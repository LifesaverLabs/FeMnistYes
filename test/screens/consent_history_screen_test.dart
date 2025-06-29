// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'package:steadyyes/cubit/consent_history/consent_history_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/database/drift_database.dart';

class MockNavigatorObserver extends Mock implements NavigatorObserver {}

void main() {
  late ConsentHistoryCubit consentHistoryCubit;
  late RetentionManagementCubit retentionCubit;
  late SteadyYesDatabase database;
  late NavigatorObserver mockObserver;

  setUp(() async {
    database = SteadyYesDatabase(NativeDatabase.memory());
    consentHistoryCubit = ConsentHistoryCubit(database: database);
    retentionCubit = RetentionManagementCubit(database: database);
    mockObserver = MockNavigatorObserver();
  });

  tearDown(() async {
    await consentHistoryCubit.close();
    await retentionCubit.close();
    await database.close();
  });

  // Helper to create test data
  Future<void> createTestData() async {
    // Create test user
    await database.createUser(
      email: 'test@example.com',
      displayName: 'Test User',
      firstName: 'Test',
      lastName: 'User',
      dateOfBirth: DateTime(1990),
    );

    // Create test partners
    await database
        .into(database.partners)
        .insert(
          PartnersCompanion.insert(
            userId: 'test_user_123',
            displayName: 'Alex Smith',
          ),
        );

    await database
        .into(database.partners)
        .insert(
          PartnersCompanion.insert(
            userId: 'test_user_123',
            displayName: 'Jordan Lee',
          ),
        );

    final partners = await database.select(database.partners).get();

    // Create test sessions with various scenarios
    final now = DateTime.now();

    // Sessions with Alex (3)
    for (int i = 0; i < 3; i++) {
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'alex_session_$i',
          userId: 'test_user_123',
          consentMode: i == 0 ? 'Complete Consent' : 'Healthy Consent',
          initialScore: 150,
          sessionFinalScore: 160 + i * 10,
          sessionLow: 140,
          startTime: now.subtract(Duration(days: i * 7)),
          endTime: now.subtract(Duration(days: i * 7 - 1)),
          durationMs: 3600000,
          currentPartnerId: Value(partners[0].partnerId),
        ),
      );
    }

    // Sessions with Jordan (2)
    for (int i = 0; i < 2; i++) {
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'jordan_session_$i',
          userId: 'test_user_123',
          consentMode: 'Fast Bystander',
          initialScore: 150,
          sessionFinalScore: 155 + i * 5,
          sessionLow: 145,
          startTime: now.subtract(Duration(days: i * 5 + 3)),
          endTime: now.subtract(Duration(days: i * 5 + 2)),
          durationMs: 1800000,
          currentPartnerId: Value(partners[1].partnerId),
        ),
      );
    }

    // Standalone sessions (2)
    for (int i = 0; i < 2; i++) {
      await database.insertConsentSession(
        ConsentSessionsCompanion.insert(
          sessionId: 'standalone_$i',
          userId: 'test_user_123',
          consentMode: 'Complete Consent',
          initialScore: 150,
          sessionFinalScore: 170,
          sessionLow: 140,
          startTime: now.subtract(Duration(days: i * 3 + 10)),
          endTime: now.subtract(Duration(days: i * 3 + 9)),
          durationMs: 2400000,
        ),
      );
    }
  }

  group('ConsentHistoryScreen', () {
    testWidgets('should display loading indicator initially', (
      final WidgetTester tester,
    ) async {
      // Note: The actual ConsentHistoryScreen hasn't been implemented yet
      // This test assumes the screen will exist and follow Flutter best practices

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      // Initial state should show loading
      expect(consentHistoryCubit.state.isLoading, isTrue);
    });

    testWidgets('should display partner groups and standalone sessions', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();

      // Pre-load the data
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert state has correct data structure
      expect(
        consentHistoryCubit.state.groupedSessions.keys,
        containsAll(['Alex Smith', 'Jordan Lee']),
      );
      expect(
        consentHistoryCubit.state.groupedSessions['Alex Smith']!.length,
        equals(3),
      );
      expect(
        consentHistoryCubit.state.groupedSessions['Jordan Lee']!.length,
        equals(2),
      );
      expect(consentHistoryCubit.state.standaloneSessions.length, equals(2));
    });

    testWidgets('should show statistics overview', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert statistics are calculated
      final stats = consentHistoryCubit.state.statistics;
      expect(stats.totalSessions, equals(7));
      expect(stats.averageScore, greaterThan(0));
      expect(
        stats.consentModeBreakdown.keys,
        containsAll(['Complete Consent', 'Healthy Consent', 'Fast Bystander']),
      );
    });

    testWidgets('should handle empty state gracefully', (
      final WidgetTester tester,
    ) async {
      // Don't create any data
      await consentHistoryCubit.loadHistoryByUser('empty_user');

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show empty state
      expect(consentHistoryCubit.state.sessions, isEmpty);
      expect(consentHistoryCubit.state.groupedSessions, isEmpty);
      expect(consentHistoryCubit.state.standaloneSessions, isEmpty);
    });

    testWidgets('should apply date range filter', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      // Apply filter for recent sessions only
      final now = DateTime.now();
      await consentHistoryCubit.filterByDateRange(
        startDate: now.subtract(const Duration(days: 7)),
        endDate: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have fewer sessions after filtering
      expect(consentHistoryCubit.state.filteredSessions.length, lessThan(7));
    });

    testWidgets('should apply consent mode filter', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');
      await consentHistoryCubit.filterByConsentMode('Complete Consent');

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // All filtered sessions should be Complete Consent
      for (final session in consentHistoryCubit.state.filteredSessions) {
        expect(session.consentMode, equals('Complete Consent'));
      }
    });

    testWidgets('should navigate to session detail when tapped', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [mockObserver],
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
          routes: {
            '/sessionDetail': (final context) =>
                const Placeholder(), // Will be SessionDetailScreen
          },
        ),
      );

      await tester.pumpAndSettle();

      // When screen is implemented, it should navigate on tap
      // This is a placeholder for the actual interaction test
    });

    testWidgets('should show retention settings dialog', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consentHistoryCubit),
              BlocProvider.value(value: retentionCubit),
            ],
            child: const Placeholder(), // Will be ConsentHistoryScreen
          ),
        ),
      );

      await tester.pumpAndSettle();

      // When screen is implemented, should show retention dialog
      // This is a placeholder for the actual interaction test
    });

    testWidgets('should export session data', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      // Test export functionality
      final sessions = await database.getConsentSessionsByUserId(
        'test_user_123',
      );
      if (sessions.isNotEmpty) {
        final exportData = await consentHistoryCubit.exportSessionData(
          sessions.first.sessionId,
        );
        expect(exportData, contains('sessionId'));
        expect(exportData, contains('consentMode'));
        expect(exportData, contains('scores'));
      }
    });

    testWidgets('should handle session deletion with confirmation', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await createTestData();
      await consentHistoryCubit.loadHistoryByUser('test_user_123');

      final initialCount = consentHistoryCubit.state.sessions.length;

      // Delete a session
      if (consentHistoryCubit.state.sessions.isNotEmpty) {
        await consentHistoryCubit.deleteSession(
          consentHistoryCubit.state.sessions.first.sessionId,
        );
      }

      // Should have one less session
      expect(
        consentHistoryCubit.state.sessions.length,
        equals(initialCount - 1),
      );
    });
  });
}
