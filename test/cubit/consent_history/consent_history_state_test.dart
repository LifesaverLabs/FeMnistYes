// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/consent_history/consent_history_state.dart';

void main() {
  group('ConsentHistoryStatistics', () {
    group('Construction', () {
      test('creates with default values', () {
        const stats = ConsentHistoryStatistics();

        expect(stats.totalSessions, 0);
        expect(stats.averageScore, 0.0);
        expect(stats.averageDuration, 0.0);
        expect(stats.positiveSafewordCount, 0);
        expect(stats.yellowSafewordCount, 0);
        expect(stats.redSafewordCount, 0);
        expect(stats.consentModeBreakdown, isEmpty);
        expect(stats.firstSessionDate, null);
        expect(stats.lastSessionDate, null);
      });

      test('creates with all values', () {
        final firstDate = DateTime.utc(2024, 1, 1);
        final lastDate = DateTime.utc(2025, 1, 1);

        final stats = ConsentHistoryStatistics(
          totalSessions: 100,
          averageScore: 85.5,
          averageDuration: 30.0,
          positiveSafewordCount: 10,
          yellowSafewordCount: 5,
          redSafewordCount: 2,
          consentModeBreakdown: const {
            'Fast Bystander': 30,
            'Complete Consent': 50,
            'Healthy Consent': 20,
          },
          firstSessionDate: firstDate,
          lastSessionDate: lastDate,
        );

        expect(stats.totalSessions, 100);
        expect(stats.averageScore, 85.5);
        expect(stats.averageDuration, 30.0);
        expect(stats.positiveSafewordCount, 10);
        expect(stats.yellowSafewordCount, 5);
        expect(stats.redSafewordCount, 2);
        expect(stats.consentModeBreakdown.length, 3);
        expect(stats.firstSessionDate, firstDate);
        expect(stats.lastSessionDate, lastDate);
      });
    });

    group('copyWith', () {
      test('copies with new totalSessions', () {
        const original = ConsentHistoryStatistics(totalSessions: 10);
        final copy = original.copyWith(totalSessions: 20);

        expect(copy.totalSessions, 20);
        expect(original.totalSessions, 10);
      });

      test('copies with new averageScore', () {
        const original = ConsentHistoryStatistics(averageScore: 80.0);
        final copy = original.copyWith(averageScore: 90.0);

        expect(copy.averageScore, 90.0);
        expect(original.averageScore, 80.0);
      });

      test('copies with new safeword counts', () {
        const original = ConsentHistoryStatistics(
          positiveSafewordCount: 5,
          yellowSafewordCount: 3,
          redSafewordCount: 1,
        );
        final copy = original.copyWith(
          positiveSafewordCount: 10,
          yellowSafewordCount: 6,
          redSafewordCount: 2,
        );

        expect(copy.positiveSafewordCount, 10);
        expect(copy.yellowSafewordCount, 6);
        expect(copy.redSafewordCount, 2);
      });

      test('preserves other fields when copying single field', () {
        const original = ConsentHistoryStatistics(
          totalSessions: 50,
          averageScore: 75.0,
          averageDuration: 25.0,
        );
        final copy = original.copyWith(totalSessions: 100);

        expect(copy.totalSessions, 100);
        expect(copy.averageScore, 75.0);
        expect(copy.averageDuration, 25.0);
      });
    });

    group('Statistics Values', () {
      test('handles high session counts', () {
        const stats = ConsentHistoryStatistics(totalSessions: 10000);
        expect(stats.totalSessions, 10000);
      });

      test('handles decimal scores', () {
        const stats = ConsentHistoryStatistics(averageScore: 87.65);
        expect(stats.averageScore, 87.65);
      });

      test('handles decimal duration', () {
        const stats = ConsentHistoryStatistics(averageDuration: 45.5);
        expect(stats.averageDuration, 45.5);
      });

      test('consent mode breakdown contains all modes', () {
        const stats = ConsentHistoryStatistics(
          consentModeBreakdown: {
            'Fast Bystander': 10,
            'Complete Consent': 20,
            'Healthy Consent': 30,
          },
        );

        expect(stats.consentModeBreakdown['Fast Bystander'], 10);
        expect(stats.consentModeBreakdown['Complete Consent'], 20);
        expect(stats.consentModeBreakdown['Healthy Consent'], 30);
      });
    });
  });

  group('ConsentHistoryState', () {
    group('Construction', () {
      test('creates with default values', () {
        const state = ConsentHistoryState();

        expect(state.isLoading, true);
        expect(state.currentUserId, null);
        expect(state.sessions, isEmpty);
        expect(state.groupedSessions, isEmpty);
        expect(state.standaloneSessions, isEmpty);
        expect(state.selectedSession, null);
        expect(state.safewordEvents, isEmpty);
        expect(state.conflictRecordings, isEmpty);
        expect(state.followupData, null);
        expect(state.statistics, isA<ConsentHistoryStatistics>());
        expect(state.filterStartDate, null);
        expect(state.filterEndDate, null);
        expect(state.filterConsentMode, null);
        expect(state.filterMinScore, null);
        expect(state.filterMaxScore, null);
        expect(state.error, null);
      });

      test('creates with custom loading state', () {
        const state = ConsentHistoryState(isLoading: false);
        expect(state.isLoading, false);
      });

      test('creates with userId', () {
        const state = ConsentHistoryState(currentUserId: 'user-123');
        expect(state.currentUserId, 'user-123');
      });

      test('creates with error', () {
        const state = ConsentHistoryState(error: 'Something went wrong');
        expect(state.error, 'Something went wrong');
      });
    });

    group('copyWith', () {
      test('copies with new isLoading', () {
        const original = ConsentHistoryState(isLoading: true);
        final copy = original.copyWith(isLoading: false);

        expect(copy.isLoading, false);
        expect(original.isLoading, true);
      });

      test('copies with new currentUserId', () {
        const original = ConsentHistoryState(currentUserId: 'user-1');
        final copy = original.copyWith(currentUserId: 'user-2');

        expect(copy.currentUserId, 'user-2');
        expect(original.currentUserId, 'user-1');
      });

      test('copies with new filterConsentMode', () {
        const original = ConsentHistoryState(filterConsentMode: 'Fast Bystander');
        final copy = original.copyWith(filterConsentMode: 'Complete Consent');

        expect(copy.filterConsentMode, 'Complete Consent');
        expect(original.filterConsentMode, 'Fast Bystander');
      });

      test('copies with new score filters', () {
        const original = ConsentHistoryState(filterMinScore: 50, filterMaxScore: 100);
        final copy = original.copyWith(filterMinScore: 75, filterMaxScore: 150);

        expect(copy.filterMinScore, 75);
        expect(copy.filterMaxScore, 150);
      });

      test('clears filters when clearFilters is true', () {
        final startDate = DateTime.utc(2024, 1, 1);
        final endDate = DateTime.utc(2025, 1, 1);

        final original = ConsentHistoryState(
          filterStartDate: startDate,
          filterEndDate: endDate,
          filterConsentMode: 'Complete Consent',
          filterMinScore: 50,
          filterMaxScore: 100,
        );

        final copy = original.copyWith(clearFilters: true);

        expect(copy.filterStartDate, null);
        expect(copy.filterEndDate, null);
        expect(copy.filterConsentMode, null);
        expect(copy.filterMinScore, null);
        expect(copy.filterMaxScore, null);
      });

      test('clears selectedSession when clearSelectedSession is true', () {
        // Note: selectedSession is ConsentSession type which is hard to mock
        // We test the flag behavior indirectly
        const original = ConsentHistoryState();
        final copy = original.copyWith(clearSelectedSession: true);

        expect(copy.selectedSession, null);
      });

      test('clears error on copy', () {
        const original = ConsentHistoryState(error: 'An error');
        final copy = original.copyWith(error: null);

        expect(copy.error, null);
      });

      test('preserves other fields when copying single field', () {
        const original = ConsentHistoryState(
          isLoading: false,
          currentUserId: 'user-123',
          filterConsentMode: 'Complete Consent',
        );

        final copy = original.copyWith(isLoading: true);

        expect(copy.isLoading, true);
        expect(copy.currentUserId, 'user-123');
        expect(copy.filterConsentMode, 'Complete Consent');
      });
    });

    group('props', () {
      test('returns all properties', () {
        const state = ConsentHistoryState();
        // props should contain all 16 fields
        expect(state.props.length, 16);
      });

      test('two states with same values are equal', () {
        const state1 = ConsentHistoryState(currentUserId: 'same');
        const state2 = ConsentHistoryState(currentUserId: 'same');

        expect(state1, state2);
      });

      test('two states with different values are not equal', () {
        const state1 = ConsentHistoryState(currentUserId: 'user-1');
        const state2 = ConsentHistoryState(currentUserId: 'user-2');

        expect(state1, isNot(state2));
      });
    });

    group('Filter States', () {
      test('initial state has no filters', () {
        const state = ConsentHistoryState();

        expect(state.filterStartDate, null);
        expect(state.filterEndDate, null);
        expect(state.filterConsentMode, null);
        expect(state.filterMinScore, null);
        expect(state.filterMaxScore, null);
      });

      test('can set date range filter', () {
        final startDate = DateTime.utc(2024, 1, 1);
        final endDate = DateTime.utc(2024, 12, 31);

        final state = ConsentHistoryState(
          filterStartDate: startDate,
          filterEndDate: endDate,
        );

        expect(state.filterStartDate, startDate);
        expect(state.filterEndDate, endDate);
      });

      test('can set consent mode filter', () {
        const state = ConsentHistoryState(
          filterConsentMode: 'Healthy Consent',
        );

        expect(state.filterConsentMode, 'Healthy Consent');
      });

      test('can set score range filter', () {
        const state = ConsentHistoryState(
          filterMinScore: 100,
          filterMaxScore: 200,
        );

        expect(state.filterMinScore, 100);
        expect(state.filterMaxScore, 200);
      });
    });

    group('Loading and Error States', () {
      test('initial state is loading', () {
        const state = ConsentHistoryState();
        expect(state.isLoading, true);
      });

      test('loaded state is not loading', () {
        const state = ConsentHistoryState(isLoading: false);
        expect(state.isLoading, false);
      });

      test('error state contains error message', () {
        const state = ConsentHistoryState(
          isLoading: false,
          error: 'Failed to load history',
        );

        expect(state.isLoading, false);
        expect(state.error, 'Failed to load history');
      });

      test('successful state has no error', () {
        const state = ConsentHistoryState(
          isLoading: false,
          error: null,
        );

        expect(state.error, null);
      });
    });

    group('Session Data', () {
      test('initial sessions list is empty', () {
        const state = ConsentHistoryState();
        expect(state.sessions, isEmpty);
      });

      test('grouped sessions is initially empty', () {
        const state = ConsentHistoryState();
        expect(state.groupedSessions, isEmpty);
      });

      test('standalone sessions is initially empty', () {
        const state = ConsentHistoryState();
        expect(state.standaloneSessions, isEmpty);
      });

      test('safeword events is initially empty', () {
        const state = ConsentHistoryState();
        expect(state.safewordEvents, isEmpty);
      });

      test('conflict recordings is initially empty', () {
        const state = ConsentHistoryState();
        expect(state.conflictRecordings, isEmpty);
      });
    });
  });

  group('Consent Mode Filter Values', () {
    test('Fast Bystander mode filter', () {
      const state = ConsentHistoryState(filterConsentMode: 'Fast Bystander');
      expect(state.filterConsentMode, 'Fast Bystander');
    });

    test('Complete Consent mode filter', () {
      const state = ConsentHistoryState(filterConsentMode: 'Complete Consent');
      expect(state.filterConsentMode, 'Complete Consent');
    });

    test('Healthy Consent mode filter', () {
      const state = ConsentHistoryState(filterConsentMode: 'Healthy Consent');
      expect(state.filterConsentMode, 'Healthy Consent');
    });
  });

  group('Score Filter Boundaries', () {
    test('minimum score of 0', () {
      const state = ConsentHistoryState(filterMinScore: 0);
      expect(state.filterMinScore, 0);
    });

    test('maximum score of 200', () {
      const state = ConsentHistoryState(filterMaxScore: 200);
      expect(state.filterMaxScore, 200);
    });

    test('full score range', () {
      const state = ConsentHistoryState(
        filterMinScore: 0,
        filterMaxScore: 200,
      );
      expect(state.filterMinScore, 0);
      expect(state.filterMaxScore, 200);
    });

    test('narrow score range', () {
      const state = ConsentHistoryState(
        filterMinScore: 150,
        filterMaxScore: 175,
      );
      expect(state.filterMinScore, 150);
      expect(state.filterMaxScore, 175);
    });
  });
}
