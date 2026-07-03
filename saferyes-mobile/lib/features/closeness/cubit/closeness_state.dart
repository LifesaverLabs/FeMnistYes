// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/closeness/cubit/closeness_copy.dart';

/// Closeness-dial want (spec 07 §4.16 `iwWant`).
enum IwWant { none, more, same, less }

/// Immutable state for the closeness dial (spec 07 §4.16).
class ClosenessState extends Equatable {
  const ClosenessState({
    this.isOpen = false,
    this.want = IwWant.none,
    this.note = '',
    this.talk = false,
    this.cues = const [],
    this.zones = const [],
    this.done = false,
  });

  final bool isOpen;
  final IwWant want;
  final String note;
  final bool talk;

  /// Selected cue indices 1–3 (insertion order, mirroring the prototype).
  final List<int> cues;

  /// Selected green days (`Mon`…`Sun`), insertion order.
  final List<String> zones;

  final bool done;

  bool get sendEnabled => want != IwWant.none;

  /// Zones sorted into week order for display.
  List<String> get orderedZones => iwDayKeys.where(zones.contains).toList();

  /// `iwCardTitle` (spec 07 §4.16, verbatim).
  String get cardTitle {
    if (!done) {
      return iwCardTitleIdle;
    }
    return switch (want) {
      IwWant.more => iwCardTitleMore,
      IwWant.less => iwCardTitleLess,
      IwWant.same => iwCardTitleSame,
      IwWant.none => iwCardTitleIdle,
    };
  }

  /// `iwCardSub` (spec 07 §4.16, verbatim).
  String get cardSub {
    if (!done) {
      return iwCardSubIdle;
    }
    switch (want) {
      case IwWant.more:
        final base = cues.isEmpty
            ? iwCardSubNoCues
            : '${cues.length} cue${cues.length == 1 ? '' : 's'} shared';
        if (zones.isEmpty) {
          return base;
        }
        return '$base · green: ${orderedZones.join(', ')}';
      case IwWant.less:
        return talk ? iwCardSubLessTalk : iwCardSubLessQuiet;
      case IwWant.same:
        return iwCardSubSame;
      case IwWant.none:
        return iwCardSubIdle;
    }
  }

  ClosenessState copyWith({
    final bool? isOpen,
    final IwWant? want,
    final String? note,
    final bool? talk,
    final List<int>? cues,
    final List<String>? zones,
    final bool? done,
  }) => ClosenessState(
    isOpen: isOpen ?? this.isOpen,
    want: want ?? this.want,
    note: note ?? this.note,
    talk: talk ?? this.talk,
    cues: cues ?? this.cues,
    zones: zones ?? this.zones,
    done: done ?? this.done,
  );

  @override
  List<Object?> get props => [isOpen, want, note, talk, cues, zones, done];
}
