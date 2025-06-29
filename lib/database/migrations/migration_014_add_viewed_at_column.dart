// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration to add viewedAt column to consent_sessions table
///
/// This column tracks when a session's details were viewed by the user,
/// which is needed for 'delete after reading' retention policies.
class Migration014AddViewedAtColumn {
  // Private constructor to prevent instantiation
  Migration014AddViewedAtColumn._();

  static Future<void> up(final Migrator m) async {
    debugPrint(
      'Migration 014: Adding viewedAt column to consent_sessions table',
    );

    try {
      // Check if column already exists (idempotent migration)
      final result = await m.database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();
      final existingColumns = result
          .map((final row) => row.data['name'] as String)
          .toSet();

      if (!existingColumns.contains('viewed_at')) {
        debugPrint('Migration 014: Adding viewed_at column');
        await m.database.customStatement(
          'ALTER TABLE consent_sessions ADD COLUMN viewed_at INTEGER',
        );
        debugPrint('Migration 014: viewed_at column added successfully');
      } else {
        debugPrint('Migration 014: viewed_at column already exists, skipping');
      }
    } catch (e) {
      debugPrint('Migration 014: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    // Note: SQLite doesn't support dropping columns directly
    // Would need to recreate table without the column
    debugPrint('Migration 014: Rollback not implemented for column removal');
  }
}
