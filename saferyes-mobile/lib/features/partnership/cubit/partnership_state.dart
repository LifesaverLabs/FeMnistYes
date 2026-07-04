// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart'
    show PartnershipCubit;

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
/// `confirmMatch`). Resume outcomes hand control back to onboarding.
enum MatchConfirmOutcome { blockedIllegal, resumeTrial, resumeDone, license }

/// Result of closing the "Paired and ready" screen (`closePairedDone`).
enum PairingCloseOutcome { closed, resumeTrial, resumeDone }

/// Outcome of unlinking (spec 07 §4.20 `unlink`): the bond is always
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
    this.pairingScreen = PairingScreen.none,
    this.bundleOpen = false,
    this.bundleCode = '',
    this.bundleTried = false,
    this.scannedPartnerName,
    this.scannedPartnerDobIso,
    this.scannedPartnerId,
    this.linkId,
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
  final PairingScreen pairingScreen;

  /// Bundle-code redemption sheet open.
  final bool bundleOpen;

  /// Bundle-code input.
  final String bundleCode;

  /// A redemption was attempted (always yields no-match in the prototype).
  final bool bundleTried;

  /// Name from the partner's scanned QR card, once a real pairing code has
  /// been read. Null in the single-device demo (the generic demo partner
  /// stands in). See [PartnershipCubit.receiveScannedPairing].
  final String? scannedPartnerName;

  /// Attested date of birth (ISO `yyyy-MM-dd`) from the partner's scanned
  /// card — feeds the match legality check. Null in the demo.
  final String? scannedPartnerDobIso;

  /// The scanned partner device's id. Null in the demo.
  final String? scannedPartnerId;

  /// The stable identifier for this pairing/link, established when the pairing
  /// is committed (see [PartnershipCubit]). It is the scope conflict recordings
  /// are filed under and the couple-sync link key the recording pipeline runs
  /// on. Durable and stable for the life of the pairing; null before pairing.
  final String? linkId;

  /// A plan still needs to be started (spec 07 §0 `trialNeeded`).
  bool get trialNeeded => plan == PlanRole.none || plan == PlanRole.lapsed;

  PartnershipState copyWith({
    final PlanRole? plan,
    final bool? paired,
    final bool? trialActive,
    final BillCycle? billCycle,
    final PairingScreen? pairingScreen,
    final bool? bundleOpen,
    final String? bundleCode,
    final bool? bundleTried,
    final String? scannedPartnerName,
    final String? scannedPartnerDobIso,
    final String? scannedPartnerId,
    final String? linkId,
  }) => PartnershipState(
    plan: plan ?? this.plan,
    paired: paired ?? this.paired,
    trialActive: trialActive ?? this.trialActive,
    billCycle: billCycle ?? this.billCycle,
    pairingScreen: pairingScreen ?? this.pairingScreen,
    bundleOpen: bundleOpen ?? this.bundleOpen,
    bundleCode: bundleCode ?? this.bundleCode,
    bundleTried: bundleTried ?? this.bundleTried,
    scannedPartnerName: scannedPartnerName ?? this.scannedPartnerName,
    scannedPartnerDobIso: scannedPartnerDobIso ?? this.scannedPartnerDobIso,
    scannedPartnerId: scannedPartnerId ?? this.scannedPartnerId,
    linkId: linkId ?? this.linkId,
  );

  @override
  List<Object?> get props => <Object?>[
    plan,
    paired,
    trialActive,
    billCycle,
    pairingScreen,
    bundleOpen,
    bundleCode,
    bundleTried,
    scannedPartnerName,
    scannedPartnerDobIso,
    scannedPartnerId,
    linkId,
  ];
}
