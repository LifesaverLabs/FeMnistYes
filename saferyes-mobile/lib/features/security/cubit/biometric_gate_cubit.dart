// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:ui' show VoidCallback;

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/data/services/security/pin_store.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_copy.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

/// Verifies an entered backup PIN — [PinStore.verify] in production.
typedef PinVerifier = Future<PinVerdict> Function(String digits);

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
    final PinVerifier? pinVerifier,
    final VoidCallback? onDuress,
  }) : _timerFactory = timerFactory ?? _realTimer,
       _authenticator = authenticator,
       _pinVerifier = pinVerifier,
       _onDuress = onDuress,
       super(const BiometricGateState());

  final TimerFactory _timerFactory;

  /// When supplied, [scan] confirms through the real OS prompt; otherwise it
  /// runs the built-in simulated scan (demo).
  final BiometricAuthenticator? _authenticator;

  /// Real backup-PIN check ([PinStore.verify]); null keeps the prototype's
  /// any-4-digits pass (demo / tests only — production MUST inject this,
  /// otherwise the PIN fallback verifies nothing).
  final PinVerifier? _pinVerifier;

  /// Fired when the DURESS PIN opens the gate: the gate proceeds normally on
  /// screen (indistinguishable to an onlooker) while this silently raises
  /// the alarm.
  final VoidCallback? _onDuress;
  final StringBuffer _pinInput = StringBuffer();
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
    _pinInput.clear();
    emit(
      state.copyWith(phase: BiometricPhase.pin, pinDigits: 0, pinError: false),
    );
  }

  /// PIN keypad digit. The 4th digit holds 140 ms, VERIFIES against the
  /// stored backup PIN, then flips to success and runs the action after the
  /// 560 ms hold. A wrong PIN (or none stored — fail-closed) resets the
  /// entry with [BiometricGateState.pinError]; the duress PIN succeeds on
  /// screen while silently raising the alarm.
  void pinDigit(final String digit) {
    if (state.phase != BiometricPhase.pin || state.pinDigits >= 4) {
      return;
    }
    _pinInput.write(digit);
    final int n = state.pinDigits + 1;
    emit(state.copyWith(pinDigits: n, pinError: false));
    if (n < 4) {
      return;
    }
    final String entered = _pinInput.toString();
    _pinInput.clear();
    _scanTimer = _timerFactory(kBiometricPinFourthDigitHold, () {
      if (isClosed ||
          state.phase != BiometricPhase.pin ||
          state.pinDigits < 4) {
        return;
      }
      final PinVerifier? verify = _pinVerifier;
      if (verify == null) {
        _pinVerified(); // Demo / tests: no stored PIN to check against.
        return;
      }
      unawaited(
        verify(entered).then((final verdict) {
          if (isClosed || state.phase != BiometricPhase.pin) {
            return;
          }
          switch (verdict) {
            case PinVerdict.duress:
              // Open normally on screen; raise the alarm silently.
              _onDuress?.call();
              _pinVerified();
            case PinVerdict.match:
              _pinVerified();
            case PinVerdict.noMatch:
            case PinVerdict.notSet:
              // Fail closed — notSet means no backup PIN exists, so the
              // fallback cannot vouch for the owner. Biometrics still work.
              emit(state.copyWith(pinDigits: 0, pinError: true));
          }
        }),
      );
    });
  }

  void _pinVerified() {
    emit(state.copyWith(phase: BiometricPhase.success));
    _holdTimer = _timerFactory(kBiometricSuccessHold, () {
      if (!isClosed && state.phase == BiometricPhase.success) {
        _runAction();
      }
    });
  }

  void pinBackspace() {
    if (state.phase != BiometricPhase.pin || state.pinDigits == 0) {
      return;
    }
    final String s = _pinInput.toString();
    _pinInput
      ..clear()
      ..write(s.isEmpty ? '' : s.substring(0, s.length - 1));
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
