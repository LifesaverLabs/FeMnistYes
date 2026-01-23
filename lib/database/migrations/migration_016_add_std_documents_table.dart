// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration to add STD test document storage tables
///
/// This migration adds two new tables:
/// 1. std_test_documents - Stores uploaded STD test PDF documents with results
/// 2. std_test_reminder_settings - User preferences for STD test reminders
class Migration016AddStdDocumentsTables {
  // Private constructor to prevent instantiation
  Migration016AddStdDocumentsTables._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 016: Starting - Adding STD documents tables');

    try {
      // Check existing tables to ensure idempotency
      final existingTables = await m.database
          .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
          .get();
      final tableNames = existingTables
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Create std_test_documents table if it doesn't exist
      if (!tableNames.contains('std_test_documents')) {
        debugPrint('Migration 016: Creating std_test_documents table');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS std_test_documents (
            document_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
            file_name TEXT NOT NULL CHECK(length(file_name) >= 1 AND length(file_name) <= 255),
            file_path TEXT NOT NULL,
            file_size_bytes INTEGER NOT NULL CHECK(file_size_bytes >= 0),
            test_date TEXT NOT NULL,
            healthcare_visit_date TEXT NOT NULL,
            test_results_json TEXT NOT NULL,
            attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
            attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
            attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
            attestation_accepted_at TEXT,
            created_at TEXT NOT NULL DEFAULT (datetime('now')),
            updated_at TEXT NOT NULL DEFAULT (datetime('now'))
          )
        ''');

        // Create indexes for std_test_documents
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
          ON std_test_documents(user_id)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_test_date
          ON std_test_documents(test_date)
        ''');

        debugPrint('Migration 016: std_test_documents table created');
      } else {
        debugPrint(
          'Migration 016: std_test_documents table already exists',
        );
      }

      // Create std_test_reminder_settings table if it doesn't exist
      if (!tableNames.contains('std_test_reminder_settings')) {
        debugPrint('Migration 016: Creating std_test_reminder_settings table');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS std_test_reminder_settings (
            setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL UNIQUE CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
            reminder_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_frequency_days INTEGER NOT NULL DEFAULT 90 CHECK(reminder_frequency_days >= 1),
            last_reminder_sent TEXT,
            next_reminder_date TEXT,
            created_at TEXT NOT NULL DEFAULT (datetime('now')),
            updated_at TEXT NOT NULL DEFAULT (datetime('now'))
          )
        ''');

        // Create index for std_test_reminder_settings
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_user
          ON std_test_reminder_settings(user_id)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_next_reminder
          ON std_test_reminder_settings(next_reminder_date)
        ''');

        debugPrint('Migration 016: std_test_reminder_settings table created');
      } else {
        debugPrint(
          'Migration 016: std_test_reminder_settings table already exists',
        );
      }

      // Verify tables were created successfully
      final verifyTables = await m.database
          .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
          .get();
      final finalTableNames = verifyTables
          .map((final row) => row.data['name'] as String)
          .toSet();

      if (!finalTableNames.contains('std_test_documents')) {
        debugPrint(
          'Migration 016: CRITICAL - std_test_documents table was not created!',
        );
        debugPrint('Migration 016: Tables found: $finalTableNames');
        throw Exception(
          'Migration 016 failed: std_test_documents table was not created',
        );
      }

      if (!finalTableNames.contains('std_test_reminder_settings')) {
        debugPrint(
          'Migration 016: CRITICAL - std_test_reminder_settings table was not created!',
        );
        throw Exception(
          'Migration 016 failed: std_test_reminder_settings table was not created',
        );
      }

      debugPrint('Migration 016: Completed successfully');
      debugPrint('Migration 016: Verified tables exist: std_test_documents, std_test_reminder_settings');
    } catch (e) {
      debugPrint('Migration 016: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint(
      'Migration 016: Rolling back - Removing STD documents tables',
    );

    try {
      // Drop tables
      await m.database.customStatement(
        'DROP TABLE IF EXISTS std_test_reminder_settings',
      );
      await m.database.customStatement(
        'DROP TABLE IF EXISTS std_test_documents',
      );

      debugPrint('Migration 016: Rollback completed');
    } catch (e) {
      debugPrint('Migration 016: Rollback error - $e');
      rethrow;
    }
  }
}
