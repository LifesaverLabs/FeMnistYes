// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration for cheating-aware pairing (APP-308).
///
/// Unpairing stops being silent: we record when this user last unpaired
/// (users.last_unpaired_at), what a new partner disclosed about their own
/// recent unpair at pairing time (partners.disclosed_last_unpair_at), and
/// when each paired device was explicitly unpaired
/// (partner_devices.unpaired_at — previously only inferable from the
/// is_active flip).
///
/// All three default to NULL: no history is invented for existing rows.
/// Local-only values; the only thing that ever leaves the device is the
/// user's own last-unpair timestamp, sent E2EE to a new partner during
/// pairing (PRD FR-5).
class Migration021AddCheatingAwarePairing {
  Migration021AddCheatingAwarePairing._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 021: Starting - cheating-aware pairing');

    try {
      const additionsByTable = {
        'users': {'last_unpaired_at': 'TEXT'},
        'partners': {'disclosed_last_unpair_at': 'TEXT'},
        'partner_devices': {'unpaired_at': 'TEXT'},
      };

      for (final table in additionsByTable.entries) {
        final info = await m.database
            .customSelect('PRAGMA table_info(${table.key})')
            .get();
        final columns = info
            .map((final row) => row.data['name'] as String)
            .toSet();

        for (final column in table.value.entries) {
          if (!columns.contains(column.key)) {
            debugPrint('Migration 021: Adding ${table.key}.${column.key}');
            await m.database.customStatement(
              'ALTER TABLE ${table.key} '
              'ADD COLUMN ${column.key} ${column.value}',
            );
          } else {
            debugPrint(
              'Migration 021: ${table.key}.${column.key} exists, skipping',
            );
          }
        }
      }

      debugPrint('Migration 021: Completed successfully');
    } catch (e) {
      debugPrint('Migration 021: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint('Migration 021: Rollback');
    // All added columns are nullable; SQLite cannot drop columns without a
    // table rebuild, so they intentionally remain.
  }
}
