// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/material.dart' hide Orientation;
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/screens/onboarding/experience_preferences_screen.dart';
import 'package:safeword/presentation/screens/settings/preferences_screen.dart';
import 'package:safeword/service/experience_preferences_repository.dart';

void main() {
  group('ExperiencePreferencesScreen (onboarding step)', () {
    testWidgets('shows all four lanes with their one-liners', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: ExperiencePreferencesScreen(onContinue: (_, _) {})),
      );
      await tester.pumpAndSettle();

      for (final division in ExperienceDivision.values) {
        expect(find.text(division.displayName), findsOneWidget);
        expect(find.text(division.definition), findsOneWidget);
      }
      expect(find.textContaining('Stays on your phone'), findsOneWidget);
    });

    testWidgets('defaults bias conservative and undisclosed', (
      final tester,
    ) async {
      ExperienceDivision? division;
      Orientation? orientation;
      await tester.pumpWidget(
        MaterialApp(
          home: ExperiencePreferencesScreen(
            onContinue: (final d, final o) {
              division = d;
              orientation = o;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));

      expect(division, ExperienceDivision.conservative);
      expect(orientation, Orientation.undisclosed);
    });

    testWidgets('selections flow through', (final tester) async {
      ExperienceDivision? division;
      Orientation? orientation;
      await tester.pumpWidget(
        MaterialApp(
          home: ExperiencePreferencesScreen(
            onContinue: (final d, final o) {
              division = d;
              orientation = o;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Waters'));
      await tester.pump();
      await tester.ensureVisible(find.text('Prefer not to say'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prefer not to say'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lesbian').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));

      expect(division, ExperienceDivision.liberal);
      expect(orientation, Orientation.lesbian);
    });
  });

  group('PreferencesScreen (Settings)', () {
    late SafewordDatabase database;
    late ExperiencePreferencesRepository repository;

    setUp(() async {
      database = SafewordDatabase(NativeDatabase.memory());
      repository = ExperiencePreferencesRepository(database);
      await database.customStatement(
        'INSERT INTO users (user_id, user_state, first_name, last_name, '
        'display_name, age, date_of_birth, gender, email, created_at, '
        "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
        "'2000-01-01', 'OTHER', 'a@b.com', '2026-06-10', '2026-06-10')",
      );
    });

    tearDown(() async {
      await database.close();
    });

    testWidgets('loads stored values and saves a lane change', (
      final tester,
    ) async {
      await repository.setUserDivision(ExperienceDivision.centripetal);
      await tester.pumpWidget(
        MaterialApp(home: PreferencesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      // Stored value selected on load.
      expect(find.text('Safe Harbor'), findsOneWidget);

      await tester.tap(find.text('Hedonist Libertine'));
      await tester.pumpAndSettle();

      expect(await repository.userDivision(), ExperienceDivision.libertine);
    });

    testWidgets('shows the community-protocols card only at libertine', (
      final tester,
    ) async {
      await repository.setUserDivision(ExperienceDivision.conservative);
      await tester.pumpWidget(
        MaterialApp(home: PreferencesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      // Not shown at conservative.
      expect(find.text('Still being charted'), findsNothing);

      await tester.tap(find.text('Hedonist Libertine'));
      await tester.pumpAndSettle();

      // Appears once the libertine lane is chosen.
      expect(find.text('Still being charted'), findsOneWidget);
    });

    testWidgets('saves an orientation change', (final tester) async {
      await tester.pumpWidget(
        MaterialApp(home: PreferencesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Prefer not to say'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prefer not to say'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pansexual').last);
      await tester.pumpAndSettle();

      expect(await repository.userOrientation(), Orientation.pansexual);
    });
  });
}
