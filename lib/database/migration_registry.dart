import 'migration.dart';

/// Registry for all database migrations
/// 
/// This uses a registration pattern where each migration file
/// registers itself with the registry. This avoids the need for
/// code generation or reflection.
class MigrationRegistry {
  static final MigrationRegistry _instance = MigrationRegistry._internal();
  
  factory MigrationRegistry() => _instance;
  
  MigrationRegistry._internal();
  
  final List<Migration> _migrations = [];
  
  /// Register a migration
  void register(Migration migration) {
    _migrations.add(migration);
    // Keep migrations sorted by version
    _migrations.sort((a, b) => a.version.compareTo(b.version));
  }
  
  /// Get all registered migrations
  List<Migration> get migrations => List.unmodifiable(_migrations);
  
  /// Get migration by version
  Migration? getMigrationByVersion(int version) {
    try {
      return _migrations.firstWhere((m) => m.version == version);
    } catch (e) {
      return null;
    }
  }
  
  /// Get migrations in version range
  List<Migration> getMigrationsInRange(int fromVersion, int toVersion) {
    return _migrations.where((m) => 
      m.version > fromVersion && m.version <= toVersion
    ).toList();
  }
  
  /// Clear all registrations (useful for testing)
  void clear() {
    _migrations.clear();
  }
}