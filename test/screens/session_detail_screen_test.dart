// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
// Project imports:
import 'package:safeword/cubit/consent_history/consent_history_cubit.dart';
import 'package:safeword/cubit/retention_management/retention_management_cubit.dart';
import 'package:safeword/database/drift_database.dart';

void main() {
  late ConsentHistoryCubit consentHistoryCubit;
  late RetentionManagementCubit retentionCubit;
  late SafewordDatabase database;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    consentHistoryCubit = ConsentHistoryCubit(database: database);
    retentionCubit = RetentionManagementCubit(database: database);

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
    await consentHistoryCubit.close();
    await retentionCubit.close();
    await database.close();
  });

  // Helper to create comprehensive test session
  Future<String> createTestSession() async {
    const sessionId = 'test_detail_session';
    const userId = 'test_user_123';

    // Create partner
    await database
        .into(database.partners)
        .insert(
          PartnersCompanion.insert(userId: userId, displayName: 'Test Partner'),
        );

    final partner =
        await (database.select(database.partners)
              ..where((final tbl) => tbl.displayName.equals('Test Partner')))
            .getSingle();

    // Create session with all fields populated
    await database.insertConsentSession(
      ConsentSessionsCompanion.insert(
        sessionId: sessionId,
        userId: userId,
        consentMode: 'Complete Consent',
        initialScore: 150,
        sessionFinalScore: 175,
        sessionLow: 135,
        startTime: DateTime.now().subtract(const Duration(hours: 3)),
        endTime: DateTime.now().subtract(const Duration(hours: 1)),
        durationMs: 7200000, // 2 hours
        currentPartnerId: Value(partner.partnerId),
        userRatedFinalScore: const Value(180),
        partnerRatedFinalScore: const Value(170),
        timeWeightedScore: const Value(172.5),
        afternoonAfterData: Value(
          jsonEncode({
            'consentStrength': 8,
            'pressure': 2,
            'communication': 9,
            'emotionalSafety': 8,
          }),
        ),
        severityData: Value(
          jsonEncode({'severity': 'none', 'concerns': <dynamic>[]}),
        ),
        notes: const Value(
          'Session went really well, great communication throughout',
        ),
      ),
    );

    // Add safeword events
    final safewordData = [
      ('green light', 'positive', 30, 150, 165),
      ('yellow light', 'yellow', 60, 165, 155),
      ('game on', 'positive', 90, 155, 175),
    ];

    for (final (word, type, minutes, before, after) in safewordData) {
      await database.insertSafewordEvent(
        SafewordEventsCompanion.insert(
          sessionId: sessionId,
          safeword: word,
          timestamp: DateTime.now().subtract(
            Duration(hours: 2, minutes: 30 - minutes),
          ),
          timepointMs: minutes * 60000,
          scoreBefore: before,
          scoreAfter: after,
          safewordType: Value(type),
        ),
      );
    }

    // Add conflict recording
    await database.insertConflictRecording(
      ConflictRecordingsCompanion.insert(
        sessionId: sessionId,
        filePath: '/recordings/conflict_at_60min.mp3',
        recordingStart: DateTime.now().subtract(const Duration(hours: 2)),
        recordingEnd: Value(
          DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
        ),
        displayName: const Value('Yellow light discussion'),
      ),
    );

    return sessionId;
  }

  group('SessionDetailScreen', () {
    testWidgets('should display all session information', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Note: The actual SessionDetailScreen hasn't been implemented yet
      // This test verifies the data is loaded correctly

      // Assert data is loaded
      expect(consentHistoryCubit.state.selectedSession, isNotNull);
      expect(
        consentHistoryCubit.state.selectedSession!.sessionId,
        equals(sessionId),
      );
      expect(
        consentHistoryCubit.state.selectedSession!.sessionFinalScore,
        equals(175),
      );
      expect(
        consentHistoryCubit.state.selectedSession!.userRatedFinalScore,
        equals(180),
      );
      expect(
        consentHistoryCubit.state.selectedSession!.partnerRatedFinalScore,
        equals(170),
      );
    });

    testWidgets('should display score progression chart', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // The screen should show:
      // - Initial score: 150
      // - Low score: 135
      // - Final score: 175
      // - User rated: 180
      // - Partner rated: 170
      // - Time weighted: 172.5

      final session = consentHistoryCubit.state.selectedSession;
      expect(session?.initialScore, equals(150));
      expect(session?.sessionLow, equals(135));
      expect(session?.sessionFinalScore, equals(175));
      expect(session?.timeWeightedScore, equals(172.5));
    });

    testWidgets('should display safeword events timeline', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Assert safeword events are loaded
      expect(consentHistoryCubit.state.safewordEvents.length, equals(3));

      // Check safeword sequence
      final events = consentHistoryCubit.state.safewordEvents;
      expect(events[0].safeword, equals('green light'));
      expect(events[0].safewordType, equals('positive'));
      expect(events[1].safeword, equals('yellow light'));
      expect(events[1].safewordType, equals('yellow'));
      expect(events[2].safeword, equals('game on'));
      expect(events[2].safewordType, equals('positive'));
    });

    testWidgets('should display afternoon after data', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Check afternoon after data
      final session = consentHistoryCubit.state.selectedSession;
      expect(session?.afternoonAfterData, isNotNull);

      final afternoonData =
          jsonDecode(session?.afternoonAfterData ?? '{}')
              as Map<String, dynamic>;
      expect(afternoonData['consentStrength'], equals(8));
      expect(afternoonData['pressure'], equals(2));
      expect(afternoonData['communication'], equals(9));
      expect(afternoonData['emotionalSafety'], equals(8));
    });

    testWidgets('should display conflict recordings', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Assert conflict recording is loaded
      expect(consentHistoryCubit.state.conflictRecordings.length, equals(1));

      final recording = consentHistoryCubit.state.conflictRecordings.first;
      expect(recording.displayName, equals('Yellow light discussion'));
      expect(recording.recordingEnd, isNotNull);
    });

    testWidgets('should display session notes', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Check notes
      final session = consentHistoryCubit.state.selectedSession;
      expect(
        session?.notes,
        equals('Session went really well, great communication throughout'),
      );
    });

    testWidgets('should handle export functionality', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Test export
      final exportData = await consentHistoryCubit.exportSessionData(sessionId);

      expect(exportData, contains('sessionId'));
      expect(exportData, contains('Complete Consent'));
      expect(exportData, contains('green light'));
      expect(exportData, contains('yellow light'));
      expect(exportData, contains('Yellow light discussion'));
      expect(exportData, contains('consentStrength'));
    });

    testWidgets('should handle session deletion', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Verify session exists
      expect(consentHistoryCubit.state.selectedSession, isNotNull);

      // Delete session
      await consentHistoryCubit.deleteSession(sessionId);

      // Try to load deleted session
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Should show error or null
      expect(consentHistoryCubit.state.selectedSession, isNull);
    });

    testWidgets('should show retention override options', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // The screen should allow setting retention override
      // This would be shown in a dialog or bottom sheet
      final session = consentHistoryCubit.state.selectedSession;

      // Currently no retention override
      expect(session?.retentionOverride, isNull);

      // The UI would allow setting this via RetentionManagementCubit
    });

    testWidgets('should calculate and display session insights', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final sessionId = await createTestSession();
      await consentHistoryCubit.loadSessionDetail(sessionId);

      // Calculate insights from the session data
      final session = consentHistoryCubit.state.selectedSession;
      final events = consentHistoryCubit.state.safewordEvents;

      // Score improved from 150 to 175 (+25)
      final scoreImprovement =
          (session?.sessionFinalScore ?? 0) - (session?.initialScore ?? 0);
      expect(scoreImprovement, equals(25));

      // Had 1 yellow light event
      final yellowEvents = events
          .where((final e) => e.safewordType == 'yellow')
          .length;
      expect(yellowEvents, equals(1));

      // 2 positive events
      final positiveEvents = events
          .where((final e) => e.safewordType == 'positive')
          .length;
      expect(positiveEvents, equals(2));

      // Session duration was 2 hours
      final durationHours = (session?.durationMs ?? 0) / 3600000;
      expect(durationHours, equals(2.0));
    });
  });
}
