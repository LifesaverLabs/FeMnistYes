// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/safety/cubit/safety_copy.dart';

part 'safety_state.dart';

/// SOS stage machine, VPN flag, emergency style/stress chips, separation
/// drill steps and the trusted contact (spec 07 §§4.15/4.22/4.23,
/// spec 06 §2).
///
/// When a [SettingsStore] is supplied, the durable settings — the VPN flag,
/// whether a trusted contact is configured, and the three per-event alert
/// toggles — are hydrated on construction and persisted on change. The
/// transient SOS stage, emergency style/stress and drill step are never
/// stored. With no store the cubit runs purely in-memory.
class SafetyCubit extends Cubit<SafetyState> {
  SafetyCubit({final SettingsStore? store})
    : _store = store,
      super(const SafetyState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  static const String _keyVpnOn = 'safety.vpnOn';
  static const String _keyTrustedSet = 'safety.trustedContactSet';
  static const String _keyOnAlarm = 'safety.trustedContactOnAlarm';
  static const String _keyOnRed = 'safety.trustedContactOnRed';
  static const String _keyOnWake = 'safety.trustedContactOnWake';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool vpnOn = await store.getBool(_keyVpnOn, fallback: state.vpnOn);
    final bool trustedContactSet = await store.getBool(
      _keyTrustedSet,
      fallback: state.trustedContactSet,
    );
    final bool? onAlarm = await _readNullableBool(store, _keyOnAlarm);
    final bool? onRed = await _readNullableBool(store, _keyOnRed);
    final bool? onWake = await _readNullableBool(store, _keyOnWake);
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        vpnOn: vpnOn,
        trustedContactSet: trustedContactSet,
        trustedContactOnAlarm: onAlarm,
        trustedContactOnRed: onRed,
        trustedContactOnWake: onWake,
      ),
    );
  }

  /// Read a persisted nullable toggle: an absent key stays `null` (treated as
  /// on), otherwise `'true'`/`'false'` maps to the stored bool.
  Future<bool?> _readNullableBool(
    final SettingsStore store,
    final String key,
  ) async {
    final String? raw = await store.getString(key);
    return raw == null ? null : raw == 'true';
  }

  /// Persist a nullable toggle: `null` is written as absent (unset), a
  /// concrete bool as `'true'`/`'false'`.
  void _persistNullableBool(final String key, final bool? value) {
    if (value == null) {
      _store?.remove(key);
    } else {
      _store?.setBool(key, value: value);
    }
  }

  // ── SOS stages: 0 closed · 1 choice · 2 alerted · 3 tips ·
  //    4 stand-down ask · 5 stood down (spec 07 §4.23) ────────────────────

  void openSos() => emit(state.copyWith(sos: 1));
  void closeSos() => emit(state.copyWith(sos: 0));
  void sosQuiet() => emit(state.copyWith(sos: 2));
  void sosSend() => emit(state.copyWith(sos: 3));
  void sosAlertedBack() => emit(state.copyWith(sos: 2));

  /// Ask whether to stand down → stage 4.
  void standAsk() => emit(state.copyWith(sos: 4));

  /// Confirm stand-down → stage 5. (Reached only via the biometric gate's
  /// stand-down action in the real app — spec 07 §4.24.)
  void standConfirm() => emit(state.copyWith(sos: 5));

  /// Keep the alarm → stage 2.
  void standKeep() => emit(state.copyWith(sos: 2));

  /// Finish the stand-down flow → stage 0.
  void standDone() => emit(state.copyWith(sos: 0));

  /// From the red-stop screen straight into SOS (stage 1).
  /// (Session/bond resets are handled by their own cubits — spec 07 §4.2.)
  void sosFromStop() => emit(state.copyWith(sos: 1));

  // ── VPN warning (spec 07 §4.23) ────────────────────────────────────────

  void vpnToggle() {
    emit(state.copyWith(vpnOn: !state.vpnOn));
    _store?.setBool(_keyVpnOn, value: state.vpnOn);
  }

  void vpnClear() {
    emit(state.copyWith(vpnOn: false));
    _store?.setBool(_keyVpnOn, value: state.vpnOn);
  }

  // ── Emergency style & stress response (spec 07 §4.15) ──────────────────

  /// Choose the emergency style (silent / coach / both).
  void chooseStyle(final EmergencyStyle style) =>
      emit(state.copyWith(style: style));

  /// Choose the stress response (flight / fight / freeze / fawn).
  void chooseStress(final StressResponse stress) =>
      emit(state.copyWith(stress: stress));

  /// Reset the separation drill to step 1.
  void drillReset() => emit(state.copyWith(drillStep: 1));

  /// Advance the separation drill → `min(4, +1)`.
  void drillNext() => emit(
    state.copyWith(drillStep: state.drillStep >= 4 ? 4 : state.drillStep + 1),
  );

  // ── Trusted contact: unset → invited (→ resent) → linked → removed
  //    (spec 07 §4.22, verbatim state effects) ────────────────────────────

  /// Invite → `{invited: true, set: false, resent: false}`.
  void trustedContactInvite() {
    emit(
      state.copyWith(
        trustedContactSet: false,
        trustedContactInvited: true,
        trustedContactResent: false,
      ),
    );
    _store?.setBool(_keyTrustedSet, value: state.trustedContactSet);
  }

  /// Resend → `{resent: true}`.
  void trustedContactResend() =>
      emit(state.copyWith(trustedContactResent: true));

  /// Link accepted → linked with every toggle on.
  void trustedContactLinkAccepted() {
    emit(
      state.copyWith(
        trustedContactSet: true,
        trustedContactInvited: false,
        trustedContactOnAlarm: true,
        trustedContactOnRed: true,
        trustedContactOnWake: true,
      ),
    );
    _store?.setBool(_keyTrustedSet, value: state.trustedContactSet);
    _persistNullableBool(_keyOnAlarm, state.trustedContactOnAlarm);
    _persistNullableBool(_keyOnRed, state.trustedContactOnRed);
    _persistNullableBool(_keyOnWake, state.trustedContactOnWake);
  }

  /// Remove → `{set: false, invited: false, resent: false}`.
  void trustedContactRemove() {
    emit(
      state.copyWith(
        trustedContactSet: false,
        trustedContactInvited: false,
        trustedContactResent: false,
      ),
    );
    _store?.setBool(_keyTrustedSet, value: state.trustedContactSet);
  }

  /// Per-event toggles: default-true (`value === false` → true pattern).
  void trustedContactToggleAlarm() {
    emit(
      state.copyWith(
        trustedContactOnAlarm: state.trustedContactOnAlarm == false,
      ),
    );
    _persistNullableBool(_keyOnAlarm, state.trustedContactOnAlarm);
  }

  void trustedContactToggleRed() {
    emit(
      state.copyWith(trustedContactOnRed: state.trustedContactOnRed == false),
    );
    _persistNullableBool(_keyOnRed, state.trustedContactOnRed);
  }

  void trustedContactToggleWake() {
    emit(
      state.copyWith(trustedContactOnWake: state.trustedContactOnWake == false),
    );
    _persistNullableBool(_keyOnWake, state.trustedContactOnWake);
  }
}
