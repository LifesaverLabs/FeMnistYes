// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:provider/provider.dart'
    show ProviderNotFoundException, ReadContext;
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/demo/demo_partner.dart';
import 'package:saferyes/data/repositories/paired_partner_repository.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/data/services/billing/stub_billing_service.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart'
    show PairingPayload;
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/legality.dart';
import 'package:saferyes/features/partnership/cubit/partnership_copy.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';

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
    final RecordingAuthorization? recordingAuthorization,
    final String? myDeviceId,
    final BillingService? billing,
  }) : _clock = clock,
       _myAge = myAge,
       _myStateCode = myStateCode,
       _store = store,
       _recordingAuthorization = recordingAuthorization,
       _myDeviceId = myDeviceId,
       _billing = billing ?? StubBillingService(),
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

  /// Optional, no-op when null (default in demo/tests + existing composition).
  /// When supplied, pairing captures the partner's durable recording consent
  /// against the stable [PartnershipState.linkId] (accepting the T&C IS the
  /// consent — recording is ON by default per the terms; this records that the
  /// partner accepted). Never gates the pairing flow.
  final RecordingAuthorization? _recordingAuthorization;

  /// This install's stable pairing device id (from `QrPairingService.deviceId`),
  /// injected by the composition root. When present it makes [_resolveLinkId]
  /// symmetric — both phones derive the SAME linkId from the sorted pair of
  /// device ids — so mirror-scoping and `deleteAllForLink` line up across the
  /// couple. Null in demo/tests, where the legacy partner-only id is used.
  final String? _myDeviceId;

  /// Subscription-billing seam (spec 07 §4.21). Optional: defaults to a local
  /// [StubBillingService] that grants entitlement immediately, so demo/tests and
  /// the existing composition build unchanged. A composition root can inject a
  /// real StoreKit 2 / Play Billing implementation. Plan-purchasing mutators
  /// gate on its answer — a cancelled/failed purchase leaves the plan untouched.
  final BillingService _billing;

  static const String _keyPlan = 'partnership.plan';
  static const String _keyPaired = 'partnership.paired';
  static const String _keyTrialActive = 'partnership.trialActive';
  static const String _keyBillCycle = 'partnership.billCycle';
  static const String _keyLinkId = 'partnership.linkId';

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
    final String? linkId = await store.getString(_keyLinkId);
    // The durable partner identity (persisted at pair time) restores the
    // partner's REAL name across restart — screens must never fall back to
    // the demo stand-in for an actually-paired couple.
    final DurablePairedPartner? partner = await PairedPartnerRepository(
      store,
    ).load();
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        plan: plan,
        paired: paired,
        trialActive: trialActive,
        billCycle: billCycle,
        linkId: linkId,
        scannedPartnerName: partner?.name,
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
  ///
  /// [durablePartner] is the persisted partner identity (device id, keys,
  /// session-key ref) built from `derivePairing`'s result — when a store is
  /// present it is saved DURABLY here so the couple recording/BLE link can be
  /// re-established after an app restart. Null on the single-device demo/tests.
  void receiveScannedPairing({
    required final String name,
    required final String dateOfBirthIso,
    required final String partnerId,
    final DurablePairedPartner? durablePartner,
  }) {
    final String linkId = _resolveLinkId(partnerId);
    emit(
      state.copyWith(
        scannedPartnerName: name,
        scannedPartnerDobIso: dateOfBirthIso,
        scannedPartnerId: partnerId,
        linkId: linkId,
        pairingScreen: PairingScreen.match,
      ),
    );
    _captureLinkConsent(linkId);
    _persistPairedPartner(durablePartner);
  }

  /// Durably persists the paired-partner identity so a relaunch has the partner
  /// id + keys to bring the couple link back up. Fire-and-forget, matching the
  /// store's other durable writes; a no-op without a store or a durable record.
  void _persistPairedPartner(final DurablePairedPartner? durablePartner) {
    final SettingsStore? store = _store;
    if (store == null || durablePartner == null) {
      return;
    }
    PairedPartnerRepository(store).save(durablePartner);
  }

  /// The partner's display name EVERY screen should use: the real name from
  /// pairing (restored across restart), the generic demo partner otherwise.
  String get partnerDisplayName => state.scannedPartnerName ?? People.partner.name;

  /// The partner's initial for avatars, from the same source of truth.
  String get partnerInitial => partnerDisplayName.isEmpty
      ? '?'
      : partnerDisplayName.substring(0, 1).toUpperCase();

  /// Display name for the match card — the scanned partner's own name from a
  /// real pairing, or the generic demo partner on a single device.
  String get matchPartnerName =>
      state.scannedPartnerName ?? People.partner.name;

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
  double? get partnerAttestedAge => ageFromDob(
    state.scannedPartnerDobIso ?? kDemoPartnerAttestedDob,
    _clock.now(),
  );

  /// My home-state display name (for the match legality note).
  String get stateName {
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

  // The attest line + legal-note copy (dynamic/ICU) moved to
  // `match_card_labels.dart`, rendered by pairing_screen.

  /// Confirming the identity is what actually commits the pairing
  /// (spec 07 §4.20 `confirmMatch`). [obResume] comes from onboarding.
  MatchConfirmOutcome confirmMatch({required final bool obResume}) {
    if (matchLegal == false) {
      return MatchConfirmOutcome.blockedIllegal;
    }
    // Committing the pairing establishes the stable link and captures the
    // partner's durable recording consent. Emitting linkId first means the
    // branch emits below preserve it (copyWith keeps the existing linkId).
    final String linkId = _resolveLinkId(state.scannedPartnerId);
    if (state.linkId != linkId) {
      emit(state.copyWith(linkId: linkId));
    }
    _captureLinkConsent(linkId);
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

  /// The stable [PartnershipState.linkId] for this pairing. A scanned partner id
  /// yields a deterministic id both phones can agree on (so a re-pair to the
  /// same partner reuses it, and a new partner gets a fresh scope for their
  /// recordings + `deleteAllForLink`); on the single-device demo path (no scan)
  /// an already-established id is reused, else one is minted from the clock.
  ///
  /// When this device's own [_myDeviceId] is known (composition root), the id is
  /// SYMMETRIC: both phones sort `{myDeviceId, partnerId}` and join them, so the
  /// two ends independently compute the identical linkId — required for the
  /// mirror-scope and `deleteAllForLink` to match on both phones. Without a
  /// device id (demo/tests) it falls back to the legacy partner-only form.
  String _resolveLinkId(final String? partnerId) {
    if (partnerId != null && partnerId.trim().isNotEmpty) {
      final String partner = partnerId.trim();
      final String? mine = _myDeviceId;
      if (mine != null && mine.isNotEmpty) {
        final List<String> ends = <String>[mine, partner]..sort();
        return 'link_${ends[0]}_${ends[1]}';
      }
      return 'link_$partner';
    }
    final String? existing = state.linkId;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    return 'link_${_clock.now().microsecondsSinceEpoch}';
  }

  /// Persists the stable link id and records the partner's durable recording
  /// consent against it. Accepting the T&C at registration IS the consent, so
  /// this captures that the partner accepted (recording ON by default); it is a
  /// no-op when no [RecordingAuthorization] was injected. Both are
  /// fire-and-forget, matching the store's other durable writes.
  void _captureLinkConsent(final String linkId) {
    _store?.setString(_keyLinkId, linkId);
    _recordingAuthorization?.recordPartnerConsent(
      linkId,
      RecordingConsent(
        accepted: true,
        termsVersion: kRecordingTermsVersion,
        acceptedAt: _clock.now(),
      ),
    );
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
    // Drop the durable partner identity so a severed link can't re-establish on
    // relaunch (fail-closed). The session key in secure storage is forgotten by
    // the composition root, which owns that store (see CoupleLinkHost).
    final SettingsStore? store = _store;
    if (store != null) {
      PairedPartnerRepository(store).clear();
    }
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

  /// Switch billing cadence — re-purchases at the new cadence through the
  /// [BillingService] and applies it FROM the granted entitlement, so a
  /// cancelled/failed switch keeps the current cadence. Preserves plan and
  /// [PartnershipState.trialActive] (switching cadence never ends a trial).
  Future<void> billSetAnnual() => _switchCadence(BillCycle.annual);

  Future<void> billSetMonthly() => _switchCadence(BillCycle.monthly);

  Future<void> _switchCadence(final BillCycle cycle) async {
    final BillingPurchase result = await _billing.purchase(
      BillingProductIds.forCycle(cycle),
    );
    if (!result.isSuccess || isClosed) {
      return;
    }
    emit(state.copyWith(billCycle: result.entitlement.cycle ?? cycle));
    _persistDurable();
  }

  /// Restart a plan as primary (lapsed/secondary views' `planStartOwn`).
  /// Purchases through the [BillingService]; the plan flips ONLY on a granted
  /// entitlement (a cancelled/failed purchase is a no-op).
  Future<void> planStartOwn() => _purchaseAsPrimary(trial: false);

  /// Onboarding trial gate: subscribe — start the 7-day trial as primary.
  /// Gated on a successful purchase (see [_purchaseAsPrimary]).
  Future<void> startTrialAsPrimary() => _purchaseAsPrimary(trial: true);

  /// Purchases the current-cadence Safer Yes Plus subscription and, only on a
  /// granted entitlement, becomes the primary subscriber. [trial] marks the
  /// 7-day free trial. A cancelled/failed purchase never flips the plan.
  Future<void> _purchaseAsPrimary({required final bool trial}) async {
    final BillingPurchase result = await _billing.purchase(
      BillingProductIds.forCycle(state.billCycle),
    );
    if (!result.isSuccess || isClosed) {
      return;
    }
    emit(
      state.copyWith(
        plan: PlanRole.primary,
        trialActive: trial,
        billCycle: result.entitlement.cycle ?? state.billCycle,
      ),
    );
    _persistDurable();
  }

  /// Onboarding trial gate: the partner subscribes instead. This device buys
  /// nothing — it relinquishes any local entitlement through the
  /// [BillingService] and is covered under the partner's plan.
  Future<void> becomeSecondary() async {
    await _billing.cancel();
    if (isClosed) {
      return;
    }
    emit(state.copyWith(plan: PlanRole.secondary));
    _persistDurable();
  }

  String get planCycleLabel => state.billCycle == BillCycle.annual
      ? kPlanCycleAnnual
      : kPlanCycleMonthly;

  // The profile plan-card title/role moved to `plan_card_labels.dart`
  // (localized via AppLocalizations, which needs a BuildContext).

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

/// The partner's display name for any widget: the REAL paired name when a
/// [PartnershipCubit] is provided (restored across restart from the durable
/// partner record). Unpaired — or in previews/tests with no provider — it
/// falls back to the GENERIC 'Partner' label (deliberately not a fabricated
/// person; see demo_partner.dart).
String partnerDisplayNameOf(final BuildContext context) {
  try {
    return context.read<PartnershipCubit>().partnerDisplayName;
  } on ProviderNotFoundException {
    return People.partner.name; // The generic 'Partner' label.
  }
}

/// The partner's avatar initial, same source of truth as
/// [partnerDisplayNameOf].
String partnerInitialOf(final BuildContext context) {
  final String name = partnerDisplayNameOf(context);
  return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
}
