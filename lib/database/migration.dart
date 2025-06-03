import 'package:sqflite_sqlcipher/sqflite.dart' show ConflictAlgorithm;

/// Base class for database migrations
abstract class Migration {
  /// The version number this migration applies to
  final int version;
  
  /// A description of what this migration does
  final String description;
  
  /// The author of this migration (optional)
  final String? author;
  
  /// The date this migration was created (optional)
  final DateTime? dateCreated;
  
  /// Tags for categorizing migrations (optional)
  final List<String> tags;
  
  /// Whether this migration should run in a transaction
  final bool runInTransaction;
  
  Migration({
    required this.version,
    required this.description,
    this.author,
    this.dateCreated,
    this.tags = const [],
    this.runInTransaction = true,
  });
  
  /// Execute the forward migration
  Future<void> up(MigrationContext context);
  
  /// Execute the rollback migration (optional)
  /// If not implemented, the migration is considered irreversible
  Future<void> down(MigrationContext context) async {
    throw UnsupportedError('Migration $version does not support rollback');
  }
  
  /// Validate that this migration can be applied
  /// Return true if the migration can proceed, false otherwise
  Future<bool> canApply(MigrationContext context) async => true;
  
  /// Called after successful migration
  Future<void> afterMigration(MigrationContext context) async {}
}

/// Context provided to migrations for database operations
class MigrationContext {
  final dynamic database;
  final int fromVersion;
  final int toVersion;
  final Map<String, dynamic> metadata;
  
  MigrationContext({
    required this.database,
    required this.fromVersion,
    required this.toVersion,
    this.metadata = const {},
  });
  
  /// Execute a SQL statement
  Future<void> execute(String sql) async {
    await database.execute(sql);
  }
  
  /// Execute multiple SQL statements
  Future<void> executeBatch(List<String> statements) async {
    final batch = database.batch();
    for (final statement in statements) {
      batch.execute(statement);
    }
    await batch.commit(noResult: true);
  }
  
  /// Query the database
  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    return await database.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }
  
  /// Insert data
  Future<int> insert(
    String table,
    Map<String, dynamic> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    return await database.insert(
      table,
      values,
      nullColumnHack: nullColumnHack,
      conflictAlgorithm: conflictAlgorithm,
    );
  }
  
  /// Update data
  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<dynamic>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    return await database.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs,
      conflictAlgorithm: conflictAlgorithm,
    );
  }
  
  /// Delete data
  Future<int> delete(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    return await database.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }
  
  /// Check if a table exists
  Future<bool> tableExists(String tableName) async {
    final result = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
      [tableName],
    );
    return result.isNotEmpty;
  }
  
  /// Check if a column exists in a table
  Future<bool> columnExists(String tableName, String columnName) async {
    try {
      await database.rawQuery('SELECT $columnName FROM $tableName LIMIT 1');
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Add a column if it doesn't exist
  Future<void> addColumnIfNotExists(
    String tableName,
    String columnName,
    String columnDefinition,
  ) async {
    if (!await columnExists(tableName, columnName)) {
      await execute('ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition');
    }
  }
}

