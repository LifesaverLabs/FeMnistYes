// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/demo/demo_partner.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart' show PairingPayload;
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/legality.dart';
import 'package:saferyes/features/partnership/cubit/partnership_copy.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';

/// Provides my current fractional age (from IdentityCubit) for match legality.
typedef AgeProvider = double? Function();

/// Provides my home-state code (from IdentityCubit) for match legality.
typedef StateCodeProvider = String? Function();

/// Pairing, unlink, plan & billing (spec 07 §0, §4.20, §4.21).
///
/// Bond severance on unlink is communicated via the returned [UnlinkOutcome]
/// — this cubit never imports BondCubit.
///
/// When a [SettingsStore] is supplied, the durable plan/billing/pairing state
/// ([PartnershipState.plan], [PartnershipState.paired],
/// [PartnershipState.trialActive], [PartnershipState.billCycle]) is hydrated
/// on construction — overriding the scenario defaults — and persisted whenever
/// a mutator changes it. The transient pairing-flow and bundle fields are
/// never stored. With no store the cubit runs purely in-memory.
class PartnershipCubit extends Cubit<PartnershipState> {
  PartnershipCubit({
    final Scenario scenario = Scenario.subscriber,
    final Clock clock = const SystemClock(),
    final AgeProvider? myAge,
    final StateCodeProvider? myStateCode,
    final SettingsStore? store,
  }) : _clock = clock,
       _myAge = myAge,
       _myStateCode = myStateCode,
       _store = store,
       super(
         PartnershipState(
           plan: defaultPlanFor(scenario),
           paired: scenario != Scenario.newUser,
         ),
       ) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final Clock _clock;
  final AgeProvider? _myAge;
  final StateCodeProvider? _myStateCode;
  final SettingsStore? _store;

  static const String _keyPlan = 'partnership.plan';
  static const String _keyPaired = 'partnership.paired';
  static const String _keyTrialActive = 'partnership.trialActive';
  static const String _keyBillCycle = 'partnership.billCycle';

  /// Hydrate the durable fields, overriding the scenario defaults resolved at
  /// construction with any persisted values (a persisted plan wins).
  Future<void> _hydrate(final SettingsStore store) async {
    final String? planName = await store.getString(_keyPlan);
    final PlanRole plan = PlanRole.values.asNameMap()[planName] ?? state.plan;
    final bool paired = await store.getBool(_keyPaired, fallback: state.paired);
    final bool trialActive = await store.getBool(
      _keyTrialActive,
      fallback: state.trialActive,
    );
    final String? cycleName = await store.getString(_keyBillCycle);
    final BillCycle billCycle =
        BillCycle.values.asNameMap()[cycleName] ?? state.billCycle;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        plan: plan,
        paired: paired,
        trialActive: trialActive,
        billCycle: billCycle,
      ),
    );
  }

  /// Persist the durable plan/billing/pairing fields (fire-and-forget, matching
  /// the store's other cubits). No-op without a store.
  void _persistDurable() {
    final SettingsStore? store = _store;
    if (store == null) {
      return;
    }
    store
      ..setString(_keyPlan, state.plan.name)
      ..setBool(_keyPaired, value: state.paired)
      ..setBool(_keyTrialActive, value: state.trialActive)
      ..setString(_keyBillCycle, state.billCycle.name);
  }

  /// Scenario → default plan (spec 07 §0).
  static PlanRole defaultPlanFor(final Scenario scenario) => switch (scenario) {
    Scenario.newUser => PlanRole.none,
    Scenario.covered => PlanRole.secondary,
    Scenario.subscriber => PlanRole.primary,
  };

  // ── Pairing flow navigation (spec 07 §4.20) ────────────────────────────

  void pairOpen() => emit(state.copyWith(pairingScreen: PairingScreen.menu));

  void pairClose() => emit(state.copyWith(pairingScreen: PairingScreen.none));

  void showPairingQr() => emit(state.copyWith(pairingScreen: PairingScreen.qr));

  void showPairingBump() =>
      emit(state.copyWith(pairingScreen: PairingScreen.bump));

  /// Handshake done — show the received card BEFORE committing the link.
  void showReceivedCard() =>
      emit(state.copyWith(pairingScreen: PairingScreen.match));

  /// Records a partner scanned and cryptographically verified from their
  /// pairing QR code, then shows the received card before the link is
  /// committed. [name] and [dateOfBirthIso] come from the authenticated
  /// [PairingPayload]; the match legality check runs against the scanned DOB.
  void receiveScannedPairing({
    required final String name,
    required final String dateOfBirthIso,
    required final String partnerId,
  }) => emit(
    state.copyWith(
      scannedPartnerName: name,
      scannedPartnerDobIso: dateOfBirthIso,
      scannedPartnerId: partnerId,
      pairingScreen: PairingScreen.match,
    ),
  );

  /// Display name for the match card — the scanned partner's own name from a
  /// real pairing, or the generic demo partner on a single device.
  String get matchPartnerName => state.scannedPartnerName ?? People.partner.name;

  /// Avatar initial for the match card.
  String get matchPartnerInitial {
    final String? name = state.scannedPartnerName;
    return (name != null && name.trim().isNotEmpty)
        ? name.trim()[0].toUpperCase()
        : People.partner.initial;
  }

  void rejectMatch() => emit(state.copyWith(pairingScreen: PairingScreen.menu));

  /// Opens the unlink confirmation screen.
  void openUnlinkConfirm() =>
      emit(state.copyWith(pairingScreen: PairingScreen.confirm));

  // ── Match legality (spec 06 §1.4) ──────────────────────────────────────

  /// The partner's attested age from the exchanged profile card — the DOB
  /// scanned from a real pairing, or the demo partner's on a single device.
  double? get partnerAttestedAge =>
      ageFromDob(state.scannedPartnerDobIso ?? kDemoPartnerAttestedDob, _clock.now());

  String get partnerAttestLineText =>
      partnerAttestLine(fmtAge(partnerAttestedAge));

  String get _stateName {
    final String? code = _myStateCode?.call();
    return stateNameFor(code == null || code.isEmpty ? null : code);
  }

  /// Legality of THIS pairing under my state's law. `null` when my own age
  /// isn't on file yet — then we can't judge, so we don't block.
  bool? get matchLegal {
    final double? a = _myAge?.call();
    if (a == null) {
      return null;
    }
    final String? code = _myStateCode?.call();
    return pairLegal(
      a,
      partnerAttestedAge,
      lawFor(code == null || code.isEmpty ? null : code),
    );
  }

  /// Confirm is allowed when legal, or when we can't judge.
  bool get matchCanConfirm => matchLegal ?? true;

  String get matchLegalNote => switch (matchLegal) {
    true => matchLegalNoteLegal(_stateName),
    false => matchLegalNoteIllegal(
      state: _stateName,
      age: fmtAge(partnerAttestedAge),
    ),
    null => kMatchLegalNoteUnknown,
  };

  /// Confirming the identity is what actually commits the pairing
  /// (spec 07 §4.20 `confirmMatch`). [obResume] comes from onboarding.
  MatchConfirmOutcome confirmMatch({required final bool obResume}) {
    if (matchLegal == false) {
      return MatchConfirmOutcome.blockedIllegal;
    }
    final bool needs = state.trialNeeded;
    if (obResume && needs) {
      // Fresh user: link made; the couple decides who pays at the trial gate.
      emit(state.copyWith(paired: true, pairingScreen: PairingScreen.none));
      _persistDurable();
      return MatchConfirmOutcome.resumeTrial;
    }
    if (obResume && state.plan == PlanRole.secondary) {
      // Already covered by partner: nothing to buy — finish onboarding.
      emit(state.copyWith(paired: true, pairingScreen: PairingScreen.none));
      _persistDurable();
      return MatchConfirmOutcome.resumeDone;
    }
    // Existing subscriber (or standalone re-pair): enfold partner.
    emit(state.copyWith(paired: true, pairingScreen: PairingScreen.license));
    _persistDurable();
    return MatchConfirmOutcome.license;
  }

  // ── Couples license (spec 07 §4.20) ────────────────────────────────────

  void confirmLicense() {
    emit(
      state.copyWith(plan: PlanRole.primary, pairingScreen: PairingScreen.done),
    );
    _persistDurable();
  }

  void toLicensePick() =>
      emit(state.copyWith(pairingScreen: PairingScreen.licensepick));

  void licenseBack() =>
      emit(state.copyWith(pairingScreen: PairingScreen.license));

  void pickMeForLicense() {
    emit(
      state.copyWith(plan: PlanRole.primary, pairingScreen: PairingScreen.done),
    );
    _persistDurable();
  }

  void pickPartnerForLicense() {
    emit(
      state.copyWith(
        plan: PlanRole.secondary,
        pairingScreen: PairingScreen.done,
      ),
    );
    _persistDurable();
  }

  String get unlinkLicenseLine => state.plan == PlanRole.secondary
      ? kUnlinkLicenseSecondary
      : kUnlinkLicensePrimary;

  String get doneCoverageLine => state.plan == PlanRole.secondary
      ? kDoneCoverageSecondary
      : kDoneCoveragePrimary;

  /// Closes the "Paired and ready" screen (`closePairedDone`). When resuming
  /// onboarding, tells the caller which step to resume at.
  PairingCloseOutcome closePairedDone({required final bool obResume}) {
    final bool needs = state.trialNeeded;
    emit(state.copyWith(pairingScreen: PairingScreen.none));
    if (!obResume) {
      return PairingCloseOutcome.closed;
    }
    return needs
        ? PairingCloseOutcome.resumeTrial
        : PairingCloseOutcome.resumeDone;
  }

  /// Unlinks the partner (biometric-gated upstream). Severs the bond
  /// silently (no banner) via the outcome; a secondary account lapses.
  UnlinkOutcome unlink() {
    final bool lapsed = state.plan == PlanRole.secondary;
    emit(
      state.copyWith(
        paired: false,
        pairingScreen: PairingScreen.menu,
        plan: lapsed ? PlanRole.lapsed : state.plan,
      ),
    );
    _persistDurable();
    return UnlinkOutcome(severBond: true, planLapsed: lapsed);
  }

  // ── Partner display fallbacks (spec 07 §4.20–§4.21) ────────────────────

  String get pairingDeviceName =>
      state.paired ? kPairingDeviceNamePaired : kPairingDeviceNameUnpaired;

  String get pairingDeviceLetter =>
      state.paired ? kPairingDeviceLetterPaired : kPairingDeviceLetterUnpaired;

  String get linkStatusSub => state.paired ? kLinkSubLinked : kLinkSubUnlinked;

  String get linkMenuStatus =>
      state.paired ? kLinkMenuStatusConnected : kLinkMenuStatusWaiting;

  String get planCoverName =>
      state.paired ? kPlanCoverNameLinked : kPlanCoverNameUnlinked;

  String get planCoverSub =>
      state.paired ? kPlanCoverSubLinked : kPlanCoverSubUnlinked;

  String get planCoverLetter =>
      state.paired ? kPlanCoverLetterLinked : kPlanCoverLetterUnlinked;

  // ── Plan & billing (spec 07 §4.21) ─────────────────────────────────────

  void billSetAnnual() {
    emit(state.copyWith(billCycle: BillCycle.annual));
    _persistDurable();
  }

  void billSetMonthly() {
    emit(state.copyWith(billCycle: BillCycle.monthly));
    _persistDurable();
  }

  /// Restart a plan as primary (lapsed/secondary views' `planStartOwn`).
  void planStartOwn() {
    emit(state.copyWith(plan: PlanRole.primary));
    _persistDurable();
  }

  /// Onboarding trial gate: subscribe — start the 7-day trial as primary.
  void startTrialAsPrimary() {
    emit(state.copyWith(plan: PlanRole.primary, trialActive: true));
    _persistDurable();
  }

  /// Onboarding trial gate: the partner subscribes instead.
  void becomeSecondary() {
    emit(state.copyWith(plan: PlanRole.secondary));
    _persistDurable();
  }

  String get planCycleLabel => state.billCycle == BillCycle.annual
      ? kPlanCycleAnnual
      : kPlanCycleMonthly;

  String get planTitle => switch (state.plan) {
    PlanRole.primary || PlanRole.secondary => kPlanTitleCouples,
    PlanRole.lapsed => kPlanTitleLapsed,
    PlanRole.none => kPlanTitleNone,
  };

  String get planRole => switch (state.plan) {
    PlanRole.primary =>
      state.trialActive ? kPlanRolePrimaryTrial : kPlanRolePrimary,
    PlanRole.secondary => planRoleSecondary(
      state.paired ? kDemoPartnerName : 'your partner',
    ),
    PlanRole.lapsed => kPlanRoleLapsed,
    PlanRole.none => kPlanRoleNone,
  };

  String get planPriceLine => switch (state.plan) {
    PlanRole.primary when state.trialActive =>
      state.billCycle == BillCycle.annual
          ? kPriceLineTrialAnnual
          : kPriceLineTrialMonthly,
    PlanRole.primary =>
      state.billCycle == BillCycle.annual
          ? kPriceLinePrimaryAnnual
          : kPriceLinePrimaryMonthly,
    PlanRole.secondary => kPriceLineSecondary,
    PlanRole.none || PlanRole.lapsed => kPriceLineNoneOrLapsed,
  };

  String get billSwitchNote => state.billCycle == BillCycle.annual
      ? kBillSwitchNoteAnnual
      : kBillSwitchNoteMonthly;

  // ── Bundle-code redemption (spec 07 §4.18 bundle, 04 §12) ──────────────

  void openBundle() => emit(
    state.copyWith(bundleOpen: true, bundleCode: '', bundleTried: false),
  );

  void closeBundle() => emit(state.copyWith(bundleOpen: false));

  /// Typing resets the "tried" flag.
  void bundleCodeChanged(final String value) =>
      emit(state.copyWith(bundleCode: value, bundleTried: false));

  /// Guarded non-blank; always yields the no-match outcome in the prototype.
  void checkBundle() {
    if (state.bundleCode.trim().isEmpty) {
      return;
    }
    emit(state.copyWith(bundleTried: true));
  }
}
