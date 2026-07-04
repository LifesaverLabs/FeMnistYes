// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// User-facing strings for the session feature — verbatim from spec 07 §4.2/§4.9.
abstract final class SessionCopy {
  /// `sessionKind` labels (spec 07 §1.1 / §4.2 / §4.8).
  static const String kindQuick = 'Quick start';
  static const String kindStandard = 'Standard · check-in done in 1m 40s';
  static const String kindFull = 'Full check-in · everything green';
  static const String kindPrepped = 'Prepped earlier · re-signed just now';

  /// Silent-steering toggle sub copy (spec 07 §4.9).
  static const String silentSubOn = 'On — steer by tapping, mic not required';
  static const String silentSubOff =
      "Deaf, hard-of-hearing, or can't speak safely? Tap instead.";
}
