// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;

/// A drift [QueryExecutor] backed by an already-opened SQLCipher database
/// (`sqflite_sqlcipher`). See `connection.dart` for how the encrypted
/// database is opened; the schema is created there on first open, so drift
/// itself runs no DDL (this executor reports the database as already at the
/// current schema version).
///
/// Ported from safeword-mobile's `SimpleSQLCipherExecutor`, trimmed for
/// Safer Yes's single key-value settings table.
class SqlCipherExecutor extends QueryExecutor {
  SqlCipherExecutor(this._db, {required final int schemaVersion})
    : _schemaVersion = schemaVersion;

  final sqflite.Database _db;
  final int _schemaVersion;
  bool _opened = false;

  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(final QueryExecutorUser user) async {
    if (!_opened) {
      _opened = true;
      // The SQLCipher database was opened + migrated by sqflite in
      // connection.dart, so tell drift it is already current — no onCreate /
      // onUpgrade DDL runs (which would collide with the existing tables).
      await user.beforeOpen(
        this,
        OpeningDetails(_schemaVersion, _schemaVersion),
      );
    }
    return true;
  }

  @override
  Future<void> runCustom(
    final String statement, [
    final List<Object?>? args,
  ]) async {
    await _db.execute(statement, args);
  }

  @override
  Future<int> runInsert(final String statement, final List<Object?> args) =>
      _db.rawInsert(statement, args);

  @override
  Future<int> runUpdate(final String statement, final List<Object?> args) =>
      _db.rawUpdate(statement, args);

  @override
  Future<int> runDelete(final String statement, final List<Object?> args) =>
      _db.rawDelete(statement, args);

  @override
  Future<List<Map<String, Object?>>> runSelect(
    final String statement,
    final List<Object?> args,
  ) => _db.rawQuery(statement, args);

  @override
  Future<void> runBatched(final BatchedStatements statements) async {
    final batch = _db.batch();
    for (var i = 0; i < statements.statements.length; i++) {
      final args = statements.arguments[i];
      batch.execute(statements.statements[i], args.arguments);
    }
    await batch.commit(noResult: true);
  }

  @override
  TransactionExecutor beginTransaction() => _SqlCipherTransaction(this);

  @override
  QueryExecutor beginExclusive() => this;

  @override
  Future<void> close() => _db.close();
}

/// Transaction executor for [SqlCipherExecutor]. sqflite commits/rolls back
/// automatically at the end of the transaction block, so [send]/[rollback]
/// are no-ops and nested transactions are unsupported.
class _SqlCipherTransaction extends TransactionExecutor {
  _SqlCipherTransaction(this._parent);

  final SqlCipherExecutor _parent;

  @override
  SqlDialect get dialect => _parent.dialect;

  @override
  Future<bool> ensureOpen(final QueryExecutorUser user) =>
      _parent.ensureOpen(user);

  @override
  Future<void> runCustom(
    final String statement, [
    final List<Object?>? args,
  ]) => _parent._db.transaction((final txn) => txn.execute(statement, args));

  @override
  Future<int> runInsert(final String statement, final List<Object?> args) =>
      _parent._db.transaction((final txn) => txn.rawInsert(statement, args));

  @override
  Future<int> runUpdate(final String statement, final List<Object?> args) =>
      _parent._db.transaction((final txn) => txn.rawUpdate(statement, args));

  @override
  Future<int> runDelete(final String statement, final List<Object?> args) =>
      _parent._db.transaction((final txn) => txn.rawDelete(statement, args));

  @override
  Future<List<Map<String, Object?>>> runSelect(
    final String statement,
    final List<Object?> args,
  ) => _parent._db.transaction((final txn) => txn.rawQuery(statement, args));

  @override
  Future<void> runBatched(final BatchedStatements statements) =>
      _parent._db.transaction((final txn) async {
        final batch = txn.batch();
        for (var i = 0; i < statements.statements.length; i++) {
          final args = statements.arguments[i];
          batch.execute(statements.statements[i], args.arguments);
        }
        await batch.commit(noResult: true);
      });

  @override
  bool get supportsNestedTransactions => false;

  @override
  TransactionExecutor beginTransaction() =>
      throw StateError('Nested transactions are not supported');

  @override
  QueryExecutor beginExclusive() => this;

  @override
  Future<void> send() async {}

  @override
  Future<void> rollback() async {}
}
