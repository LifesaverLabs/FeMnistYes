// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The standardized voice-enrollment script (APP-311).
///
/// Everyone reads the same thing, the same way: a short, warm passage
/// chosen for broad phonetic coverage (every English vowel, the major
/// consonant clusters, rising and falling intonation), followed by the
/// couple's ACTUAL active safewords spoken twice each. The fixed passage
/// makes voiceprints comparable across enrollments and robust to future
/// safewords; the safeword lines add text-dependent coverage for the
/// exact words that matter most.
///
/// Replaces the old "speak naturally for 8 seconds" free-form prompt,
/// which produced a single fragile voiceprint from whatever the user
/// happened to say.
// Intentionally a static-only namespace (same pattern as
// ModelVersionManager): pure functions grouped by domain.
// ignore: avoid_classes_with_only_static_members
abstract final class SpeakerEnrollmentScript {
  /// The fixed phonetic passage, one line per breath. Written for warmth
  /// and phonetic breadth, not poetry prizes.
  static const List<String> passage = [
    'Hello — this is my voice, and I want Safeword to know it well.',
    'We choose our joy together, and we choose our limits out loud.',
    'Bright mornings, quiet evenings, thunder and blue water.',
    'Ask me clearly, hear me fully, and pause the moment I say so.',
    'One, two, three, four, five — yes, maybe, no.',
    'When either of us speaks up, everything gently stops.',
  ];

  /// Rough reading pace used to size the recording window.
  static const double _wordsPerSecond = 1.8;

  /// Never shorter than this — the old 8-second enrollment was a big
  /// part of why recognition struggled.
  static const int minimumSeconds = 20;

  /// The full script: the fixed passage plus each active safeword read
  /// twice (deduplicated case-insensitively, original casing kept).
  static List<String> linesFor(final List<String> activeSafewords) {
    final seen = <String>{};
    final safewordLines = <String>[];
    for (final word in activeSafewords) {
      final key = word.trim().toLowerCase();
      if (key.isEmpty || !seen.add(key)) {
        continue;
      }
      final spoken = word.trim();
      safewordLines.add('$spoken. $spoken.');
    }
    return [
      ...passage,
      if (safewordLines.isNotEmpty)
        'Now your safewords, twice each, naturally:',
      ...safewordLines,
    ];
  }

  /// Estimated reading time for [activeSafewords]'s script — drives the
  /// recording timer so the window always fits the reader.
  static int estimatedSeconds(final List<String> activeSafewords) {
    final lines = linesFor(activeSafewords);
    final words = lines.fold<int>(
      0,
      (final sum, final line) => sum + line.split(RegExp(r'\s+')).length,
    );
    final estimate = (words / _wordsPerSecond).ceil();
    return estimate < minimumSeconds ? minimumSeconds : estimate;
  }
}
