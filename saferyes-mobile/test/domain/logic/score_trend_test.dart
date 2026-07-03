// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/logic/score_trend.dart';

void main() {
  group('scoreTrendSeries', () {
    test('is the exact fixed demo series', () {
      expect(scoreTrendSeries, hasLength(7));
      final expected = [
        ('Apr 12', 'B', 80),
        ('Apr 27', 'B+', 84),
        ('May 10', 'A-', 90),
        ('May 24', 'A', 93),
        ('Jun 8', 'A', 93),
        ('Jun 22', 'A-', 90),
        ('Jun 28', 'A+', 97),
      ];
      for (var i = 0; i < expected.length; i++) {
        expect(scoreTrendSeries[i].label, expected[i].$1);
        expect(scoreTrendSeries[i].grade, expected[i].$2);
        expect(scoreTrendSeries[i].score, expected[i].$3);
      }
    });
  });

  group('round1', () {
    test('rounds to one decimal place', () {
      expect(round1(27.92), 27.9);
      expect(round1(50.96), 51.0);
      expect(round1(2.25), 2.3);
      expect(round1(10), 10.0);
    });
  });

  group('trendX', () {
    test('spreads 7 points evenly across 8..292', () {
      expect(trendX(0, 7), 8.0);
      expect(trendX(1, 7), 55.3);
      expect(trendX(2, 7), 102.7);
      expect(trendX(3, 7), 150.0);
      expect(trendX(4, 7), 197.3);
      expect(trendX(5, 7), 244.7);
      expect(trendX(6, 7), 292.0);
    });

    test('two points span the full width', () {
      expect(trendX(0, 2), 8.0);
      expect(trendX(1, 2), 292.0);
    });

    test('a single point sits at the left edge', () {
      expect(trendX(0, 1), 8.0);
    });
  });

  group('trendY', () {
    test('maps the 75..100 range onto 74 (bottom)..10 (top)', () {
      expect(trendY(75), 74.0);
      expect(trendY(100), 10.0);
      expect(trendY(80), 61.2);
      expect(trendY(84), 51.0);
      expect(trendY(90), 35.6);
      expect(trendY(93), 27.9);
      expect(trendY(97), 17.7);
    });
  });

  group('trendChartPoints', () {
    test('produces the full rounded point list for the demo series', () {
      expect(trendChartPoints(scoreTrendSeries), [
        (x: 8.0, y: 61.2),
        (x: 55.3, y: 51.0),
        (x: 102.7, y: 35.6),
        (x: 150.0, y: 27.9),
        (x: 197.3, y: 27.9),
        (x: 244.7, y: 35.6),
        (x: 292.0, y: 17.7),
      ]);
    });
  });

  group('trendHas / trendLast', () {
    test('needs at least two points', () {
      expect(trendHas(scoreTrendSeries), isTrue);
      expect(trendHas(scoreTrendSeries.sublist(0, 2)), isTrue);
      expect(trendHas(scoreTrendSeries.sublist(0, 1)), isFalse);
      expect(trendHas(const []), isFalse);
    });

    test('trendLast is the newest grade', () {
      expect(trendLast(scoreTrendSeries), 'A+');
    });
  });

  group('trendDirection', () {
    test('compares last against first', () {
      expect(trendDirection(scoreTrendSeries), TrendDirection.up);
      expect(
        trendDirection(scoreTrendSeries.reversed.toList()),
        TrendDirection.down,
      );
      expect(
        trendDirection(const [
          TrendPoint(label: 'Jun 8', grade: 'A', score: 93),
          TrendPoint(label: 'Jun 22', grade: 'A-', score: 90),
          TrendPoint(label: 'Jun 28', grade: 'A', score: 93),
        ]),
        TrendDirection.flat,
      );
    });

    test('direction colors', () {
      expect(trendDirectionColor(TrendDirection.up), 0xFF55875D);
      expect(trendDirectionColor(TrendDirection.down), 0xFFBE5747);
      expect(trendDirectionColor(TrendDirection.flat), 0xFF848A7E);
    });
  });

  group('trendSummary', () {
    test('demo series trends up from B', () {
      expect(trendSummary(scoreTrendSeries), '7 sessions · trending up from B');
    });

    test('a falling series reads down from the first grade', () {
      expect(
        trendSummary(scoreTrendSeries.reversed.toList()),
        '7 sessions · down from A+',
      );
    });

    test('a flat series reads steady around the last grade', () {
      expect(
        trendSummary(const [
          TrendPoint(label: 'Jun 8', grade: 'A', score: 90),
          TrendPoint(label: 'Jun 22', grade: 'A-', score: 90),
        ]),
        '2 sessions · steady around A-',
      );
    });
  });
}
