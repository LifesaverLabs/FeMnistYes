// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration for Experience Divisions & Couple Configuration (APP-307).
///
/// Users gain an optional sexual orientation and a required experience
/// division (defaulting to 'conservative' — absence of information
/// narrows, never widens, per the PRD's conservative-mixture rule).
/// Partners gain an optional gender plus the division the partner stated,
/// with a verified flag (1 = received over the sealed pairing channel,
/// 0 = manually recorded "as told to you").
///
/// These values are local-only: never written to the cloud relay, the BLE
/// advertisement, logs, or analytics.
class Migration020AddExperiencePreferences {
  Migration020AddExperiencePreferences._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 020: Starting - experience preferences');

    try {
      // users additions (idempotent per column).
      final userInfo = await m.database
          .customSelect('PRAGMA table_info(users)')
          .get();
      final userColumns = userInfo
          .map((final row) => row.data['name'] as String)
          .toSet();

      const userAdditions = {
        'orientation': 'TEXT',
        'experience_division': "TEXT NOT NULL DEFAULT 'conservative'",
      };
      for (final entry in userAdditions.entries) {
        if (!userColumns.contains(entry.key)) {
          debugPrint('Migration 020: Adding users.${entry.key}');
          await m.database.customStatement(
            'ALTER TABLE users ADD COLUMN ${entry.key} ${entry.value}',
          );
        } else {
          debugPrint('Migration 020: users.${entry.key} exists, skipping');
        }
      }

      // partners additions (idempotent per column).
      final partnerInfo = await m.database
          .customSelect('PRAGMA table_info(partners)')
          .get();
      final partnerColumns = partnerInfo
          .map((final row) => row.data['name'] as String)
          .toSet();

      const partnerAdditions = {
        'gender': 'TEXT',
        'stated_division': 'TEXT',
        'division_verified': 'INTEGER NOT NULL DEFAULT 0',
        'division_disclosed_at': 'TEXT',
      };
      for (final entry in partnerAdditions.entries) {
        if (!partnerColumns.contains(entry.key)) {
          debugPrint('Migration 020: Adding partners.${entry.key}');
          await m.database.customStatement(
            'ALTER TABLE partners ADD COLUMN ${entry.key} ${entry.value}',
          );
        } else {
          debugPrint('Migration 020: partners.${entry.key} exists, skipping');
        }
      }

      debugPrint('Migration 020: Completed successfully');
    } catch (e) {
      debugPrint('Migration 020: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint('Migration 020: Rollback');
    // All added columns are nullable or defaulted; SQLite cannot drop
    // columns without a table rebuild, so they intentionally remain.
  }
}
