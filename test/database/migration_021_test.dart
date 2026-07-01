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

  group('Migration 021 schema (cheating-aware pairing, APP-308)', () {
    test('schema version is at least 21', () {
      expect(DatabaseConfig.currentSchemaVersion, greaterThanOrEqualTo(21));
    });

    test('fresh installs get the cheating-aware columns', () async {
      expect(await columnsOf('users'), contains('last_unpaired_at'));
      expect(await columnsOf('partners'), contains('disclosed_last_unpair_at'));
      expect(await columnsOf('partner_devices'), contains('unpaired_at'));
    });

    test(
      'the migration is idempotent: running twice changes nothing',
      () async {
        final migrator = database.createMigrator();

        await Migration021AddCheatingAwarePairing.up(migrator);
        await Migration021AddCheatingAwarePairing.up(migrator);

        for (final table in ['users', 'partners', 'partner_devices']) {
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

    test('all new columns default to null — no history invented', () async {
      await database.customStatement(
        'INSERT INTO users (user_id, user_state, first_name, last_name, '
        'display_name, age, date_of_birth, gender, email, created_at, '
        "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
        "'2000-01-01', 'OTHER', 'a@b.com', '2026-07-01', '2026-07-01')",
      );
      await database.customStatement(
        'INSERT INTO partners (user_id, display_name, is_current_partner) '
        "VALUES ('user-0001', 'Alex', 1)",
      );

      final user = await database
          .customSelect('SELECT last_unpaired_at FROM users LIMIT 1')
          .getSingle();
      expect(user.data['last_unpaired_at'], isNull);

      final partner = await database
          .customSelect('SELECT disclosed_last_unpair_at FROM partners LIMIT 1')
          .getSingle();
      expect(partner.data['disclosed_last_unpair_at'], isNull);
    });
  });
}
