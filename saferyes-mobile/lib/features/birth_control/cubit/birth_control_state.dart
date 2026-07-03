// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

/// Birth-control mode (spec 07 §4.4 `bcMode`).
enum BcMode { prevent, ttc, na }

/// Immutable state for the birth-control (Five Nines) topic.
class BirthControlState extends Equatable {
  const BirthControlState({
    this.detailOpen = false,
    this.sel = const [],
    this.mode = BcMode.prevent,
    this.summary = '',
    this.done = false,
    this.mySex = Sex.female,
    this.samSex = Sex.male,
  });

  final bool detailOpen;

  /// Selected method ids, insertion order (oldest first — matters for the
  /// supplemental-layer eviction rule).
  final List<String> sel;

  final BcMode mode;

  /// `bcSummary` — saved summary line shown on the topic card.
  final String summary;

  /// `bcDone` — topic completed.
  final bool done;

  final Sex mySex;
  final Sex samSex;

  /// The exact math over the current selection.
  FiveNines get fiveNines => FiveNines.fromSelection(sel);

  /// Selected labels in METHODS-table order (spec 03 §3.8 `saveBC`).
  List<String> get selectedLabels => bcMethods
      .where((final m) => sel.contains(m.id))
      .map((final m) => m.label)
      .toList();

  /// `bcSaveBgG` gate: mode ≠ prevent OR ≥1 method selected.
  bool get saveEnabled => mode != BcMode.prevent || sel.isNotEmpty;

  /// `bcAuto = !pregRisk(mySex, samSex)`.
  bool get auto => !pregRisk(mySex, samSex);

  /// `bcAutoRow = bcAuto && !bcDone`.
  bool get autoRow => auto && !done;

  /// `bcNotDone = !bcDone && !bcAuto`.
  bool get notDone => !done && !auto;

  BirthControlState copyWith({
    final bool? detailOpen,
    final List<String>? sel,
    final BcMode? mode,
    final String? summary,
    final bool? done,
    final Sex? mySex,
    final Sex? samSex,
  }) => BirthControlState(
    detailOpen: detailOpen ?? this.detailOpen,
    sel: sel ?? this.sel,
    mode: mode ?? this.mode,
    summary: summary ?? this.summary,
    done: done ?? this.done,
    mySex: mySex ?? this.mySex,
    samSex: samSex ?? this.samSex,
  );

  @override
  List<Object?> get props => [
    detailOpen,
    sel,
    mode,
    summary,
    done,
    mySex,
    samSex,
  ];
}
