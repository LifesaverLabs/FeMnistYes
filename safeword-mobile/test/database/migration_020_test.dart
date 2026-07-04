// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/database_config.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/database/migrations/migrations.dart';

void main() {
  late SafewordDatabase database;

  setUp(() {
    database = SafewordDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<Set<String>> columnsOf(final String table) async {
    final result = await database
        .customSelect('PRAGMA table_info($table)')
        .get();
    return result.map((final row) => row.data['name'] as String).toSet();
  }

  group('Migration 020 schema', () {
    test('schema version is at least 20', () {
      expect(DatabaseConfig.currentSchemaVersion, greaterThanOrEqualTo(20));
    });

    test('fresh installs get the experience preference columns', () async {
      final userColumns = await columnsOf('users');
      expect(userColumns, containsAll(['orientation', 'experience_division']));

      final partnerColumns = await columnsOf('partners');
      expect(
        partnerColumns,
        containsAll([
          'gender',
          'stated_division',
          'division_verified',
          'division_disclosed_at',
        ]),
      );
    });

    test(
      'the migration is idempotent: running twice changes nothing',
      () async {
        final migrator = database.createMigrator();

        await Migration020AddExperiencePreferences.up(migrator);
        await Migration020AddExperiencePreferences.up(migrator);

        for (final table in ['users', 'partners']) {
          final info = await database
              .customSelect('PRAGMA table_info($table)')
              .get();
          final names = info
              .map((final row) => row.data['name'] as String)
              .toList();
          expect(
            names.toSet().length,
            names.length,
            reason: 'duplicate columns in $table after double-run',
          );
        }
      },
    );

    test(
      'experience_division defaults to conservative and is constrained',
      () async {
        await database.customStatement(
          'INSERT INTO users (user_id, user_state, first_name, last_name, '
          'display_name, age, date_of_birth, gender, email, created_at, '
          "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
          "'2000-01-01', 'OTHER', 'a@b.com', '2026-06-10', '2026-06-10')",
        );
        final row = await database
            .customSelect(
              'SELECT experience_division, orientation FROM users '
              "WHERE user_id = 'user-0001'",
            )
            .getSingle();
        expect(row.data['experience_division'], 'conservative');
        expect(row.data['orientation'], isNull);

        // An out-of-spectrum division is rejected by the CHECK constraint.
        expect(
          () => database.customStatement(
            "UPDATE users SET experience_division = 'anything-goes' "
            "WHERE user_id = 'user-0001'",
          ),
          throwsA(anything),
        );
      },
    );

    test(
      'partner stated_division is null until disclosed and constrained',
      () async {
        await database.customStatement(
          'INSERT INTO partners (user_id, display_name, is_current_partner) '
          "VALUES ('user-1', 'Alex', 1)",
        );
        final row = await database
            .customSelect(
              'SELECT stated_division, division_verified FROM partners '
              'LIMIT 1',
            )
            .getSingle();
        expect(row.data['stated_division'], isNull);
        expect(row.data['division_verified'], 0);

        await database.customStatement(
          "UPDATE partners SET stated_division = 'liberal', "
          'division_verified = 1',
        );
        expect(
          () => database.customStatement(
            "UPDATE partners SET stated_division = 'chartreuse'",
          ),
          throwsA(anything),
        );
      },
    );
  });
}
