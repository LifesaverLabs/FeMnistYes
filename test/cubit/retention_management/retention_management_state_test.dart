// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/retention_management/retention_management_state.dart';

void main() {
  group('RetentionPeriod', () {
    group('Enum Values', () {
      test('has 8 retention periods', () {
        expect(RetentionPeriod.values.length, 8);
      });

      test('afterReading value is delete_after_reading', () {
        expect(RetentionPeriod.afterReading.value, 'delete_after_reading');
      });

      test('twentyFourHours value is delete_after_24_hours', () {
        expect(RetentionPeriod.twentyFourHours.value, 'delete_after_24_hours');
      });

      test('oneWeek value is delete_after_1_week', () {
        expect(RetentionPeriod.oneWeek.value, 'delete_after_1_week');
      });

      test('oneMonth value is delete_after_1_month', () {
        expect(RetentionPeriod.oneMonth.value, 'delete_after_1_month');
      });

      test('threeMonths value is delete_after_3_months', () {
        expect(RetentionPeriod.threeMonths.value, 'delete_after_3_months');
      });

      test('sixMonths value is delete_after_6_months', () {
        expect(RetentionPeriod.sixMonths.value, 'delete_after_6_months');
      });

      test('twelveMonths value is delete_after_12_months', () {
        expect(RetentionPeriod.twelveMonths.value, 'delete_after_12_months');
      });

      test('indefinite value is indefinite_retention', () {
        expect(RetentionPeriod.indefinite.value, 'indefinite_retention');
      });
    });

    group('fromString', () {
      test('parses afterReading', () {
        expect(
          RetentionPeriod.fromString('delete_after_reading'),
          RetentionPeriod.afterReading,
        );
      });

      test('parses twentyFourHours', () {
        expect(
          RetentionPeriod.fromString('delete_after_24_hours'),
          RetentionPeriod.twentyFourHours,
        );
      });

      test('parses oneWeek', () {
        expect(
          RetentionPeriod.fromString('delete_after_1_week'),
          RetentionPeriod.oneWeek,
        );
      });

      test('parses oneMonth', () {
        expect(
          RetentionPeriod.fromString('delete_after_1_month'),
          RetentionPeriod.oneMonth,
        );
      });

      test('parses threeMonths', () {
        expect(
          RetentionPeriod.fromString('delete_after_3_months'),
          RetentionPeriod.threeMonths,
        );
      });

      test('parses sixMonths', () {
        expect(
          RetentionPeriod.fromString('delete_after_6_months'),
          RetentionPeriod.sixMonths,
        );
      });

      test('parses twelveMonths', () {
        expect(
          RetentionPeriod.fromString('delete_after_12_months'),
          RetentionPeriod.twelveMonths,
        );
      });

      test('parses indefinite', () {
        expect(
          RetentionPeriod.fromString('indefinite_retention'),
          RetentionPeriod.indefinite,
        );
      });

      test('returns sixMonths for unknown value', () {
        expect(
          RetentionPeriod.fromString('unknown_value'),
          RetentionPeriod.sixMonths,
        );
      });

      test('returns sixMonths for empty string', () {
        expect(
          RetentionPeriod.fromString(''),
          RetentionPeriod.sixMonths,
        );
      });
    });

    group('Index Order', () {
      test('afterReading is first', () {
        expect(RetentionPeriod.afterReading.index, 0);
      });

      test('indefinite is last', () {
        expect(RetentionPeriod.indefinite.index, 7);
      });

      test('periods are in ascending duration order', () {
        expect(
          RetentionPeriod.afterReading.index <
              RetentionPeriod.twentyFourHours.index,
          true,
        );
        expect(
          RetentionPeriod.twentyFourHours.index < RetentionPeriod.oneWeek.index,
          true,
        );
        expect(
          RetentionPeriod.oneWeek.index < RetentionPeriod.oneMonth.index,
          true,
        );
        expect(
          RetentionPeriod.oneMonth.index < RetentionPeriod.threeMonths.index,
          true,
        );
        expect(
          RetentionPeriod.threeMonths.index < RetentionPeriod.sixMonths.index,
          true,
        );
        expect(
          RetentionPeriod.sixMonths.index < RetentionPeriod.twelveMonths.index,
          true,
        );
        expect(
          RetentionPeriod.twelveMonths.index < RetentionPeriod.indefinite.index,
          true,
        );
      });
    });
  });

  group('DataTypeRetention', () {
    group('Enum Values', () {
      test('has 9 retention options', () {
        expect(DataTypeRetention.values.length, 9);
      });

      test('sameAsGlobal value is same_as_global', () {
        expect(DataTypeRetention.sameAsGlobal.value, 'same_as_global');
      });

      test('afterReading value matches RetentionPeriod', () {
        expect(DataTypeRetention.afterReading.value, 'delete_after_reading');
      });

      test('all values contain expected prefix or suffix', () {
        for (final value in DataTypeRetention.values) {
          expect(
            value.value.contains('delete_after') ||
                value.value.contains('same_as') ||
                value.value.contains('indefinite'),
            true,
            reason: '${value.value} should have expected format',
          );
        }
      });
    });

    group('fromString', () {
      test('parses sameAsGlobal', () {
        expect(
          DataTypeRetention.fromString('same_as_global'),
          DataTypeRetention.sameAsGlobal,
        );
      });

      test('parses afterReading', () {
        expect(
          DataTypeRetention.fromString('delete_after_reading'),
          DataTypeRetention.afterReading,
        );
      });

      test('returns sameAsGlobal for unknown value', () {
        expect(
          DataTypeRetention.fromString('unknown'),
          DataTypeRetention.sameAsGlobal,
        );
      });

      test('returns sameAsGlobal for empty string', () {
        expect(
          DataTypeRetention.fromString(''),
          DataTypeRetention.sameAsGlobal,
        );
      });
    });
  });

  group('DataType', () {
    test('has 5 data types', () {
      expect(DataType.values.length, 5);
    });

    test('contains sessionMetadata', () {
      expect(DataType.values.contains(DataType.sessionMetadata), true);
    });

    test('contains safewordEvents', () {
      expect(DataType.values.contains(DataType.safewordEvents), true);
    });

    test('contains audioRecordings', () {
      expect(DataType.values.contains(DataType.audioRecordings), true);
    });

    test('contains followupData', () {
      expect(DataType.values.contains(DataType.followupData), true);
    });

    test('contains analyticsData', () {
      expect(DataType.values.contains(DataType.analyticsData), true);
    });
  });

  group('RetentionSuggestion', () {
    test('creates with required fields', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'Based on your usage patterns',
        confidenceScore: 0.85,
      );

      expect(suggestion.period, RetentionPeriod.sixMonths);
      expect(suggestion.reason, 'Based on your usage patterns');
      expect(suggestion.confidenceScore, 0.85);
    });

    test('title defaults to reason', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.threeMonths,
        reason: 'Default reason',
        confidenceScore: 0.7,
      );

      expect(suggestion.title, 'Default reason');
    });

    test('title can be custom', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.threeMonths,
        reason: 'Default reason',
        confidenceScore: 0.7,
        title: 'Custom Title',
      );

      expect(suggestion.title, 'Custom Title');
    });

    test('description shows confidence percentage', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'Test',
        confidenceScore: 0.85,
      );

      expect(suggestion.description, 'Confidence: 85%');
    });

    test('description can be custom', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'Test',
        confidenceScore: 0.85,
        description: 'Custom description',
      );

      expect(suggestion.description, 'Custom description');
    });

    test('recommendedPeriod defaults to period', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.oneMonth,
        reason: 'Test',
        confidenceScore: 0.9,
      );

      expect(suggestion.recommendedPeriod, RetentionPeriod.oneMonth);
    });

    test('recommendedPeriod can be different from period', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.oneMonth,
        reason: 'Test',
        confidenceScore: 0.9,
        recommendedPeriod: RetentionPeriod.threeMonths,
      );

      expect(suggestion.period, RetentionPeriod.oneMonth);
      expect(suggestion.recommendedPeriod, RetentionPeriod.threeMonths);
    });

    test('confidenceScore can be 0', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'Low confidence',
        confidenceScore: 0.0,
      );

      expect(suggestion.confidenceScore, 0.0);
      expect(suggestion.description, 'Confidence: 0%');
    });

    test('confidenceScore can be 1', () {
      final suggestion = RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'High confidence',
        confidenceScore: 1.0,
      );

      expect(suggestion.confidenceScore, 1.0);
      expect(suggestion.description, 'Confidence: 100%');
    });
  });

  group('RetentionManagementState', () {
    group('Construction', () {
      test('creates with default values', () {
        const state = RetentionManagementState();

        expect(state.isLoading, false);
        expect(state.currentUserId, null);
        expect(state.globalRetentionPolicy, RetentionPeriod.sixMonths);
        expect(state.sessionMetadataRetention, DataTypeRetention.sameAsGlobal);
        expect(state.safewordEventsRetention, DataTypeRetention.sameAsGlobal);
        expect(state.audioRecordingsRetention, DataTypeRetention.oneMonth);
        expect(state.followupDataRetention, DataTypeRetention.sameAsGlobal);
        expect(state.analyticsDataRetention, DataTypeRetention.twelveMonths);
        expect(state.acknowledgedWarnings, isEmpty);
        expect(state.privacyWarnings, isEmpty);
        expect(state.partnerOverrides, isEmpty);
        expect(state.sessionOverrides, isEmpty);
        expect(state.lastUpdated, null);
        expect(state.error, null);
        expect(state.smartRecommendations, isEmpty);
      });

      test('globalRetention getter returns globalRetentionPolicy', () {
        const state = RetentionManagementState(
          globalRetentionPolicy: RetentionPeriod.threeMonths,
        );

        expect(state.globalRetention, RetentionPeriod.threeMonths);
        expect(state.globalRetention, state.globalRetentionPolicy);
      });

      test('creates with custom loading state', () {
        const state = RetentionManagementState(isLoading: true);
        expect(state.isLoading, true);
      });

      test('creates with userId', () {
        const state = RetentionManagementState(currentUserId: 'user-123');
        expect(state.currentUserId, 'user-123');
      });

      test('creates with custom global retention', () {
        const state = RetentionManagementState(
          globalRetentionPolicy: RetentionPeriod.indefinite,
        );
        expect(state.globalRetentionPolicy, RetentionPeriod.indefinite);
      });

      test('creates with error', () {
        const state = RetentionManagementState(error: 'Failed to load');
        expect(state.error, 'Failed to load');
      });
    });

    group('copyWith', () {
      test('copies with new isLoading', () {
        const original = RetentionManagementState(isLoading: false);
        final copy = original.copyWith(isLoading: true);

        expect(copy.isLoading, true);
        expect(original.isLoading, false);
      });

      test('copies with new globalRetentionPolicy', () {
        const original = RetentionManagementState(
          globalRetentionPolicy: RetentionPeriod.sixMonths,
        );
        final copy = original.copyWith(
          globalRetentionPolicy: RetentionPeriod.oneMonth,
        );

        expect(copy.globalRetentionPolicy, RetentionPeriod.oneMonth);
        expect(original.globalRetentionPolicy, RetentionPeriod.sixMonths);
      });

      test('copies with new data type retentions', () {
        const original = RetentionManagementState();
        final copy = original.copyWith(
          sessionMetadataRetention: DataTypeRetention.oneWeek,
          safewordEventsRetention: DataTypeRetention.oneMonth,
          audioRecordingsRetention: DataTypeRetention.afterReading,
          followupDataRetention: DataTypeRetention.threeMonths,
          analyticsDataRetention: DataTypeRetention.indefinite,
        );

        expect(copy.sessionMetadataRetention, DataTypeRetention.oneWeek);
        expect(copy.safewordEventsRetention, DataTypeRetention.oneMonth);
        expect(copy.audioRecordingsRetention, DataTypeRetention.afterReading);
        expect(copy.followupDataRetention, DataTypeRetention.threeMonths);
        expect(copy.analyticsDataRetention, DataTypeRetention.indefinite);
      });

      test('copies with new partnerOverrides', () {
        const original = RetentionManagementState();
        final copy = original.copyWith(
          partnerOverrides: {'partner-1': RetentionPeriod.oneMonth},
        );

        expect(copy.partnerOverrides.length, 1);
        expect(copy.partnerOverrides['partner-1'], RetentionPeriod.oneMonth);
      });

      test('copies with new sessionOverrides', () {
        const original = RetentionManagementState();
        final copy = original.copyWith(
          sessionOverrides: {'session-1': RetentionPeriod.indefinite},
        );

        expect(copy.sessionOverrides.length, 1);
        expect(copy.sessionOverrides['session-1'], RetentionPeriod.indefinite);
      });

      test('copies with new warnings', () {
        const original = RetentionManagementState();
        final copy = original.copyWith(
          acknowledgedWarnings: ['warning-1'],
          privacyWarnings: ['privacy-1', 'privacy-2'],
        );

        expect(copy.acknowledgedWarnings.length, 1);
        expect(copy.privacyWarnings.length, 2);
      });

      test('copies with lastUpdated', () {
        final now = DateTime.now();
        const original = RetentionManagementState();
        final copy = original.copyWith(lastUpdated: now);

        expect(copy.lastUpdated, now);
      });

      test('error is cleared if not provided', () {
        const original = RetentionManagementState(error: 'Some error');
        final copy = original.copyWith(isLoading: false);

        // Note: Based on copyWith implementation, error is set to null when not provided
        expect(copy.error, null);
      });

      test('preserves other fields when copying single field', () {
        const original = RetentionManagementState(
          isLoading: false,
          currentUserId: 'user-123',
          globalRetentionPolicy: RetentionPeriod.threeMonths,
        );

        final copy = original.copyWith(isLoading: true);

        expect(copy.isLoading, true);
        expect(copy.currentUserId, 'user-123');
        expect(copy.globalRetentionPolicy, RetentionPeriod.threeMonths);
      });
    });

    group('props', () {
      test('returns all 15 properties', () {
        const state = RetentionManagementState();
        expect(state.props.length, 15);
      });

      test('two states with same values are equal', () {
        const state1 = RetentionManagementState(currentUserId: 'same');
        const state2 = RetentionManagementState(currentUserId: 'same');

        expect(state1, state2);
      });

      test('two states with different values are not equal', () {
        const state1 = RetentionManagementState(currentUserId: 'user-1');
        const state2 = RetentionManagementState(currentUserId: 'user-2');

        expect(state1, isNot(state2));
      });

      test('states with different global policies are not equal', () {
        const state1 = RetentionManagementState(
          globalRetentionPolicy: RetentionPeriod.oneMonth,
        );
        const state2 = RetentionManagementState(
          globalRetentionPolicy: RetentionPeriod.sixMonths,
        );

        expect(state1, isNot(state2));
      });
    });

    group('Default Retention Policies', () {
      test('audio recordings default to one month', () {
        const state = RetentionManagementState();
        expect(state.audioRecordingsRetention, DataTypeRetention.oneMonth);
      });

      test('analytics data defaults to twelve months', () {
        const state = RetentionManagementState();
        expect(state.analyticsDataRetention, DataTypeRetention.twelveMonths);
      });

      test('other data types default to same as global', () {
        const state = RetentionManagementState();
        expect(state.sessionMetadataRetention, DataTypeRetention.sameAsGlobal);
        expect(state.safewordEventsRetention, DataTypeRetention.sameAsGlobal);
        expect(state.followupDataRetention, DataTypeRetention.sameAsGlobal);
      });

      test('global policy defaults to six months', () {
        const state = RetentionManagementState();
        expect(state.globalRetentionPolicy, RetentionPeriod.sixMonths);
      });
    });

    group('Smart Recommendations', () {
      test('smart recommendations is empty by default', () {
        const state = RetentionManagementState();
        expect(state.smartRecommendations, isEmpty);
      });

      test('can set smart recommendations', () {
        final recommendations = [
          RetentionSuggestion(
            period: RetentionPeriod.threeMonths,
            reason: 'Based on your patterns',
            confidenceScore: 0.9,
          ),
        ];

        final state = RetentionManagementState(
          smartRecommendations: recommendations,
        );

        expect(state.smartRecommendations.length, 1);
        expect(state.smartRecommendations.first.confidenceScore, 0.9);
      });

      test('copyWith updates smart recommendations', () {
        const original = RetentionManagementState();
        final copy = original.copyWith(
          smartRecommendations: [
            RetentionSuggestion(
              period: RetentionPeriod.oneMonth,
              reason: 'New recommendation',
              confidenceScore: 0.75,
            ),
          ],
        );

        expect(copy.smartRecommendations.length, 1);
        expect(original.smartRecommendations, isEmpty);
      });
    });
  });

  group('Retention Period Duration Mapping', () {
    test('can map periods to approximate days', () {
      const periodToDays = {
        RetentionPeriod.afterReading: 0,
        RetentionPeriod.twentyFourHours: 1,
        RetentionPeriod.oneWeek: 7,
        RetentionPeriod.oneMonth: 30,
        RetentionPeriod.threeMonths: 90,
        RetentionPeriod.sixMonths: 180,
        RetentionPeriod.twelveMonths: 365,
        RetentionPeriod.indefinite: -1, // Special case
      };

      expect(periodToDays.length, RetentionPeriod.values.length);
    });
  });
}
