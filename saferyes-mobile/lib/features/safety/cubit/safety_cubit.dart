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

  /// `sosStandAsk` → stage 4.
  void standAsk() => emit(state.copyWith(sos: 4));

  /// `sosStandConfirm` → stage 5. (Reached only via the biometric gate
  /// `bioStandDown` in the real app — spec 07 §4.24.)
  void standConfirm() => emit(state.copyWith(sos: 5));

  /// `sosStandKeep` → stage 2 (keep the alarm).
  void standKeep() => emit(state.copyWith(sos: 2));

  /// `sosStandDone` → stage 0.
  void standDone() => emit(state.copyWith(sos: 0));

  /// `sosFromStop` — from the red-stop screen straight into SOS (stage 1).
  /// (Session/bond resets are handled by their own cubits — spec 07 §4.2.)
  void sosFromStop() => emit(state.copyWith(sos: 1));

  // ── VPN warning (spec 07 §4.23) ────────────────────────────────────────

  void vpnToggle() => emit(state.copyWith(vpnOn: !state.vpnOn));
  void vpnClear() => emit(state.copyWith(vpnOn: false));

  // ── Emergency style & stress response (spec 07 §4.15) ──────────────────

  /// `es{Silent|Coach|Both}Tap`.
  void chooseStyle(final EmergencyStyle style) =>
      emit(state.copyWith(style: style));

  /// `st7{Flight|Fight|Freeze|Fawn}Tap`.
  void chooseStress(final StressResponse stress) =>
      emit(state.copyWith(stress: stress));

  /// `es3Open` / `es7Drill` reset the drill to step 1.
  void drillReset() => emit(state.copyWith(drillStep: 1));

  /// `ds7Next` → `min(4, +1)`.
  void drillNext() => emit(
    state.copyWith(drillStep: state.drillStep >= 4 ? 4 : state.drillStep + 1),
  );

  // ── Trusted contact: unset → invited (→ resent) → linked → removed
  //    (spec 07 §4.22, verbatim state effects) ────────────────────────────

  /// `tcInviteFn` → `{tcInvited: true, tcSet: false, tcResent: false}`.
  void tcInvite() =>
      emit(state.copyWith(tcSet: false, tcInvited: true, tcResent: false));

  /// `tcResend` → `{tcResent: true}`.
  void tcResend() => emit(state.copyWith(tcResent: true));

  /// `tcCheckLink` (link accepted) → linked with every toggle on.
  void tcLinkAccepted() => emit(
    state.copyWith(
      tcSet: true,
      tcInvited: false,
      tcOnAlarm: true,
      tcOnRed: true,
      tcOnWake: true,
    ),
  );

  /// `tcRemove` → `{tcSet: false, tcInvited: false, tcResent: false}`.
  void tcRemove() =>
      emit(state.copyWith(tcSet: false, tcInvited: false, tcResent: false));

  /// Per-event toggles: default-true (`p.x === false` → true pattern).
  void tcToggleAlarm() =>
      emit(state.copyWith(tcOnAlarm: state.tcOnAlarm == false));
  void tcToggleRed() => emit(state.copyWith(tcOnRed: state.tcOnRed == false));
  void tcToggleWake() =>
      emit(state.copyWith(tcOnWake: state.tcOnWake == false));
}
