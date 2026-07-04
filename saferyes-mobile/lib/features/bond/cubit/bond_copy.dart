// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// User-facing strings for the Bedroom Bond — verbatim from spec 07 §4.11.
abstract final class BondCopy {
  /// `bondSeveredMsg` when the cause is a red-ended session.
  static const String severedRed =
      'Your bond is set aside. There’s nothing to prove right now — take care of yourself and each other first.';

  /// `bondSeveredMsg` for every other cause (revoke, SOS-from-stop).
  static const String severedGeneric =
      'Your bond was severed. When you’re both ready, you can earn it again from scratch.';

  /// `bondArcTitle` / `bondArcSub` when everything is met.
  static const String arcTitleMet = 'What you’ve built together';
  static const String arcSubMet =
      'Five green nights, every topic covered, every step verified. The two of you are fluent in this now.';

  /// `bondArcTitle` / `bondArcSub` while still building.
  static const String arcTitleBuilding = 'Building your bond';
  static const String arcSubBuilding =
      'A trusted bond is earned, not switched on. Here’s what’s left before you can certify it together.';

  /// The five verification items (icon name · title · sub), in order.
  static const List<({String icon, String title, String sub})>
  verifications = <({String icon, String title, String sub})>[
    (
      icon: 'record_voice_over',
      title: 'You learned the words',
      sub: 'Your safewords are set — one word, and everything stops.',
    ),
    (
      icon: 'pause_circle',
      title: 'You honored a pause',
      sub: 'A “yellow” landed and you slowed down instead of pushing through.',
    ),
    (
      icon: 'restart_alt',
      title: 'You came back on your terms',
      sub:
          'The person who called it brought the night back with a clear green.',
    ),
    (
      icon: 'shield',
      title: 'You rehearsed the exit',
      sub:
          'Run the Stop · Separate · Settle drill together, all the way through.',
    ),
    (
      icon: 'spa',
      title: 'You found your rhythm',
      sub: 'A full green night, hands-free — no fumbling for the phone.',
    ),
  ];
}
