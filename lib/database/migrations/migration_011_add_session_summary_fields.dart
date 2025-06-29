// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration 011: Add session summary fields to consent_sessions table
///
/// This migration adds user_rated_final_score, partner_rated_final_score,
/// time_weighted_score, and condom_breakage_check columns to support
/// database-driven SessionSummaryScreen functionality.
class Migration011AddSessionSummaryFields {
  // Private constructor to prevent instantiation
  Migration011AddSessionSummaryFields._();

  /// Execute the migration to add session summary fields
  static Future<void> up(final Migrator m) async {
    try {
      debugPrint('Migration 011: Adding session summary fields...');

      // Check existing table structure
      final result = await m.database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();

      final existingColumns = result
          .map((final row) => row.data['name'] as String)
          .toSet();
      debugPrint(
        'Migration 011: Existing columns: ${existingColumns.toList()}',
      );

      // Add user_rated_final_score column if it doesn't exist
      if (!existingColumns.contains('user_rated_final_score')) {
        debugPrint('Migration 011: Adding user_rated_final_score column...');
        await m.database.customStatement('''
          ALTER TABLE consent_sessions 
          ADD COLUMN user_rated_final_score INTEGER
          CHECK (user_rated_final_score IS NULL OR (user_rated_final_score >= 0 AND user_rated_final_score <= 200))
        ''');
        debugPrint(
          'Migration 011: user_rated_final_score column added successfully',
        );
      } else {
        debugPrint(
          'Migration 011: user_rated_final_score column already exists',
        );
      }

      // Add partner_rated_final_score column if it doesn't exist
      if (!existingColumns.contains('partner_rated_final_score')) {
        debugPrint('Migration 011: Adding partner_rated_final_score column...');
        await m.database.customStatement('''
          ALTER TABLE consent_sessions 
          ADD COLUMN partner_rated_final_score INTEGER
          CHECK (partner_rated_final_score IS NULL OR (partner_rated_final_score >= 0 AND partner_rated_final_score <= 200))
        ''');
        debugPrint(
          'Migration 011: partner_rated_final_score column added successfully',
        );
      } else {
        debugPrint(
          'Migration 011: partner_rated_final_score column already exists',
        );
      }

      // Add time_weighted_score column if it doesn't exist
      if (!existingColumns.contains('time_weighted_score')) {
        debugPrint('Migration 011: Adding time_weighted_score column...');
        await m.database.customStatement('''
          ALTER TABLE consent_sessions 
          ADD COLUMN time_weighted_score REAL
          CHECK (time_weighted_score IS NULL OR (time_weighted_score >= 0 AND time_weighted_score <= 200))
        ''');
        debugPrint(
          'Migration 011: time_weighted_score column added successfully',
        );
      } else {
        debugPrint('Migration 011: time_weighted_score column already exists');
      }

      // Add condom_breakage_check column if it doesn't exist
      if (!existingColumns.contains('condom_breakage_check')) {
        debugPrint('Migration 011: Adding condom_breakage_check column...');
        await m.database.customStatement('''
          ALTER TABLE consent_sessions 
          ADD COLUMN condom_breakage_check TEXT
          CHECK (condom_breakage_check IN ('checked', 'not_used'))
        ''');
        debugPrint(
          'Migration 011: condom_breakage_check column added successfully',
        );
      } else {
        debugPrint(
          'Migration 011: condom_breakage_check column already exists',
        );
      }

      // Verify all columns were added by re-checking table structure
      final afterResult = await m.database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();
      final afterColumns = afterResult
          .map((final row) => row.data['name'] as String)
          .toSet();
      debugPrint('Migration 011: Final columns: ${afterColumns.toList()}');

      debugPrint('Migration 011: Completed successfully');
    } catch (e) {
      debugPrint('Migration 011: Failed with error: $e');
      rethrow;
    }
  }

  /// Rollback migration (removes session summary columns)
  /// Note: This requires recreating the table in SQLite
  static Future<void> down(final Migrator m) async {
    try {
      debugPrint(
        'Migration 011: Rolling back - recreating consent_sessions table...',
      );

      // Create temporary table without the new columns
      await m.database.customStatement('''
        CREATE TABLE consent_sessions_temp (
          session_id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          consent_mode TEXT NOT NULL CHECK (consent_mode IN ('Fast Bystander', 'Complete Consent', 'Healthy Consent')),
          practice_mode BOOLEAN DEFAULT FALSE,
          initial_score INTEGER NOT NULL CHECK (initial_score >= 0 AND initial_score <= 200),
          session_final_score INTEGER NOT NULL CHECK (session_final_score >= 0 AND session_final_score <= 200),
          session_low INTEGER NOT NULL CHECK (session_low >= 0 AND session_low <= 200),
          start_time DATETIME NOT NULL,
          end_time DATETIME NOT NULL,
          duration_ms INTEGER NOT NULL CHECK (duration_ms >= 0),
          location_id INTEGER,
          notes TEXT,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Copy data back (excluding the new columns)
      await m.database.customStatement('''
        INSERT INTO consent_sessions_temp 
        SELECT session_id, user_id, consent_mode, practice_mode, initial_score,
               session_final_score, session_low, start_time, end_time, duration_ms,
               location_id, notes, created_at
        FROM consent_sessions
      ''');

      // Replace original table
      await m.database.customStatement('DROP TABLE consent_sessions');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions_temp RENAME TO consent_sessions',
      );

      debugPrint('Migration 011: Rollback completed successfully');
    } catch (e) {
      debugPrint('Migration 011: Rollback failed: $e');
      rethrow;
    }
  }
}
