// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration for the Partner Proximity & Green Mode feature (APP-306).
///
/// Adds proximity calibration/opt-in columns to partner_devices and the
/// proceptivity tables (status + weekly schedule). Stores opt-in flags,
/// the pairing-time RSSI calibration constant, and proceptivity state
/// only — never zones, RSSI samples, or key material.
class Migration019AddPartnerProximity {
  Migration019AddPartnerProximity._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 019: Starting - partner proximity & proceptivity');

    try {
      // partner_devices additions (idempotent per column).
      final deviceInfo = await m.database
          .customSelect('PRAGMA table_info(partner_devices)')
          .get();
      final deviceColumns = deviceInfo
          .map((final row) => row.data['name'] as String)
          .toSet();

      const deviceAdditions = {
        'reference_rssi': 'INTEGER',
        'proximity_opt_in': 'INTEGER NOT NULL DEFAULT 0',
        'partner_opt_in_seen': 'INTEGER',
        'partner_opt_in_seen_at': 'TEXT',
        'partner_platform': 'TEXT',
      };
      for (final entry in deviceAdditions.entries) {
        if (!deviceColumns.contains(entry.key)) {
          debugPrint('Migration 019: Adding partner_devices.${entry.key}');
          await m.database.customStatement(
            'ALTER TABLE partner_devices ADD COLUMN ${entry.key} '
            '${entry.value}',
          );
        } else {
          debugPrint(
            'Migration 019: partner_devices.${entry.key} exists, skipping',
          );
        }
      }

      // Proceptivity state, one row per partner.
      await m.database.customStatement('''
        CREATE TABLE IF NOT EXISTS proceptivity_states (
          state_id INTEGER PRIMARY KEY AUTOINCREMENT,
          partner_id INTEGER NOT NULL UNIQUE REFERENCES partners(partner_id),
          my_status TEXT NOT NULL DEFAULT 'red'
            CHECK (my_status IN ('dark_green','light_green','yellow','red')),
          my_status_mode TEXT NOT NULL DEFAULT 'manual'
            CHECK (my_status_mode IN ('manual','schedule')),
          manual_expires_at TEXT,
          my_status_updated_at TEXT,
          partner_status TEXT
            CHECK (partner_status IS NULL OR partner_status IN
              ('dark_green','light_green','yellow','red')),
          partner_status_updated_at TEXT,
          last_suggestion_at TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      // Weekly recurring green windows, each with its own intensity.
      await m.database.customStatement('''
        CREATE TABLE IF NOT EXISTS proceptivity_schedules (
          schedule_id INTEGER PRIMARY KEY AUTOINCREMENT,
          partner_id INTEGER NOT NULL REFERENCES partners(partner_id),
          day_of_week INTEGER NOT NULL
            CHECK (day_of_week BETWEEN 0 AND 6),
          start_minute INTEGER NOT NULL
            CHECK (start_minute BETWEEN 0 AND 1439),
          end_minute INTEGER NOT NULL
            CHECK (end_minute BETWEEN 1 AND 1440),
          window_status TEXT NOT NULL DEFAULT 'light_green'
            CHECK (window_status IN ('dark_green','light_green')),
          is_active INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_proceptivity_schedules_partner '
        'ON proceptivity_schedules(partner_id)',
      );

      debugPrint('Migration 019: Completed successfully');
    } catch (e) {
      debugPrint('Migration 019: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint('Migration 019: Rollback - dropping proceptivity tables');
    await m.database.customStatement(
      'DROP TABLE IF EXISTS proceptivity_schedules',
    );
    await m.database.customStatement(
      'DROP TABLE IF EXISTS proceptivity_states',
    );
    // The partner_devices columns are nullable/defaulted; SQLite cannot
    // drop columns without a table rebuild, so they intentionally remain.
  }
}
