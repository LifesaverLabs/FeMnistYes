// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Shared domain primitives used across features.
library;

import 'package:saferyes/data/demo/demo_partner.dart';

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

/// Display identities for the couple.
///
/// [you] is the local user's own demo identity. [partner] is a GENERIC
/// stand-in — no fabricated person is hard-coded here; a real pairing replaces
/// it with the partner's exchanged profile card (see
/// `package:saferyes/data/demo/demo_partner.dart`).
// ignore: avoid_classes_with_only_static_members — demo identity namespace, mirrors SyColors
abstract final class People {
  static const PersonRef you = PersonRef(
    name: 'Jess',
    initial: 'J',
    colorHex: 0xFF5E7B60,
  );

  /// Generic linked-partner stand-in for the standalone demo.
  static const PersonRef partner = PersonRef(
    name: kDemoPartnerName,
    initial: kDemoPartnerInitial,
    colorHex: kDemoPartnerColor,
  );

  /// Shown before any partner is linked.
  static const PersonRef partnerUnpaired = PersonRef(
    name: 'your partner',
    initial: '+',
    colorHex: kDemoPartnerColor,
  );

  static PersonRef of(final Speaker speaker, {final bool paired = true}) =>
      switch (speaker) {
        Speaker.you => you,
        Speaker.partner => paired ? partner : partnerUnpaired,
      };
}

/// Subscription plan role (spec 07 §4.21).
enum PlanRole { primary, secondary, none, lapsed }

/// Billing cadence.
enum BillCycle { annual, monthly }
