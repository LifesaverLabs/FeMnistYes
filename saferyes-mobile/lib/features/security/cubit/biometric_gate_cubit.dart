// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:ui' show VoidCallback;

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_copy.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

/// Builds timers — injectable so tests fire them manually.
typedef TimerFactory =
    Timer Function(Duration duration, void Function() callback);

Timer _realTimer(final Duration duration, final void Function() callback) =>
    Timer(duration, callback);

/// Gate timings (spec 07 §4.24).
const Duration kBiometricScanDuration = Duration(milliseconds: 1000);
const Duration kBiometricSuccessHold = Duration(milliseconds: 560);
const Duration kBiometricPinFourthDigitHold = Duration(milliseconds: 140);

/// Biometric confirmation gate (spec 07 §4.24): proves the phone's owner —
/// not whoever is holding it — pressed a sensitive button.
///
/// The gate stores a callback when armed and runs it exactly once, AFTER
/// clearing its own state. Cancelling discards the callback unrun.
class BiometricGateCubit extends Cubit<BiometricGateState> {
  BiometricGateCubit({
    final TimerFactory? timerFactory,
    final BiometricAuthenticator? authenticator,
  }) : _timerFactory = timerFactory ?? _realTimer,
       _authenticator = authenticator,
       super(const BiometricGateState());

  final TimerFactory _timerFactory;

  /// When supplied, [scan] confirms through the real OS prompt; otherwise it
  /// runs the built-in simulated scan (demo).
  final BiometricAuthenticator? _authenticator;
  VoidCallback? _onSuccess;
  Timer? _scanTimer;
  Timer? _holdTimer;

  @override
  Future<void> close() {
    _cancelTimers();
    return super.close();
  }

  void _cancelTimers() {
    _scanTimer?.cancel();
    _holdTimer?.cancel();
  }

  /// Arms the gate for [action]; [onSuccess] runs only after verification.
  void arm(final BiometricAction action, final VoidCallback onSuccess) {
    _cancelTimers();
    _onSuccess = onSuccess;
    emit(BiometricGateState(action: action));
  }

  /// Action banner label; empty when not armed.
  String get biometricLabel => kBiometricLabels[state.action] ?? '';

  /// Per-action explanation, with the generic fallback.
  String get biometricSub =>
      kBiometricSubs[state.action] ?? kBiometricSubFallback;

  /// Begins verification. With a real [BiometricAuthenticator] this shows the
  /// OS prompt and awaits its result; without one it runs the simulated scan
  /// (1000 ms → success → 560 ms → run). Either way, a confirmation ends in the
  /// 560 ms success hold before the action runs.
  void scan() {
    if (!state.isOpen) {
      return;
    }
    emit(state.copyWith(phase: BiometricPhase.scanning));
    final BiometricAuthenticator? authenticator = _authenticator;
    if (authenticator != null) {
      _authenticateWith(authenticator);
      return;
    }
    _scanTimer = _timerFactory(kBiometricScanDuration, _onVerified);
  }

  Future<void> _authenticateWith(final BiometricAuthenticator auth) async {
    final bool ok = await auth.authenticate(reason: biometricSub);
    if (isClosed || state.phase != BiometricPhase.scanning) {
      return;
    }
    if (ok) {
      _onVerified();
    } else {
      // Failed or cancelled at the OS prompt — return to the gate prompt.
      emit(state.copyWith(phase: BiometricPhase.prompt));
    }
  }

  /// Shared success tail: show the check, hold 560 ms, then run the action.
  void _onVerified() {
    if (isClosed || state.phase != BiometricPhase.scanning) {
      return;
    }
    emit(state.copyWith(phase: BiometricPhase.success));
    _holdTimer = _timerFactory(kBiometricSuccessHold, () {
      if (!isClosed && state.phase == BiometricPhase.success) {
        _runAction();
      }
    });
  }

  /// Switches to the backup-PIN fallback.
  void usePin() {
    if (!state.isOpen) {
      return;
    }
    emit(state.copyWith(phase: BiometricPhase.pin, pinDigits: 0));
  }

  /// PIN keypad digit. The 4th digit holds 140 ms, flips to success, then
  /// runs the action after the 560 ms hold.
  void pinDigit() {
    if (state.phase != BiometricPhase.pin || state.pinDigits >= 4) {
      return;
    }
    final int n = state.pinDigits + 1;
    emit(state.copyWith(pinDigits: n));
    if (n < 4) {
      return;
    }
    _scanTimer = _timerFactory(kBiometricPinFourthDigitHold, () {
      if (isClosed ||
          state.phase != BiometricPhase.pin ||
          state.pinDigits < 4) {
        return;
      }
      emit(state.copyWith(phase: BiometricPhase.success));
      _holdTimer = _timerFactory(kBiometricSuccessHold, () {
        if (!isClosed && state.phase == BiometricPhase.success) {
          _runAction();
        }
      });
    });
  }

  void pinBackspace() {
    if (state.phase != BiometricPhase.pin || state.pinDigits == 0) {
      return;
    }
    emit(state.copyWith(pinDigits: state.pinDigits - 1));
  }

  /// Dismisses the gate — the armed action never runs.
  void cancel() {
    _cancelTimers();
    _onSuccess = null;
    emit(const BiometricGateState());
  }

  /// Clears the gate state FIRST, then invokes the stored callback once.
  void _runAction() {
    final VoidCallback? act = _onSuccess;
    _onSuccess = null;
    emit(const BiometricGateState());
    act?.call();
  }
}
