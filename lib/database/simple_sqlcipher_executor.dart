// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Package imports:
import 'package:drift/drift.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
// Project imports:
import 'package:safeword/database/database_config.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;

/// Simple SQLCipher query executor that wraps an already-opened database
class SimpleSQLCipherExecutor extends QueryExecutor {
  SimpleSQLCipherExecutor(this.database);
  final sqflite.Database database;
  bool _isInitialized = false;

  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(final QueryExecutorUser user) async {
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
        await user.beforeOpen(this, const OpeningDetails(1, versionNow));
      } else if (!tablesExist) {
        // Database has version but no tables - force onUpgrade to recreate tables
        debugPrint(
          'Database version exists but tables missing - forcing onUpgrade to recreate',
        );
        await user.beforeOpen(this, const OpeningDetails(1, versionNow));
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

  /// Check if a specific table exists in the database
  Future<bool> tableExists(final String tableName) async {
    try {
      final result = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [tableName],
      );
      return result.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking if table $tableName exists: $e');
      return false;
    }
  }

  @override
  Future<void> close() async {
    await database.close();
  }

  @override
  Future<void> runCustom(
    final String statement, [
    final List<Object?>? args,
  ]) async {
    await database.rawQuery(statement, args);
  }

  @override
  Future<int> runDelete(
    final String statement,
    final List<Object?> args,
  ) async => database.rawDelete(statement, args);

  @override
  Future<int> runInsert(
    final String statement,
    final List<Object?> args,
  ) async => database.rawInsert(statement, args);

  @override
  Future<List<Map<String, Object?>>> runSelect(
    final String statement,
    final List<Object?> args,
  ) async => database.rawQuery(statement, args);

  @override
  Future<int> runUpdate(
    final String statement,
    final List<Object?> args,
  ) async => database.rawUpdate(statement, args);

  @override
  Future<void> runBatched(final BatchedStatements statements) async {
    final batch = database.batch();

    for (var i = 0; i < statements.statements.length; i++) {
      final statement = statements.statements[i];
      final args = statements.arguments[i];
      batch.execute(statement, args.arguments);
    }

    await batch.commit(noResult: true);
  }

  @override
  TransactionExecutor beginTransaction() => _SQLCipherTransactionExecutor(this);

  @override
  QueryExecutor beginExclusive() => this;
}

class _SQLCipherTransactionExecutor extends TransactionExecutor {
  _SQLCipherTransactionExecutor(this._parent);
  final SimpleSQLCipherExecutor _parent;

  @override
  SqlDialect get dialect => _parent.dialect;

  @override
  Future<bool> ensureOpen(final QueryExecutorUser user) =>
      _parent.ensureOpen(user);

  @override
  Future<void> runCustom(
    final String statement, [
    final List<Object?>? args,
  ]) async {
    await _parent.database.transaction((final txn) async {
      await txn.rawQuery(statement, args);
    });
  }

  @override
  Future<int> runDelete(
    final String statement,
    final List<Object?> args,
  ) async => _parent.database.transaction(
    (final txn) async => txn.rawDelete(statement, args),
  );

  @override
  Future<int> runInsert(
    final String statement,
    final List<Object?> args,
  ) async => _parent.database.transaction(
    (final txn) async => txn.rawInsert(statement, args),
  );

  @override
  Future<List<Map<String, Object?>>> runSelect(
    final String statement,
    final List<Object?> args,
  ) async => _parent.database.transaction(
    (final txn) async => txn.rawQuery(statement, args),
  );

  @override
  Future<int> runUpdate(
    final String statement,
    final List<Object?> args,
  ) async => _parent.database.transaction(
    (final txn) async => txn.rawUpdate(statement, args),
  );

  @override
  Future<void> runBatched(final BatchedStatements statements) async {
    await _parent.database.transaction((final txn) async {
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
  QueryExecutor beginExclusive() => this;

  @override
  Future<void> send() async {
    // Transaction is committed automatically
  }

  @override
  Future<void> rollback() async {
    // Transaction will be rolled back automatically if not committed
  }
}
