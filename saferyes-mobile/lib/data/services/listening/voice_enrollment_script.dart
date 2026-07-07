// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// One voice-enrollment prompt: what the user reads and how long the mic
/// records for it.
class EnrollmentPrompt {
  const EnrollmentPrompt({required this.text, required this.capture});

  final String text;
  final Duration capture;
}

/// The voice-enrollment script — the single source for onboarding's voice
/// step AND the profile re-record flow, so both always train the same
/// voiceprint the same way.
///
/// Three prompts (the design's three-recording flow), each made to earn its
/// seconds (adapted from safeword-mobile's APP-311 findings — a short
/// free-form sample made voiceprints too fragile to match one-word
/// safeword utterances):
///
/// 1. A fixed warm passage — comparable across enrollments and robust to
///    FUTURE safewords (text-independent coverage).
/// 2. The yellow word spoken twice — text-dependent coverage for the word
///    that matters.
/// 3. The red word twice, then once *whispered* — safewords under stress
///    don't always come out loud, and a whisper shifts the voice enough
///    that it must be enrolled to match.
///
/// Longer captures also mean more sliding windows per recording
/// (3 s window / 1.5 s hop), so the voiceprint holds many renditions of
/// the voice instead of a fragile few.
// Intentionally a static-only namespace: pure functions grouped by domain.
// ignore: avoid_classes_with_only_static_members
abstract final class VoiceEnrollmentScript {
  /// The fixed opening passage (prompt 1).
  static const String passage =
      '“Safeword, safeword — this is my voice, and I want Safer Yes to '
      'know it well.”';

  /// Number of prompts — the enrollment UIs size their progress bars and
  /// completion gates off this.
  static const int promptCount = 3;

  static const Duration _passageCapture = Duration(seconds: 8);
  static const Duration _wordCapture = Duration(seconds: 6);
  static const Duration _whisperCapture = Duration(seconds: 8);

  /// The three prompts for the given safewords.
  static List<EnrollmentPrompt> prompts({
    required final String yellowWord,
    required final String redWord,
  }) => [
    const EnrollmentPrompt(text: passage, capture: _passageCapture),
    EnrollmentPrompt(
      text: '“$yellowWord. $yellowWord.”',
      capture: _wordCapture,
    ),
    EnrollmentPrompt(
      text: '“$redWord. $redWord.” — then once more in a whisper',
      capture: _whisperCapture,
    ),
  ];
}
