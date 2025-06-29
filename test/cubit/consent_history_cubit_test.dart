// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/cubit/consent_history/consent_history_cubit.dart';
import 'package:steadyyes/database/drift_database.dart';

void main() {
  late ConsentHistoryCubit cubit;
  late SteadyYesDatabase database;

  setUp(() async {
    database = SteadyYesDatabase(NativeDatabase.memory());
    cubit = ConsentHistoryCubit(database: database);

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
    await cubit.close();
    await database.close();
  });

  group('ConsentHistoryCubit', () {
    test('initial state should be loading', () {
      expect(cubit.state.isLoading, isTrue);
      expect(cubit.state.sessions, isEmpty);
      expect(cubit.state.groupedSessions, isEmpty);
    });

    group('loadHistoryByUser', () {
      test('should load and group sessions by partner', () async {
        // Arrange
        const userId = 'test_user_123';

        // Create test partners
        await database
            .into(database.partners)
            .insert(
              PartnersCompanion.insert(
                userId: userId,
                displayName: 'Partner A',
              ),
            );

        final partner =
            await (database.select(database.partners)
                  ..where((final tbl) => tbl.displayName.equals('Partner A')))
                .getSingle();

        // Create test sessions
        final now = DateTime.now();
        for (int i = 0; i < 5; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'session_$i',
              userId: userId,
              consentMode: 'Complete Consent',
              initialScore: 150,
              sessionFinalScore: 160 + i * 5,
              sessionLow: 140,
              startTime: now.subtract(Duration(days: i * 7)),
              endTime: now.subtract(Duration(days: i * 7 - 1)),
              durationMs: 3600000,
              currentPartnerId: Value(
                i < 3 ? partner.partnerId : null,
              ), // First 3 with partner
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);

        // Assert
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.sessions.length, equals(5));
        expect(cubit.state.groupedSessions.containsKey('Partner A'), isTrue);
        expect(cubit.state.groupedSessions['Partner A']!.length, equals(3));
        expect(cubit.state.standaloneSessions.length, equals(2));
      });

      test('should handle sessions without partners', () async {
        // Arrange
        const userId = 'test_user_123';

        // Create standalone sessions
        final now = DateTime.now();
        for (int i = 0; i < 3; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'standalone_$i',
              userId: userId,
              consentMode: 'Fast Bystander',
              initialScore: 150,
              sessionFinalScore: 160,
              sessionLow: 140,
              startTime: now.subtract(Duration(days: i)),
              endTime: now
                  .subtract(Duration(days: i))
                  .add(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);

        // Assert
        expect(cubit.state.standaloneSessions.length, equals(3));
        expect(cubit.state.groupedSessions, isEmpty);
      });

      test('should sort sessions by date descending', () async {
        // Arrange
        const userId = 'test_user_123';
        final dates = [
          DateTime(2025),
          DateTime(2025, 1, 15),
          DateTime(2025, 1, 8),
        ];

        for (int i = 0; i < dates.length; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'session_date_$i',
              userId: userId,
              consentMode: 'Complete Consent',
              initialScore: 150,
              sessionFinalScore: 160,
              sessionLow: 140,
              startTime: dates[i],
              endTime: dates[i].add(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);

        // Assert
        final sessions = cubit.state.sessions;
        expect(sessions[0].startTime, equals(DateTime(2025, 1, 15)));
        expect(sessions[1].startTime, equals(DateTime(2025, 1, 8)));
        expect(sessions[2].startTime, equals(DateTime(2025)));
      });
    });

    group('loadSessionDetail', () {
      test('should load session with all related data', () async {
        // Arrange
        const userId = 'test_user_123';
        const sessionId = 'detail_session_123';

        // Create session
        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: sessionId,
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 180,
            sessionLow: 140,
            startTime: DateTime.now().subtract(const Duration(hours: 2)),
            endTime: DateTime.now().subtract(const Duration(hours: 1)),
            durationMs: 3600000,
            userRatedFinalScore: const Value(185),
            partnerRatedFinalScore: const Value(175),
            timeWeightedScore: const Value(178.5),
            afternoonAfterData: const Value(
              '{"consentStrength": 8, "pressure": 2}',
            ),
            notes: const Value('Great session'),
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
            scoreAfter: 170,
            safewordType: const Value('positive'),
          ),
        );

        // Act
        await cubit.loadSessionDetail(sessionId);

        // Assert
        expect(cubit.state.selectedSession, isNotNull);
        expect(cubit.state.selectedSession!.sessionId, equals(sessionId));
        expect(cubit.state.selectedSession!.userRatedFinalScore, equals(185));
        expect(cubit.state.safewordEvents.length, equals(1));
        expect(
          cubit.state.safewordEvents.first.safeword,
          equals('green light'),
        );
      });

      test('should handle conflict recordings', () async {
        // Arrange
        const sessionId = 'conflict_session_123';

        // Create session first
        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: sessionId,
            userId: 'test_user_123',
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 100,
            sessionLow: 80,
            startTime: DateTime.now().subtract(const Duration(hours: 2)),
            endTime: DateTime.now().subtract(const Duration(hours: 1)),
            durationMs: 3600000,
          ),
        );

        // Add conflict recording
        await database.insertConflictRecording(
          ConflictRecordingsCompanion.insert(
            sessionId: sessionId,
            filePath: '/path/to/recording.mp3',
            recordingStart: DateTime.now().subtract(
              const Duration(minutes: 45),
            ),
            displayName: const Value('Conflict at 45min'),
          ),
        );

        // Act
        await cubit.loadSessionDetail(sessionId);

        // Assert
        expect(cubit.state.conflictRecordings.length, equals(1));
        expect(
          cubit.state.conflictRecordings.first.displayName,
          equals('Conflict at 45min'),
        );
      });
    });

    group('filtering', () {
      test('should filter by date range', () async {
        // Arrange
        const userId = 'test_user_123';
        final jan1 = DateTime(2025);
        final jan15 = DateTime(2025, 1, 15);
        final feb1 = DateTime(2025, 2);

        // Create sessions across different dates
        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: 'jan1_session',
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 160,
            sessionLow: 140,
            startTime: jan1,
            endTime: jan1.add(const Duration(hours: 1)),
            durationMs: 3600000,
          ),
        );

        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: 'jan15_session',
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 160,
            sessionLow: 140,
            startTime: jan15,
            endTime: jan15.add(const Duration(hours: 1)),
            durationMs: 3600000,
          ),
        );

        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: 'feb1_session',
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 160,
            sessionLow: 140,
            startTime: feb1,
            endTime: feb1.add(const Duration(hours: 1)),
            durationMs: 3600000,
          ),
        );

        // Act
        await cubit.loadHistoryByUser(userId);
        await cubit.filterByDateRange(
          startDate: DateTime(2025, 1, 10),
          endDate: DateTime(2025, 1, 20),
        );

        // Assert
        expect(cubit.state.filteredSessions.length, equals(1));
        expect(
          cubit.state.filteredSessions.first.sessionId,
          equals('jan15_session'),
        );
      });

      test('should filter by consent mode', () async {
        // Arrange
        const userId = 'test_user_123';

        // Create sessions with different modes
        final modes = ['Fast Bystander', 'Complete Consent', 'Healthy Consent'];
        for (int i = 0; i < modes.length; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'mode_session_$i',
              userId: userId,
              consentMode: modes[i],
              initialScore: 150,
              sessionFinalScore: 160,
              sessionLow: 140,
              startTime: DateTime.now().subtract(Duration(days: i)),
              endTime: DateTime.now()
                  .subtract(Duration(days: i))
                  .add(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);
        await cubit.filterByConsentMode('Complete Consent');

        // Assert
        expect(cubit.state.filteredSessions.length, equals(1));
        expect(
          cubit.state.filteredSessions.first.consentMode,
          equals('Complete Consent'),
        );
      });

      test('should filter by score range', () async {
        // Arrange
        const userId = 'test_user_123';
        final scores = [120, 150, 180];

        for (int i = 0; i < scores.length; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'score_session_$i',
              userId: userId,
              consentMode: 'Complete Consent',
              initialScore: 150,
              sessionFinalScore: scores[i],
              sessionLow: scores[i] - 20,
              startTime: DateTime.now().subtract(Duration(days: i)),
              endTime: DateTime.now()
                  .subtract(Duration(days: i))
                  .add(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);
        await cubit.filterByScoreRange(minScore: 140, maxScore: 170);

        // Assert
        expect(cubit.state.filteredSessions.length, equals(1));
        expect(
          cubit.state.filteredSessions.first.sessionFinalScore,
          equals(150),
        );
      });
    });

    group('statistics', () {
      test('should calculate average scores correctly', () async {
        // Arrange
        const userId = 'test_user_123';
        final scores = [140, 160, 180];

        for (int i = 0; i < scores.length; i++) {
          await database.insertConsentSession(
            ConsentSessionsCompanion.insert(
              sessionId: 'stats_session_$i',
              userId: userId,
              consentMode: 'Complete Consent',
              initialScore: 150,
              sessionFinalScore: scores[i],
              sessionLow: scores[i] - 20,
              startTime: DateTime.now().subtract(Duration(days: i)),
              endTime: DateTime.now()
                  .subtract(Duration(days: i))
                  .add(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);

        // Assert
        expect(cubit.state.statistics.averageScore, equals(160.0));
        expect(cubit.state.statistics.totalSessions, equals(3));
      });

      test('should track safeword usage statistics', () async {
        // Arrange
        const userId = 'test_user_123';
        const sessionId = 'stats_safeword_session';

        await database.insertConsentSession(
          ConsentSessionsCompanion.insert(
            sessionId: sessionId,
            userId: userId,
            consentMode: 'Complete Consent',
            initialScore: 150,
            sessionFinalScore: 170,
            sessionLow: 140,
            startTime: DateTime.now().subtract(const Duration(hours: 2)),
            endTime: DateTime.now().subtract(const Duration(hours: 1)),
            durationMs: 3600000,
          ),
        );

        // Add various safeword events
        final safewords = [
          ('green light', 'positive'),
          ('yellow light', 'yellow'),
          ('game on', 'positive'),
        ];

        for (final (word, type) in safewords) {
          await database.insertSafewordEvent(
            SafewordEventsCompanion.insert(
              sessionId: sessionId,
              safeword: word,
              timestamp: DateTime.now().subtract(const Duration(minutes: 90)),
              timepointMs: 1800000,
              scoreBefore: 150,
              scoreAfter: 160,
              safewordType: Value(type),
            ),
          );
        }

        // Act
        await cubit.loadHistoryByUser(userId);
        await cubit.loadSessionDetail(sessionId);

        // Assert
        expect(cubit.state.statistics.positiveSafewordCount, equals(2));
        expect(cubit.state.statistics.yellowSafewordCount, equals(1));
        expect(cubit.state.statistics.redSafewordCount, equals(0));
      });
    });
  });
}
