// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// Security state: Change PIN, duress PIN, biometrics flag
/// (spec 07 §1.2 "Profile & settings", §4.18).
///
/// The prototype's `cp*` names collide with consent pulse (spec 07 §4.9);
/// change-PIN fields here are unambiguously named `changePin*`.
class SecurityState extends Equatable {
  const SecurityState({
    this.changePinOpen = false,
    this.changePinDigits = 0,
    this.changePinDone = false,
    this.duressOpen = false,
    this.duressStage = 0,
    this.duressDigits = 0,
    this.duressSet = false,
    this.biometricEnabled = true,
  });

  /// Change-PIN sheet open.
  final bool changePinOpen;

  /// Digits entered (0–4); done flips at 4.
  final int changePinDigits;
  final bool changePinDone;

  /// Duress PIN flow: open, stage (0 intro · 1 enter · 2 done), digits, set.
  final bool duressOpen;
  final int duressStage;
  final int duressDigits;
  final bool duressSet;

  /// Face ID / fingerprint unlock enabled (onboarding-independent).
  final bool biometricEnabled;

  SecurityState copyWith({
    final bool? changePinOpen,
    final int? changePinDigits,
    final bool? changePinDone,
    final bool? duressOpen,
    final int? duressStage,
    final int? duressDigits,
    final bool? duressSet,
    final bool? biometricEnabled,
  }) => SecurityState(
    changePinOpen: changePinOpen ?? this.changePinOpen,
    changePinDigits: changePinDigits ?? this.changePinDigits,
    changePinDone: changePinDone ?? this.changePinDone,
    duressOpen: duressOpen ?? this.duressOpen,
    duressStage: duressStage ?? this.duressStage,
    duressDigits: duressDigits ?? this.duressDigits,
    duressSet: duressSet ?? this.duressSet,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
  );

  @override
  List<Object?> get props => <Object?>[
    changePinOpen,
    changePinDigits,
    changePinDone,
    duressOpen,
    duressStage,
    duressDigits,
    duressSet,
    biometricEnabled,
  ];
}
