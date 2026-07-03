// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/domain/common.dart';

/// Demo scenario prop (spec 07 §0) — drives plan/pairing defaults.
enum Scenario { newUser, subscriber, covered }

/// Pairing flow position (spec 07 §4.20). `none` = flow closed.
enum PairingScreen {
  none,
  menu,
  qr,
  bump,
  match,
  done,
  confirm,
  license,
  licensepick,
}

/// Result of confirming the received partner card (spec 07 §4.20
/// `pvMatchConfirm`). Resume outcomes hand control back to onboarding.
enum MatchConfirmOutcome { blockedIllegal, resumeTrial, resumeDone, license }

/// Result of closing the "Paired and ready" screen (`pvDoneClose`).
enum PairingCloseOutcome { closed, resumeTrial, resumeDone }

/// Outcome of unlinking (spec 07 §4.20 `pvUnlink`): the bond is always
/// severed silently (BondCubit reacts to this — not imported here), and a
/// secondary account lapses.
class UnlinkOutcome extends Equatable {
  const UnlinkOutcome({required this.severBond, required this.planLapsed});

  /// Always true — unlinking severs the bond (no severed banner).
  final bool severBond;

  /// True when the account was secondary and its coverage lapsed.
  final bool planLapsed;

  @override
  List<Object?> get props => <Object?>[severBond, planLapsed];
}

/// Partnership: pairing, plan & billing state (spec 07 §0, §4.20, §4.21).
///
/// Scenario defaults are resolved into [plan]/[paired] at construction, so
/// the state never carries the prototype's `null → default` dance.
class PartnershipState extends Equatable {
  const PartnershipState({
    required this.plan,
    required this.paired,
    this.trialActive = false,
    this.billCycle = BillCycle.annual,
    this.pv = PairingScreen.none,
    this.bnOpen = false,
    this.bnCode = '',
    this.bnTried = false,
  });

  /// Current plan role (scenario default until changed).
  final PlanRole plan;

  /// Paired with a partner (scenario default until changed).
  final bool paired;

  /// 7-day free trial running.
  final bool trialActive;

  /// Billing cadence — the subscriber is on exactly one at a time.
  final BillCycle billCycle;

  /// Pairing flow screen.
  final PairingScreen pv;

  /// Bundle-code redemption sheet open.
  final bool bnOpen;

  /// Bundle-code input.
  final String bnCode;

  /// A redemption was attempted (always yields no-match in the prototype).
  final bool bnTried;

  /// A plan still needs to be started (spec 07 §0 `trialNeeded`).
  bool get trialNeeded => plan == PlanRole.none || plan == PlanRole.lapsed;

  PartnershipState copyWith({
    final PlanRole? plan,
    final bool? paired,
    final bool? trialActive,
    final BillCycle? billCycle,
    final PairingScreen? pv,
    final bool? bnOpen,
    final String? bnCode,
    final bool? bnTried,
  }) => PartnershipState(
    plan: plan ?? this.plan,
    paired: paired ?? this.paired,
    trialActive: trialActive ?? this.trialActive,
    billCycle: billCycle ?? this.billCycle,
    pv: pv ?? this.pv,
    bnOpen: bnOpen ?? this.bnOpen,
    bnCode: bnCode ?? this.bnCode,
    bnTried: bnTried ?? this.bnTried,
  );

  @override
  List<Object?> get props => <Object?>[
    plan,
    paired,
    trialActive,
    billCycle,
    pv,
    bnOpen,
    bnCode,
    bnTried,
  ];
}
