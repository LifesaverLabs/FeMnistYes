// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/consent_settings_screen.dart';

void main() {
  late SafewordDatabase database;

  setUp(() {
    database = SafewordDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  PartnerProfile testPartner() => PartnerProfile(
    partnerId: 1,
    userId: 'user-1',
    displayName: 'Alex',
    relationshipStartDate: DateTime(2026, 1, 1),
    totalSessions: 3,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  Widget buildScreen({
    required final String consentMode,
    final Map<String, dynamic>? capturedPairingArgs,
  }) => MaterialApp(
    home: ConsentSettingsScreen(
      currentPartner: testPartner(),
      consentMode: consentMode,
      database: database,
    ),
    routes: {
      '/pairPartnerDevice': (final context) {
        capturedPairingArgs?.addAll(
          ModalRoute.of(context)!.settings.arguments! as Map<String, dynamic>,
        );
        return const Scaffold(body: Text('pairing-screen'));
      },
    },
  );

  group('ConsentSettingsScreen partner device pairing topic', () {
    testWidgets('shows the pairing card for Complete Consent (FR-2.1/2.4)', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen(consentMode: 'Complete Consent'));
      await tester.pumpAndSettle();

      expect(find.text('Pair Partner Device'), findsOneWidget);
      expect(find.text("Pair with your partner's phone"), findsOneWidget);
      expect(find.text('Not paired'), findsOneWidget);
    });

    testWidgets('shows the pairing card for Healthy Consent', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen(consentMode: 'Healthy Consent'));
      await tester.pumpAndSettle();

      expect(find.text('Pair Partner Device'), findsOneWidget);
    });

    testWidgets('hides the pairing card for Blitz Start (FR-2.5)', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen(consentMode: 'Blitz Start'));
      await tester.pumpAndSettle();

      expect(find.text('Pair Partner Device'), findsNothing);
      // The other topics are unaffected.
      expect(find.text('Birth Control'), findsOneWidget);
    });

    testWidgets(
      'tapping the card opens the pairing route flagged as consent setup',
      (final tester) async {
        final capturedArgs = <String, dynamic>{};
        await tester.pumpWidget(
          buildScreen(
            consentMode: 'Complete Consent',
            capturedPairingArgs: capturedArgs,
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Pair Partner Device'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pair Partner Device'));
        await tester.pumpAndSettle();

        expect(find.text('pairing-screen'), findsOneWidget);
        expect(capturedArgs['fromConsentSetup'], isTrue);
        expect(capturedArgs['partnerId'], 1);
      },
    );
  });
}
