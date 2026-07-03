// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// User-facing strings for the consent pulse — verbatim from spec 07 §4.9.
abstract final class ConsentPulseCopy {
  /// In-session card, nudge pending (`cpStage` 1).
  static const String nudgedTitle = 'A gentle nudge';
  static const String nudgedSub =
      'One soft buzz on your phone. Say “Yes, yes” if you’re into it — nothing happens if you don’t.';

  /// In-session card, calm listening (`cpStage` 0).
  static const String calmTitle = 'Consent pulse · on';

  /// Settings row sub copy (off variant).
  static const String rowSubOff = 'Off · optional enthusiasm nudge';

  /// Settings toggle sub copy (off variant).
  static const String toggleSubOff = 'Off — turn on when you both want it';
}

/// In-session calm card sub — interval-dependent.
String consentPulseCalmSub(final int intervalMin) =>
    'A soft nudge every $intervalMin min. Say “Yes, yes” anytime to lift the score.';

/// Settings row sub copy (on variant).
String consentPulseRowSubOn(final int intervalMin) =>
    'On · gentle “Yes, yes” nudge every $intervalMin min';

/// Settings toggle sub copy (on variant).
String consentPulseToggleSubOn(final int intervalMin) =>
    'On — a soft nudge every $intervalMin min';
