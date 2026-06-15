// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/presentation/screens/account/proximity/proceptivity_schedule_screen.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/presentation/widgets/proceptivity_tile.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/session_suggestion_service.dart';

import '../../helpers/pairing_test_fakes.dart';

void main() {
  late SafewordDatabase database;
  late ProceptivityRepository repository;
  late ProceptivityService service;
  late int partnerId;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ProceptivityRepository(database);
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-1', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
    service = ProceptivityService(
      repository: repository,
      manager: PairingConnectionManager.forTest(makeTestPairingController()),
    );
    await service.start(partnerId: partnerId);
  });

  tearDown(() async {
    await service.dispose();
    await database.close();
  });

  PartnerProfile partner() => PartnerProfile(
    partnerId: partnerId,
    userId: 'user-1',
    displayName: 'Alex',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  group('ProceptivityStatusSheet', () {
    testWidgets('selects a status with a duration and applies it', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityStatusSheet(
              service: service,
              partnerId: partnerId,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // All four steps of the scale render.
      expect(find.text('Dark Green'), findsOneWidget);
      expect(find.text('Light Green'), findsOneWidget);
      expect(find.text('Yellow'), findsOneWidget);
      expect(find.text('Red'), findsOneWidget);
      // The audience sentence names who sees the status and when.
      expect(
        find.textContaining('Only your partner can see your status'),
        findsOneWidget,
      );

      await tester.tap(find.text('Dark Green'));
      await tester.tap(find.text('4 hours'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set status'));
      await tester.pumpAndSettle();

      expect(service.myStatus.value, ProceptivityStatus.darkGreen);
      final state = await repository.state(partnerId: partnerId);
      expect(state.manualExpiresAt, isNotNull);
    });
    testWidgets('names the partner in the audience sentence', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityStatusSheet(
              service: service,
              partnerId: partnerId,
              partnerName: 'Alex',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Only Alex can see your status'),
        findsOneWidget,
      );
    });

    testWidgets('mutes session suggestions from the sheet', (
      final tester,
    ) async {
      var storedMuted = false;
      final suggestions = SessionSuggestionService(
        proceptivity: service,
        repository: repository,
        loadMuted: () async => storedMuted,
        saveMuted: ({required final muted}) async => storedMuted = muted,
      );
      await suggestions.start(partnerId: partnerId);
      addTearDown(suggestions.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityStatusSheet(
              service: service,
              partnerId: partnerId,
              suggestions: suggestions,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggle = find.widgetWithText(SwitchListTile, 'Session suggestions');
      expect(toggle, findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(suggestions.muted.value, isTrue);
      expect(storedMuted, isTrue);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    });

    testWidgets('hands control to the weekly schedule', (final tester) async {
      // A manual override is in place; the sheet should clear it.
      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityStatusSheet(
              service: service,
              partnerId: partnerId,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Follow my weekly schedule instead'));
      await tester.pumpAndSettle();

      final state = await repository.state(partnerId: partnerId);
      expect(state.mode, ProceptivityMode.schedule);
      // No windows exist, so the effective status falls back to Red.
      expect(service.myStatus.value, ProceptivityStatus.red);
    });
  });

  group('ProceptivityTile', () {
    testWidgets('shows my status and the partner state with its age', (
      final tester,
    ) async {
      final now = DateTime(2026, 6, 10, 21, 30);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityTile(
              partner: partner(),
              service: service,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Feeling: Red'), findsOneWidget);
      // Unknown status names the partner and offers the remedy.
      expect(
        find.text(
          "Alex's status unknown — ask them to set one and turn on sharing",
        ),
        findsOneWidget,
      );

      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.lightGreen,
      );
      await service.recordRelayedPartnerStatus(
        ProceptivityStatus.darkGreen,
        DateTime(2026, 6, 10, 21),
      );
      await tester.pump();

      expect(find.text('Feeling: Light Green'), findsOneWidget);
      expect(find.text('Set manually, until changed'), findsOneWidget);
      expect(find.text('Partner: Dark Green · 30m ago'), findsOneWidget);
    });

    testWidgets('shows the manual expiry and the schedule handoff', (
      final tester,
    ) async {
      final now = DateTime(2026, 6, 10, 20);
      final clockedService = ProceptivityService(
        repository: repository,
        manager: PairingConnectionManager.forTest(makeTestPairingController()),
        clock: () => now,
      );
      // start/dispose touch real-async stream plumbing; run them outside
      // the fake-async test zone or they never complete.
      await tester.runAsync(() => clockedService.start(partnerId: partnerId));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityTile(
              partner: partner(),
              service: clockedService,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.runAsync(
        () => clockedService.setManual(
          partnerId: partnerId,
          status: ProceptivityStatus.darkGreen,
          duration: const Duration(hours: 3),
        ),
      );
      await tester.pump();
      expect(find.text('Set manually, until 11:00 PM'), findsOneWidget);

      await tester.runAsync(
        () => clockedService.useSchedule(partnerId: partnerId),
      );
      await tester.pump();
      expect(find.text('Following your weekly schedule'), findsOneWidget);

      // Unmount the tile before disposing the notifiers it listens to.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(clockedService.dispose);
    });

    testWidgets('hides without a partner', (final tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProceptivityTile(partner: null, service: service),
          ),
        ),
      );
      expect(find.byType(ListTile), findsNothing);
    });
  });

  group('ProceptivityScheduleScreen', () {
    testWidgets('lists windows and removes one', (final tester) async {
      await repository.addWindow(
        partnerId: partnerId,
        dayOfWeek: 4,
        startMinute: 20 * 60,
        endMinute: 23 * 60,
        status: ProceptivityStatus.darkGreen,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ProceptivityScheduleScreen(
            repository: repository,
            partnerId: partnerId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Friday 20:00–23:00'), findsOneWidget);
      expect(find.text('Dark Green'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(find.text('No Green windows yet'), findsOneWidget);
    });

    testWidgets('adds a window through the dialog', (final tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProceptivityScheduleScreen(
            repository: repository,
            partnerId: partnerId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Green window'));
      await tester.pumpAndSettle();
      // Defaults: Friday 20:00-23:00, Light Green.
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Friday 20:00–23:00'), findsOneWidget);
      expect(find.text('Light Green'), findsOneWidget);
    });
  });
}
