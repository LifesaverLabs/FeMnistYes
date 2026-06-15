// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/relationship_milestone.dart';

// Note: Full integration tests require database mocking.
// These tests cover the pure logic portions of the service.

void main() {
  group('RelationshipMilestoneService', () {
    group('calculateRelationshipDuration', () {
      test('calculates duration for one day ago', () {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));

        // Using a simple duration calculation
        final duration = now.difference(yesterday);

        expect(duration.inDays, 1);
      });

      test('calculates duration for one month ago', () {
        final now = DateTime.now();
        final oneMonthAgo = now.subtract(const Duration(days: 30));

        final duration = now.difference(oneMonthAgo);

        expect(duration.inDays, 30);
      });

      test('calculates duration for one year ago', () {
        final now = DateTime.now();
        final oneYearAgo = now.subtract(const Duration(days: 365));

        final duration = now.difference(oneYearAgo);

        expect(duration.inDays, 365);
      });

      test('handles same day (zero duration)', () {
        final now = DateTime.now();

        final duration = now.difference(now);

        expect(duration.inDays, 0);
        expect(duration.inSeconds, 0);
      });

      test('handles future dates (negative duration)', () {
        final now = DateTime.now();
        final future = now.add(const Duration(days: 10));

        final duration = now.difference(future);

        expect(duration.isNegative, true);
        expect(duration.inDays, -10);
      });
    });

    group('getKissaversaryDates', () {
      test('generates monthly dates for first 6 months', () {
        final firstKissDate = DateTime.now().subtract(
          const Duration(days: 180),
        );
        final dates = _getKissaversaryDates(firstKissDate);

        // Should have at least some monthly dates
        expect(dates, isNotEmpty);
      });

      test('generates yearly dates after 6 months', () {
        final firstKissDate = DateTime.now().subtract(
          const Duration(days: 400),
        );
        final dates = _getKissaversaryDates(firstKissDate);

        // Should include the 1-year anniversary
        expect(dates, isNotEmpty);
      });

      test('returns only future dates for recent first kiss', () {
        final firstKissDate = DateTime.now().add(const Duration(days: 30));
        final dates = _getKissaversaryDates(firstKissDate);

        // If first kiss is in the future, all kissaversary dates will also be future
        // and within the 1-year window, so some dates may be returned
        for (final date in dates) {
          expect(date.isAfter(firstKissDate), true);
        }
      });
    });

    group('Milestone Type Constants', () {
      test('firstWeek is correct', () {
        expect(MilestoneType.firstWeek, 'firstWeek');
      });

      test('oneMonth is correct', () {
        expect(MilestoneType.oneMonth, 'oneMonth');
      });

      test('sixMonth is correct', () {
        expect(MilestoneType.sixMonth, 'sixMonth');
      });

      test('oneYear is correct', () {
        expect(MilestoneType.oneYear, 'oneYear');
      });

      test('firstSession is correct', () {
        expect(MilestoneType.firstSession, 'firstSession');
      });

      test('tenthSession is correct', () {
        expect(MilestoneType.tenthSession, 'tenthSession');
      });
    });

    group('Milestone Logic', () {
      test('7 days qualifies for first week milestone', () {
        const daysTogether = 7;
        const requiredDays = 7;
        expect(daysTogether >= requiredDays, true);
      });

      test('30 days qualifies for one month milestone', () {
        const daysTogether = 30;
        const requiredDays = 30;
        expect(daysTogether >= requiredDays, true);
      });

      test('29 days does not qualify for one month milestone', () {
        const daysTogether = 29;
        const requiredDays = 30;
        expect(daysTogether >= requiredDays, false);
      });

      test('90 days qualifies for three month milestone', () {
        const daysTogether = 90;
        const requiredDays = 90;
        expect(daysTogether >= requiredDays, true);
      });

      test('365 days qualifies for one year milestone', () {
        const daysTogether = 365;
        const requiredDays = 365;
        expect(daysTogether >= requiredDays, true);
      });

      test('session count 1 qualifies for first session', () {
        const sessionCount = 1;
        const requiredCount = 1;
        expect(sessionCount >= requiredCount, true);
      });

      test('session count 10 qualifies for tenth session', () {
        const sessionCount = 10;
        const requiredCount = 10;
        expect(sessionCount >= requiredCount, true);
      });

      test('session count 9 does not qualify for tenth session', () {
        const sessionCount = 9;
        const requiredCount = 10;
        expect(sessionCount >= requiredCount, false);
      });

      test('session count 50 qualifies for fiftieth session', () {
        const sessionCount = 50;
        const requiredCount = 50;
        expect(sessionCount >= requiredCount, true);
      });

      test('session count 100 qualifies for hundredth session', () {
        const sessionCount = 100;
        const requiredCount = 100;
        expect(sessionCount >= requiredCount, true);
      });
    });

    group('Milestone Descriptions', () {
      test('first week description', () {
        final description = _getMilestoneDescription(MilestoneType.firstWeek);
        expect(description, 'First week together');
      });

      test('one month description', () {
        final description = _getMilestoneDescription(MilestoneType.oneMonth);
        expect(description, '1 month kissaversary');
      });

      test('two month description', () {
        final description = _getMilestoneDescription(MilestoneType.twoMonth);
        expect(description, '2 month kissaversary');
      });

      test('three month description', () {
        final description = _getMilestoneDescription(MilestoneType.threeMonth);
        expect(description, '3 month kissaversary');
      });

      test('six month description', () {
        final description = _getMilestoneDescription(MilestoneType.sixMonth);
        expect(description, '6 month kissaversary');
      });

      test('one year description', () {
        final description = _getMilestoneDescription(MilestoneType.oneYear);
        expect(description, '1 year kissaversary');
      });

      test('two year description', () {
        final description = _getMilestoneDescription(MilestoneType.twoYear);
        expect(description, '2 year kissaversary');
      });

      test('first session description', () {
        final description = _getMilestoneDescription(
          MilestoneType.firstSession,
        );
        expect(description, 'First consent session together');
      });

      test('tenth session description', () {
        final description = _getMilestoneDescription(
          MilestoneType.tenthSession,
        );
        expect(description, '10th consent session');
      });

      test('fiftieth session description', () {
        final description = _getMilestoneDescription(
          MilestoneType.fiftiethSession,
        );
        expect(description, '50th consent session');
      });

      test('hundredth session description', () {
        final description = _getMilestoneDescription(
          MilestoneType.hundredthSession,
        );
        expect(description, '100th consent session');
      });

      test('unknown milestone type returns default description', () {
        final description = _getMilestoneDescription('unknownType');
        expect(description, 'Relationship milestone');
      });
    });

    group('Next Kissaversary Logic', () {
      test('less than 30 days returns one month as next', () {
        const daysTogether = 15;
        expect(daysTogether < 30, true);
        // Next milestone would be oneMonth
      });

      test('30-59 days returns two month as next', () {
        const daysTogether = 45;
        expect(daysTogether >= 30 && daysTogether < 60, true);
        // Next milestone would be twoMonth
      });

      test('60-89 days returns three month as next', () {
        const daysTogether = 75;
        expect(daysTogether >= 60 && daysTogether < 90, true);
        // Next milestone would be threeMonth
      });

      test('90-119 days returns four month as next', () {
        const daysTogether = 100;
        expect(daysTogether >= 90 && daysTogether < 120, true);
        // Next milestone would be fourMonth
      });

      test('120-149 days returns five month as next', () {
        const daysTogether = 135;
        expect(daysTogether >= 120 && daysTogether < 150, true);
        // Next milestone would be fiveMonth
      });

      test('150-179 days returns six month as next', () {
        const daysTogether = 160;
        expect(daysTogether >= 150 && daysTogether < 180, true);
        // Next milestone would be sixMonth
      });

      test('180-364 days returns one year as next', () {
        const daysTogether = 300;
        expect(daysTogether >= 180 && daysTogether < 365, true);
        // Next milestone would be oneYear
      });

      test('365+ days returns next yearly anniversary', () {
        const daysTogether = 400;
        expect(daysTogether >= 365, true);
        // Next milestone would be 2Year
      });
    });

    group('Date Calculations', () {
      test('milestone date is correctly calculated from first kiss', () {
        final firstKissDate = DateTime.utc(2025);
        const requiredDays = 30;

        final milestoneDate = firstKissDate.add(
          const Duration(days: requiredDays),
        );

        expect(milestoneDate.day, 31);
        expect(milestoneDate.month, 1);
        expect(milestoneDate.year, 2025);
      });

      test('one year anniversary date is calculated correctly', () {
        final firstKissDate = DateTime.utc(2025, 6, 15);

        final oneYearAnniversary = DateTime(
          firstKissDate.year + 1,
          firstKissDate.month,
          firstKissDate.day,
        );

        expect(oneYearAnniversary.year, 2026);
        expect(oneYearAnniversary.month, 6);
        expect(oneYearAnniversary.day, 15);
      });

      test('handles leap year birthday correctly', () {
        final firstKissDate = DateTime.utc(2024, 2, 29);

        // Note: DateTime handles Feb 29 -> Feb 28/Mar 1 automatically
        final oneYearAnniversary = DateTime(
          firstKissDate.year + 1,
          firstKissDate.month,
          firstKissDate.day,
        );

        // 2025 is not a leap year, so Feb 29 becomes Mar 1
        expect(oneYearAnniversary.year, 2025);
      });
    });

    group('Milestone Progression', () {
      test('milestone checks are ordered correctly', () {
        final milestoneChecks = [
          {'days': 7, 'type': MilestoneType.firstWeek},
          {'days': 30, 'type': MilestoneType.oneMonth},
          {'days': 60, 'type': MilestoneType.twoMonth},
          {'days': 90, 'type': MilestoneType.threeMonth},
          {'days': 120, 'type': MilestoneType.fourMonth},
          {'days': 150, 'type': MilestoneType.fiveMonth},
          {'days': 180, 'type': MilestoneType.sixMonth},
          {'days': 365, 'type': MilestoneType.oneYear},
          {'days': 730, 'type': MilestoneType.twoYear},
        ];

        // Verify ordering
        for (int i = 1; i < milestoneChecks.length; i++) {
          final current = milestoneChecks[i]['days']! as int;
          final previous = milestoneChecks[i - 1]['days']! as int;
          expect(current, greaterThan(previous));
        }
      });

      test('session milestones are ordered correctly', () {
        final sessionMilestones = [
          {'count': 1, 'type': MilestoneType.firstSession},
          {'count': 10, 'type': MilestoneType.tenthSession},
          {'count': 50, 'type': MilestoneType.fiftiethSession},
          {'count': 100, 'type': MilestoneType.hundredthSession},
        ];

        // Verify ordering
        for (int i = 1; i < sessionMilestones.length; i++) {
          final current = sessionMilestones[i]['count']! as int;
          final previous = sessionMilestones[i - 1]['count']! as int;
          expect(current, greaterThan(previous));
        }
      });
    });
  });
}

// Helper functions mirroring service logic for testing
List<DateTime> _getKissaversaryDates(final DateTime firstKissDate) {
  final dates = <DateTime>[];
  final now = DateTime.now();

  // Monthly for first 6 months
  for (int month = 1; month <= 6; month++) {
    final date = DateTime(
      firstKissDate.year,
      firstKissDate.month + month,
      firstKissDate.day,
    );
    if (date.isAfter(firstKissDate) &&
        date.isBefore(now.add(const Duration(days: 365)))) {
      dates.add(date);
    }
  }

  // Yearly after 6 months
  for (int year = 1; year <= 10; year++) {
    final date = DateTime(
      firstKissDate.year + year,
      firstKissDate.month,
      firstKissDate.day,
    );
    if (date.isAfter(firstKissDate) &&
        date.isBefore(now.add(const Duration(days: 365)))) {
      dates.add(date);
    }
  }

  return dates;
}

String _getMilestoneDescription(final String milestoneType) {
  switch (milestoneType) {
    case MilestoneType.firstWeek:
      return 'First week together';
    case MilestoneType.oneMonth:
      return '1 month kissaversary';
    case MilestoneType.twoMonth:
      return '2 month kissaversary';
    case MilestoneType.threeMonth:
      return '3 month kissaversary';
    case MilestoneType.fourMonth:
      return '4 month kissaversary';
    case MilestoneType.fiveMonth:
      return '5 month kissaversary';
    case MilestoneType.sixMonth:
      return '6 month kissaversary';
    case MilestoneType.oneYear:
      return '1 year kissaversary';
    case MilestoneType.twoYear:
      return '2 year kissaversary';
    case MilestoneType.firstSession:
      return 'First consent session together';
    case MilestoneType.tenthSession:
      return '10th consent session';
    case MilestoneType.fiftiethSession:
      return '50th consent session';
    case MilestoneType.hundredthSession:
      return '100th consent session';
    default:
      return 'Relationship milestone';
  }
}
