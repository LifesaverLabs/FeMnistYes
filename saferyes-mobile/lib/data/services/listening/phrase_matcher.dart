// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/listening_service.dart';

/// A configured phrase found inside a transcript.
class PhraseMatch {
  const PhraseMatch({
    required this.kind,
    required this.phrase,
    required this.confidence,
  });

  final SafewordKind kind;

  /// The canonical configured phrase (not the raw ASR text).
  final String phrase;

  /// 1.0 for an exact word-for-word match, lower when fuzzy matching had
  /// to absorb small ASR errors.
  final double confidence;
}

/// Pure transcript → safeword matching, ported from safeword-mobile's
/// PhraseDetector and adapted to Safer Yes' fixed three-phrase config
/// (yellow word, red word, green lift phrase).
///
/// Matching is case-insensitive and punctuation-blind, scans a sliding
/// word window so phrases embedded in a sentence still hit, and tolerates
/// small ASR errors per word via a length-scaled edit distance (streaming
/// ASR loves "yello" and "red lite"). Short words get zero tolerance so
/// "red" never fires on "rad".
class PhraseMatcher {
  PhraseMatcher({
    required final String yellowWord,
    required final String redWord,
    final String greenPhrase = 'Yes, yes',
  }) : _entries = [
         // Red first: when one utterance somehow matches several phrases,
         // the most safety-critical detection is emitted first.
         _Entry(SafewordKind.red, redWord),
         _Entry(SafewordKind.yellow, yellowWord),
         _Entry(SafewordKind.green, greenPhrase),
       ];

  final List<_Entry> _entries;

  /// All configured phrases found in [transcript] (at most one match per
  /// kind), best-scoring window first per entry, red before yellow before
  /// green.
  ///
  /// Besides the transcript as heard, each adjacent word pair is also tried
  /// joined: streaming BPE ASR splits compound safewords ("Mayday" comes out
  /// "MAY DAY"), which per-word alignment alone can never absorb — measured
  /// by tool/speaker_eval.dart on the TTS corpus.
  List<PhraseMatch> match(final String transcript) {
    final words = normalize(transcript);
    if (words.isEmpty) {
      return const [];
    }

    final matches = <PhraseMatch>[];
    for (final entry in _entries) {
      double? best = _bestWindowScore(words, entry.words);
      for (final variant in _joinedVariants(words)) {
        final score = _bestWindowScore(variant, entry.words);
        if (score != null && (best == null || score > best)) {
          best = score;
        }
      }
      if (best != null) {
        matches.add(
          PhraseMatch(kind: entry.kind, phrase: entry.phrase, confidence: best),
        );
      }
    }
    return matches;
  }

  /// Every variant of [words] with one adjacent pair joined —
  /// ["i", "said", "may", "day"] yields (among others)
  /// ["i", "said", "mayday"].
  static Iterable<List<String>> _joinedVariants(
    final List<String> words,
  ) sync* {
    for (var i = 0; i + 1 < words.length; i++) {
      yield [
        ...words.take(i),
        words[i] + words[i + 1],
        ...words.skip(i + 2),
      ];
    }
  }

  /// Lowercased words with punctuation stripped — "Yes, yes!" becomes
  /// ["yes", "yes"]. Apostrophes are dropped entirely (not split on): the
  /// ASR loves possessive artifacts ("BANANA'S" for "bananas"), and a
  /// stray apostrophe must cost edit distance 1, not break the word.
  static List<String> normalize(final String text) => text
      .toLowerCase()
      .replaceAll("'", '')
      .replaceAll(RegExp('[^a-z0-9]+'), ' ')
      .trim()
      .split(' ')
      .where((final w) => w.isNotEmpty)
      .toList();

  /// Edit-distance budget for a phrase word: short words must be exact,
  /// longer ones absorb one or two ASR slips.
  static int toleranceFor(final String word) {
    if (word.length <= 3) {
      return 0;
    }
    if (word.length <= 6) {
      return 1;
    }
    return 2;
  }

  /// Levenshtein distance, small-word sized (phrases are a few words).
  static int editDistance(final String a, final String b) {
    if (a == b) {
      return 0;
    }
    var previous = List<int>.generate(b.length + 1, (final j) => j);
    var current = List<int>.filled(b.length + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final substitution = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
        final insertion = current[j - 1] + 1;
        final deletion = previous[j] + 1;
        current[j] = [
          substitution,
          insertion,
          deletion,
        ].reduce((final x, final y) => x < y ? x : y);
      }
      final swap = previous;
      previous = current;
      current = swap;
    }
    return previous[b.length];
  }

  /// Best confidence over every alignment of [phraseWords] inside
  /// [transcriptWords]; null when no window passes per-word tolerance.
  double? _bestWindowScore(
    final List<String> transcriptWords,
    final List<String> phraseWords,
  ) {
    if (phraseWords.isEmpty || transcriptWords.length < phraseWords.length) {
      return null;
    }
    double? best;
    for (
      var start = 0;
      start + phraseWords.length <= transcriptWords.length;
      start++
    ) {
      final score = _windowScore(transcriptWords, start, phraseWords);
      if (score != null && (best == null || score > best)) {
        best = score;
      }
    }
    return best;
  }

  double? _windowScore(
    final List<String> transcriptWords,
    final int start,
    final List<String> phraseWords,
  ) {
    var total = 0.0;
    for (var i = 0; i < phraseWords.length; i++) {
      final expected = phraseWords[i];
      final heard = transcriptWords[start + i];
      final distance = editDistance(expected, heard);
      if (distance > toleranceFor(expected)) {
        return null;
      }
      total += 1 - distance / expected.length;
    }
    return (total / phraseWords.length).clamp(0.0, 1.0);
  }
}

class _Entry {
  _Entry(this.kind, this.phrase) : words = PhraseMatcher.normalize(phrase);

  final SafewordKind kind;
  final String phrase;
  final List<String> words;
}

/// Rolling buffer of recent ASR utterances so a phrase split across two
/// transcription results ("red" … "light") is still caught — but only when
/// the pieces arrived close together in time, which is what separates an
/// authentic multi-word phrase from coincidental words minutes apart.
/// Ported from safeword-mobile's PhraseDetector sliding window.
class TranscriptWindow {
  TranscriptWindow({
    this.window = const Duration(seconds: 2),
    this.maxEntries = 10,
  });

  /// How close together utterances must be to count as one phrase.
  final Duration window;

  /// Memory cap on buffered utterances.
  final int maxEntries;

  final List<({String text, DateTime at})> _entries = [];

  void add(final String text, final DateTime at) {
    _entries.add((text: text, at: at));
    if (_entries.length > maxEntries) {
      _entries.removeAt(0);
    }
  }

  /// The utterances within [window] of [now], oldest first, joined with
  /// spaces. Empty when nothing recent is buffered.
  String joined(final DateTime now) {
    final recent = <String>[];
    for (var i = _entries.length - 1; i >= 0; i--) {
      if (now.difference(_entries[i].at) > window) {
        break;
      }
      recent.insert(0, _entries[i].text);
    }
    return recent.join(' ');
  }

  void clear() => _entries.clear();
}
