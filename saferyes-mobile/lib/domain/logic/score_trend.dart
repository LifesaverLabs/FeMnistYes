// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Journal score-trend series, chart geometry and summary (spec 07 §4.13).
/// Pure Dart.
library;

/// One point in the score trend.
class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.grade,
    required this.score,
  });

  final String label;
  final String grade;
  final int score;
}

/// The fixed demo series (spec 07 §4.13).
const List<TrendPoint> scoreTrendSeries = [
  TrendPoint(label: 'Apr 12', grade: 'B', score: 80),
  TrendPoint(label: 'Apr 27', grade: 'B+', score: 84),
  TrendPoint(label: 'May 10', grade: 'A-', score: 90),
  TrendPoint(label: 'May 24', grade: 'A', score: 93),
  TrendPoint(label: 'Jun 8', grade: 'A', score: 93),
  TrendPoint(label: 'Jun 22', grade: 'A-', score: 90),
  TrendPoint(label: 'Jun 28', grade: 'A+', score: 97),
];

/// Chart geometry constants: x spans 8..292, y spans 74 (bottom) to 10 (top),
/// score range 75..100.
const double trendXMin = 8;
const double trendXMax = 292;
const double trendYBottom = 74;
const double trendYTop = 10;
const int trendScoreMin = 75;
const int trendScoreMax = 100;

/// Rounds to 1 decimal place.
double round1(final double v) => (v * 10).round() / 10;

/// X coordinate for point [i] of [n], evenly spaced across 8..292.
double trendX(final int i, final int n) {
  if (n <= 1) {
    return trendXMin;
  }
  return round1(trendXMin + i * (trendXMax - trendXMin) / (n - 1));
}

/// Y coordinate for [score]: 75 → 74 (bottom), 100 → 10 (top).
double trendY(final num score) => round1(
  trendYBottom -
      (score - trendScoreMin) /
          (trendScoreMax - trendScoreMin) *
          (trendYBottom - trendYTop),
);

/// All chart points for [points], rounded to 1 decimal.
List<({double x, double y})> trendChartPoints(final List<TrendPoint> points) =>
    [
      for (var i = 0; i < points.length; i++)
        (x: trendX(i, points.length), y: trendY(points[i].score)),
    ];

/// A trend needs at least 2 points to draw.
bool trendHas(final List<TrendPoint> points) => points.length >= 2;

/// Grade of the most recent session.
String trendLast(final List<TrendPoint> points) => points.last.grade;

/// Direction of the trend, comparing last score to first.
enum TrendDirection { up, down, flat }

/// Compares the last score against the first.
TrendDirection trendDirection(final List<TrendPoint> points) {
  final first = points.first.score;
  final last = points.last.score;
  if (last > first) {
    return TrendDirection.up;
  }
  if (last < first) {
    return TrendDirection.down;
  }
  return TrendDirection.flat;
}

/// Direction icon color: up `#55875D`, down `#BE5747`, flat `#848A7E`.
int trendDirectionColor(final TrendDirection direction) => switch (direction) {
  TrendDirection.up => 0xFF55875D,
  TrendDirection.down => 0xFFBE5747,
  TrendDirection.flat => 0xFF848A7E,
};

/// `'{n} sessions · trending up from {first}'` / `'down from {first}'` /
/// `'steady around {last}'` (spec 07 §4.13).
String trendSummary(final List<TrendPoint> points) {
  final n = points.length;
  return switch (trendDirection(points)) {
    TrendDirection.up => '$n sessions · trending up from ${points.first.grade}',
    TrendDirection.down => '$n sessions · down from ${points.first.grade}',
    TrendDirection.flat => '$n sessions · steady around ${points.last.grade}',
  };
}
