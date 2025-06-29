// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration 010: Add display_name column to conflict_recordings table
///
/// This migration adds a display_name column to store human-readable names
/// for conflict recordings like 'Red Light Conflict Recording' instead of
/// showing cryptic filenames to users.
class Migration010AddConflictRecordingDisplayName {
  // Private constructor to prevent instantiation
  Migration010AddConflictRecordingDisplayName._();

  /// Execute the migration to add display_name column
  static Future<void> up(final Migrator m) async {
    try {
      debugPrint(
        'Migration 010: Checking conflict_recordings table structure...',
      );

      // Check if display_name column already exists
      final result = await m.database
          .customSelect('PRAGMA table_info(conflict_recordings)')
          .get();

      final hasDisplayName = result.any(
        (final row) => row.data['name'] == 'display_name',
      );

      debugPrint('Migration 010: has_display_name=$hasDisplayName');

      if (!hasDisplayName) {
        debugPrint('Migration 010: Adding display_name column...');

        // Add new column with default value
        await m.database.customStatement('''
          ALTER TABLE conflict_recordings 
          ADD COLUMN display_name TEXT DEFAULT 'Conflict Recording'
        ''');

        // Update existing records to have the default display name
        await m.database.customStatement('''
          UPDATE conflict_recordings 
          SET display_name = 'Conflict Recording' 
          WHERE display_name IS NULL
        ''');

        debugPrint(
          'Migration 010: Updated existing records with default display names',
        );
      } else {
        debugPrint(
          'Migration 010: display_name column already exists, skipping...',
        );
      }

      debugPrint('Migration 010: Completed successfully');
    } catch (e) {
      debugPrint('Migration 010: Failed with error: $e');
      rethrow;
    }
  }

  /// Rollback migration (removes display_name column)
  /// Note: This requires recreating the table in SQLite
  static Future<void> down(final Migrator m) async {
    try {
      debugPrint(
        'Migration 010: Rolling back - this will recreate the conflict_recordings table...',
      );

      // Create temporary table without display_name
      await m.database.customStatement('''
        CREATE TABLE conflict_recordings_temp (
          recording_id INTEGER PRIMARY KEY AUTOINCREMENT,
          session_id TEXT NOT NULL,
          file_path TEXT NOT NULL,
          recording_start DATETIME NOT NULL,
          recording_end DATETIME,
          file_size_bytes INTEGER CHECK (file_size_bytes >= 0),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Copy data back (excluding display_name)
      await m.database.customStatement('''
        INSERT INTO conflict_recordings_temp 
        SELECT recording_id, session_id, file_path, recording_start, 
               recording_end, file_size_bytes, created_at
        FROM conflict_recordings
      ''');

      // Replace original table
      await m.database.customStatement('DROP TABLE conflict_recordings');
      await m.database.customStatement(
        'ALTER TABLE conflict_recordings_temp RENAME TO conflict_recordings',
      );

      // Recreate indexes
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_conflict_recordings_session_id ON conflict_recordings(session_id)',
      );

      debugPrint('Migration 010: Rollback completed successfully');
    } catch (e) {
      debugPrint('Migration 010: Rollback failed: $e');
      rethrow;
    }
  }
}
