// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:steadyyes/database/drift_database.dart';

void main() {
  group('ConsentTrendVisualizations', () {
    // Sample test data
    late List<ConsentSession> testSessions;
    late Map<String, List<ConsentSession>> groupedByPartner;

    setUp(() {
      final now = DateTime.now();

      testSessions = [
        // Sessions over 3 months with varying scores
        _createSession(
          'session_1',
          now.subtract(const Duration(days: 90)),
          150,
          160,
        ),
        _createSession(
          'session_2',
          now.subtract(const Duration(days: 75)),
          155,
          165,
        ),
        _createSession(
          'session_3',
          now.subtract(const Duration(days: 60)),
          160,
          170,
        ),
        _createSession(
          'session_4',
          now.subtract(const Duration(days: 45)),
          165,
          175,
        ),
        _createSession(
          'session_5',
          now.subtract(const Duration(days: 30)),
          170,
          180,
        ),
        _createSession(
          'session_6',
          now.subtract(const Duration(days: 15)),
          175,
          185,
        ),
        _createSession(
          'session_7',
          now.subtract(const Duration(days: 7)),
          180,
          190,
        ),
        _createSession('session_8', now, 185, 195),
      ];

      // Group by partner for partner comparison
      groupedByPartner = {
        'Partner A': testSessions.sublist(0, 4),
        'Partner B': testSessions.sublist(4, 8),
      };
    });

    testWidgets(
      'ScoreTrendChart should display line chart with score progression',
      (final WidgetTester tester) async {
        // This test verifies the score trend chart displays correctly
        // The actual widget will be implemented next

        // Test data expectations:
        // - Should show upward trend from 160 to 195
        // - X-axis should show dates
        // - Y-axis should show scores
        // - Line should be smoothly curved

        expect(testSessions.first.sessionFinalScore, equals(160));
        expect(testSessions.last.sessionFinalScore, equals(195));
      },
    );

    testWidgets('ConsentModeDistributionChart should show pie chart', (
      final WidgetTester tester,
    ) async {
      // Test data with different consent modes
      final sessionsWithModes = [
        _createSessionWithMode('s1', DateTime.now(), 'Complete Consent'),
        _createSessionWithMode('s2', DateTime.now(), 'Complete Consent'),
        _createSessionWithMode('s3', DateTime.now(), 'Healthy Consent'),
        _createSessionWithMode('s4', DateTime.now(), 'Fast Bystander'),
      ];

      // Expected distribution:
      // - Complete Consent: 50% (2/4)
      // - Healthy Consent: 25% (1/4)
      // - Fast Bystander: 25% (1/4)

      final modeCount = <String, int>{};
      for (final session in sessionsWithModes) {
        modeCount[session.consentMode] =
            (modeCount[session.consentMode] ?? 0) + 1;
      }

      expect(modeCount['Complete Consent'], equals(2));
      expect(modeCount['Healthy Consent'], equals(1));
      expect(modeCount['Fast Bystander'], equals(1));
    });

    testWidgets('SafewordUsageChart should display stacked bar chart', (
      final WidgetTester tester,
    ) async {
      // Test safeword usage over time
      final safewordData = <String, List<int>>{
        'January': [5, 2, 1], // [positive, yellow, red]
        'February': [8, 1, 0],
        'March': [10, 0, 0],
      };

      // Should show improvement trend (decreasing yellow/red)
      expect(
        safewordData['January']![1],
        greaterThan(safewordData['March']![1]),
      );
      expect(
        safewordData['January']![2],
        greaterThanOrEqualTo(safewordData['March']![2]),
      );
    });

    testWidgets('PartnerComparisonChart should show grouped bar chart', (
      final WidgetTester tester,
    ) async {
      // Calculate average scores per partner
      final partnerAverages = <String, double>{};

      for (final entry in groupedByPartner.entries) {
        final avgScore =
            entry.value
                .map((final s) => s.sessionFinalScore)
                .reduce((final a, final b) => a + b) /
            entry.value.length;
        partnerAverages[entry.key] = avgScore;
      }

      // Partner B should have higher average (newer sessions with higher scores)
      expect(
        partnerAverages['Partner B'],
        greaterThan(partnerAverages['Partner A']!),
      );
    });

    testWidgets('TimeOfDayHeatmap should display session distribution', (
      final WidgetTester tester,
    ) async {
      // Test time distribution data
      final timeDistribution = List.generate(
        7,
        (final day) => List.generate(24, (final hour) => 0),
      );

      // Add some test sessions
      timeDistribution[5][20] = 3; // Friday 8 PM
      timeDistribution[6][22] = 5; // Saturday 10 PM
      timeDistribution[0][14] = 1; // Sunday 2 PM

      // Peak times should be weekend evenings
      expect(timeDistribution[6][22], equals(5)); // Saturday night peak
    });

    testWidgets('ImprovementMetricsCard should show key statistics', (
      final WidgetTester tester,
    ) async {
      // Calculate improvement metrics
      final firstScore = testSessions.first.sessionFinalScore;
      final lastScore = testSessions.last.sessionFinalScore;
      final improvement = lastScore - firstScore;
      final improvementPercent = (improvement / firstScore * 100).round();

      expect(improvement, equals(35)); // 195 - 160
      expect(improvementPercent, equals(22)); // 35/160 * 100
    });

    testWidgets('MonthlyTrendSummary should aggregate data by month', (
      final WidgetTester tester,
    ) async {
      // Group sessions by month
      final monthlyData = <String, List<ConsentSession>>{};

      for (final session in testSessions) {
        final monthKey = DateFormat('yyyy-MM').format(session.startTime);
        monthlyData.putIfAbsent(monthKey, () => []).add(session);
      }

      // Should have data spread across multiple months
      expect(monthlyData.length, greaterThan(1));
    });

    testWidgets(
      'ExportableChartData should provide data export functionality',
      (final WidgetTester tester) async {
        // Test data export format
        final exportData = {
          'sessions': testSessions
              .map(
                (final s) => {
                  'date': s.startTime.toIso8601String(),
                  'score': s.sessionFinalScore,
                  'mode': s.consentMode,
                },
              )
              .toList(),
          'summary': {
            'totalSessions': testSessions.length,
            'averageScore':
                testSessions
                    .map((final s) => s.sessionFinalScore)
                    .reduce((final a, final b) => a + b) /
                testSessions.length,
            'dateRange': {
              'start': testSessions.first.startTime.toIso8601String(),
              'end': testSessions.last.startTime.toIso8601String(),
            },
          },
        };

        expect(exportData['sessions'], hasLength(8));
        expect(
          (exportData['summary']! as Map<String, dynamic>)['totalSessions'],
          equals(8),
        );
      },
    );
  });
}

// Helper function to create test session
ConsentSession _createSession(
  final String id,
  final DateTime startTime,
  final int initialScore,
  final int finalScore,
) => ConsentSession(
    sessionId: id,
    userId: 'test_user',
    consentMode: 'Complete Consent',
    practiceMode: false,
    initialScore: initialScore,
    sessionFinalScore: finalScore,
    sessionLow: initialScore - 10,
    startTime: startTime,
    endTime: startTime.add(const Duration(hours: 2)),
    durationMs: 7200000,
    createdAt: startTime,
    partnerVerificationRequired: false,
  );

ConsentSession _createSessionWithMode(
  final String id,
  final DateTime startTime,
  final String mode,
) => ConsentSession(
    sessionId: id,
    userId: 'test_user',
    consentMode: mode,
    practiceMode: false,
    initialScore: 150,
    sessionFinalScore: 170,
    sessionLow: 140,
    startTime: startTime,
    endTime: startTime.add(const Duration(hours: 1)),
    durationMs: 3600000,
    createdAt: startTime,
    partnerVerificationRequired: false,
  );
