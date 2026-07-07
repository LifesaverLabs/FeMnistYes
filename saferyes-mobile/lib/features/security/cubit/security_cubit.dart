// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/services/security/pin_store.dart';
import 'package:saferyes/features/security/cubit/security_copy.dart';
import 'package:saferyes/features/security/cubit/security_state.dart';

/// Change PIN + duress PIN + biometrics flag (spec 07 §4.18, spec 04 §16/§18).
///
/// Named `changePin*` (not `cp*`) to resolve the prototype's collision with
/// consent pulse (spec 07 §4.9).
///
/// With a [PinStore] the entered digits are REALLY stored (salted hash in
/// the keychain) and the duress flag hydrates from what is actually set; the
/// null seam keeps the prototype's count-only behavior (demo / tests).
class SecurityCubit extends Cubit<SecurityState> {
  SecurityCubit({final PinStore? pins}) : _pins = pins, super(const SecurityState()) {
    final PinStore? store = pins;
    if (store != null) {
      unawaited(
        store.hasDuressPin().then((final set) {
          if (!isClosed && set) {
            emit(state.copyWith(duressSet: true));
          }
        }),
      );
    }
  }

  final PinStore? _pins;
  final StringBuffer _changePinInput = StringBuffer();
  final StringBuffer _duressInput = StringBuffer();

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

  /// Entering the 4th digit sets done automatically (no confirm-repeat step)
  /// and — with a real [PinStore] — replaces the stored backup PIN.
  void changePinDigit(final String digit) {
    if (state.changePinDigits >= 4) {
      return;
    }
    _changePinInput.write(digit);
    final int n = state.changePinDigits + 1;
    emit(state.copyWith(changePinDigits: n, changePinDone: n >= 4));
    if (n >= 4) {
      final String pin = _changePinInput.toString();
      _changePinInput.clear();
      unawaited(_pins?.setPin(pin) ?? Future<void>.value());
    }
  }

  void changePinBackspace() {
    if (state.changePinDigits > 0) {
      final String s = _changePinInput.toString();
      _changePinInput
        ..clear()
        ..write(s.isEmpty ? '' : s.substring(0, s.length - 1));
      emit(state.copyWith(changePinDigits: state.changePinDigits - 1));
    }
  }

  // ── Duress PIN ─────────────────────────────────────────────────────────

  void duressOpen() =>
      emit(state.copyWith(duressOpen: true, duressStage: 0, duressDigits: 0));

  void duressClose() =>
      emit(state.copyWith(duressOpen: false, duressStage: 0, duressDigits: 0));

  void duressStart() => emit(state.copyWith(duressStage: 1, duressDigits: 0));

  /// The 4th digit completes setup: stage 2 + set — and with a real
  /// [PinStore] the decoy PIN is actually stored, so entering it at the
  /// biometric gate later raises the silent alarm.
  void duressDigit(final String digit) {
    if (state.duressDigits >= 4) {
      return;
    }
    _duressInput.write(digit);
    final int n = state.duressDigits + 1;
    if (n >= 4) {
      final String pin = _duressInput.toString();
      _duressInput.clear();
      unawaited(_pins?.setDuressPin(pin) ?? Future<void>.value());
      emit(state.copyWith(duressDigits: n, duressStage: 2, duressSet: true));
    } else {
      emit(state.copyWith(duressDigits: n));
    }
  }

  void duressBackspace() {
    if (state.duressDigits > 0) {
      final String s = _duressInput.toString();
      _duressInput
        ..clear()
        ..write(s.isEmpty ? '' : s.substring(0, s.length - 1));
      emit(state.copyWith(duressDigits: state.duressDigits - 1));
    }
  }

  void duressRemove() {
    unawaited(_pins?.removeDuressPin() ?? Future<void>.value());
    emit(
      state.copyWith(
        duressSet: false,
        duressOpen: false,
        duressStage: 0,
        duressDigits: 0,
      ),
    );
  }

  /// Security row sub copy for the duress PIN.
  String get duressSub => state.duressSet ? kDuressRowSubOn : kDuressRowSubOff;

  /// Security row trailing action label.
  String get duressAction =>
      state.duressSet ? kDuressActionChange : kDuressActionSetUp;

  // ── Biometrics (onboarding-independent) ────────────────────────────────

  void setBiometricEnabled({required final bool enabled}) =>
      emit(state.copyWith(biometricEnabled: enabled));
}
