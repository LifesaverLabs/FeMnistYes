// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/screens/partner/create_partner_dialog.dart';

void main() {
  late SafewordDatabase database;
  late PartnerManagementCubit cubit;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    cubit = PartnerManagementCubit(database: database);
    // Seed the phone owner through Drift's createUser so DateTime columns
    // store in Drift's own format (the cubit reads the row back via the
    // typed mapper, which a raw date string would crash).
    await database.createUser(
      email: 'a@b.com',
      displayName: 'AB',
      firstName: 'A',
      lastName: 'B',
      dateOfBirth: DateTime(2000),
      gender: 'OTHER',
    );
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  Future<Map<String, dynamic>?> partnerRow() async {
    final row = await database
        .customSelect(
          'SELECT display_name, gender, preferred_pronouns FROM partners '
          'LIMIT 1',
        )
        .getSingleOrNull();
    return row?.data;
  }

  group('createPartner persistence (APP-307)', () {
    test('stores gender and pronouns when provided', () async {
      await cubit.createPartner(
        displayName: 'Alex',
        gender: 'FEMALE',
        preferredPronouns: 'she/her',
      );

      final row = await partnerRow();
      expect(row, isNotNull);
      expect(row!['display_name'], 'Alex');
      expect(row['gender'], 'FEMALE');
      expect(row['preferred_pronouns'], 'she/her');
    });

    test('leaves gender and pronouns null when omitted', () async {
      await cubit.createPartner(displayName: 'Sam');

      final row = await partnerRow();
      expect(row, isNotNull);
      expect(row!['display_name'], 'Sam');
      expect(row['gender'], isNull);
      expect(row['preferred_pronouns'], isNull);
    });
  });

  group('CreatePartnerDialog renders the new fields', () {
    testWidgets('shows the gender dropdown and pronouns field', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const Scaffold(body: CreatePartnerDialog()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('They are… (Optional)'), findsOneWidget);
      expect(find.text('Their Pronouns (Optional)'), findsOneWidget);

      // The gender dropdown opens to the warm option labels.
      await tester.tap(find.text('They are… (Optional)'));
      await tester.pumpAndSettle();
      expect(find.text('Non-binary'), findsWidgets);
      expect(find.text('Prefer not to say'), findsWidgets);
    });
  });
}
