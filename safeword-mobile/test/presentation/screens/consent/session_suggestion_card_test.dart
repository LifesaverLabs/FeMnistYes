// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/presentation/screens/consent/widgets/session_suggestion_card.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/session_suggestion_service.dart';

import '../../../helpers/pairing_test_fakes.dart';

void main() {
  late SafewordDatabase database;
  late ProceptivityRepository repository;
  late ProceptivityService proceptivity;
  late SessionSuggestionService service;
  late int partnerId;
  final now = DateTime(2026, 6, 10, 21);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ProceptivityRepository(database, clock: () => now);
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-1', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
    proceptivity = ProceptivityService(
      repository: repository,
      manager: PairingConnectionManager.forTest(makeTestPairingController()),
      clock: () => now,
    );
    await proceptivity.start(partnerId: partnerId);
    service = SessionSuggestionService(
      proceptivity: proceptivity,
      repository: repository,
      notify: (_) async {},
      clock: () => now,
    );
    await service.start(partnerId: partnerId);
  });

  tearDown(() async {
    await service.dispose();
    await proceptivity.dispose();
    await database.close();
  });

  testWidgets('renders nothing without a suggestion and shows one when '
      'both partners turn Green', (final tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SessionSuggestionCard(service: service)),
      ),
    );
    expect(find.byType(Card), findsNothing);

    await proceptivity.setManual(
      partnerId: partnerId,
      status: ProceptivityStatus.darkGreen,
    );
    await proceptivity.recordRelayedPartnerStatus(
      ProceptivityStatus.darkGreen,
      now,
    );
    await tester.pumpAndSettle();

    expect(find.text("You're both feeling Dark Green"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.byType(Card), findsNothing);
  });
}
