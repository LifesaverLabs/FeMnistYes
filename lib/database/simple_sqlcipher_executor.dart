// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;
import 'database_config.dart';

/// Simple SQLCipher query executor that wraps an already-opened database
class SimpleSQLCipherExecutor extends QueryExecutor {
  final sqflite.Database database;
  bool _isInitialized = false;

  SimpleSQLCipherExecutor(this.database);

  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async {
    // This is called by Drift to ensure the database is ready
    // We need to trigger the migration strategy here on first access
    if (!_isInitialized) {
      debugPrint('Triggering Drift migration strategy...');

      // Get the current database version
      final currentVersion = await database.getVersion();
      debugPrint('Current database version: $currentVersion');

      // Check if essential tables exist
      final tablesExist = await _checkTablesExist();
      debugPrint('Essential tables exist: $tablesExist');

      _isInitialized =
          true; // Set this BEFORE calling user.beforeOpen to prevent infinite recursion

      // Determine version parameters for migration
      const versionNow = DatabaseConfig
          .currentSchemaVersion; // Use single source of truth for schema version

      if (currentVersion == 0) {
        // New database - trigger onCreate
        debugPrint('New database detected - triggering onCreate');
        await user.beforeOpen(this, OpeningDetails(1, versionNow));
      } else if (!tablesExist) {
        // Database has version but no tables - force onUpgrade to recreate tables
        debugPrint(
          'Database version exists but tables missing - forcing onUpgrade to recreate',
        );
        await user.beforeOpen(this, OpeningDetails(1, versionNow));
      } else {
        // Existing database with tables - normal path
        debugPrint('Existing database with tables - normal migration path');
        await user.beforeOpen(this, OpeningDetails(currentVersion, versionNow));
      }
    }
    return true;
  }

  /// Check if essential database tables exist
  Future<bool> _checkTablesExist() async {
    try {
      final result = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='users'",
      );
      return result.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking table existence: $e');
      return false;
    }
  }

  @override
  Future<void> close() async {
    await database.close();
  }

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {
    await database.rawQuery(statement, args);
  }

  @override
  Future<int> runDelete(String statement, List<Object?> args) async {
    return await database.rawDelete(statement, args);
  }

  @override
  Future<int> runInsert(String statement, List<Object?> args) async {
    return await database.rawInsert(statement, args);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    String statement,
    List<Object?> args,
  ) async {
    return await database.rawQuery(statement, args);
  }

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async {
    return await database.rawUpdate(statement, args);
  }

  @override
  Future<void> runBatched(BatchedStatements statements) async {
    final batch = database.batch();

    for (var i = 0; i < statements.statements.length; i++) {
      final statement = statements.statements[i];
      final args = statements.arguments[i];
      batch.execute(statement, args.arguments);
    }

    await batch.commit(noResult: true);
  }

  @override
  TransactionExecutor beginTransaction() {
    return _SQLCipherTransactionExecutor(this);
  }

  @override
  QueryExecutor beginExclusive() {
    // Return self as sqflite handles locking internally
    return this;
  }
}

class _SQLCipherTransactionExecutor extends TransactionExecutor {
  final SimpleSQLCipherExecutor _parent;

  _SQLCipherTransactionExecutor(this._parent);

  @override
  SqlDialect get dialect => _parent.dialect;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) => _parent.ensureOpen(user);

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {
    await _parent.database.transaction((txn) async {
      await txn.rawQuery(statement, args);
    });
  }

  @override
  Future<int> runDelete(String statement, List<Object?> args) async {
    return await _parent.database.transaction((txn) async {
      return await txn.rawDelete(statement, args);
    });
  }

  @override
  Future<int> runInsert(String statement, List<Object?> args) async {
    return await _parent.database.transaction((txn) async {
      return await txn.rawInsert(statement, args);
    });
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    String statement,
    List<Object?> args,
  ) async {
    return await _parent.database.transaction((txn) async {
      return await txn.rawQuery(statement, args);
    });
  }

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async {
    return await _parent.database.transaction((txn) async {
      return await txn.rawUpdate(statement, args);
    });
  }

  @override
  Future<void> runBatched(BatchedStatements statements) async {
    await _parent.database.transaction((txn) async {
      final batch = txn.batch();

      for (var i = 0; i < statements.statements.length; i++) {
        final statement = statements.statements[i];
        final args = statements.arguments[i];
        batch.execute(statement, args.arguments);
      }

      await batch.commit(noResult: true);
    });
  }

  @override
  bool get supportsNestedTransactions => false;

  @override
  TransactionExecutor beginTransaction() {
    throw StateError('Nested transactions are not supported');
  }

  @override
  QueryExecutor beginExclusive() {
    return this;
  }

  @override
  Future<void> send() async {
    // Transaction is committed automatically
  }

  @override
  Future<void> rollback() async {
    // Transaction will be rolled back automatically if not committed
  }
}
