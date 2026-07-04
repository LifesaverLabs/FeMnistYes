// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/location_provider.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart';
import 'package:saferyes/data/services/safety/trusted_contact_invite_service.dart';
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
///
/// The SOS actions route through an injected [DispatchService] (the emergency
/// dispatch / Neighbor 911 seam — spec 06 §2) and append verifiable entries to
/// an optional [AuditLedger]. Both are optional: [dispatch] defaults to a local
/// [StubDispatchService] so existing construction (and `app.dart`) compiles
/// unchanged, and [ledger] is `null` until a composition root injects one — the
/// same optional-ledger pattern as `SessionRecordingService`.
class SafetyCubit extends Cubit<SafetyState> {
  SafetyCubit({
    final SettingsStore? store,
    final DispatchService? dispatch,
    final LocationProvider? location,
    final TrustedContactInviteService? invite,
    final AuditLedger? ledger,
  }) : _store = store,
       _dispatch = dispatch ?? StubDispatchService(),
       _location = location ?? const NoLocationProvider(),
       _invite = invite ?? const NoopTrustedContactInviteService(),
       _ledger = ledger,
       super(const SafetyState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;
  final DispatchService _dispatch;
  final LocationProvider _location;
  final TrustedContactInviteService _invite;

  /// The invite message shared with a prospective trusted contact.
  /// TODO(product): include the real deep link / invite code once the linking
  /// backend exists.
  static const String _inviteMessage =
      'Be my trusted contact on Safer Yes — if I ever raise an alarm, you’ll get '
      'a critical alert with my location so you can help. Set it up here: '
      'https://saferyes.app/trusted-contact';
  final AuditLedger? _ledger;

  static const String _keyTrustedSet = 'safety.trustedContactSet';
  static const String _keyOnAlarm = 'safety.trustedContactOnAlarm';
  static const String _keyOnRed = 'safety.trustedContactOnRed';
  static const String _keyOnWake = 'safety.trustedContactOnWake';

  Future<void> _hydrate(final SettingsStore store) async {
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

  /// Silent "Alert Neighbor 911 quietly" (spec 06 §2.1) → alerted (stage 2).
  /// Emits immediately, then captures a GPS fix and dispatches the quiet raise.
  Future<void> sosQuiet({final DispatchLocation? location}) async {
    emit(state.copyWith(sos: 2));
    await _raiseAlert(quiet: true, location: await _withFix(location));
  }

  /// Overt "Call 911" (spec 06 §2.1) → alerted (stage 2). Its own handler —
  /// the prototype (and the pre-fix screen) reused the quiet path, which lost
  /// the quiet/overt distinction the dispatch provider needs.
  Future<void> sosCall911({final DispatchLocation? location}) async {
    emit(state.copyWith(sos: 2));
    await _raiseAlert(quiet: false, location: await _withFix(location));
  }

  /// Deliver the user-sent text-to-911 (spec 06 §2.2) → tips (stage 3). The
  /// place label is enriched with a live GPS fix so the 911 text carries exact
  /// coordinates.
  Future<void> sosSend({final DispatchLocation? location}) async {
    emit(state.copyWith(sos: 3));
    final DispatchResult res = await _dispatch.sendText911(
      await _withFix(location),
    );
    await _ledger?.record(AuditEventType.sosRaised, {
      'step': 'text911Sent',
      'dispatched': res.ok,
    });
  }

  /// Lays a live GPS fix onto the SOS place label so dispatch carries exact
  /// coordinates. Fails soft: a null base stays null, and when no fix is
  /// available (denied / unavailable / demo's [NoLocationProvider]) the original
  /// place label is used unchanged.
  Future<DispatchLocation?> _withFix(final DispatchLocation? base) async {
    if (base == null) {
      return null;
    }
    final GpsFix? fix = await _location.currentFix();
    if (fix == null) {
      return base;
    }
    return base.withFix(
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracyMeters: fix.accuracyMeters,
    );
  }

  void sosAlertedBack() => emit(state.copyWith(sos: 2));

  /// Raise the alarm through the dispatch seam, fan out a trusted-contact
  /// critical alert when configured (linked + alarm toggle on — spec 07 §4.22),
  /// and append the verifiable SOS-raise ledger entry.
  Future<void> _raiseAlert({
    required final bool quiet,
    final DispatchLocation? location,
  }) async {
    final DispatchResult res = await _dispatch.raiseAlert(
      quiet: quiet,
      location: location,
    );
    final bool trustedContactNotified = state.trustedContactSosShow;
    if (trustedContactNotified) {
      await _dispatch.notifyTrustedContact(event: 'alarm', location: location);
    }
    await _ledger?.record(AuditEventType.sosRaised, {
      'quiet': quiet,
      'dispatched': res.ok,
      'trustedContactNotified': trustedContactNotified,
    });
  }

  /// Ask whether to stand down → stage 4.
  void standAsk() => emit(state.copyWith(sos: 4));

  /// Confirm stand-down → stage 5. (Reached only via the biometric gate's
  /// stand-down action in the real app — spec 07 §4.24.) Emits immediately,
  /// then tells dispatch it was a false alarm, sends the trusted contact an
  /// all-clear when configured, and appends the stand-down ledger entry.
  Future<void> standConfirm() async {
    emit(state.copyWith(sos: 5));
    final DispatchResult res = await _dispatch.standDown();
    final bool trustedContactAllClear = state.trustedContactSosShow;
    if (trustedContactAllClear) {
      await _dispatch.allClearTrustedContact();
    }
    await _ledger?.record(AuditEventType.sosStoodDown, {
      'dispatched': res.ok,
      'trustedContactAllClear': trustedContactAllClear,
    });
  }

  /// Keep the alarm → stage 2.
  void standKeep() => emit(state.copyWith(sos: 2));

  /// Finish the stand-down flow → stage 0.
  void standDone() => emit(state.copyWith(sos: 0));

  /// From the red-stop screen straight into SOS (stage 1).
  /// (Session/bond resets are handled by their own cubits — spec 07 §4.2.)
  void sosFromStop() => emit(state.copyWith(sos: 1));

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
    // Actually send the invite (share sheet); the UI reflects "invited".
    unawaited(_invite.sendInvite(_inviteMessage));
    emit(
      state.copyWith(
        trustedContactSet: false,
        trustedContactInvited: true,
        trustedContactResent: false,
      ),
    );
    _store?.setBool(_keyTrustedSet, value: state.trustedContactSet);
  }

  /// Resend → re-shares the invite and flags `{resent: true}`.
  void trustedContactResend() {
    unawaited(_invite.sendInvite(_inviteMessage));
    emit(state.copyWith(trustedContactResent: true));
  }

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
