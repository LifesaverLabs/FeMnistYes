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

  group('Migration 019 schema', () {
    test('schema version includes migration 019', () {
      expect(DatabaseConfig.currentSchemaVersion, greaterThanOrEqualTo(19));
    });

    test('fresh installs get the proximity columns and tables', () async {
      final deviceColumns = await columnsOf('partner_devices');
      expect(
        deviceColumns,
        containsAll([
          'reference_rssi',
          'proximity_opt_in',
          'partner_opt_in_seen',
          'partner_opt_in_seen_at',
          'partner_platform',
        ]),
      );

      final stateColumns = await columnsOf('proceptivity_states');
      expect(
        stateColumns,
        containsAll([
          'partner_id',
          'my_status',
          'my_status_mode',
          'manual_expires_at',
          'partner_status',
          'last_suggestion_at',
        ]),
      );

      final scheduleColumns = await columnsOf('proceptivity_schedules');
      expect(
        scheduleColumns,
        containsAll([
          'partner_id',
          'day_of_week',
          'start_minute',
          'end_minute',
          'window_status',
          'is_active',
        ]),
      );
    });

    test(
      'the migration is idempotent: running twice changes nothing',
      () async {
        final migrator = database.createMigrator();

        await Migration019AddPartnerProximity.up(migrator);
        await Migration019AddPartnerProximity.up(migrator);

        // No duplicate columns and the tables still exist exactly once.
        final deviceColumns = await database
            .customSelect('PRAGMA table_info(partner_devices)')
            .get();
        final names = deviceColumns
            .map((final row) => row.data['name'] as String)
            .toList();
        expect(
          names.toSet().length,
          names.length,
          reason: 'duplicate columns after double-run',
        );

        final tables = await database
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' "
              "AND name LIKE 'proceptivity_%'",
            )
            .get();
        expect(tables, hasLength(2));
      },
    );

    test(
      'schedule windows are constrained to valid days and intensities',
      () async {
        await database.customStatement(
          'INSERT INTO partners (user_id, display_name, is_current_partner) '
          "VALUES ('user-1', 'Alex', 1)",
        );
        // A valid window inserts.
        await database.customStatement(
          'INSERT INTO proceptivity_schedules (partner_id, day_of_week, '
          'start_minute, end_minute, window_status, created_at, updated_at) '
          "VALUES (1, 4, 1200, 1380, 'dark_green', '2026-06-10', '2026-06-10')",
        );
        // Day 7 violates the 0-6 CHECK.
        expect(
          () => database.customStatement(
            'INSERT INTO proceptivity_schedules (partner_id, day_of_week, '
            'start_minute, end_minute, window_status, created_at, updated_at) '
            "VALUES (1, 7, 0, 60, 'dark_green', '2026-06-10', '2026-06-10')",
          ),
          throwsA(anything),
        );
        // Yellow is not a window intensity.
        expect(
          () => database.customStatement(
            'INSERT INTO proceptivity_schedules (partner_id, day_of_week, '
            'start_minute, end_minute, window_status, created_at, updated_at) '
            "VALUES (1, 1, 0, 60, 'yellow', '2026-06-10', '2026-06-10')",
          ),
          throwsA(anything),
        );
      },
    );

    test('proceptivity status values are constrained', () async {
      await database.customStatement(
        'INSERT INTO partners (user_id, display_name, is_current_partner) '
        "VALUES ('user-1', 'Alex', 1)",
      );
      // A valid four-step status inserts fine.
      await database.customStatement(
        'INSERT INTO proceptivity_states '
        '(partner_id, my_status, created_at, updated_at) '
        "VALUES (1, 'dark_green', '2026-06-10', '2026-06-10')",
      );
      // An invalid status is rejected by the CHECK constraint.
      expect(
        () => database.customStatement(
          'INSERT INTO proceptivity_states '
          '(partner_id, my_status, created_at, updated_at) '
          "VALUES (2, 'chartreuse', '2026-06-10', '2026-06-10')",
        ),
        throwsA(anything),
      );
    });
  });
}
