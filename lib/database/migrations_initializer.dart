import 'package:flutter/foundation.dart';
import 'migration_registry.dart';

// Import all migration files here
// Each migration file will auto-register when imported
import 'migrations/migration_001_initial_schema.dart';
import 'migrations/migration_002_speaker_embeddings.dart';
import 'migrations/migration_003_user_achievements.dart';
import 'migrations/migration_004_location_enhancements.dart';
import 'migrations/migration_005_location_name_constraint.dart';
import 'migrations/migration_006_comprehensive_addresses.dart';
import 'migrations/migration_007_consent_tables.dart';
// Add new migration imports here as they are created

/// Initialize all migrations by importing them
/// This should be called once at app startup before database initialization
void initializeMigrations() {
  // The import statements above will cause each migration to register itself
  // Reference the auto-registration to prevent tree-shaking
  _ensureAutoRegistration();
  
  // For debugging in development mode
  if (kDebugMode) {
    final registry = MigrationRegistry();
    debugPrint('[Migrations] Registered ${registry.migrations.length} migrations');
    for (final migration in registry.migrations) {
      debugPrint('  - v${migration.version}: ${migration.description}');
    }
  }
}

/// Ensure auto-registration variables are not optimized away
void _ensureAutoRegistration() {
  // This function ensures that the auto-registration code in each migration
  // file is not removed by tree-shaking by actually referencing the variables.
  
  // Reference each migration's auto-registration variable to prevent tree-shaking
  final registrationStatuses = [
    migration001AutoRegister,
    migration002AutoRegister,
    migration003AutoRegister,
    migration004AutoRegister,
    migration005AutoRegister,
    migration006AutoRegister,
    migration007AutoRegister,
  ];
  
  if (kDebugMode) {
    final activeRegistrations = registrationStatuses.where((status) => status).length;
    debugPrint('[Migrations] Auto-registration check: $activeRegistrations/${registrationStatuses.length} migrations registered');
  }
}