// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration to add consent history retention features
///
/// This migration adds:
/// 1. Retention fields to ConsentSessions table
/// 2. New tables for partner relationships, session follow-up data, and user retention preferences
/// 3. Support for configurable data retention policies
///
/// IMPORTANT: This migration is IDEMPOTENT - it can be run multiple times safely
class Migration013AddConsentHistoryRetention {
  // Private constructor to prevent instantiation
  Migration013AddConsentHistoryRetention._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 013: Adding consent history retention features...');

    // 1. Add retention fields to ConsentSessions table
    await _addRetentionFieldsToConsentSessions(m);

    // 2. Create partner_relationships table
    await _createPartnerRelationshipsTable(m);

    // 3. Create session_followup_data table
    await _createSessionFollowupDataTable(m);

    // 4. Create user_retention_preferences table
    await _createUserRetentionPreferencesTable(m);

    debugPrint(
      'Migration 013: Consent history retention features added successfully',
    );
  }

  static Future<void> down(final Migrator m) async {
    debugPrint(
      'Migration 013: Rolling back consent history retention features...',
    );

    // Drop new tables (reverse order of creation)
    await m.database.customStatement(
      'DROP TABLE IF EXISTS user_retention_preferences',
    );
    await m.database.customStatement(
      'DROP TABLE IF EXISTS session_followup_data',
    );
    await m.database.customStatement(
      'DROP TABLE IF EXISTS partner_relationships',
    );

    // Note: We cannot easily remove columns from existing tables in SQLite
    // The retention_override and scheduled_purge_date columns would remain

    debugPrint('Migration 013: Rollback completed');
  }

  static Future<void> _addRetentionFieldsToConsentSessions(
    final Migrator m,
  ) async {
    debugPrint('Adding retention fields to consent_sessions table...');

    // Check if columns already exist before adding them
    final result = await m.database
        .customSelect('PRAGMA table_info(consent_sessions)')
        .get();
    final existingColumns = result
        .map((final row) => row.data['name'] as String)
        .toSet();

    // Add retention_override column if it doesn't exist
    if (!existingColumns.contains('retention_override')) {
      debugPrint('Adding retention_override column...');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN retention_override TEXT',
      );
    } else {
      debugPrint('retention_override column already exists, skipping...');
    }

    // Add scheduled_purge_date column if it doesn't exist
    if (!existingColumns.contains('scheduled_purge_date')) {
      debugPrint('Adding scheduled_purge_date column...');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN scheduled_purge_date INTEGER',
      );
    } else {
      debugPrint('scheduled_purge_date column already exists, skipping...');
    }

    // Add afternoon_after_data column if it doesn't exist
    if (!existingColumns.contains('afternoon_after_data')) {
      debugPrint('Adding afternoon_after_data column...');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN afternoon_after_data TEXT',
      );
    } else {
      debugPrint('afternoon_after_data column already exists, skipping...');
    }

    // Add severity_data column if it doesn't exist
    if (!existingColumns.contains('severity_data')) {
      debugPrint('Adding severity_data column...');
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN severity_data TEXT',
      );
    } else {
      debugPrint('severity_data column already exists, skipping...');
    }
  }

  static Future<void> _createPartnerRelationshipsTable(final Migrator m) async {
    debugPrint('Creating partner_relationships table...');

    await m.database.customStatement('''
      CREATE TABLE IF NOT EXISTS partner_relationships (
        relationship_id TEXT PRIMARY KEY NOT NULL,
        user_id TEXT NOT NULL,
        partner_identifier TEXT NOT NULL,
        relationship_name TEXT,
        retention_override TEXT,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        is_active INTEGER NOT NULL DEFAULT 1,
        CHECK (is_active IN (0, 1))
      )
    ''');

    // Create index for user_id lookups
    await m.database.customStatement('''
      CREATE INDEX IF NOT EXISTS idx_partner_relationships_user_id 
      ON partner_relationships(user_id)
    ''');

    debugPrint('partner_relationships table created successfully');
  }

  static Future<void> _createSessionFollowupDataTable(final Migrator m) async {
    debugPrint('Creating session_followup_data table...');

    await m.database.customStatement('''
      CREATE TABLE IF NOT EXISTS session_followup_data (
        followup_id TEXT PRIMARY KEY NOT NULL,
        session_id TEXT NOT NULL,
        afternoon_after_data TEXT,
        severity_data TEXT,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id)
      )
    ''');

    // Create index for session_id lookups
    await m.database.customStatement('''
      CREATE INDEX IF NOT EXISTS idx_session_followup_data_session_id 
      ON session_followup_data(session_id)
    ''');

    debugPrint('session_followup_data table created successfully');
  }

  static Future<void> _createUserRetentionPreferencesTable(
    final Migrator m,
  ) async {
    debugPrint('Creating user_retention_preferences table...');

    await m.database.customStatement('''
      CREATE TABLE IF NOT EXISTS user_retention_preferences (
        user_id TEXT PRIMARY KEY NOT NULL,
        global_retention_policy TEXT NOT NULL DEFAULT 'delete_after_6_months',
        session_metadata_retention TEXT NOT NULL DEFAULT 'same_as_global',
        safeword_events_retention TEXT NOT NULL DEFAULT 'same_as_global',
        audio_recordings_retention TEXT NOT NULL DEFAULT 'delete_after_1_month',
        followup_data_retention TEXT NOT NULL DEFAULT 'same_as_global',
        analytics_data_retention TEXT NOT NULL DEFAULT 'delete_after_12_months',
        privacy_acknowledgments TEXT,
        last_updated INTEGER NOT NULL DEFAULT (strftime('%s', 'now') * 1000),
        FOREIGN KEY (user_id) REFERENCES users(user_id),
        CHECK (global_retention_policy IN (
          'delete_after_reading', 
          'delete_after_24_hours', 
          'delete_after_1_week',
          'delete_after_1_month', 
          'delete_after_3_months', 
          'delete_after_6_months',
          'delete_after_12_months', 
          'indefinite_retention'
        ))
      )
    ''');

    debugPrint('user_retention_preferences table created successfully');
  }
}
