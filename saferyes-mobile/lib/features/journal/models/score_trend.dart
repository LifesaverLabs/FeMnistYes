// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Score-trend math (spec 07 §4.13 / spec 01 §6.2).
///
/// NOTE: `package:saferyes/domain/logic/score_trend.dart` did not exist when
/// this was written (it is owned by the domain-logic work stream). This file
/// is a minimal local equivalent; fold it into `domain/logic` once that
/// module lands.
library;

import 'package:equatable/equatable.dart';

/// One trend sample: date label, grade label and 75–100 value.
class TrendSample extends Equatable {
  const TrendSample({
    required this.date,
    required this.grade,
    required this.value,
  });

  final String date;
  final String grade;
  final int value;

  @override
  List<Object?> get props => [date, grade, value];
}

/// Fixed demo score series (DEMO SEED) (spec 07 §4.13, verbatim).
// ── DEMO SEED (delete for pairing-only) ──
const List<TrendSample> demoScoreTrend = [
  TrendSample(date: 'Apr 12', grade: 'B', value: 80),
  TrendSample(date: 'Apr 27', grade: 'B+', value: 84),
  TrendSample(date: 'May 10', grade: 'A-', value: 90),
  TrendSample(date: 'May 24', grade: 'A', value: 93),
  TrendSample(date: 'Jun 8', grade: 'A', value: 93),
  TrendSample(date: 'Jun 22', grade: 'A-', value: 90),
  TrendSample(date: 'Jun 28', grade: 'A+', value: 97),
];

/// Chart value (the 75–100 scale above) for a real session's end grade, on
/// the live-scoring ladder `['B', 'A−', 'A', 'A+', 'A++']`. Anchored to the
/// demo series' own grade↔value pairs (A−=90, A=93, A+=97); unknown grades
/// chart at the ladder floor.
int trendValueForGrade(final String grade) => switch (grade) {
  'B' => 80,
  'A−' => 90,
  'A' => 93,
  'A+' => 97,
  'A++' => 100,
  _ => 80,
};

const List<String> _trendMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// `'Jun 28'` — the sample date-label form used by the demo series.
String trendDateLabel(final DateTime d) =>
    '${_trendMonths[d.month - 1]} ${d.day}';

enum TrendDirection { up, down, flat }

TrendDirection trendDirection(final List<TrendSample> series) {
  if (series.length < 2) {
    return TrendDirection.flat;
  }
  final first = series.first.value;
  final last = series.last.value;
  if (last > first) {
    return TrendDirection.up;
  }
  if (last < first) {
    return TrendDirection.down;
  }
  return TrendDirection.flat;
}

/// `'{n} sessions · trending up from {first}'` / `'… down from {first}'` /
/// `'… steady around {last}'` (spec 07 §4.13).
String trendSummary(final List<TrendSample> series) {
  if (series.isEmpty) {
    return '';
  }
  final n = series.length;
  return switch (trendDirection(series)) {
    TrendDirection.up => '$n sessions · trending up from ${series.first.grade}',
    TrendDirection.down =>
      '$n sessions · trending down from ${series.first.grade}',
    TrendDirection.flat => '$n sessions · steady around ${series.last.grade}',
  };
}

/// One chart point (spec 07 §4.13 geometry, rounded to 1 decimal).
class TrendPoint extends Equatable {
  const TrendPoint({required this.x, required this.y});

  final double x;
  final double y;

  @override
  List<Object?> get props => [x, y];
}

double _round1(final double v) => (v * 10).roundToDouble() / 10;

/// Chart geometry: x spans 8→292 evenly; y = 74 − 64·((v−75)/(100−75)).
List<TrendPoint> trendPoints(final List<TrendSample> series) {
  if (series.isEmpty) {
    return const [];
  }
  final n = series.length;
  return [
    for (var i = 0; i < n; i++)
      TrendPoint(
        x: _round1(n == 1 ? 8 : 8 + i * 284 / (n - 1)),
        y: _round1(74 - 64 * ((series[i].value - 75) / 25)),
      ),
  ];
}
