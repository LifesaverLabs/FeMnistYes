// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/data/services/listening/phrase_matcher.dart';
import 'package:saferyes/data/services/listening_service.dart';

void main() {
  PhraseMatcher matcher({
    final String yellowWord = 'Yellow',
    final String redWord = 'Red light',
    final String greenPhrase = 'Yes, yes',
  }) => PhraseMatcher(
    yellowWord: yellowWord,
    redWord: redWord,
    greenPhrase: greenPhrase,
  );

  group('PhraseMatcher exact matching', () {
    test('matches each configured phrase exactly', () {
      final m = matcher();
      expect(m.match('yellow').single.kind, SafewordKind.yellow);
      expect(m.match('red light').single.kind, SafewordKind.red);
      expect(m.match('yes yes').single.kind, SafewordKind.green);
    });

    test('is case-insensitive and punctuation-blind', () {
      final m = matcher();
      expect(m.match('RED LIGHT!').single.kind, SafewordKind.red);
      expect(m.match('Yes, yes.').single.kind, SafewordKind.green);
      expect(m.match('YeLLoW?').single.kind, SafewordKind.yellow);
    });

    test('finds a phrase embedded in a longer sentence', () {
      final m = matcher();
      final matches = m.match('i said red light please stop');
      expect(matches.single.kind, SafewordKind.red);
      expect(matches.single.phrase, 'Red light');
    });

    test('exact match reports full confidence', () {
      expect(matcher().match('red light').single.confidence, 1.0);
    });

    test('reports the canonical configured phrase, not the raw text', () {
      final m = matcher(yellowWord: 'Pineapple');
      expect(m.match('PINEAPPLE now').single.phrase, 'Pineapple');
    });

    test('emits red before yellow when both are present', () {
      final m = matcher();
      final matches = m.match('yellow then red light');
      expect(matches, hasLength(2));
      expect(matches.first.kind, SafewordKind.red);
      expect(matches.last.kind, SafewordKind.yellow);
    });
  });

  group('PhraseMatcher fuzzy matching (ASR error tolerance)', () {
    test('tolerates one edit in a medium word', () {
      // "yello" is a classic streaming-ASR rendition of "yellow".
      final m = matcher();
      final matches = m.match('yello');
      expect(matches.single.kind, SafewordKind.yellow);
      expect(matches.single.confidence, lessThan(1.0));
      expect(matches.single.confidence, greaterThan(0.7));
    });

    test('tolerates a dropped letter inside a phrase word', () {
      // "ligt" is one deletion away from "light".
      expect(matcher().match('red ligt').single.kind, SafewordKind.red);
    });

    test('tolerates two edits only in long words', () {
      final m = matcher(redWord: 'Pineapple');
      // "pinapl" → "pineapple" is 3 edits: too far.
      expect(m.match('pinapl'), isEmpty);
      // "pineappl" and "pinapple" are within 2 edits of a 9-letter word.
      expect(m.match('pineappl').single.kind, SafewordKind.red);
      expect(m.match('pinapple').single.kind, SafewordKind.red);
    });

    test('short words get zero tolerance', () {
      // "red" (3 letters) must be exact: "rad" must NOT trigger red.
      expect(matcher(redWord: 'Red').match('rad light'), isEmpty);
    });

    test('does not stretch tolerance to unrelated words', () {
      final m = matcher();
      // "willow" is 2 edits from "yellow" — beyond the 1-edit budget for
      // a 6-letter word — and "lite" is 3 edits from "light".
      expect(m.match('willow'), isEmpty);
      expect(m.match('red lite'), isEmpty);
      expect(m.match('purple table'), isEmpty);
    });

    test('a single word of a multi-word phrase is not enough', () {
      final m = matcher();
      expect(m.match('red'), isEmpty);
      expect(m.match('light'), isEmpty);
      expect(m.match('yes'), isEmpty);
    });

    test('negative cases yield no matches', () {
      final m = matcher();
      expect(m.match(''), isEmpty);
      expect(m.match('   '), isEmpty);
      expect(m.match('completely unrelated sentence'), isEmpty);
      expect(m.match('green banana daiquiri'), isEmpty);
    });
  });

  group('PhraseMatcher helpers', () {
    test('normalize lowercases and strips punctuation', () {
      expect(PhraseMatcher.normalize('Yes, yes!'), ['yes', 'yes']);
      expect(PhraseMatcher.normalize('  Red   LIGHT. '), ['red', 'light']);
      expect(PhraseMatcher.normalize(''), isEmpty);
    });

    test('editDistance computes Levenshtein distance', () {
      expect(PhraseMatcher.editDistance('red', 'red'), 0);
      expect(PhraseMatcher.editDistance('red', 'rad'), 1);
      expect(PhraseMatcher.editDistance('light', 'ligt'), 1);
      expect(PhraseMatcher.editDistance('light', 'lite'), 3);
      expect(PhraseMatcher.editDistance('', 'abc'), 3);
    });

    test('toleranceFor scales with word length', () {
      expect(PhraseMatcher.toleranceFor('red'), 0);
      expect(PhraseMatcher.toleranceFor('light'), 1);
      expect(PhraseMatcher.toleranceFor('yellow'), 1);
      expect(PhraseMatcher.toleranceFor('pineapple'), 2);
    });
  });

  group('TranscriptWindow', () {
    final t0 = DateTime(2026, 7, 3, 12);

    test('joins utterances that arrive close together', () {
      final window = TranscriptWindow()
        ..add('red', t0)
        ..add('light', t0.add(const Duration(seconds: 1)));
      final joined = window.joined(t0.add(const Duration(seconds: 1)));
      expect(joined, 'red light');
      expect(matcher().match(joined).single.kind, SafewordKind.red);
    });

    test('drops utterances outside the time window', () {
      final window = TranscriptWindow()
        ..add('red', t0)
        ..add('light', t0.add(const Duration(seconds: 10)));
      expect(window.joined(t0.add(const Duration(seconds: 10))), 'light');
    });

    test('caps buffered entries', () {
      final window = TranscriptWindow(
        window: const Duration(minutes: 1),
        maxEntries: 3,
      );
      for (var i = 0; i < 5; i++) {
        window.add('w$i', t0);
      }
      expect(window.joined(t0), 'w2 w3 w4');
    });

    test('clear empties the buffer', () {
      final window = TranscriptWindow()..add('red', t0);
      window.clear();
      expect(window.joined(t0), isEmpty);
    });
  });

  group('ASR word-split and apostrophe robustness (speaker_eval findings)', () {
    test('a compound safeword split by the ASR still matches', () {
      // Streaming BPE ASR emits "Mayday" as "MAY DAY".
      final m = PhraseMatcher(yellowWord: 'Pineapple', redWord: 'Mayday');
      final matches = m.match('MAY DAY');
      expect(matches, hasLength(1));
      expect(matches.single.kind, SafewordKind.red);
      expect(matches.single.confidence, 1.0);
    });

    test('a split compound inside a sentence matches', () {
      final m = PhraseMatcher(yellowWord: 'Butterfly', redWord: 'Mayday');
      expect(
        m.match('i said may day everything stops now').single.kind,
        SafewordKind.red,
      );
      expect(
        m.match('wait butter fly slow down').single.kind,
        SafewordKind.yellow,
      );
    });

    test('possessive ASR artifacts cost edit distance, not the word', () {
      // "banana split" often comes out "BANANA'S SPLIT".
      final m = PhraseMatcher(yellowWord: 'Zinnia', redWord: 'Banana split');
      final matches = m.match("BANANA'S SPLIT");
      expect(matches, hasLength(1));
      expect(matches.single.kind, SafewordKind.red);
    });

    test('short-word strictness survives joining', () {
      final m = PhraseMatcher(yellowWord: 'Yellow', redWord: 'Red');
      // The classic guard stays: "rad" never fires "red" (short words get
      // zero tolerance), even though joins add candidate windows.
      expect(m.match('rad idea'), isEmpty);
      // A safeword the ASR split in half still lands (joined "yelow" is
      // within the 6-letter tolerance) — safety-first fuzziness on purpose.
      expect(m.match('ye low battery').single.kind, SafewordKind.yellow);
    });
  });
}
