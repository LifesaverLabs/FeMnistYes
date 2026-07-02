// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ConsentDocument, ConsentType, UserConsent;
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_gate_service.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';
import 'package:safeword/presentation/screens/settings/privacy_legal_screen.dart';

void main() {
  late SafewordDatabase database;
  late ConsentRepositoryImpl repository;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    DriftDatabaseHelper.setTestDatabase(database);
    repository = ConsentRepositoryImpl();
    // Seed the default documents.
    await ConsentGateService(
      repository: repository,
    ).mandatoryConsentsCurrent('seed');
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpScreen(final WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PrivacyLegalScreen(
          repository: repository,
          userIdLoader: () async => 'user-1',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PrivacyLegalScreen (APP-310 FR-4)', () {
    testWidgets('lists the mandatory documents and optional switches', (
      final tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsNWidgets(3));
    });

    testWidgets('toggling an optional consent records it', (
      final tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();

      final consents = await repository.getUserConsents('user-1');
      expect(consents, hasLength(1));
      expect(consents.single.action, ConsentAction.accepted);
      expect(consents.single.method, ConsentMethod.checkbox);
    });

    testWidgets('withdrawing records a withdrawal — not a deletion', (
      final tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();

      // Both records are kept — a paper trail, not a deletion. (Same-
      // millisecond timestamps make DESC order ambiguous, so assert the
      // set rather than the head.)
      final consents = await repository.getUserConsents('user-1');
      expect(consents, hasLength(2));
      expect(
        consents.map((final c) => c.action),
        containsAll([ConsentAction.accepted, ConsentAction.withdrawn]),
      );
    });

    testWidgets('tapping a document opens its content', (final tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();

      final document = await repository.getCurrentDocument(
        ConsentTypeId.privacyPolicy,
      );
      expect(find.text('Version ${document!.version}'), findsOneWidget);
    });
  });
}
