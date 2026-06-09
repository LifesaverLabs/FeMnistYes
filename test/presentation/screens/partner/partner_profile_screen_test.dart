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
}
