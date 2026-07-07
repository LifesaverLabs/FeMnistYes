// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/check_in/cubit/check_in_state.dart';

/// Cubit for the standard (4-step) and full (6-step) check-in flows plus the
/// prepped-consent path (spec 07 §4.8, spec 02 §3–§4, spec 03 §2).
///
/// The begin events reset the wizard; the session's own kind label is resolved
/// by the session feature — SessionCubit is deliberately not a dependency here.
///
/// When a [SettingsStore] is supplied, the durable [CheckInState.preppedConsentSaved]
/// flag is hydrated on construction and persisted on change (the transient
/// wizard/nav fields are never stored). With no store the cubit runs purely
/// in-memory.
class CheckInCubit extends Cubit<CheckInState> {
  CheckInCubit({final SettingsStore? store, final Clock clock = const SystemClock()})
    : _store = store,
      _clock = clock,
      super(const CheckInState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;
  final Clock _clock;

  static const String _keyAttestations = 'checkIn.attestations';

  /// A check-in's sobriety/feeling attestations are consent-relevant facts —
  /// they now leave a durable, timestamped, append-only record instead of
  /// evaporating when the wizard closes.
  Future<void> _recordAttestation(final Map<String, Object?> record) async {
    final SettingsStore? store = _store;
    if (store == null) {
      return;
    }
    final String? raw = await store.getString(_keyAttestations);
    final List<Object?> records = raw == null
        ? <Object?>[]
        : (jsonDecode(raw) as List<Object?>);
    records.add(<String, Object?>{
      'at': _clock.now().toIso8601String(),
      ...record,
    });
    await store.setString(_keyAttestations, jsonEncode(records));
  }

  static const String _keyPreppedConsentSaved = 'checkIn.preppedConsentSaved';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool saved = await store.getBool(
      _keyPreppedConsentSaved,
      fallback: state.preppedConsentSaved,
    );
    if (isClosed) {
      return;
    }
    emit(state.copyWith(preppedConsentSaved: saved));
  }

  // ── Standard flow ──────────────────────────────────────────────────────

  /// Opens the standard flow at step 1 with fresh sobriety cards.
  void startStandard() => emit(
    state.copyWith(
      standardOpen: true,
      standardStep: 1,
      soberYou: false,
      soberPartner: false,
    ),
  );

  /// Closes and resets the standard flow.
  void closeStandard() => emit(
    state.copyWith(
      standardOpen: false,
      standardStep: 1,
      soberYou: false,
      soberPartner: false,
    ),
  );

  /// Toggles your own sobriety attestation.
  void soberYouTap() => emit(state.copyWith(soberYou: !state.soberYou));

  /// Toggles your partner's sobriety attestation.
  void soberPartnerTap() =>
      emit(state.copyWith(soberPartner: !state.soberPartner));

  /// Guarded on both sobriety attestations.
  void standardStep1Continue() {
    if (!state.standardStep1Ready) {
      return;
    }
    emit(state.copyWith(standardStep: 2));
  }

  /// Advances from step 2 to step 3.
  void standardStep2Next() => emit(state.copyWith(standardStep: 3));

  /// Advances from step 3 to step 4.
  void standardStep3Next() => emit(state.copyWith(standardStep: 4));

  /// Steps back one, flooring at step 1.
  void standardBack() =>
      emit(state.copyWith(standardStep: math.max(1, state.standardStep - 1)));

  /// Resets the flow so a session can begin.
  void beginStandard() {
    unawaited(
      _recordAttestation(<String, Object?>{
        'flow': 'standard',
        'soberYou': state.soberYou,
        'soberPartner': state.soberPartner,
      }),
    );
    emit(
      state.copyWith(
        standardOpen: false,
        standardStep: 1,
        soberYou: false,
        soberPartner: false,
      ),
    );
  }

  // ── Full flow ──────────────────────────────────────────────────────────

  /// Opens the full flow at step 1 with fresh attestations and no feeling.
  void startFull() => emit(
    state.copyWith(
      fullOpen: true,
      fullStep: 1,
      fullSoberYou: false,
      fullSoberPartner: false,
      feeling: Feeling.none,
    ),
  );

  /// Closes and resets the full flow.
  void closeFull() => emit(
    state.copyWith(
      fullOpen: false,
      fullStep: 1,
      fullSoberYou: false,
      fullSoberPartner: false,
      feeling: Feeling.none,
    ),
  );

  /// Toggles your own sobriety attestation.
  void fullSoberYouTap() =>
      emit(state.copyWith(fullSoberYou: !state.fullSoberYou));

  /// Toggles your partner's sobriety attestation.
  void fullSoberPartnerTap() =>
      emit(state.copyWith(fullSoberPartner: !state.fullSoberPartner));

  /// Guarded on both sobriety attestations.
  void fullStep1Continue() {
    if (!state.fullStep1Ready) {
      return;
    }
    emit(state.copyWith(fullStep: 2));
  }

  /// Single select of the step-2 feeling.
  void feelingTap(final Feeling value) => emit(state.copyWith(feeling: value));

  /// Guarded on a feeling being chosen.
  void fullStep2Continue() {
    if (!state.fullStep2Ready) {
      return;
    }
    emit(state.copyWith(fullStep: 3));
  }

  /// Advances from step 3 to step 4.
  void fullStep3Next() => emit(state.copyWith(fullStep: 4));

  /// Advances from step 4 to step 5.
  void fullStep4Next() => emit(state.copyWith(fullStep: 5));

  /// Advances from step 5 to step 6.
  void fullStep5Next() => emit(state.copyWith(fullStep: 6));

  /// Steps back one, flooring at step 1.
  void fullBack() =>
      emit(state.copyWith(fullStep: math.max(1, state.fullStep - 1)));

  /// Resets the flow so a session can begin.
  void beginFull() {
    unawaited(
      _recordAttestation(<String, Object?>{
        'flow': 'full',
        'soberYou': state.fullSoberYou,
        'soberPartner': state.fullSoberPartner,
        'feeling': state.feeling.name,
      }),
    );
    emit(
      state.copyWith(
        fullOpen: false,
        fullStep: 1,
        fullSoberYou: false,
        fullSoberPartner: false,
        feeling: Feeling.none,
      ),
    );
  }

  // ── Prepped consent (spec 07 §4.8) ─────────────────────────────────────

  /// From either flow; closes both, keeps consent prepped.
  void savePreppedConsent() {
    emit(
      state.copyWith(
        standardOpen: false,
        fullOpen: false,
        standardStep: 1,
        fullStep: 1,
        preppedConsentSaved: true,
        soberYou: false,
        soberPartner: false,
        fullSoberYou: false,
        fullSoberPartner: false,
        feeling: Feeling.none,
      ),
    );
    _store?.setBool(_keyPreppedConsentSaved, value: state.preppedConsentSaved);
  }

  /// Opens the fresh re-sign confirmation.
  void beginPreppedConsent() => emit(state.copyWith(freshSignOpen: true));

  /// Consumes the prep so a session can begin.
  void freshSign() {
    emit(state.copyWith(freshSignOpen: false, preppedConsentSaved: false));
    _store?.setBool(_keyPreppedConsentSaved, value: state.preppedConsentSaved);
  }

  /// The prep is discarded.
  void notTonight() {
    emit(state.copyWith(freshSignOpen: false, preppedConsentSaved: false));
    _store?.setBool(_keyPreppedConsentSaved, value: state.preppedConsentSaved);
  }
}
