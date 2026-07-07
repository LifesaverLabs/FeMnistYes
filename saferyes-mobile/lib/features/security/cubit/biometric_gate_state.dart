// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// The seven biometric-gated actions (spec 07 §4.24).
enum BiometricAction {
  imSafe,
  end,
  standDown,
  unlink,
  signout,
  deleteAccount,
  journalDeleteAll,
  freshSign,
}

/// Gate phases.
enum BiometricPhase { prompt, scanning, success, pin }

const Object _unset = Object();

/// Biometric confirmation gate state (spec 07 §4.24).
class BiometricGateState extends Equatable {
  const BiometricGateState({
    this.action,
    this.phase = BiometricPhase.prompt,
    this.pinDigits = 0,
    this.pinError = false,
  });

  /// Pending gated action key; `null` = gate closed.
  final BiometricAction? action;

  /// Current phase.
  final BiometricPhase phase;

  /// Backup-PIN digits entered (0–4).
  final int pinDigits;

  /// The last full PIN entry didn't match (cleared on the next digit).
  final bool pinError;

  /// The gate sheet is showing.
  bool get isOpen => action != null;

  BiometricGateState copyWith({
    final Object? action = _unset,
    final BiometricPhase? phase,
    final int? pinDigits,
    final bool? pinError,
  }) => BiometricGateState(
    action: identical(action, _unset)
        ? this.action
        : action as BiometricAction?,
    phase: phase ?? this.phase,
    pinDigits: pinDigits ?? this.pinDigits,
    pinError: pinError ?? this.pinError,
  );

  @override
  List<Object?> get props => <Object?>[action, phase, pinDigits, pinError];
}
