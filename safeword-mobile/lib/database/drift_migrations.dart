// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
// Project imports:
import 'package:safeword/database/database_config.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/database/migrations/migrations.dart';

// Import all migrations

/// Migration from old SQLite to Drift schema
class DriftMigrations {
  // Private constructor to prevent instantiation
  DriftMigrations._();

  static const int initialSQLiteVersion = DatabaseConfig
      .lastLegacySQLiteVersion; // Last version of the old SQLite schema

  /// Migration strategy for Drift database
  static MigrationStrategy get migrationStrategy => MigrationStrategy(
    onCreate: (final Migrator m) async {
      // Create all tables for new installations
      debugPrint('Drift onCreate called - creating all tables...');
      await m.createAll();
      debugPrint('All tables created successfully');
    },
    onUpgrade: (final Migrator m, final int from, final int to) async {
      debugPrint('Drift onUpgrade called: $from -> $to');

      // Check if tables exist first - if not, create them regardless of version
      final hasSchema = await _hasExistingSchema(m);
      if (!hasSchema) {
        debugPrint('No schema found, creating all tables...');
        await m.createAll();
        return;
      }

      debugPrint('Existing schema found, proceeding with migrations...');

      // Handle migration from old SQLite schema to Drift
      if (from <= initialSQLiteVersion && to > initialSQLiteVersion) {
        debugPrint('Migrating from SQLite schema (version $from) to Drift...');
        await _migrateFromSQLiteToDrift(m, from, to);
      }

      // Handle future Drift schema upgrades
      debugPrint('Handling Drift schema upgrades from $from to $to...');
      await _handleDriftSchemaUpgrades(m, from, to);

      debugPrint('Migration completed: $from -> $to');
    },
    beforeOpen: (final details) async {
      // Enable foreign key constraints and other pragmas
      // Note: Some pragmas are set during connection setup
    },
  );

  /// Migrate from old SQLite schema to Drift schema
  static Future<void> _migrateFromSQLiteToDrift(
    final Migrator m,
    final int from,
    final int to,
  ) async {
    try {
      // Check if we have existing SQLite tables (old schema)
      final hasOldSchema = await _hasOldSQLiteSchema(m);

      if (hasOldSchema) {
        debugPrint('Migrating existing SQLite data to Drift schema...');
        await _migrateExistingData(m);
      } else {
        debugPrint('Fresh installation: creating all Drift tables...');
        await m.createAll();
      }
    } catch (e) {
      debugPrint('Migration error, falling back to creating all tables: $e');
      // If anything fails, just create all tables (fresh install)
      await m.createAll();
    }
  }

  /// Check if any existing schema exists (old or new)
  static Future<bool> _hasExistingSchema(final Migrator m) async {
    try {
      // Check for the existence of any main tables
      final result = await m.database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND (name='users' OR name='consent_documents')",
          )
          .get();
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Check if old SQLite schema exists
  static Future<bool> _hasOldSQLiteSchema(final Migrator m) async {
    try {
      // Check for the existence of old schema tables
      final result = await m.database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='users'",
          )
          .get();
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Migrate existing data from old SQLite schema to Drift schema
  static Future<void> _migrateExistingData(final Migrator m) async {
    // Check which tables exist and need migration
    final existingTables = await _getExistingTables(m);

    // Create all new Drift tables first
    await m.createAll();

    // Migrate data table by table
    if (existingTables.contains('users')) {
      await _migrateUsersTable(m);
    }

    if (existingTables.contains('speaker_embeddings')) {
      await _migrateSpeakerEmbeddingsTable(m);
    }

    if (existingTables.contains('geo_locations')) {
      await _migrateGeoLocationsTable(m);
    }

    if (existingTables.contains('consent_types')) {
      await _migrateConsentTables(m);
    }

    if (existingTables.contains('achievements')) {
      await _migrateAchievementsTable(m);
    }

    // Add more migration methods for other tables as needed
  }

  /// Get list of existing tables
  static Future<List<String>> _getExistingTables(final Migrator m) async {
    final result = await m.database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    return result.map((final row) => row.data['name'] as String).toList();
  }

  /// Migrate users table data
  static Future<void> _migrateUsersTable(final Migrator m) async {
    try {
      // Read old data
      final oldUsers = await m.database.customSelect('''
        SELECT user_id, user_state, first_name, last_name, display_name, age,
               date_of_birth, gender, id_verified, identification, email, phone,
               secret_pin, decoy_pin, secret_cancel_phrase, alias, city, state,
               zip, created_at, updated_at
        FROM users
      ''').get();

      // Insert into new table with data transformation if needed
      for (final user in oldUsers) {
        final data = user.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO users (
            user_id, user_state, first_name, last_name, display_name, age,
            date_of_birth, gender, id_verified, identification, email, phone,
            secret_pin, decoy_pin, secret_cancel_phrase, alias, city, state,
            zip, created_at, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withString(data['user_id'] as String),
            Variable.withString(data['user_state'] as String),
            Variable.withString(data['first_name'] as String),
            Variable.withString(data['last_name'] as String),
            Variable.withString(data['display_name'] as String),
            Variable.withInt(data['age'] as int),
            Variable.withString(data['date_of_birth'] as String),
            Variable.withString(data['gender'] as String),
            Variable.withBool(data['id_verified'] == 1),
            Variable(data['identification']),
            Variable.withString(data['email'] as String),
            Variable(data['phone']),
            Variable(data['secret_pin']),
            Variable(data['decoy_pin']),
            Variable(data['secret_cancel_phrase']),
            Variable(data['alias']),
            Variable(data['city']),
            Variable(data['state']),
            Variable(data['zip']),
            Variable.withString(data['created_at'] as String),
            Variable.withString(data['updated_at'] as String),
          ],
        );
      }
    } catch (e) {
      debugPrint('Error migrating users table: $e');
      // Continue with migration even if this table fails
    }
  }

  /// Migrate speaker embeddings table data
  static Future<void> _migrateSpeakerEmbeddingsTable(final Migrator m) async {
    try {
      final oldEmbeddings = await m.database.customSelect('''
        SELECT speaker_name, embedding
        FROM speaker_embeddings
      ''').get();

      for (final embedding in oldEmbeddings) {
        final data = embedding.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO speaker_embeddings (speaker_name, embedding, created_at)
             VALUES (?, ?, ?)''',
          variables: [
            Variable.withString(data['speaker_name'] as String),
            Variable.withBlob(
              Uint8List.fromList(data['embedding'] as List<int>),
            ),
            Variable.withString(DateTime.now().toIso8601String()),
          ],
        );
      }
    } catch (e) {
      debugPrint('Error migrating speaker_embeddings table: $e');
    }
  }

  /// Migrate geo locations table data
  static Future<void> _migrateGeoLocationsTable(final Migrator m) async {
    try {
      final oldLocations = await m.database.customSelect('''
        SELECT location_id, latitude, longitude, accuracy_meters, associated_user_id,
               is_bedroom, name, street_number, street_name, city, state, postal_code,
               country, formatted_address, place_id, floor_level, room_details,
               access_code, location_notes, created_at
        FROM geo_locations
      ''').get();

      for (final location in oldLocations) {
        final data = location.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO geo_locations (
            location_id, latitude, longitude, accuracy_meters, associated_user_id,
            is_bedroom, name, street_number, street_name, city, state, postal_code,
            country, formatted_address, place_id, floor_level, room_details,
            access_code, location_notes, created_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withInt(data['location_id'] as int),
            Variable.withReal(data['latitude'] as double),
            Variable.withReal(data['longitude'] as double),
            Variable(data['accuracy_meters']),
            Variable.withString(data['associated_user_id'] as String),
            Variable.withBool(data['is_bedroom'] == 1),
            Variable(data['name']),
            Variable(data['street_number']),
            Variable(data['street_name']),
            Variable(data['city']),
            Variable(data['state']),
            Variable(data['postal_code']),
            Variable(data['country']),
            Variable(data['formatted_address']),
            Variable(data['place_id']),
            Variable(data['floor_level']),
            Variable(data['room_details']),
            Variable(data['access_code']),
            Variable(data['location_notes']),
            Variable.withString(data['created_at'] as String),
          ],
        );
      }
    } catch (e) {
      debugPrint('Error migrating geo_locations table: $e');
    }
  }

  /// Migrate consent-related tables
  static Future<void> _migrateConsentTables(final Migrator m) async {
    try {
      // Migrate consent_types
      final consentTypes = await m.database.customSelect('''
        SELECT consent_type_id, name, description, is_mandatory, category, created_at, updated_at
        FROM consent_types
      ''').get();

      for (final type in consentTypes) {
        final data = type.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO consent_types (
            consent_type_id, name, description, is_mandatory, category, created_at, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withString(data['consent_type_id'] as String),
            Variable.withString(data['name'] as String),
            Variable(data['description']),
            Variable.withBool(data['is_mandatory'] == 1),
            Variable.withString(data['category'] as String),
            Variable.withString(data['created_at'] as String),
            Variable.withString(data['updated_at'] as String),
          ],
        );
      }

      // Migrate consent_documents
      final consentDocs = await m.database.customSelect('''
        SELECT document_id, consent_type_id, version, title, content, summary,
               effective_date, created_at, is_active, requires_re_consent
        FROM consent_documents
      ''').get();

      for (final doc in consentDocs) {
        final data = doc.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO consent_documents (
            document_id, consent_type_id, version, title, content, summary,
            effective_date, created_at, is_active, requires_re_consent
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withString(data['document_id'] as String),
            Variable.withString(data['consent_type_id'] as String),
            Variable.withString(data['version'] as String),
            Variable.withString(data['title'] as String),
            Variable.withString(data['content'] as String),
            Variable(data['summary']),
            Variable.withString(data['effective_date'] as String),
            Variable.withString(data['created_at'] as String),
            Variable.withBool(data['is_active'] == 1),
            Variable.withBool(data['requires_re_consent'] == 1),
          ],
        );
      }

      // Migrate user_consents
      final userConsents = await m.database.customSelect('''
        SELECT consent_id, user_id, document_id, action, timestamp, ip_address,
               device_id, device_info, location_lat, location_lon, method,
               server_consent_id, sync_status, sync_attempts, last_sync_attempt,
               sync_error, created_at_local
        FROM user_consents
      ''').get();

      for (final consent in userConsents) {
        final data = consent.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO user_consents (
            consent_id, user_id, document_id, action, timestamp, ip_address,
            device_id, device_info, location_lat, location_lon, method,
            server_consent_id, sync_status, sync_attempts, last_sync_attempt,
            sync_error, created_at_local
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withString(data['consent_id'] as String),
            Variable.withString(data['user_id'] as String),
            Variable.withString(data['document_id'] as String),
            Variable.withString(data['action'] as String),
            Variable.withString(data['timestamp'] as String),
            Variable(data['ip_address']),
            Variable(data['device_id']),
            Variable(data['device_info']),
            Variable(data['location_lat']),
            Variable(data['location_lon']),
            Variable.withString(data['method'] as String),
            Variable(data['server_consent_id']),
            Variable.withString(data['sync_status'] as String),
            Variable.withInt(data['sync_attempts'] as int),
            Variable(data['last_sync_attempt']),
            Variable(data['sync_error']),
            Variable.withString(data['created_at_local'] as String),
          ],
        );
      }
    } catch (e) {
      debugPrint('Error migrating consent tables: $e');
    }
  }

  /// Migrate achievements table data
  static Future<void> _migrateAchievementsTable(final Migrator m) async {
    try {
      final oldAchievements = await m.database.customSelect('''
        SELECT achievement_id, user_id, name, description, earned_at, expires
        FROM achievements
      ''').get();

      for (final achievement in oldAchievements) {
        final data = achievement.data;
        await m.database.customInsert(
          '''
INSERT OR REPLACE INTO user_achievements (
            achievement_id, user_id, name, description, earned_at, expires
          ) VALUES (?, ?, ?, ?, ?, ?)''',
          variables: [
            Variable.withString(data['achievement_id'] as String),
            Variable.withString(data['user_id'] as String),
            Variable.withString(data['name'] as String),
            Variable(data['description']),
            Variable.withString(data['earned_at'] as String),
            Variable(data['expires']),
          ],
        );
      }
    } catch (e) {
      debugPrint('Error migrating achievements table: $e');
    }
  }

  /// Handle future schema upgrades within Drift
  static Future<void> _handleDriftSchemaUpgrades(
    final Migrator m,
    final int from,
    final int to,
  ) async {
    // Handle upgrade to version 8 - add consent session tables
    if (from < 8 && to >= 8) {
      debugPrint('Upgrading to version 8: Adding consent session tables...');
      await _upgradeToVersion8(m);
    }

    // Handle upgrade to version 9 - rename final_score to session_final_score
    if (from < 9 && to >= 9) {
      debugPrint(
        'Upgrading to version 9: Renaming final_score to session_final_score...',
      );
      await _upgradeToVersion9(m);
    }

    // Handle upgrade to version 10 - add display_name to conflict_recordings
    if (from < 10 && to >= 10) {
      debugPrint(
        'Upgrading to version 10: Adding display_name to conflict_recordings...',
      );
      await _upgradeToVersion10(m);
    }

    // Handle upgrade to version 11 - add session summary fields
    if (from < 11 && to >= 11) {
      debugPrint(
        'Upgrading to version 11: Adding session summary fields to consent_sessions...',
      );
      try {
        await _upgradeToVersion11(m);
        debugPrint('Version 11 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 11 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 12 - add enhanced partners tables
    if (from < 12 && to >= 12) {
      debugPrint('Upgrading to version 12: Adding enhanced partners tables...');
      try {
        await _upgradeToVersion12(m);
        debugPrint('Version 12 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 12 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 13 - add consent history retention features
    if (from < 13 && to >= 13) {
      debugPrint(
        'Upgrading to version 13: Adding consent history retention features...',
      );
      try {
        await _upgradeToVersion13(m);
        debugPrint('Version 13 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 13 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 14 - add viewedAt column for retention tracking
    if (from < 14 && to >= 14) {
      debugPrint(
        'Upgrading to version 14: Adding viewedAt column to consent_sessions...',
      );
      try {
        await _upgradeToVersion14(m);
        debugPrint('Version 14 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 14 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 15 - add consent settings tables
    if (from < 15 && to >= 15) {
      debugPrint('Upgrading to version 15: Adding consent settings tables...');
      try {
        await _upgradeToVersion15(m);
        debugPrint('Version 15 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 15 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 16 - add STD test documents tables
    if (from < 16 && to >= 16) {
      debugPrint(
        'Upgrading to version 16: Adding STD test documents tables...',
      );
      try {
        await _upgradeToVersion16(m);
        debugPrint('Version 16 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 16 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 17 - fix STD test documents date columns
    if (from < 17 && to >= 17) {
      debugPrint(
        'Upgrading to version 17: Fixing STD test documents date columns...',
      );
      try {
        await _upgradeToVersion17(m);
        debugPrint('Version 17 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 17 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 18 - add preferred_pronouns to users table
    if (from < 18 && to >= 18) {
      debugPrint(
        'Upgrading to version 18: Adding preferred_pronouns to users table...',
      );
      try {
        await _upgradeToVersion18(m);
        debugPrint('Version 18 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 18 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 19 - partner proximity & proceptivity
    if (from < 19 && to >= 19) {
      debugPrint(
        'Upgrading to version 19: Partner proximity & proceptivity...',
      );
      try {
        await _upgradeToVersion19(m);
        debugPrint('Version 19 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 19 upgrade failed: $e');
        rethrow;
      }
    }

    // Handle upgrade to version 20 - experience preferences
    if (from < 20 && to >= 20) {
      debugPrint('Upgrading to version 20: Experience preferences...');
      try {
        await _upgradeToVersion20(m);
        debugPrint('Version 20 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 20 upgrade failed: $e');
        rethrow;
      }
    }

    if (from < 21 && to >= 21) {
      debugPrint('Upgrading to version 21: Cheating-aware pairing...');
      try {
        await _upgradeToVersion21(m);
        debugPrint('Version 21 upgrade completed successfully');
      } catch (e) {
        debugPrint('Version 21 upgrade failed: $e');
        rethrow;
      }
    }
  }

  /// Upgrade to version 19 - partner proximity & proceptivity (APP-306)
  static Future<void> _upgradeToVersion19(final Migrator m) async {
    await Migration019AddPartnerProximity.up(m);
  }

  /// Upgrade to version 20 - experience preferences (APP-307)
  static Future<void> _upgradeToVersion20(final Migrator m) async {
    await Migration020AddExperiencePreferences.up(m);
  }

  /// Upgrade to version 21 - cheating-aware pairing (APP-308)
  static Future<void> _upgradeToVersion21(final Migrator m) async {
    await Migration021AddCheatingAwarePairing.up(m);
  }

  /// Upgrade to version 8 - add consent session tracking tables
  static Future<void> _upgradeToVersion8(final Migrator m) async {
    try {
      debugPrint('Migration 008: Adding consent session tracking tables...');
      final db = m.database as SafewordDatabase;

      // Create consent_sessions table if it doesn't exist (Drift's createTable is idempotent)
      await m.createTable(db.consentSessions);
      debugPrint('Migration 008: consent_sessions table created/verified');

      // Create safeword_events table if it doesn't exist (Drift's createTable is idempotent)
      await m.createTable(db.safewordEvents);
      debugPrint('Migration 008: safeword_events table created/verified');

      // Create conflict_recordings table if it doesn't exist (Drift's createTable is idempotent)
      await m.createTable(db.conflictRecordings);
      debugPrint('Migration 008: conflict_recordings table created/verified');

      // Create indexes for performance (all use IF NOT EXISTS for idempotency)
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_consent_sessions_user_id ON consent_sessions(user_id)',
      );
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_consent_sessions_start_time ON consent_sessions(start_time)',
      );
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_safeword_events_session_id ON safeword_events(session_id)',
      );
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_safeword_events_timestamp ON safeword_events(timestamp)',
      );
      await m.database.customStatement(
        'CREATE INDEX IF NOT EXISTS idx_conflict_recordings_session_id ON conflict_recordings(session_id)',
      );

      debugPrint('Migration 008: Completed successfully');
    } catch (e) {
      debugPrint('Migration 008: Failed with error: $e');
      rethrow;
    }
  }

  /// Upgrade to version 9 - rename final_score to session_final_score
  static Future<void> _upgradeToVersion9(final Migrator m) async {
    await Migration009RenameFinalScoreColumn.up(m);
  }

  /// Upgrade to version 10 - add display_name to conflict_recordings
  static Future<void> _upgradeToVersion10(final Migrator m) async {
    await Migration010AddConflictRecordingDisplayName.up(m);
  }

  /// Upgrade to version 11 - add session summary fields to consent_sessions
  static Future<void> _upgradeToVersion11(final Migrator m) async {
    await Migration011AddSessionSummaryFields.up(m);
  }

  /// Upgrade to version 12 - add enhanced partners tables
  static Future<void> _upgradeToVersion12(final Migrator m) async {
    await Migration012AddEnhancedPartners.up(m);
  }

  /// Upgrade to version 13 - add consent history retention features
  static Future<void> _upgradeToVersion13(final Migrator m) async {
    await Migration013AddConsentHistoryRetention.up(m);
  }

  /// Upgrade to version 14 - add viewedAt column for retention tracking
  static Future<void> _upgradeToVersion14(final Migrator m) async {
    await Migration014AddViewedAtColumn.up(m);
  }

  /// Upgrade to version 15 - add consent settings tables
  static Future<void> _upgradeToVersion15(final Migrator m) async {
    await Migration015AddConsentSettingsTables.up(m);
  }

  /// Upgrade to version 16 - add STD test documents tables
  static Future<void> _upgradeToVersion16(final Migrator m) async {
    await Migration016AddStdDocumentsTables.up(m);
  }

  /// Upgrade to version 17 - fix STD test documents date columns
  static Future<void> _upgradeToVersion17(final Migrator m) async {
    await Migration017FixStdDocumentsDateColumns.up(m);
  }

  /// Upgrade to version 18 - add preferred_pronouns to users table
  static Future<void> _upgradeToVersion18(final Migrator m) async {
    await Migration018AddUserPronouns.up(m);
  }
}
