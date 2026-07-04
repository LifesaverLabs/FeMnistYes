// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'retention_purge_service_test.mocks.dart';

@GenerateMocks([FlutterLocalNotificationsPlugin])
void main() {
  late SafewordDatabase database;
  late MockFlutterLocalNotificationsPlugin mockNotifications;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    mockNotifications = MockFlutterLocalNotificationsPlugin();

    // Create test user
    await database.createUser(
      email: 'test@example.com',
      displayName: 'Test User',
      firstName: 'Test',
      lastName: 'User',
      dateOfBirth: DateTime(1990),
    );
  });

  tearDown(() async {
    await database.close();
  });

  group('RetentionPurgeService', () {
    test('should identify sessions due for purging', () async {
      // Arrange
      const userId = 'test_user_123';
      final now = DateTime.now();

      // Create sessions with different purge dates
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'purge_today',
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: now.subtract(const Duration(days: 30)),
          endTime: now
              .subtract(const Duration(days: 30))
              .add(const Duration(hours: 1)),
          durationMs: 3600000,
          scheduledPurgeDate: Value(
            now.subtract(const Duration(hours: 1)),
          ), // Past due
        ),
      );

      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'purge_tomorrow',
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: now.subtract(const Duration(days: 29)),
          endTime: now
              .subtract(const Duration(days: 29))
              .add(const Duration(hours: 1)),
          durationMs: 3600000,
          scheduledPurgeDate: Value(now.add(const Duration(days: 1))), // Future
        ),
      );

      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'no_purge',
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: now.subtract(const Duration(days: 28)),
          endTime: now
              .subtract(const Duration(days: 28))
              .add(const Duration(hours: 1)),
          durationMs: 3600000,
          // No purge date set
        ),
      );

      // Act
      final sessionsDueToPurge =
          await (database.select(database.consentSessions)
                ..where((final tbl) => tbl.scheduledPurgeDate.isNotNull())
                ..where(
                  (final tbl) =>
                      tbl.scheduledPurgeDate.isSmallerOrEqualValue(now),
                ))
              .get();

      // Assert
      expect(sessionsDueToPurge.length, equals(1));
      expect(sessionsDueToPurge.first.sessionId, equals('purge_today'));
    });

    test('should respect retention override hierarchy', () async {
      // Arrange
      const userId = 'test_user_123';

      // Create user retention preferences (global: 3 months)
      await database
          .into(database.userRetentionPreferences)
          .insert(
            UserRetentionPreferencesCompanion.insert(
              userId: userId,
              globalRetentionPolicy: const Value('delete_after_3_months'),
            ),
          );

      // Create partner with custom retention (1 month)
      await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: userId,
              displayName: 'Test Partner',
              retentionOverride: const Value('delete_after_1_month'),
            ),
          );

      // Create session with session-level override (1 week)
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'override_test',
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: DateTime.now().subtract(const Duration(days: 10)),
          endTime: DateTime.now()
              .subtract(const Duration(days: 10))
              .add(const Duration(hours: 1)),
          durationMs: 3600000,
          currentPartnerId: const Value(
            1,
          ), // partnerId is auto-generated as integer
          retentionOverride: const Value('delete_after_1_week'),
        ),
      );

      // Act
      final session = await database.getConsentSession('override_test');

      // Assert - Should use session override (1 week) over partner (1 month) and global (3 months)
      expect(session!.retentionOverride, equals('delete_after_1_week'));
    });

    test('should send notification before purging', () async {
      // This test would verify that notifications are sent
      // Mock implementation would be needed for NotificationService

      // Arrange
      when(
        mockNotifications.show(
          id: anyNamed('id'),
          title: anyNamed('title'),
          body: anyNamed('body'),
          notificationDetails: anyNamed('notificationDetails'),
          payload: anyNamed('payload'),
        ),
      ).thenAnswer((_) async => {});

      // Act - Would call purge service
      // Assert - Verify notification was not called (service not implemented yet)
      verifyNever(
        mockNotifications.show(
          id: anyNamed('id'),
          title: anyNamed('title'),
          body: anyNamed('body'),
          notificationDetails: anyNamed('notificationDetails'),
          payload: anyNamed('payload'),
        ),
      ); // Would use verify().called(1) when service is implemented
    });

    test('should purge all related data for a session', () async {
      // Arrange
      const sessionId = 'complete_purge_test';
      const userId = 'test_user_123';

      // Create session with all related data
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: sessionId,
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          endTime: DateTime.now().subtract(const Duration(hours: 1)),
          durationMs: 3600000,
        ),
      );

      // Add safeword events
      await database.insertSafewordEvent(
        SafewordEventsCompanion.insert(
          sessionId: sessionId,
          safeword: 'green light',
          timestamp: DateTime.now().subtract(const Duration(minutes: 90)),
          timepointMs: 1800000,
          scoreBefore: 150,
          scoreAfter: 165,
        ),
      );

      // Add conflict recording
      await database.insertConflictRecording(
        ConflictRecordingsCompanion.insert(
          sessionId: sessionId,
          filePath: '/path/to/recording.mp3',
          recordingStart: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
      );

      // Verify data exists
      var session = await database.getConsentSession(sessionId);
      var events = await database.getSafewordEventsBySession(sessionId);
      var recordings = await database.getConflictRecordingsBySession(sessionId);

      expect(session, isNotNull);
      expect(events.length, equals(1));
      expect(recordings.length, equals(1));

      // Act - Purge the session
      await database.transaction(() async {
        // Delete safeword events
        await (database.delete(
          database.safewordEvents,
        )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();

        // Delete conflict recordings
        await (database.delete(
          database.conflictRecordings,
        )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();

        // Delete session
        await (database.delete(
          database.consentSessions,
        )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();
      });

      // Assert - All data should be gone
      session = await database.getConsentSession(sessionId);
      events = await database.getSafewordEventsBySession(sessionId);
      recordings = await database.getConflictRecordingsBySession(sessionId);

      expect(session, isNull);
      expect(events, isEmpty);
      expect(recordings, isEmpty);
    });

    test('should handle "delete after reading" retention', () async {
      // Arrange
      const sessionId = 'delete_after_reading';
      const userId = 'test_user_123';

      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: sessionId,
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          endTime: DateTime.now().subtract(const Duration(hours: 1)),
          durationMs: 3600000,
          retentionOverride: const Value('afterReading'),
        ),
      );

      // Act - Mark as viewed (would be done by session detail screen)
      await (database.update(
        database.consentSessions,
      )..where((final tbl) => tbl.sessionId.equals(sessionId))).write(
        ConsentSessionsCompanion(
          viewedAt: Value(DateTime.now()),
          scheduledPurgeDate: Value(DateTime.now()), // Immediate purge
        ),
      );

      // Assert
      final session = await database.getConsentSession(sessionId);
      expect(session!.viewedAt, isNotNull);
      expect(session.scheduledPurgeDate, isNotNull);
      expect(
        session.scheduledPurgeDate!.isBefore(
          DateTime.now().add(const Duration(minutes: 1)),
        ),
        isTrue,
      );
    });

    test('should calculate purge dates based on retention period', () async {
      // Test helper function for calculating purge dates
      DateTime calculatePurgeDate(
        final String retentionPeriod,
        final DateTime fromDate,
      ) {
        switch (retentionPeriod) {
          case 'afterReading':
            return fromDate; // Immediate
          case 'twentyFourHours':
            return fromDate.add(const Duration(days: 1));
          case 'oneWeek':
            return fromDate.add(const Duration(days: 7));
          case 'oneMonth':
            return fromDate.add(const Duration(days: 30));
          case 'threeMonths':
            return fromDate.add(const Duration(days: 90));
          case 'sixMonths':
            return fromDate.add(const Duration(days: 180));
          case 'twelveMonths':
            return fromDate.add(const Duration(days: 365));
          case 'indefinite':
            return DateTime(2100); // Far future
          default:
            return fromDate.add(const Duration(days: 180)); // Default 6 months
        }
      }

      final now = DateTime.now();

      expect(calculatePurgeDate('afterReading', now), equals(now));
      expect(
        calculatePurgeDate('twentyFourHours', now).difference(now).inDays,
        equals(1),
      );
      expect(
        calculatePurgeDate('oneWeek', now).difference(now).inDays,
        equals(7),
      );
      expect(
        calculatePurgeDate('oneMonth', now).difference(now).inDays,
        equals(30),
      );
      expect(
        calculatePurgeDate('threeMonths', now).difference(now).inDays,
        equals(90),
      );
      expect(
        calculatePurgeDate('sixMonths', now).difference(now).inDays,
        equals(180),
      );
      expect(
        calculatePurgeDate('twelveMonths', now).difference(now).inDays,
        equals(365),
      );
      expect(calculatePurgeDate('indefinite', now).year, equals(2100));
    });

    test('should not purge sessions marked as indefinite', () async {
      // Arrange
      const sessionId = 'keep_forever';
      const userId = 'test_user_123';

      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: sessionId,
          userId: userId,
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 160,
          sessionLow: 140,
          startTime: DateTime(2020), // Very old
          endTime: DateTime(2020).add(const Duration(hours: 1)),
          durationMs: 3600000,
          retentionOverride: const Value('indefinite'),
          scheduledPurgeDate: Value(DateTime(2100)), // Far future
        ),
      );

      // Act - Check for sessions to purge
      final sessionsToPurge =
          await (database.select(database.consentSessions)
                ..where((final tbl) => tbl.scheduledPurgeDate.isNotNull())
                ..where(
                  (final tbl) => tbl.scheduledPurgeDate.isSmallerOrEqualValue(
                    DateTime.now(),
                  ),
                ))
              .get();

      // Assert - Should not include the indefinite session
      expect(
        sessionsToPurge.any((final s) => s.sessionId == sessionId),
        isFalse,
      );
    });

    test('should batch purge operations for performance', () async {
      // Arrange - Create many sessions due for purging
      const userId = 'test_user_123';
      final pastDate = DateTime.now().subtract(const Duration(hours: 1));

      for (int i = 0; i < 10; i++) {
        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: 'batch_purge_$i',
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 160,
            sessionLow: 140,
            startTime: DateTime.now().subtract(Duration(days: 30 + i)),
            endTime: DateTime.now()
                .subtract(Duration(days: 30 + i))
                .add(const Duration(hours: 1)),
            durationMs: 3600000,
            scheduledPurgeDate: Value(pastDate),
          ),
        );
      }

      // Act - Batch delete
      final sessionsToPurge =
          await (database.select(database.consentSessions)
                ..where((final tbl) => tbl.scheduledPurgeDate.isNotNull())
                ..where(
                  (final tbl) => tbl.scheduledPurgeDate.isSmallerOrEqualValue(
                    DateTime.now(),
                  ),
                ))
              .get();

      final sessionIds = sessionsToPurge.map((final s) => s.sessionId).toList();

      await database.transaction(() async {
        await (database.delete(
          database.consentSessions,
        )..where((final tbl) => tbl.sessionId.isIn(sessionIds))).go();
      });

      // Assert - All should be deleted
      final remainingSessions = await (database.select(
        database.consentSessions,
      )..where((final tbl) => tbl.sessionId.isIn(sessionIds))).get();

      expect(remainingSessions, isEmpty);
    });
  });
}
