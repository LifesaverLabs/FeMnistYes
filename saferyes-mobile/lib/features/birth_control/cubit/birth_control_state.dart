// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

/// Birth-control mode (spec 07 §4.4).
enum BirthControlMode { prevent, tryingToConceive, notApplicable }

/// Immutable state for the birth-control (Five Nines) topic.
class BirthControlState extends Equatable {
  const BirthControlState({
    this.detailOpen = false,
    this.selectedIds = const [],
    this.mode = BirthControlMode.prevent,
    this.summary = '',
    this.done = false,
    this.mySex = Sex.female,
    this.partnerSex = Sex.male,
  });

  final bool detailOpen;

  /// Selected method ids, insertion order (oldest first — matters for the
  /// supplemental-layer eviction rule).
  final List<String> selectedIds;

  final BirthControlMode mode;

  /// Saved summary line shown on the topic card.
  final String summary;

  /// Whether the topic is completed.
  final bool done;

  final Sex mySex;
  final Sex partnerSex;

  /// The exact math over the current selection.
  FiveNines get fiveNines => FiveNines.fromSelection(selectedIds);

  /// Selected labels in METHODS-table order (spec 03 §3.8).
  List<String> get selectedLabels => methods
      .where((final method) => selectedIds.contains(method.id))
      .map((final method) => method.label)
      .toList();

  /// Save gate: mode ≠ prevent OR ≥1 method selected.
  bool get saveEnabled =>
      mode != BirthControlMode.prevent || selectedIds.isNotEmpty;

  /// Whether pregnancy isn't a risk for this pairing (topic auto-completes).
  bool get auto => !pregnancyRisk(mySex, partnerSex);

  /// Show the auto-complete row: auto-completes and not yet done.
  bool get autoRow => auto && !done;

  /// Not done and pregnancy is a risk (still needs attention).
  bool get notDone => !done && !auto;

  BirthControlState copyWith({
    final bool? detailOpen,
    final List<String>? selectedIds,
    final BirthControlMode? mode,
    final String? summary,
    final bool? done,
    final Sex? mySex,
    final Sex? partnerSex,
  }) => BirthControlState(
    detailOpen: detailOpen ?? this.detailOpen,
    selectedIds: selectedIds ?? this.selectedIds,
    mode: mode ?? this.mode,
    summary: summary ?? this.summary,
    done: done ?? this.done,
    mySex: mySex ?? this.mySex,
    partnerSex: partnerSex ?? this.partnerSex,
  );

  @override
  List<Object?> get props => [
    detailOpen,
    selectedIds,
    mode,
    summary,
    done,
    mySex,
    partnerSex,
  ];
}
