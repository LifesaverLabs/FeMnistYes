// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/closeness/cubit/closeness_copy.dart';

/// Closeness-dial want (spec 07 §4.16).
enum ClosenessWant { none, more, same, less }

/// Immutable state for the closeness dial (spec 07 §4.16).
class ClosenessState extends Equatable {
  const ClosenessState({
    this.isOpen = false,
    this.want = ClosenessWant.none,
    this.note = '',
    this.talk = false,
    this.cues = const [],
    this.zones = const [],
    this.done = false,
  });

  final bool isOpen;
  final ClosenessWant want;
  final String note;
  final bool talk;

  /// Selected cue indices 1–3 (insertion order, mirroring the prototype).
  final List<int> cues;

  /// Selected green days (`Mon`…`Sun`), insertion order.
  final List<String> zones;

  final bool done;

  bool get sendEnabled => want != ClosenessWant.none;

  /// Zones sorted into week order for display.
  List<String> get orderedZones =>
      closenessDayKeys.where(zones.contains).toList();

  /// Card title (spec 07 §4.16, verbatim).
  String get cardTitle {
    if (!done) {
      return closenessCardTitleIdle;
    }
    return switch (want) {
      ClosenessWant.more => closenessCardTitleMore,
      ClosenessWant.less => closenessCardTitleLess,
      ClosenessWant.same => closenessCardTitleSame,
      ClosenessWant.none => closenessCardTitleIdle,
    };
  }

  /// Card subtitle (spec 07 §4.16, verbatim).
  String get cardSub {
    if (!done) {
      return closenessCardSubIdle;
    }
    switch (want) {
      case ClosenessWant.more:
        final base = cues.isEmpty
            ? closenessCardSubNoCues
            : '${cues.length} cue${cues.length == 1 ? '' : 's'} shared';
        if (zones.isEmpty) {
          return base;
        }
        return '$base · green: ${orderedZones.join(', ')}';
      case ClosenessWant.less:
        return talk ? closenessCardSubLessTalk : closenessCardSubLessQuiet;
      case ClosenessWant.same:
        return closenessCardSubSame;
      case ClosenessWant.none:
        return closenessCardSubIdle;
    }
  }

  ClosenessState copyWith({
    final bool? isOpen,
    final ClosenessWant? want,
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
