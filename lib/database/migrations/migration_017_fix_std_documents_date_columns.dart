// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration to fix STD documents table date columns
///
/// Migration 016 incorrectly created date columns as TEXT type,
/// but Drift expects INTEGER (Unix timestamps) for DateTimeColumn.
/// This migration recreates the tables with correct column types.
class Migration017FixStdDocumentsDateColumns {
  // Private constructor to prevent instantiation
  Migration017FixStdDocumentsDateColumns._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 017: Starting - Fixing STD documents date columns');

    try {
      // Check if tables exist
      final existingTables = await m.database
          .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
          .get();
      final tableNames = existingTables
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Fix std_test_documents table
      if (tableNames.contains('std_test_documents')) {
        debugPrint(
          'Migration 017: Recreating std_test_documents with correct date types',
        );

        // Check if we have any existing data
        final existingDocs = await m.database
            .customSelect('SELECT COUNT(*) as count FROM std_test_documents')
            .getSingle();
        final docCount = existingDocs.data['count'] as int;
        debugPrint('Migration 017: Found $docCount existing documents');

        if (docCount > 0) {
          // Migrate existing data
          debugPrint('Migration 017: Migrating existing data...');

          // Create new table with correct schema
          await m.database.customStatement('''
            CREATE TABLE std_test_documents_new (
              document_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              file_name TEXT NOT NULL CHECK(length(file_name) >= 1 AND length(file_name) <= 255),
              file_path TEXT NOT NULL,
              file_size_bytes INTEGER NOT NULL CHECK(file_size_bytes >= 0),
              test_date INTEGER NOT NULL,
              healthcare_visit_date INTEGER NOT NULL,
              test_results_json TEXT NOT NULL,
              attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
              attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
              attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
              attestation_accepted_at INTEGER,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');

          // Copy data, converting TEXT dates to INTEGER timestamps
          // strftime('%s', date) converts ISO date to Unix timestamp in seconds
          await m.database.customStatement('''
            INSERT INTO std_test_documents_new (
              document_id, user_id, file_name, file_path, file_size_bytes,
              test_date, healthcare_visit_date, test_results_json,
              attestation_saw_healthcare_worker, attestation_took_recommended_tests,
              attestation_accurate_summary, attestation_accepted_at,
              created_at, updated_at
            )
            SELECT
              document_id, user_id, file_name, file_path, file_size_bytes,
              CAST(strftime('%s', test_date) AS INTEGER),
              CAST(strftime('%s', healthcare_visit_date) AS INTEGER),
              test_results_json,
              attestation_saw_healthcare_worker, attestation_took_recommended_tests,
              attestation_accurate_summary,
              CASE WHEN attestation_accepted_at IS NOT NULL
                   THEN CAST(strftime('%s', attestation_accepted_at) AS INTEGER)
                   ELSE NULL END,
              CAST(strftime('%s', created_at) AS INTEGER),
              CAST(strftime('%s', updated_at) AS INTEGER)
            FROM std_test_documents
          ''');

          // Drop old table and rename new one
          await m.database.customStatement('DROP TABLE std_test_documents');
          await m.database.customStatement(
            'ALTER TABLE std_test_documents_new RENAME TO std_test_documents',
          );
        } else {
          // No data, just drop and recreate
          await m.database.customStatement('DROP TABLE std_test_documents');
          await m.database.customStatement('''
            CREATE TABLE std_test_documents (
              document_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              file_name TEXT NOT NULL CHECK(length(file_name) >= 1 AND length(file_name) <= 255),
              file_path TEXT NOT NULL,
              file_size_bytes INTEGER NOT NULL CHECK(file_size_bytes >= 0),
              test_date INTEGER NOT NULL,
              healthcare_visit_date INTEGER NOT NULL,
              test_results_json TEXT NOT NULL,
              attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
              attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
              attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
              attestation_accepted_at INTEGER,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
        }

        // Recreate indexes
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
          ON std_test_documents(user_id)
        ''');
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_test_date
          ON std_test_documents(test_date)
        ''');

        debugPrint('Migration 017: std_test_documents table fixed');
      }

      // Fix std_test_reminder_settings table
      if (tableNames.contains('std_test_reminder_settings')) {
        debugPrint(
          'Migration 017: Recreating std_test_reminder_settings with correct date types',
        );

        // Check if we have any existing data
        final existingSettings = await m.database
            .customSelect(
              'SELECT COUNT(*) as count FROM std_test_reminder_settings',
            )
            .getSingle();
        final settingsCount = existingSettings.data['count'] as int;
        debugPrint(
          'Migration 017: Found $settingsCount existing reminder settings',
        );

        if (settingsCount > 0) {
          // Migrate existing data
          debugPrint('Migration 017: Migrating existing reminder settings...');

          // Create new table with correct schema
          await m.database.customStatement('''
            CREATE TABLE std_test_reminder_settings_new (
              setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL UNIQUE CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              reminder_enabled INTEGER NOT NULL DEFAULT 1,
              reminder_frequency_days INTEGER NOT NULL DEFAULT 90 CHECK(reminder_frequency_days >= 1),
              last_reminder_sent INTEGER,
              next_reminder_date INTEGER,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');

          // Copy data, converting TEXT dates to INTEGER timestamps
          await m.database.customStatement('''
            INSERT INTO std_test_reminder_settings_new (
              setting_id, user_id, reminder_enabled, reminder_frequency_days,
              last_reminder_sent, next_reminder_date, created_at, updated_at
            )
            SELECT
              setting_id, user_id, reminder_enabled, reminder_frequency_days,
              CASE WHEN last_reminder_sent IS NOT NULL
                   THEN CAST(strftime('%s', last_reminder_sent) AS INTEGER)
                   ELSE NULL END,
              CASE WHEN next_reminder_date IS NOT NULL
                   THEN CAST(strftime('%s', next_reminder_date) AS INTEGER)
                   ELSE NULL END,
              CAST(strftime('%s', created_at) AS INTEGER),
              CAST(strftime('%s', updated_at) AS INTEGER)
            FROM std_test_reminder_settings
          ''');

          // Drop old table and rename new one
          await m.database.customStatement(
            'DROP TABLE std_test_reminder_settings',
          );
          await m.database.customStatement(
            'ALTER TABLE std_test_reminder_settings_new RENAME TO std_test_reminder_settings',
          );
        } else {
          // No data, just drop and recreate
          await m.database.customStatement(
            'DROP TABLE std_test_reminder_settings',
          );
          await m.database.customStatement('''
            CREATE TABLE std_test_reminder_settings (
              setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL UNIQUE CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              reminder_enabled INTEGER NOT NULL DEFAULT 1,
              reminder_frequency_days INTEGER NOT NULL DEFAULT 90 CHECK(reminder_frequency_days >= 1),
              last_reminder_sent INTEGER,
              next_reminder_date INTEGER,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
        }

        // Recreate indexes
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_user
          ON std_test_reminder_settings(user_id)
        ''');
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_next_reminder
          ON std_test_reminder_settings(next_reminder_date)
        ''');

        debugPrint('Migration 017: std_test_reminder_settings table fixed');
      }

      debugPrint('Migration 017: Completed successfully');
    } catch (e) {
      debugPrint('Migration 017: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint(
      'Migration 017: Rollback not supported - would lose data precision',
    );
    // Rolling back would require converting INTEGER back to TEXT
    // which could lose precision. Not implementing rollback.
  }
}
