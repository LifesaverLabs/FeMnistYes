import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'migration.dart';
import 'migration_registry.dart';

/// Manages database migrations similar to Liquibase
class MigrationManager {
  final List<Migration> migrations;
  final bool throwOnDowngradeError;
  
  MigrationManager({
    required List<Migration> migrations,
    this.throwOnDowngradeError = true,
  }) : migrations = List<Migration>.from(migrations) {
    // Sort migrations by version to ensure proper order
    this.migrations.sort((a, b) => a.version.compareTo(b.version));
  }
  
  /// Factory constructor that loads migrations from the registry
  static MigrationManager fromRegistry() {
    final registry = MigrationRegistry();
    return MigrationManager(migrations: registry.migrations);
  }
  
  /// Get the latest migration version
  int get latestVersion {
    if (migrations.isEmpty) return 1;
    return migrations.last.version;
  }
  
  /// Initialize the migration tracking table
  Future<void> initializeMigrationTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER PRIMARY KEY,
        description TEXT NOT NULL,
        author TEXT,
        executed_at DATETIME NOT NULL,
        execution_time_ms INTEGER,
        checksum TEXT,
        success BOOLEAN NOT NULL DEFAULT 1,
        error_message TEXT,
        tags TEXT
      )
    ''');
    
    // Create index for faster lookups
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_schema_migrations_executed_at 
      ON schema_migrations(executed_at)
    ''');
  }
  
  /// Get applied migrations from the database
  Future<List<int>> getAppliedMigrations(Database db) async {
    final results = await db.query(
      'schema_migrations',
      columns: ['version'],
      where: 'success = ?',
      whereArgs: [1],
      orderBy: 'version ASC',
    );
    
    return results.map((row) => row['version'] as int).toList();
  }
  
  /// Record a migration as applied
  Future<void> recordMigration(
    Database db,
    Migration migration,
    int executionTimeMs,
    {String? error}
  ) async {
    await db.insert('schema_migrations', {
      'version': migration.version,
      'description': migration.description,
      'author': migration.author,
      'executed_at': DateTime.now().toIso8601String(),
      'execution_time_ms': executionTimeMs,
      'success': error == null ? 1 : 0,
      'error_message': error,
      'tags': migration.tags.join(','),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
  
  /// Remove a migration record (for rollbacks)
  Future<void> removeMigrationRecord(Database db, int version) async {
    await db.delete(
      'schema_migrations',
      where: 'version = ?',
      whereArgs: [version],
    );
  }
  
  /// Execute onCreate - runs all migrations from scratch
  Future<void> onCreate(Database db, int version) async {
    debugPrint('[MigrationManager] Creating new database at version $version');
    
    // Initialize migration tracking table
    await initializeMigrationTable(db);
    
    // Run all migrations up to the target version
    final migrationsToRun = migrations.where((m) => m.version <= version).toList();
    
    for (final migration in migrationsToRun) {
      await _runMigration(db, migration, 0, version);
    }
  }
  
  /// Execute onUpgrade - runs migrations from oldVersion to newVersion
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('[MigrationManager] Upgrading database from $oldVersion to $newVersion');
    
    // Ensure migration table exists
    await initializeMigrationTable(db);
    
    // Get already applied migrations
    final appliedMigrations = await getAppliedMigrations(db);
    
    // Find migrations to run
    final migrationsToRun = migrations.where((m) => 
      m.version > oldVersion && 
      m.version <= newVersion &&
      !appliedMigrations.contains(m.version)
    ).toList();
    
    debugPrint('[MigrationManager] Found ${migrationsToRun.length} migrations to run');
    
    for (final migration in migrationsToRun) {
      await _runMigration(db, migration, oldVersion, newVersion);
    }
  }
  
  /// Execute onDowngrade - rolls back migrations from oldVersion to newVersion
  Future<void> onDowngrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('[MigrationManager] Downgrading database from $oldVersion to $newVersion');
    
    if (throwOnDowngradeError) {
      throw Exception(
        'Database downgrade from version $oldVersion to $newVersion is not supported'
      );
    }
    
    // Ensure migration table exists
    await initializeMigrationTable(db);
    
    // Find migrations to rollback (in reverse order)
    final migrationsToRollback = migrations
      .where((m) => m.version > newVersion && m.version <= oldVersion)
      .toList()
      .reversed;
    
    for (final migration in migrationsToRollback) {
      await _rollbackMigration(db, migration, oldVersion, newVersion);
    }
  }
  
  /// Run a single migration
  Future<void> _runMigration(
    Database db,
    Migration migration,
    int fromVersion,
    int toVersion,
  ) async {
    final stopwatch = Stopwatch()..start();
    final context = MigrationContext(
      database: db,
      fromVersion: fromVersion,
      toVersion: toVersion,
    );
    
    try {
      debugPrint('[MigrationManager] Running migration ${migration.version}: ${migration.description}');
      
      // Check if migration can be applied
      if (!await migration.canApply(context)) {
        debugPrint('[MigrationManager] Migration ${migration.version} cannot be applied, skipping');
        return;
      }
      
      // Run the migration
      if (migration.runInTransaction) {
        await db.transaction((txn) async {
          final txnContext = MigrationContext(
            database: txn,
            fromVersion: fromVersion,
            toVersion: toVersion,
          );
          await migration.up(txnContext);
        });
      } else {
        await migration.up(context);
      }
      
      // Call after migration hook
      await migration.afterMigration(context);
      
      // Record successful migration
      stopwatch.stop();
      await recordMigration(db, migration, stopwatch.elapsedMilliseconds);
      
      debugPrint('[MigrationManager] Migration ${migration.version} completed in ${stopwatch.elapsedMilliseconds}ms');
    } catch (e) {
      stopwatch.stop();
      
      // Record failed migration
      await recordMigration(
        db,
        migration,
        stopwatch.elapsedMilliseconds,
        error: e.toString(),
      );
      
      debugPrint('[MigrationManager] Migration ${migration.version} failed: $e');
      rethrow;
    }
  }
  
  /// Rollback a single migration
  Future<void> _rollbackMigration(
    Database db,
    Migration migration,
    int fromVersion,
    int toVersion,
  ) async {
    final context = MigrationContext(
      database: db,
      fromVersion: fromVersion,
      toVersion: toVersion,
    );
    
    try {
      debugPrint('[MigrationManager] Rolling back migration ${migration.version}: ${migration.description}');
      
      // Run the rollback
      if (migration.runInTransaction) {
        await db.transaction((txn) async {
          final txnContext = MigrationContext(
            database: txn,
            fromVersion: fromVersion,
            toVersion: toVersion,
          );
          await migration.down(txnContext);
        });
      } else {
        await migration.down(context);
      }
      
      // Remove migration record
      await removeMigrationRecord(db, migration.version);
      
      debugPrint('[MigrationManager] Rollback of migration ${migration.version} completed');
    } catch (e) {
      debugPrint('[MigrationManager] Rollback of migration ${migration.version} failed: $e');
      rethrow;
    }
  }
  
  /// Get migration history
  Future<List<Map<String, dynamic>>> getMigrationHistory(Database db) async {
    return await db.query(
      'schema_migrations',
      orderBy: 'executed_at DESC',
    );
  }
  
  /// Validate database integrity
  Future<bool> validateDatabase(Database db) async {
    try {
      // Check if all expected migrations have been applied
      final appliedMigrations = await getAppliedMigrations(db);
      final currentVersion = await db.getVersion();
      
      // All migrations up to current version should be applied
      final expectedMigrations = migrations
        .where((m) => m.version <= currentVersion)
        .map((m) => m.version)
        .toSet();
      
      final appliedSet = appliedMigrations.toSet();
      
      if (expectedMigrations.difference(appliedSet).isNotEmpty) {
        debugPrint('[MigrationManager] Missing migrations detected');
        return false;
      }
      
      return true;
    } catch (e) {
      debugPrint('[MigrationManager] Database validation failed: $e');
      return false;
    }
  }
}