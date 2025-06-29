// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'retention_management_cubit_test.mocks.dart';

@GenerateMocks([SteadyYesDatabase])
void main() {
  late RetentionManagementCubit cubit;
  late MockSteadyYesDatabase mockDatabase;

  setUp(() {
    mockDatabase = MockSteadyYesDatabase();
    cubit = RetentionManagementCubit(database: mockDatabase);
  });

  tearDown(() {
    cubit.close();
  });

  group('RetentionManagementCubit', () {
    group('loadRetentionPreferences', () {
      test('should load user retention preferences from database', () async {
        // Arrange
        const userId = 'test_user_123';
        final preferences = UserRetentionPreference(
          userId: userId,
          globalRetentionPolicy: 'delete_after_3_months',
          sessionMetadataRetention: 'same_as_global',
          safewordEventsRetention: 'same_as_global',
          audioRecordingsRetention: 'delete_after_1_week',
          followupDataRetention: 'same_as_global',
          analyticsDataRetention: 'delete_after_12_months',
          privacyAcknowledgments:
              '["privacy_warning_1", "extended_retention_warning"]',
          lastUpdated: DateTime.now(),
        );

        // Mock the select statement for userRetentionPreferences
        final mockSelectStatement = _MockSelectStatement(preferences);
        when(
          mockDatabase.select(mockDatabase.userRetentionPreferences),
        ).thenReturn(
          mockSelectStatement
              as SimpleSelectStatement<
                $UserRetentionPreferencesTable,
                UserRetentionPreference
              >,
        );

        // Mock the select statement for partnerRelationships
        final mockPartnerSelect =
            _MockMultiSelectStatement<PartnerRelationship>([]);
        when(mockDatabase.select(mockDatabase.partnerRelationships)).thenReturn(
          mockPartnerSelect
              as SimpleSelectStatement<
                $PartnerRelationshipsTable,
                PartnerRelationship
              >,
        );

        // Act
        await cubit.loadRetentionPreferences(userId);

        // Assert
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.currentUserId, equals(userId));
        expect(
          cubit.state.globalRetentionPolicy,
          equals(RetentionPeriod.threeMonths),
        );
      });

      test('should create default preferences if none exist', () async {
        // Arrange
        const userId = 'new_user_123';

        // Mock the select statement to return null (no existing preferences)
        final mockSelectStatement =
            _MockSelectStatement<UserRetentionPreference>(null);
        when(
          mockDatabase.select(mockDatabase.userRetentionPreferences),
        ).thenReturn(
          mockSelectStatement
              as SimpleSelectStatement<
                $UserRetentionPreferencesTable,
                UserRetentionPreference
              >,
        );

        // Mock the insert operation
        when(
          mockDatabase.into(mockDatabase.userRetentionPreferences),
        ).thenReturn(
          _MockInsertStatement<UserRetentionPreference>()
              as InsertStatement<
                $UserRetentionPreferencesTable,
                UserRetentionPreference
              >,
        );

        // Mock the select statement for partnerRelationships
        final mockPartnerSelect =
            _MockMultiSelectStatement<PartnerRelationship>([]);
        when(mockDatabase.select(mockDatabase.partnerRelationships)).thenReturn(
          mockPartnerSelect
              as SimpleSelectStatement<
                $PartnerRelationshipsTable,
                PartnerRelationship
              >,
        );

        // Act
        await cubit.loadRetentionPreferences(userId);

        // Assert
        expect(
          cubit.state.globalRetentionPolicy,
          equals(RetentionPeriod.sixMonths),
        );
        expect(
          cubit.state.sessionMetadataRetention,
          equals(DataTypeRetention.sameAsGlobal),
        );
      });
    });

    group('updateGlobalRetentionPolicy', () {
      test(
        'should update global retention policy and recalculate purge dates',
        () async {
          // Arrange
          const userId = 'test_user_123';
          cubit.emit(cubit.state.copyWith(currentUserId: userId));

          when(
            mockDatabase.update(mockDatabase.userRetentionPreferences),
          ).thenReturn(_MockUpdateStatement());
          when(
            mockDatabase.getConsentSessionsByUserId(any),
          ).thenAnswer((_) async => []);

          // Act
          await cubit.updateGlobalRetentionPolicy(RetentionPeriod.oneMonth);

          // Assert
          expect(
            cubit.state.globalRetentionPolicy,
            equals(RetentionPeriod.oneMonth),
          );
        },
      );

      test('should show privacy warning for very short retention', () async {
        // Act
        await cubit.updateGlobalRetentionPolicy(
          RetentionPeriod.twentyFourHours,
        );

        // Assert
        expect(cubit.state.privacyWarnings.isNotEmpty, isTrue);
        expect(
          cubit.state.privacyWarnings.any((final w) => w.contains('24 hours')),
          isTrue,
        );
      });

      test('should show privacy warning for indefinite retention', () async {
        // Act
        await cubit.updateGlobalRetentionPolicy(RetentionPeriod.indefinite);

        // Assert
        expect(cubit.state.privacyWarnings.isNotEmpty, isTrue);
        expect(
          cubit.state.privacyWarnings.any(
            (final w) => w.contains('indefinite'),
          ),
          isTrue,
        );
      });
    });

    group('calculateScheduledPurgeDates', () {
      test('should calculate purge date based on retention period', () {
        // Arrange
        final sessionDate = DateTime.now();

        // Act & Assert
        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.oneWeek),
          equals(sessionDate.add(const Duration(days: 7))),
        );

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.oneMonth),
          equals(sessionDate.add(const Duration(days: 30))),
        );

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.threeMonths),
          equals(sessionDate.add(const Duration(days: 90))),
        );

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.sixMonths),
          equals(sessionDate.add(const Duration(days: 180))),
        );

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.twelveMonths),
          equals(sessionDate.add(const Duration(days: 365))),
        );

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.indefinite),
          isNull,
        );
      });

      test('should handle "delete after reading" special case', () {
        // This would be handled when the session summary is viewed
        final sessionDate = DateTime.now();

        expect(
          cubit.calculatePurgeDate(sessionDate, RetentionPeriod.afterReading),
          equals(sessionDate), // Immediate deletion
        );
      });
    });

    group('retention override hierarchy', () {
      test('should apply session override over partner override', () {
        // Arrange
        const globalPolicy = RetentionPeriod.sixMonths;
        const partnerOverride = RetentionPeriod.threeMonths;
        const sessionOverride = RetentionPeriod.oneMonth;

        // Act
        final effectivePolicy = cubit.getEffectiveRetentionPolicy(
          globalPolicy: globalPolicy,
          partnerOverride: partnerOverride,
          sessionOverride: sessionOverride,
        );

        // Assert
        expect(effectivePolicy, equals(sessionOverride));
      });

      test('should apply partner override when no session override', () {
        // Arrange
        const globalPolicy = RetentionPeriod.sixMonths;
        const partnerOverride = RetentionPeriod.threeMonths;

        // Act
        final effectivePolicy = cubit.getEffectiveRetentionPolicy(
          globalPolicy: globalPolicy,
          partnerOverride: partnerOverride,
        );

        // Assert
        expect(effectivePolicy, equals(partnerOverride));
      });

      test('should use global policy when no overrides', () {
        // Arrange
        const globalPolicy = RetentionPeriod.sixMonths;

        // Act
        final effectivePolicy = cubit.getEffectiveRetentionPolicy(
          globalPolicy: globalPolicy,
        );

        // Assert
        expect(effectivePolicy, equals(globalPolicy));
      });
    });

    group('data type retention', () {
      test(
        'should handle different retention for different data types',
        () async {
          // Arrange
          await cubit.updateDataTypeRetention(
            DataType.audioRecordings,
            DataTypeRetention.oneWeek,
          );

          // Assert
          expect(
            cubit.state.audioRecordingsRetention,
            equals(DataTypeRetention.oneWeek),
          );
          expect(
            cubit.state.sessionMetadataRetention,
            equals(DataTypeRetention.sameAsGlobal),
          );
        },
      );

      test('should resolve "same as global" to actual retention period', () {
        // Arrange
        cubit.emit(
          cubit.state.copyWith(
            globalRetentionPolicy: RetentionPeriod.threeMonths,
            sessionMetadataRetention: DataTypeRetention.sameAsGlobal,
          ),
        );

        // Act
        final resolvedPeriod = cubit.resolveDataTypeRetention(
          DataTypeRetention.sameAsGlobal,
        );

        // Assert
        expect(resolvedPeriod, equals(RetentionPeriod.threeMonths));
      });
    });

    group('privacy acknowledgments', () {
      test('should track acknowledged warnings', () async {
        // Arrange
        const warnings = [
          'short_retention_warning',
          'indefinite_retention_warning',
        ];

        // Act
        await cubit.acknowledgePrivacyWarnings(warnings);

        // Assert
        expect(cubit.state.acknowledgedWarnings, containsAll(warnings));
      });

      test('should require acknowledgment for risky retention periods', () {
        // Act
        final requiresAck24h = cubit.requiresPrivacyAcknowledgment(
          RetentionPeriod.twentyFourHours,
        );
        final requiresAckIndefinite = cubit.requiresPrivacyAcknowledgment(
          RetentionPeriod.indefinite,
        );
        final requiresAck3Months = cubit.requiresPrivacyAcknowledgment(
          RetentionPeriod.threeMonths,
        );

        // Assert
        expect(requiresAck24h, isTrue);
        expect(requiresAckIndefinite, isTrue);
        expect(requiresAck3Months, isFalse);
      });
    });

    group('retention impact analysis', () {
      test('should calculate available insights based on retention', () {
        // Act
        final insights24h = cubit.getAvailableInsights(
          RetentionPeriod.twentyFourHours,
        );
        final insights1Week = cubit.getAvailableInsights(
          RetentionPeriod.oneWeek,
        );
        final insights3Months = cubit.getAvailableInsights(
          RetentionPeriod.threeMonths,
        );
        final insights12Months = cubit.getAvailableInsights(
          RetentionPeriod.twelveMonths,
        );

        // Assert
        expect(insights24h, contains('Basic session review'));
        expect(insights24h, isNot(contains('Weekly patterns')));

        expect(insights1Week, contains('Weekly patterns'));
        expect(insights1Week, isNot(contains('Monthly trends')));

        expect(insights3Months, contains('Monthly trends'));
        expect(insights3Months, contains('Relationship patterns'));

        expect(insights12Months, contains('Annual analysis'));
        expect(insights12Months, contains('Long-term growth tracking'));
      });
    });

    group('smart retention suggestions', () {
      test('should suggest longer retention for improving patterns', () async {
        // Arrange - simulate improving consent scores
        final sessions = [
          _createMockSession(score: 120, daysAgo: 30),
          _createMockSession(score: 140, daysAgo: 20),
          _createMockSession(score: 160, daysAgo: 10),
          _createMockSession(score: 180, daysAgo: 1),
        ];

        // Act
        final suggestion = cubit.suggestRetentionPeriod(sessions);

        // Assert
        expect(
          suggestion.period.index,
          greaterThanOrEqualTo(RetentionPeriod.threeMonths.index),
        );
        expect(suggestion.reason, contains('improvement'));
      });

      test('should warn about short retention limiting insights', () async {
        // Act
        final warnings = cubit.getRetentionWarnings(
          RetentionPeriod.twentyFourHours,
        );

        // Assert
        expect(warnings.isNotEmpty, isTrue);
        expect(warnings.any((final w) => w.contains('pattern')), isTrue);
      });
    });
  });
}

// Helper function to create mock sessions
ConsentSession _createMockSession({
  required final int score,
  required final int daysAgo,
}) {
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
    partnerVerificationRequired: false,
  );
}

// Mock classes for database operations
class _MockUpdateStatement extends Fake
    implements
        UpdateStatement<
          $UserRetentionPreferencesTable,
          UserRetentionPreference
        > {
  @override
  Future<int> write(
    final Insertable<UserRetentionPreference> entity, {
    final bool dontExecute = false,
  }) async => 1;
}

class _MockInsertStatement<T extends DataClass> extends Fake
    implements InsertStatement<Table, T> {
  @override
  Future<int> insert(
    final Insertable<T> entity, {
    final InsertMode? mode,
    final UpsertClause<Table, T>? onConflict,
  }) async => 1;
}

class _MockSelectStatement<T extends DataClass> extends Fake
    implements SingleSelectable<T> {
  _MockSelectStatement(this.result);
  final T? result;

  Future<T?> getSingleOrNull() async => result;
}

class _MockMultiSelectStatement<T extends DataClass> extends Fake
    implements MultiSelectable<T> {
  _MockMultiSelectStatement(this.results);
  final List<T> results;

  @override
  Future<List<T>> get() async => results;
}
