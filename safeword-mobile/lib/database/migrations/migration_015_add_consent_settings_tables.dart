// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

/// Migration to add consent settings tables for partner-based consent configuration
///
/// This migration adds three new tables:
/// 1. partner_consent_configs - Stores partner-specific consent configurations
/// 2. consent_topic_registries - Manages available consent topics
/// 3. relationship_milestones - Tracks relationship milestones (kissaversaries, etc.)
///
/// It also adds new fields to the partners table for relationship tracking
class Migration015AddConsentSettingsTables {
  // Private constructor to prevent instantiation
  Migration015AddConsentSettingsTables._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 015: Starting - Adding consent settings tables');

    try {
      // Check existing tables to ensure idempotency
      final existingTables = await m.database
          .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
          .get();
      final tableNames = existingTables
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Create partner_consent_configs table if it doesn't exist
      if (!tableNames.contains('partner_consent_configs')) {
        debugPrint('Migration 015: Creating partner_consent_configs table');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS partner_consent_configs (
            config_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
            partner_id INTEGER NOT NULL,
            topic_id TEXT NOT NULL CHECK(length(topic_id) >= 1 AND length(topic_id) <= 100),
            config_data TEXT NOT NULL,
            summary TEXT,
            completed_at TEXT,
            score_contribution INTEGER NOT NULL DEFAULT 0,
            version INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (partner_id) REFERENCES partners(partner_id) ON DELETE CASCADE,
            UNIQUE(partner_id, topic_id)
          )
        ''');

        // Create indexes for partner_consent_configs
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_partner_consent_configs_partner 
          ON partner_consent_configs(partner_id)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_partner_consent_configs_topic 
          ON partner_consent_configs(topic_id)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_partner_consent_configs_user 
          ON partner_consent_configs(user_id)
        ''');
      } else {
        debugPrint(
          'Migration 015: partner_consent_configs table already exists',
        );
      }

      // Create consent_topic_registries table if it doesn't exist
      if (!tableNames.contains('consent_topic_registries')) {
        debugPrint('Migration 015: Creating consent_topic_registries table');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS consent_topic_registries (
            topic_id TEXT PRIMARY KEY CHECK(length(topic_id) >= 1 AND length(topic_id) <= 100),
            display_name TEXT NOT NULL CHECK(length(display_name) >= 1 AND length(display_name) <= 200),
            description TEXT,
            category TEXT NOT NULL CHECK(length(category) >= 1 AND length(category) <= 50),
            icon_name TEXT,
            max_score INTEGER NOT NULL DEFAULT 0,
            refresh_interval_days INTEGER,
            is_active INTEGER NOT NULL DEFAULT 1,
            display_order INTEGER NOT NULL DEFAULT 0,
            metadata TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        // Create indexes for consent_topic_registries
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_consent_topic_registries_category 
          ON consent_topic_registries(category)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_consent_topic_registries_active 
          ON consent_topic_registries(is_active)
        ''');

        // Insert default consent topics
        debugPrint('Migration 015: Inserting default consent topics');
        final now = DateTime.now().toIso8601String();

        await m.database.customStatement(
          '''
          INSERT OR IGNORE INTO consent_topic_registries (
            topic_id, display_name, description, category, icon_name, 
            max_score, refresh_interval_days, is_active, display_order, 
            created_at, updated_at
          ) VALUES 
          ('birth_control', 'Birth Control', 'Birth control methods and pregnancy prevention', 
           'health', 'medical_services', 25, 90, 1, 1, ?, ?),
          ('std_talk', 'STD Discussion', 'STD testing and prevention discussion', 
           'health', 'health_and_safety', 20, 90, 1, 2, ?, ?),
          ('recording_consent', 'Recording Permissions', 'Consent for audio/video recording', 
           'privacy', 'mic', 15, 30, 1, 3, ?, ?),
          ('safeword_practice', 'Safeword Practice', 'Practice using safewords', 
           'safety', 'security', 20, 14, 1, 4, ?, ?)
        ''',
          [now, now, now, now, now, now, now, now],
        );
      } else {
        debugPrint(
          'Migration 015: consent_topic_registries table already exists',
        );
      }

      // Create relationship_milestones table if it doesn't exist
      if (!tableNames.contains('relationship_milestones')) {
        debugPrint('Migration 015: Creating relationship_milestones table');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS relationship_milestones (
            milestone_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
            partner_id INTEGER NOT NULL,
            milestone_type TEXT NOT NULL CHECK(length(milestone_type) >= 1 AND length(milestone_type) <= 50),
            milestone_date TEXT NOT NULL,
            description TEXT,
            is_celebrated INTEGER NOT NULL DEFAULT 0,
            celebration_data TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (partner_id) REFERENCES partners(partner_id) ON DELETE CASCADE
          )
        ''');

        // Create indexes for relationship_milestones
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_relationship_milestones_partner 
          ON relationship_milestones(partner_id)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_relationship_milestones_date 
          ON relationship_milestones(milestone_date)
        ''');

        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_relationship_milestones_type 
          ON relationship_milestones(milestone_type)
        ''');
      } else {
        debugPrint(
          'Migration 015: relationship_milestones table already exists',
        );
      }

      // Add new columns to partners table if they don't exist
      debugPrint('Migration 015: Checking partners table for new columns');
      final partnersInfo = await m.database
          .customSelect('PRAGMA table_info(partners)')
          .get();
      final existingColumns = partnersInfo
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Add relationship_start_date column if it doesn't exist
      if (!existingColumns.contains('relationship_start_date')) {
        debugPrint(
          'Migration 015: Adding relationship_start_date to partners table',
        );
        await m.database.customStatement('''
          ALTER TABLE partners ADD COLUMN relationship_start_date TEXT
        ''');
      }

      // Add practice_mode column if it doesn't exist
      if (!existingColumns.contains('practice_mode')) {
        debugPrint('Migration 015: Adding practice_mode to partners table');
        await m.database.customStatement('''
          ALTER TABLE partners ADD COLUMN practice_mode INTEGER NOT NULL DEFAULT 0
        ''');
      }

      // Add total_sessions column if it doesn't exist
      if (!existingColumns.contains('total_sessions')) {
        debugPrint('Migration 015: Adding total_sessions to partners table');
        await m.database.customStatement('''
          ALTER TABLE partners ADD COLUMN total_sessions INTEGER NOT NULL DEFAULT 0
        ''');
      }

      // Add consent_settings_metadata column if it doesn't exist
      if (!existingColumns.contains('consent_settings_metadata')) {
        debugPrint(
          'Migration 015: Adding consent_settings_metadata to partners table',
        );
        await m.database.customStatement('''
          ALTER TABLE partners ADD COLUMN consent_settings_metadata TEXT
        ''');
      }

      debugPrint('Migration 015: Completed successfully');
    } catch (e) {
      debugPrint('Migration 015: Error - $e');
      rethrow;
    }
  }

  static Future<void> down(final Migrator m) async {
    debugPrint(
      'Migration 015: Rolling back - Removing consent settings tables',
    );

    try {
      // Drop tables in reverse order due to foreign key constraints
      await m.database.customStatement(
        'DROP TABLE IF EXISTS relationship_milestones',
      );
      await m.database.customStatement(
        'DROP TABLE IF EXISTS partner_consent_configs',
      );
      await m.database.customStatement(
        'DROP TABLE IF EXISTS consent_topic_registries',
      );

      // Note: We cannot easily remove columns from the partners table in SQLite
      // Would need to recreate the table without those columns
      debugPrint(
        'Migration 015: Rollback completed (partners table columns remain)',
      );
    } catch (e) {
      debugPrint('Migration 015: Rollback error - $e');
      rethrow;
    }
  }
}
