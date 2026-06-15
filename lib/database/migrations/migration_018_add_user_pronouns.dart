// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration to add preferred_pronouns column to users table
///
/// This adds support for storing user pronouns (he/him, she/her, they/them)
/// which can be auto-selected based on gender selection during onboarding.
class Migration018AddUserPronouns {
  // Private constructor to prevent instantiation
  Migration018AddUserPronouns._();

  static Future<void> up(final Migrator m) async {
    debugPrint(
      'Migration 018: Starting - Adding preferred_pronouns to users table',
    );

    try {
      // Check existing table structure BEFORE making changes
      final result = await m.database
          .customSelect('PRAGMA table_info(users)')
          .get();
      final existingColumns = result
          .map((final row) => row.data['name'] as String)
          .toSet();

      debugPrint(
        'Migration 018: Existing columns in users table: $existingColumns',
      );

      // Only add column if it doesn't exist (idempotent)
      if (!existingColumns.contains('preferred_pronouns')) {
        debugPrint('Migration 018: Adding preferred_pronouns column');
        await m.database.customStatement(
          'ALTER TABLE users ADD COLUMN preferred_pronouns TEXT',
        );
        debugPrint(
          'Migration 018: preferred_pronouns column added successfully',
        );
      } else {
        debugPrint(
          'Migration 018: preferred_pronouns column already exists, skipping',
        );
      }

      debugPrint('Migration 018: Completed successfully');
    } catch (e) {
      debugPrint('Migration 018: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint(
      'Migration 018: Rollback - SQLite does not support DROP COLUMN directly',
    );
    // SQLite doesn't support DROP COLUMN easily, would require table recreation
    // This is intentionally left as a no-op since the column is nullable
  }
}
