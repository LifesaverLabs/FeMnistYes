// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/security/cubit/security_copy.dart';
import 'package:saferyes/features/security/cubit/security_state.dart';

/// Change PIN + duress PIN + biometrics flag (spec 07 §4.18, spec 04 §16/§18).
///
/// Named `changePin*` (not `cp*`) to resolve the prototype's collision with
/// consent pulse (spec 07 §4.9).
class SecurityCubit extends Cubit<SecurityState> {
  SecurityCubit() : super(const SecurityState());

  // ── Change PIN ─────────────────────────────────────────────────────────

  void changePinOpen() => emit(
    state.copyWith(
      changePinOpen: true,
      changePinDigits: 0,
      changePinDone: false,
    ),
  );

  void changePinClose() => emit(
    state.copyWith(
      changePinOpen: false,
      changePinDigits: 0,
      changePinDone: false,
    ),
  );

  /// Entering the 4th digit sets done automatically (no confirm-repeat step).
  void changePinDigit() {
    if (state.changePinDigits >= 4) {
      return;
    }
    final int n = state.changePinDigits + 1;
    emit(state.copyWith(changePinDigits: n, changePinDone: n >= 4));
  }

  void changePinBackspace() {
    if (state.changePinDigits > 0) {
      emit(state.copyWith(changePinDigits: state.changePinDigits - 1));
    }
  }

  // ── Duress PIN ─────────────────────────────────────────────────────────

  void duressOpen() =>
      emit(state.copyWith(duressOpen: true, duressStage: 0, duressDigits: 0));

  void duressClose() =>
      emit(state.copyWith(duressOpen: false, duressStage: 0, duressDigits: 0));

  void duressStart() => emit(state.copyWith(duressStage: 1, duressDigits: 0));

  /// The 4th digit completes setup: stage 2 + set.
  void duressDigit() {
    if (state.duressDigits >= 4) {
      return;
    }
    final int n = state.duressDigits + 1;
    if (n >= 4) {
      emit(state.copyWith(duressDigits: n, duressStage: 2, duressSet: true));
    } else {
      emit(state.copyWith(duressDigits: n));
    }
  }

  void duressBackspace() {
    if (state.duressDigits > 0) {
      emit(state.copyWith(duressDigits: state.duressDigits - 1));
    }
  }

  void duressRemove() => emit(
    state.copyWith(
      duressSet: false,
      duressOpen: false,
      duressStage: 0,
      duressDigits: 0,
    ),
  );

  /// Security row sub copy for the duress PIN.
  String get duressSub => state.duressSet ? kDuressRowSubOn : kDuressRowSubOff;

  /// Security row trailing action label.
  String get duressAction =>
      state.duressSet ? kDuressActionChange : kDuressActionSetUp;

  // ── Biometrics (onboarding-independent) ────────────────────────────────

  void setBiometricEnabled({required final bool enabled}) =>
      emit(state.copyWith(biometricEnabled: enabled));
}
