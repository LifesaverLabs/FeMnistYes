// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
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
class PartnershipCubit extends Cubit<PartnershipState> {
  PartnershipCubit({
    final Scenario scenario = Scenario.subscriber,
    final Clock clock = const SystemClock(),
    final AgeProvider? myAge,
    final StateCodeProvider? myStateCode,
  }) : _clock = clock,
       _myAge = myAge,
       _myStateCode = myStateCode,
       super(
         PartnershipState(
           plan: defaultPlanFor(scenario),
           paired: scenario != Scenario.newUser,
         ),
       );

  final Clock _clock;
  final AgeProvider? _myAge;
  final StateCodeProvider? _myStateCode;

  /// Scenario → default plan (spec 07 §0).
  static PlanRole defaultPlanFor(final Scenario scenario) => switch (scenario) {
    Scenario.newUser => PlanRole.none,
    Scenario.covered => PlanRole.secondary,
    Scenario.subscriber => PlanRole.primary,
  };

  // ── Pairing flow navigation (spec 07 §4.20) ────────────────────────────

  void pairOpen() => emit(state.copyWith(pv: PairingScreen.menu));

  void pairClose() => emit(state.copyWith(pv: PairingScreen.none));

  void pvQr() => emit(state.copyWith(pv: PairingScreen.qr));

  void pvBump() => emit(state.copyWith(pv: PairingScreen.bump));

  /// Handshake done — show the received card BEFORE committing the link.
  void pvPaired() => emit(state.copyWith(pv: PairingScreen.match));

  void pvMatchReject() => emit(state.copyWith(pv: PairingScreen.menu));

  /// Opens the unlink confirmation screen.
  void pvConfirm() => emit(state.copyWith(pv: PairingScreen.confirm));

  // ── Match legality (spec 06 §1.4) ──────────────────────────────────────

  /// Sam's attested age from the exchanged profile card.
  double? get samAttestedAge => ageFromDob(kSamAttestedDob, _clock.now());

  String get samAttestLineText => samAttestLine(fmtAge(samAttestedAge));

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
      samAttestedAge,
      lawFor(code == null || code.isEmpty ? null : code),
    );
  }

  /// Confirm is allowed when legal, or when we can't judge.
  bool get matchCanConfirm => matchLegal ?? true;

  String get matchLegalNote => switch (matchLegal) {
    true => matchLegalNoteLegal(_stateName),
    false => matchLegalNoteIllegal(
      state: _stateName,
      age: fmtAge(samAttestedAge),
    ),
    null => kMatchLegalNoteUnknown,
  };

  /// Confirming the identity is what actually commits the pairing
  /// (spec 07 §4.20 `pvMatchConfirm`). [obResume] comes from onboarding.
  MatchConfirmOutcome pvMatchConfirm({required final bool obResume}) {
    if (matchLegal == false) {
      return MatchConfirmOutcome.blockedIllegal;
    }
    final bool needs = state.trialNeeded;
    if (obResume && needs) {
      // Fresh user: link made; the couple decides who pays at the trial gate.
      emit(state.copyWith(paired: true, pv: PairingScreen.none));
      return MatchConfirmOutcome.resumeTrial;
    }
    if (obResume && state.plan == PlanRole.secondary) {
      // Already covered by partner: nothing to buy — finish onboarding.
      emit(state.copyWith(paired: true, pv: PairingScreen.none));
      return MatchConfirmOutcome.resumeDone;
    }
    // Existing subscriber (or standalone re-pair): enfold partner.
    emit(state.copyWith(paired: true, pv: PairingScreen.license));
    return MatchConfirmOutcome.license;
  }

  // ── Couples license (spec 07 §4.20) ────────────────────────────────────

  void pvLicenseConfirm() =>
      emit(state.copyWith(plan: PlanRole.primary, pv: PairingScreen.done));

  void pvToLicensePick() => emit(state.copyWith(pv: PairingScreen.licensepick));

  void pvLicenseBack() => emit(state.copyWith(pv: PairingScreen.license));

  void pvPickMe() =>
      emit(state.copyWith(plan: PlanRole.primary, pv: PairingScreen.done));

  void pvPickPartner() =>
      emit(state.copyWith(plan: PlanRole.secondary, pv: PairingScreen.done));

  String get pvUnlinkLicenseLine => state.plan == PlanRole.secondary
      ? kPvUnlinkLicenseSecondary
      : kPvUnlinkLicensePrimary;

  String get pvDoneCoverage => state.plan == PlanRole.secondary
      ? kPvDoneCoverageSecondary
      : kPvDoneCoveragePrimary;

  /// Closes the "Paired and ready" screen (`pvDoneClose`). When resuming
  /// onboarding, tells the caller which step to resume at.
  PairingCloseOutcome pvDoneClose({required final bool obResume}) {
    final bool needs = state.trialNeeded;
    emit(state.copyWith(pv: PairingScreen.none));
    if (!obResume) {
      return PairingCloseOutcome.closed;
    }
    return needs
        ? PairingCloseOutcome.resumeTrial
        : PairingCloseOutcome.resumeDone;
  }

  /// Unlinks the partner (biometric-gated upstream). Severs the bond
  /// silently (no banner) via the outcome; a secondary account lapses.
  UnlinkOutcome pvUnlink() {
    final bool lapsed = state.plan == PlanRole.secondary;
    emit(
      state.copyWith(
        paired: false,
        pv: PairingScreen.menu,
        plan: lapsed ? PlanRole.lapsed : state.plan,
      ),
    );
    return UnlinkOutcome(severBond: true, planLapsed: lapsed);
  }

  // ── Partner display fallbacks (spec 07 §4.20–§4.21) ────────────────────

  String get pvDevName => state.paired ? kPvDevNamePaired : kPvDevNameUnpaired;

  String get pvDevLetter =>
      state.paired ? kPvDevLetterPaired : kPvDevLetterUnpaired;

  String get plSub => state.paired ? kPlSubLinked : kPlSubUnlinked;

  String get plMenuStatus =>
      state.paired ? kPlMenuStatusConnected : kPlMenuStatusWaiting;

  String get planCoverName =>
      state.paired ? kPlanCoverNameLinked : kPlanCoverNameUnlinked;

  String get planCoverSub =>
      state.paired ? kPlanCoverSubLinked : kPlanCoverSubUnlinked;

  String get planCoverLetter =>
      state.paired ? kPlanCoverLetterLinked : kPlanCoverLetterUnlinked;

  // ── Plan & billing (spec 07 §4.21) ─────────────────────────────────────

  void billSetAnnual() => emit(state.copyWith(billCycle: BillCycle.annual));

  void billSetMonthly() => emit(state.copyWith(billCycle: BillCycle.monthly));

  /// Restart a plan as primary (lapsed/secondary views' `planStartOwn`).
  void planStartOwn() => emit(state.copyWith(plan: PlanRole.primary));

  /// Onboarding trial gate: subscribe — start the 7-day trial as primary.
  void startTrialAsPrimary() =>
      emit(state.copyWith(plan: PlanRole.primary, trialActive: true));

  /// Onboarding trial gate: the partner subscribes instead.
  void becomeSecondary() => emit(state.copyWith(plan: PlanRole.secondary));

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
      state.paired ? 'Sam' : 'your partner',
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

  void bnOpen() =>
      emit(state.copyWith(bnOpen: true, bnCode: '', bnTried: false));

  void bnClose() => emit(state.copyWith(bnOpen: false));

  /// Typing resets the "tried" flag.
  void bnCodeChanged(final String value) =>
      emit(state.copyWith(bnCode: value, bnTried: false));

  /// Guarded non-blank; always yields the no-match outcome in the prototype.
  void bnCheck() {
    if (state.bnCode.trim().isEmpty) {
      return;
    }
    emit(state.copyWith(bnTried: true));
  }
}
