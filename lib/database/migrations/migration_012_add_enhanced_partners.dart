// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';

/// Migration to add enhanced partner profile tables and features
///
/// This migration adds comprehensive partner management capabilities including:
/// - Partners table with dual ID strategy (local auto-increment + global server ID)
/// - Partner verifications table for identity verification tracking
/// - Partner devices table for device trust management
/// - Updates to users table to add global_user_id for server sync
/// - Updates to consent_sessions for partner linkage
class Migration012AddEnhancedPartners {
  // Private constructor to prevent instantiation
  Migration012AddEnhancedPartners._();

  static Future<void> up(final Migrator m) async {
    debugPrint('Migration 012: Starting enhanced partners migration...');

    // First, add global_user_id to users table if it doesn't exist
    final usersTableInfo = await m.database
        .customSelect('PRAGMA table_info(users)')
        .get();
    final userColumns = usersTableInfo
        .map((final row) => row.data['name'] as String)
        .toSet();

    if (!userColumns.contains('global_user_id')) {
      debugPrint(
        'Migration 012: Adding global_user_id column to users table...',
      );
      await m.database.customStatement(
        'ALTER TABLE users ADD COLUMN global_user_id INTEGER',
      );

      // Create index for global_user_id lookups
      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_users_global_id 
        ON users(global_user_id)
      ''');
    }

    // Check for existing partners table
    final partnersTableInfo = await m.database
        .customSelect('PRAGMA table_info(partners)')
        .get();

    if (partnersTableInfo.isEmpty) {
      debugPrint('Migration 012: Creating partners table...');

      // Create partners table with dual ID strategy
      await m.database.customStatement('''
        CREATE TABLE IF NOT EXISTS partners (
          partner_id INTEGER PRIMARY KEY AUTOINCREMENT,
          global_partner_id INTEGER,
          user_id TEXT NOT NULL,
          display_name TEXT NOT NULL,
          real_name TEXT,
          preferred_pronouns TEXT,
          bio TEXT,
          date_of_birth TEXT,
          age_range TEXT,
          phone_number TEXT,
          email_address TEXT,
          emergency_contact INTEGER DEFAULT 0,
          verification_level INTEGER DEFAULT 0 CHECK (verification_level >= 0 AND verification_level <= 4),
          verification_method TEXT,
          verification_timestamp TEXT,
          verification_expiry TEXT,
          trust_score REAL DEFAULT 0.0 CHECK (trust_score >= 0.0 AND trust_score <= 10.0),
          profile_photo_url TEXT,
          profile_photos TEXT,
          social_media_handles TEXT,
          accessibility_needs TEXT,
          communication_preferences TEXT,
          privacy_settings TEXT,
          relationship_status TEXT DEFAULT 'active' CHECK (relationship_status IN ('active', 'paused', 'ended', 'blocked')),
          relationship_type TEXT DEFAULT 'dating',
          relationship_start_date TEXT,
          relationship_notes TEXT,
          is_current_partner INTEGER DEFAULT 0,
          sync_status TEXT DEFAULT 'pending' CHECK (sync_status IN ('pending', 'synced', 'failed')),
          last_sync_attempt TEXT,
          sync_error TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users(user_id)
        )
      ''');

      // Create indices for efficient lookups
      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_partners_global_id 
        ON partners(global_partner_id)
      ''');

      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_partners_user_id 
        ON partners(user_id)
      ''');

      // Create unique index for current partner constraint
      await m.database.customStatement('''
        CREATE UNIQUE INDEX IF NOT EXISTS idx_current_partner_per_user 
        ON partners(user_id, is_current_partner) 
        WHERE is_current_partner = 1
      ''');

      debugPrint('Migration 012: Partners table created successfully');
    } else {
      debugPrint(
        'Migration 012: Partners table already exists, skipping creation',
      );
    }

    // Check for existing partner_verifications table
    final verificationsTableInfo = await m.database
        .customSelect('PRAGMA table_info(partner_verifications)')
        .get();

    if (verificationsTableInfo.isEmpty) {
      debugPrint('Migration 012: Creating partner_verifications table...');

      await m.database.customStatement('''
        CREATE TABLE IF NOT EXISTS partner_verifications (
          verification_id INTEGER PRIMARY KEY AUTOINCREMENT,
          partner_id INTEGER NOT NULL,
          verification_type TEXT NOT NULL,
          verification_status TEXT NOT NULL CHECK (verification_status IN ('pending', 'approved', 'rejected', 'expired')),
          verification_data TEXT,
          verified_by TEXT,
          verified_at TEXT,
          expires_at TEXT,
          verification_notes TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (partner_id) REFERENCES partners(partner_id) ON DELETE CASCADE
        )
      ''');

      // Create index for partner lookups
      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_verifications_partner_id 
        ON partner_verifications(partner_id)
      ''');

      debugPrint(
        'Migration 012: Partner verifications table created successfully',
      );
    } else {
      debugPrint(
        'Migration 012: Partner verifications table already exists, skipping creation',
      );
    }

    // Check for existing partner_devices table
    final devicesTableInfo = await m.database
        .customSelect('PRAGMA table_info(partner_devices)')
        .get();

    if (devicesTableInfo.isEmpty) {
      debugPrint('Migration 012: Creating partner_devices table...');

      await m.database.customStatement('''
        CREATE TABLE IF NOT EXISTS partner_devices (
          device_id INTEGER PRIMARY KEY AUTOINCREMENT,
          partner_id INTEGER NOT NULL,
          device_type TEXT NOT NULL,
          device_identifier TEXT NOT NULL,
          device_name TEXT,
          trust_level INTEGER DEFAULT 1 CHECK (trust_level >= 1 AND trust_level <= 5),
          last_seen TEXT,
          is_active INTEGER DEFAULT 1,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (partner_id) REFERENCES partners(partner_id) ON DELETE CASCADE
        )
      ''');

      // Create indices for efficient lookups
      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_partner_devices_identifier 
        ON partner_devices(device_identifier)
      ''');

      await m.database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_partner_devices_partner_id 
        ON partner_devices(partner_id)
      ''');

      debugPrint('Migration 012: Partner devices table created successfully');
    } else {
      debugPrint(
        'Migration 012: Partner devices table already exists, skipping creation',
      );
    }

    // Add partner columns to consent_sessions table
    final sessionInfo = await m.database
        .customSelect('PRAGMA table_info(consent_sessions)')
        .get();
    final existingColumns = sessionInfo
        .map((final row) => row.data['name'] as String)
        .toSet();

    debugPrint('Migration 012: Checking consent_sessions columns...');
    debugPrint('Migration 012: Existing columns: $existingColumns');

    if (!existingColumns.contains('current_partner_id')) {
      debugPrint(
        'Migration 012: Adding current_partner_id column to consent_sessions...',
      );
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN current_partner_id INTEGER',
      );
    }

    if (!existingColumns.contains('partner_verification_required')) {
      debugPrint(
        'Migration 012: Adding partner_verification_required column to consent_sessions...',
      );
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN partner_verification_required INTEGER DEFAULT 0',
      );
    }

    if (!existingColumns.contains('partner_verification_status')) {
      debugPrint(
        'Migration 012: Adding partner_verification_status column to consent_sessions...',
      );
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN partner_verification_status TEXT',
      );
    }

    if (!existingColumns.contains('partner_specific_settings')) {
      debugPrint(
        'Migration 012: Adding partner_specific_settings column to consent_sessions...',
      );
      await m.database.customStatement(
        'ALTER TABLE consent_sessions ADD COLUMN partner_specific_settings TEXT',
      );
    }

    // Create index for partner lookups in consent sessions
    await m.database.customStatement('''
      CREATE INDEX IF NOT EXISTS idx_consent_sessions_partner_id 
      ON consent_sessions(current_partner_id)
    ''');

    debugPrint(
      'Migration 012: Enhanced partners migration completed successfully',
    );
  }

  static Future<void> down(final Migrator m) async {
    debugPrint('Migration 012: Reverting enhanced partners migration...');

    // Drop indices first
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_consent_sessions_partner_id',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_partner_devices_partner_id',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_partner_devices_identifier',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_verifications_partner_id',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_current_partner_per_user',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_partners_user_id',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_partners_global_id',
    );
    await m.database.customStatement(
      'DROP INDEX IF EXISTS idx_users_global_id',
    );

    // Drop tables in reverse order due to foreign key constraints
    await m.database.customStatement('DROP TABLE IF EXISTS partner_devices');
    await m.database.customStatement(
      'DROP TABLE IF EXISTS partner_verifications',
    );
    await m.database.customStatement('DROP TABLE IF EXISTS partners');

    // Note: Cannot easily remove columns from users and consent_sessions in SQLite
    // The columns will remain but won't be used

    debugPrint('Migration 012: Enhanced partners migration reverted');
  }
}
