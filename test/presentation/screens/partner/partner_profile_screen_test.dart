// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/screens/partner/create_partner_dialog.dart';
import 'package:safeword/presentation/screens/partner/partner_profile_screen.dart';

void main() {
  late SafewordDatabase database;
  late PartnerManagementCubit cubit;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    await database.createUser(
      email: 'test@example.com',
      displayName: 'Test User',
      firstName: 'Test',
      lastName: 'User',
      dateOfBirth: DateTime(1990),
    );
    // Firebase is unavailable in tests, so the constructor skips its
    // auto-load; drive the load explicitly.
    cubit = PartnerManagementCubit(database: database);
    await cubit.loadPartnerData();
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  Widget buildScreen() => BlocProvider<PartnerManagementCubit>.value(
    value: cubit,
    child: const MaterialApp(home: PartnerProfileScreen()),
  );

  group('PartnerProfileScreen create partner dialog', () {
    testWidgets(
      'opens CreatePartnerDialog from the app bar without a provider error',
      (final tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pumpAndSettle();

        // Regression: the dialog route used to lose the cubit provider and
        // throw ProviderNotFoundException at mount.
        expect(tester.takeException(), isNull);
        expect(find.byType(CreatePartnerDialog), findsOneWidget);
      },
    );

    testWidgets('opens CreatePartnerDialog from the empty-state button', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Partner'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CreatePartnerDialog), findsOneWidget);
    });
  });

  group('PartnerProfileScreen with a current partner', () {
    setUp(() async {
      final userId = (await database.getCurrentUserId())!;
      final now = DateTime(2026, 6, 1).toIso8601String();
      await database.customStatement(
        'INSERT INTO partners (user_id, display_name, is_current_partner, '
        'created_at, updated_at) VALUES (?, ?, 1, ?, ?)',
        [userId, 'Alex', now, now],
      );
      await cubit.loadPartnerData();
    });

    testWidgets('adds a verification through the Add Verification dialog', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();
      expect(find.text('No verifications yet'), findsOneWidget);

      // The Verification section's Add button is the first of the two.
      await tester.ensureVisible(find.text('Verification'));
      await tester.tap(find.text('Add').at(0));
      await tester.pumpAndSettle();

      expect(find.text('Add Verification'), findsOneWidget);
      // Default type is photo; just confirm.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('No verifications yet'), findsNothing);
      expect(find.text('Photo Verification'), findsOneWidget);
    });

    testWidgets('adds a device through the Add Device dialog', (
      final tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();
      expect(find.text('No devices registered'), findsOneWidget);

      await tester.ensureVisible(find.text('Trusted Devices'));
      await tester.tap(find.text('Add').at(1));
      await tester.pumpAndSettle();

      expect(find.text('Add Trusted Device'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Device identifier'),
        'flic-1',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Device name (optional)'),
        "Alex's Flic",
      );
      await tester.tap(find.text('Add Device'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('No devices registered'), findsNothing);
      expect(find.text("Alex's Flic"), findsOneWidget);
    });

    testWidgets('device dialog requires an identifier', (final tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add').at(1));
      await tester.pumpAndSettle();

      // No identifier entered: saving is blocked, the dialog stays open.
      await tester.tap(find.text('Add Device'));
      await tester.pumpAndSettle();
      expect(find.text('Add Trusted Device'), findsOneWidget);
      expect(find.text('No devices registered'), findsOneWidget);
    });
  });
}
