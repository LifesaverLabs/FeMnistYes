// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// Setup progress on the Partner tab (spec 07 §4.7).
///
/// Four topics are pre-done in the demo; birth control counts when done OR
/// auto-N/A, and the STI talk counts when done.
class SetupProgress extends Equatable {
  const SetupProgress({required this.bcCounts, required this.stiDone});

  /// `bcAuto || bcDone`.
  final bool bcCounts;

  final bool stiDone;

  static const int _total = 6;

  int get doneCount => 4 + (bcCounts ? 1 : 0) + (stiDone ? 1 : 0);

  /// `pgText`.
  String get text => '$doneCount of $_total done';

  /// `pgFrac`.
  String get frac => '$doneCount/$_total';

  /// `pgPct`.
  String get pct => '${(doneCount / _total * 100).round()}%';

  /// `pgSub` (verbatim).
  String get sub {
    if (doneCount == _total) {
      return 'All six done — you’re fully set up';
    }
    if (bcCounts) {
      return 'One conversation left — the STI talk';
    }
    if (stiDone) {
      return 'One topic left — birth control';
    }
    return 'Two left — birth control and the STI talk';
  }

  @override
  List<Object?> get props => [bcCounts, stiDone];
}
