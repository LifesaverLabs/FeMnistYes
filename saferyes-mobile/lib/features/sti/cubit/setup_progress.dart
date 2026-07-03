// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// Setup progress on the Partner tab (spec 07 §4.7).
///
/// Four topics are pre-done in the demo; birth control counts when done OR
/// auto-N/A, and the STI talk counts when done.
class SetupProgress extends Equatable {
  const SetupProgress({
    required this.birthControlCounts,
    required this.stiDone,
  });

  /// Whether birth control counts (done or auto-N/A).
  final bool birthControlCounts;

  final bool stiDone;

  static const int _total = 6;

  int get doneCount =>
      4 + (birthControlCounts ? 1 : 0) + (stiDone ? 1 : 0);

  /// Progress text, e.g. "4 of 6 done".
  String get text => '$doneCount of $_total done';

  /// Progress as a fraction, e.g. "4/6".
  String get fraction => '$doneCount/$_total';

  /// Progress as a percentage, e.g. "67%".
  String get percent => '${(doneCount / _total * 100).round()}%';

  /// Subtitle line (verbatim copy).
  String get subtitle {
    if (doneCount == _total) {
      return 'All six done — you’re fully set up';
    }
    if (birthControlCounts) {
      return 'One conversation left — the STI talk';
    }
    if (stiDone) {
      return 'One topic left — birth control';
    }
    return 'Two left — birth control and the STI talk';
  }

  @override
  List<Object?> get props => [birthControlCounts, stiDone];
}
