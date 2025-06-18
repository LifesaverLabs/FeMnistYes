// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

/// Database configuration constants
/// 
/// This file serves as the single source of truth for database versioning
/// and configuration to prevent version mismatches and migration issues.
class DatabaseConfig {
  /// Current schema version for the SteadyYes database
  /// 
  /// This version number MUST be incremented whenever schema changes are made.
  /// It should match the schemaVersion in SteadyYesDatabase and be used throughout
  /// the migration system to ensure consistency.
  static const int currentSchemaVersion = 12;
  
  /// Last version of the old SQLite schema before migration to Drift
  /// 
  /// This is used in the migration system to handle upgrades from legacy
  /// SQLite implementations to the current Drift-based schema.
  static const int lastLegacySQLiteVersion = 7;
  
  /// Database file name
  static const String databaseFileName = 'steady_yes_encrypted_app.db';
}