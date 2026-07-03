// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// Consent-pulse settings + nudge stage (spec 07 §1.1 consent-pulse fields).
class ConsentPulseState extends Equatable {
  const ConsentPulseState({
    required this.on,
    required this.intervalMin,
    required this.stage,
  });

  /// Prototype-initial state: on, every 5 minutes, calm.
  const ConsentPulseState.initial() : this(on: true, intervalMin: 5, stage: 0);

  /// Interval cycle order (`cpCycleInt`).
  static const List<int> intervals = <int>[3, 5, 10];

  /// Feature on/off (`cpOn` — treated as on unless strictly false).
  final bool on;

  /// Nudge interval in minutes; cycles 3 → 5 → 10 (`cpInterval`).
  final int intervalMin;

  /// 0 = calm listening, 1 = gentle nudge pending (`cpStage`). Reset to 0
  /// when a green ("Yes, yes") is heard.
  final int stage;

  ConsentPulseState copyWith({
    final bool? on,
    final int? intervalMin,
    final int? stage,
  }) => ConsentPulseState(
    on: on ?? this.on,
    intervalMin: intervalMin ?? this.intervalMin,
    stage: stage ?? this.stage,
  );

  @override
  List<Object?> get props => <Object?>[on, intervalMin, stage];
}
