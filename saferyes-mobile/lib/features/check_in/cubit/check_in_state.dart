// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Full check-in step-2 feeling (spec 07 §4.8 `feel`).
enum Feeling { none, excited, comfortable, nervous, unsure }

/// Immutable state for the standard/full check-in flows and prepped consent
/// (spec 07 §4.8).
class CheckInState extends Equatable {
  const CheckInState({
    this.stdOpen = false,
    this.stdStep = 1,
    this.sobYou = false,
    this.sobSam = false,
    this.fulOpen = false,
    this.fulStep = 1,
    this.fsobYou = false,
    this.fsobSam = false,
    this.feel = Feeling.none,
    this.prepSaved = false,
    this.freshSignOpen = false,
  });

  /// `std3` — standard check-in flow open.
  final bool stdOpen;

  /// `stdStep` 1–4.
  final int stdStep;

  final bool sobYou;
  final bool sobSam;

  /// `ful3` — full check-in flow open.
  final bool fulOpen;

  /// `fulStep` 1–6.
  final int fulStep;

  final bool fsobYou;
  final bool fsobSam;
  final Feeling feel;

  /// `prep3` — prepped consent saved earlier.
  final bool prepSaved;

  /// `fresh3` — "re-sign tonight" confirmation open.
  final bool freshSignOpen;

  // ── Standard derived (spec 07 §4.8) ────────────────────────────────────

  String get stdLabel => 'Step ${math.min(stdStep, 4)} of 4';

  double get stdProgress => math.min(stdStep, 4) / 4;

  /// Both sobriety attestations required to leave step 1.
  bool get std1Ready => sobYou && sobSam;

  // ── Full derived ───────────────────────────────────────────────────────

  String get fulLabel => 'Step ${math.min(fulStep, 6)} of 6';

  double get fulProgress => math.min(fulStep, 6) / 6;

  bool get ful1Ready => fsobYou && fsobSam;

  /// A feeling is required to leave step 2.
  bool get ful2Ready => feel != Feeling.none;

  CheckInState copyWith({
    final bool? stdOpen,
    final int? stdStep,
    final bool? sobYou,
    final bool? sobSam,
    final bool? fulOpen,
    final int? fulStep,
    final bool? fsobYou,
    final bool? fsobSam,
    final Feeling? feel,
    final bool? prepSaved,
    final bool? freshSignOpen,
  }) => CheckInState(
    stdOpen: stdOpen ?? this.stdOpen,
    stdStep: stdStep ?? this.stdStep,
    sobYou: sobYou ?? this.sobYou,
    sobSam: sobSam ?? this.sobSam,
    fulOpen: fulOpen ?? this.fulOpen,
    fulStep: fulStep ?? this.fulStep,
    fsobYou: fsobYou ?? this.fsobYou,
    fsobSam: fsobSam ?? this.fsobSam,
    feel: feel ?? this.feel,
    prepSaved: prepSaved ?? this.prepSaved,
    freshSignOpen: freshSignOpen ?? this.freshSignOpen,
  );

  @override
  List<Object?> get props => [
    stdOpen,
    stdStep,
    sobYou,
    sobSam,
    fulOpen,
    fulStep,
    fsobYou,
    fsobSam,
    feel,
    prepSaved,
    freshSignOpen,
  ];
}
