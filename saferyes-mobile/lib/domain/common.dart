// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Shared domain primitives used across features.
library;

/// Which member of the couple performed an action.
enum Speaker { you, partner }

/// Display identity for a member of the couple (spec 07 §3.2).
class PersonRef {
  const PersonRef({
    required this.name,
    required this.initial,
    required this.colorHex,
  });

  final String name;
  final String initial;
  final int colorHex;
}

/// The demo couple. When unpaired the partner goes generic.
abstract final class People {
  static const PersonRef you =
      PersonRef(name: 'Jess', initial: 'J', colorHex: 0xFF5E7B60);
  static const PersonRef partner =
      PersonRef(name: 'Sam', initial: 'S', colorHex: 0xFFA76B4F);
  static const PersonRef partnerUnpaired =
      PersonRef(name: 'Partner', initial: 'P', colorHex: 0xFFA76B4F);

  static PersonRef of(final Speaker s, {final bool paired = true}) =>
      switch (s) {
        Speaker.you => you,
        Speaker.partner => paired ? partner : partnerUnpaired,
      };
}

/// Subscription plan role (spec 07 §4.21).
enum PlanRole { primary, secondary, none, lapsed }

/// Billing cadence.
enum BillCycle { annual, monthly }
