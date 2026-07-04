// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Full check-in step-2 feeling (spec 07 §4.8).
enum Feeling { none, excited, comfortable, nervous, unsure }

/// Immutable state for the standard/full check-in flows and prepped consent
/// (spec 07 §4.8).
class CheckInState extends Equatable {
  const CheckInState({
    this.standardOpen = false,
    this.standardStep = 1,
    this.soberYou = false,
    this.soberPartner = false,
    this.fullOpen = false,
    this.fullStep = 1,
    this.fullSoberYou = false,
    this.fullSoberPartner = false,
    this.feeling = Feeling.none,
    this.preppedConsentSaved = false,
    this.freshSignOpen = false,
  });

  /// Standard check-in flow open.
  final bool standardOpen;

  /// Standard flow step, 1–4.
  final int standardStep;

  final bool soberYou;
  final bool soberPartner;

  /// Full check-in flow open.
  final bool fullOpen;

  /// Full flow step, 1–6.
  final int fullStep;

  final bool fullSoberYou;
  final bool fullSoberPartner;
  final Feeling feeling;

  /// Prepped consent saved earlier.
  final bool preppedConsentSaved;

  /// "Re-sign tonight" confirmation open.
  final bool freshSignOpen;

  // ── Standard derived (spec 07 §4.8) ────────────────────────────────────

  String get standardLabel => 'Step ${math.min(standardStep, 4)} of 4';

  double get standardProgress => math.min(standardStep, 4) / 4;

  /// Both sobriety attestations required to leave step 1.
  bool get standardStep1Ready => soberYou && soberPartner;

  // ── Full derived ───────────────────────────────────────────────────────

  String get fullLabel => 'Step ${math.min(fullStep, 6)} of 6';

  double get fullProgress => math.min(fullStep, 6) / 6;

  bool get fullStep1Ready => fullSoberYou && fullSoberPartner;

  /// A feeling is required to leave step 2.
  bool get fullStep2Ready => feeling != Feeling.none;

  CheckInState copyWith({
    final bool? standardOpen,
    final int? standardStep,
    final bool? soberYou,
    final bool? soberPartner,
    final bool? fullOpen,
    final int? fullStep,
    final bool? fullSoberYou,
    final bool? fullSoberPartner,
    final Feeling? feeling,
    final bool? preppedConsentSaved,
    final bool? freshSignOpen,
  }) => CheckInState(
    standardOpen: standardOpen ?? this.standardOpen,
    standardStep: standardStep ?? this.standardStep,
    soberYou: soberYou ?? this.soberYou,
    soberPartner: soberPartner ?? this.soberPartner,
    fullOpen: fullOpen ?? this.fullOpen,
    fullStep: fullStep ?? this.fullStep,
    fullSoberYou: fullSoberYou ?? this.fullSoberYou,
    fullSoberPartner: fullSoberPartner ?? this.fullSoberPartner,
    feeling: feeling ?? this.feeling,
    preppedConsentSaved: preppedConsentSaved ?? this.preppedConsentSaved,
    freshSignOpen: freshSignOpen ?? this.freshSignOpen,
  );

  @override
  List<Object?> get props => [
    standardOpen,
    standardStep,
    soberYou,
    soberPartner,
    fullOpen,
    fullStep,
    fullSoberYou,
    fullSoberPartner,
    feeling,
    preppedConsentSaved,
    freshSignOpen,
  ];
}
