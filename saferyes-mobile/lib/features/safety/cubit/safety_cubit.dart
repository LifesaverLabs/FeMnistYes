// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/features/safety/cubit/safety_copy.dart';

part 'safety_state.dart';

/// SOS stage machine, VPN flag, emergency style/stress chips, separation
/// drill steps and the trusted contact (spec 07 §§4.15/4.22/4.23,
/// spec 06 §2).
class SafetyCubit extends Cubit<SafetyState> {
  SafetyCubit() : super(const SafetyState());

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

  void vpnToggle() => emit(state.copyWith(vpnOn: !state.vpnOn));
  void vpnClear() => emit(state.copyWith(vpnOn: false));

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
  void trustedContactInvite() => emit(
    state.copyWith(
      trustedContactSet: false,
      trustedContactInvited: true,
      trustedContactResent: false,
    ),
  );

  /// Resend → `{resent: true}`.
  void trustedContactResend() =>
      emit(state.copyWith(trustedContactResent: true));

  /// Link accepted → linked with every toggle on.
  void trustedContactLinkAccepted() => emit(
    state.copyWith(
      trustedContactSet: true,
      trustedContactInvited: false,
      trustedContactOnAlarm: true,
      trustedContactOnRed: true,
      trustedContactOnWake: true,
    ),
  );

  /// Remove → `{set: false, invited: false, resent: false}`.
  void trustedContactRemove() => emit(
    state.copyWith(
      trustedContactSet: false,
      trustedContactInvited: false,
      trustedContactResent: false,
    ),
  );

  /// Per-event toggles: default-true (`value === false` → true pattern).
  void trustedContactToggleAlarm() => emit(
    state.copyWith(trustedContactOnAlarm: state.trustedContactOnAlarm == false),
  );
  void trustedContactToggleRed() => emit(
    state.copyWith(trustedContactOnRed: state.trustedContactOnRed == false),
  );
  void trustedContactToggleWake() => emit(
    state.copyWith(trustedContactOnWake: state.trustedContactOnWake == false),
  );
}
