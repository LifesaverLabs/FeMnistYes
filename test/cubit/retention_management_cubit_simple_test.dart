// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:drift/native.dart';

void main() {
  late RetentionManagementCubit cubit;
  late SteadyYesDatabase database;

  setUp(() {
    // Use in-memory database for testing
    database = SteadyYesDatabase(NativeDatabase.memory());
    cubit = RetentionManagementCubit(database: database);
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  group('RetentionManagementCubit', () {
    test('initial state should have default values', () {
      expect(cubit.state.isLoading, isFalse);
      expect(
        cubit.state.globalRetentionPolicy,
        equals(RetentionPeriod.sixMonths),
      );
      expect(
        cubit.state.sessionMetadataRetention,
        equals(DataTypeRetention.sameAsGlobal),
      );
      expect(
        cubit.state.audioRecordingsRetention,
        equals(DataTypeRetention.oneMonth),
      );
      expect(
        cubit.state.analyticsDataRetention,
        equals(DataTypeRetention.twelveMonths),
      );
    });

    test('calculatePurgeDate should return correct dates', () {
      final baseDate = DateTime(2025, 1, 1);

      expect(
        cubit.calculatePurgeDate(baseDate, RetentionPeriod.afterReading),
        equals(baseDate),
      );

      expect(
        cubit.calculatePurgeDate(baseDate, RetentionPeriod.twentyFourHours),
        equals(DateTime(2025, 1, 2)),
      );

      expect(
        cubit.calculatePurgeDate(baseDate, RetentionPeriod.oneWeek),
        equals(DateTime(2025, 1, 8)),
      );

      expect(
        cubit.calculatePurgeDate(baseDate, RetentionPeriod.oneMonth),
        equals(DateTime(2025, 1, 31)),
      );

      expect(
        cubit.calculatePurgeDate(baseDate, RetentionPeriod.indefinite),
        isNull,
      );
    });

    test('getEffectiveRetentionPolicy should follow override hierarchy', () {
      // Session override takes precedence
      expect(
        cubit.getEffectiveRetentionPolicy(
          globalPolicy: RetentionPeriod.sixMonths,
          partnerOverride: RetentionPeriod.threeMonths,
          sessionOverride: RetentionPeriod.oneMonth,
        ),
        equals(RetentionPeriod.oneMonth),
      );

      // Partner override when no session override
      expect(
        cubit.getEffectiveRetentionPolicy(
          globalPolicy: RetentionPeriod.sixMonths,
          partnerOverride: RetentionPeriod.threeMonths,
          sessionOverride: null,
        ),
        equals(RetentionPeriod.threeMonths),
      );

      // Global policy when no overrides
      expect(
        cubit.getEffectiveRetentionPolicy(
          globalPolicy: RetentionPeriod.sixMonths,
          partnerOverride: null,
          sessionOverride: null,
        ),
        equals(RetentionPeriod.sixMonths),
      );
    });

    test('requiresPrivacyAcknowledgment should identify risky periods', () {
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.afterReading),
        isTrue,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.twentyFourHours),
        isTrue,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.indefinite),
        isTrue,
      );

      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.oneWeek),
        isFalse,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.oneMonth),
        isFalse,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.threeMonths),
        isFalse,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.sixMonths),
        isFalse,
      );
      expect(
        cubit.requiresPrivacyAcknowledgment(RetentionPeriod.twelveMonths),
        isFalse,
      );
    });

    test(
      'getAvailableInsights should return appropriate insights for retention period',
      () {
        final insights24h = cubit.getAvailableInsights(
          RetentionPeriod.twentyFourHours,
        );
        expect(insights24h, contains('Basic session review'));
        expect(insights24h, isNot(contains('Weekly patterns')));

        final insights1Week = cubit.getAvailableInsights(
          RetentionPeriod.oneWeek,
        );
        expect(insights1Week, contains('Weekly patterns'));
        expect(insights1Week, isNot(contains('Monthly trends')));

        final insights3Months = cubit.getAvailableInsights(
          RetentionPeriod.threeMonths,
        );
        expect(insights3Months, contains('Monthly trends'));
        expect(insights3Months, contains('Relationship patterns'));

        final insights12Months = cubit.getAvailableInsights(
          RetentionPeriod.twelveMonths,
        );
        expect(insights12Months, contains('Annual analysis'));
        expect(insights12Months, contains('Long-term growth tracking'));
      },
    );

    test('getRetentionWarnings should warn about short retention', () {
      final warningsAfterReading = cubit.getRetentionWarnings(
        RetentionPeriod.afterReading,
      );
      expect(warningsAfterReading.isNotEmpty, isTrue);
      expect(
        warningsAfterReading.any((w) => w.contains('immediately')),
        isTrue,
      );

      final warnings24h = cubit.getRetentionWarnings(
        RetentionPeriod.twentyFourHours,
      );
      expect(warnings24h.isNotEmpty, isTrue);
      expect(warnings24h.any((w) => w.contains('24-hour')), isTrue);

      final warnings3Months = cubit.getRetentionWarnings(
        RetentionPeriod.threeMonths,
      );
      expect(warnings3Months.isEmpty, isTrue);
    });

    test('resolveDataTypeRetention should handle same as global', () {
      // Set global policy
      cubit.emit(
        cubit.state.copyWith(
          globalRetentionPolicy: RetentionPeriod.threeMonths,
        ),
      );

      expect(
        cubit.resolveDataTypeRetention(DataTypeRetention.sameAsGlobal),
        equals(RetentionPeriod.threeMonths),
      );

      expect(
        cubit.resolveDataTypeRetention(DataTypeRetention.oneWeek),
        equals(RetentionPeriod.oneWeek),
      );
    });

    test('suggestRetentionPeriod should provide sensible suggestions', () {
      // Empty sessions
      final suggestionEmpty = cubit.suggestRetentionPeriod([]);
      expect(suggestionEmpty.period, equals(RetentionPeriod.sixMonths));
      expect(suggestionEmpty.reason, contains('Default'));

      // Create improving pattern
      final sessions = [
        _createSession(score: 120, daysAgo: 30),
        _createSession(score: 140, daysAgo: 20),
        _createSession(score: 160, daysAgo: 10),
        _createSession(score: 180, daysAgo: 5),
        _createSession(score: 190, daysAgo: 1),
      ];

      final suggestionImproving = cubit.suggestRetentionPeriod(sessions);
      expect(suggestionImproving.reason, contains('improvement'));
      expect(suggestionImproving.confidenceScore, greaterThan(0.5));
    });
  });
}

ConsentSession _createSession({required int score, required int daysAgo}) {
  final date = DateTime.now().subtract(Duration(days: daysAgo));
  return ConsentSession(
    sessionId: 'session_$daysAgo',
    userId: 'test_user',
    consentMode: 'Complete Consent',
    practiceMode: false,
    initialScore: 150,
    sessionFinalScore: score,
    sessionLow: score - 20,
    startTime: date,
    endTime: date.add(const Duration(hours: 1)),
    durationMs: 3600000,
    createdAt: date,
    userRatedFinalScore: score,
    partnerRatedFinalScore: score + 5,
    timeWeightedScore: score.toDouble(),
    currentPartnerId: null,
    partnerVerificationRequired: false,
    locationId: null,
    notes: null,
    partnerVerificationStatus: null,
    partnerSpecificSettings: null,
    condomBreakageCheck: null,
    retentionOverride: null,
    scheduledPurgeDate: null,
    afternoonAfterData: null,
    severityData: null,
  );
}
