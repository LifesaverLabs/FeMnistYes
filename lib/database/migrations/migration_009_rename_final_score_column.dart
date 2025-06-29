// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration 009: Rename final_score column to session_final_score in consent_sessions table
///
/// This migration adds a new session_final_score column and copies data from the existing
/// final_score column. SQLite doesn't support column renaming directly, so we add the new
/// column and migrate the data while keeping the old column for compatibility.
class Migration009RenameFinalScoreColumn {
  // Private constructor to prevent instantiation
  Migration009RenameFinalScoreColumn._();

  /// Execute the migration to add session_final_score column
  static Future<void> up(final Migrator m) async {
    try {
      debugPrint('Migration 009: Checking consent_sessions table structure...');

      // Check if session_final_score column already exists
      final result = await m.database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();

      final hasSessionFinalScore = result.any(
        (final row) => row.data['name'] == 'session_final_score',
      );
      final hasFinalScore = result.any(
        (final row) => row.data['name'] == 'final_score',
      );

      debugPrint(
        'Migration 009: has_session_final_score=$hasSessionFinalScore, has_final_score=$hasFinalScore',
      );

      if (!hasSessionFinalScore) {
        debugPrint('Migration 009: Adding session_final_score column...');

        // Add new column
        await m.database.customStatement('''
          ALTER TABLE consent_sessions 
          ADD COLUMN session_final_score INTEGER CHECK (session_final_score >= 0 AND session_final_score <= 200)
        ''');

        if (hasFinalScore) {
          debugPrint(
            'Migration 009: Copying data from final_score to session_final_score...',
          );

          // Copy data from old column to new column
          await m.database.customStatement('''
            UPDATE consent_sessions 
            SET session_final_score = final_score 
          ''');
        } else {
          debugPrint(
            'Migration 009: No final_score column found, setting default values...',
          );

          // Set default values for existing records
          await m.database.customStatement('''
            UPDATE consent_sessions 
            SET session_final_score = initial_score 
            WHERE session_final_score IS NULL
          ''');
        }
      } else {
        debugPrint(
          'Migration 009: session_final_score column already exists, skipping...',
        );
      }

      debugPrint('Migration 009: Completed successfully');
    } catch (e) {
      debugPrint('Migration 009: Failed with error: $e');
      rethrow;
    }
  }

  /// Rollback migration (removes session_final_score column)
  /// Note: This requires recreating the table in SQLite
  static Future<void> down(final Migrator m) async {
    try {
      debugPrint(
        'Migration 009: Rolling back - this will recreate the consent_sessions table...',
      );

      // Create temporary table without session_final_score
      await m.database.customStatement('''
        CREATE TABLE consent_sessions_temp (
          session_id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          consent_mode TEXT CHECK (consent_mode IN ('Fast Bystander', 'Complete Consent', 'Healthy Consent')),
          practice_mode BOOLEAN DEFAULT FALSE,
          initial_score INTEGER CHECK (initial_score >= 0 AND initial_score <= 200),
          final_score INTEGER CHECK (final_score >= 0 AND final_score <= 200),
          session_low INTEGER CHECK (session_low >= 0 AND session_low <= 200),
          start_time DATETIME NOT NULL,
          end_time DATETIME NOT NULL,
          duration_ms INTEGER CHECK (duration_ms >= 0),
          location_id INTEGER,
          notes TEXT,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users(user_id),
          FOREIGN KEY (location_id) REFERENCES geo_locations(location_id)
        )
      ''');

      // Copy data back (excluding session_final_score)
      await m.database.customStatement('''
        INSERT INTO consent_sessions_temp 
        SELECT session_id, user_id, consent_mode, practice_mode, initial_score, 
               final_score, session_low, start_time, end_time, duration_ms, 
               location_id, notes, created_at
        FROM consent_sessions
      ''');

      // Replace original table
      await m.database.customStatement('DROP TABLE consent_sessions');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions_temp RENAME TO consent_sessions',
      );

      // Recreate indexes
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_consent_sessions_user_id ON consent_sessions(user_id)',
      );
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_consent_sessions_start_time ON consent_sessions(start_time)',
      );

      debugPrint('Migration 009: Rollback completed successfully');
    } catch (e) {
      debugPrint('Migration 009: Rollback failed: $e');
      rethrow;
    }
  }
}
