// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// A simple on-device key-value store for durable app state (spec: all
/// consent/journal/session data stays on-device, SQLCipher-encrypted).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The on-device drift database. The [QueryExecutor] is injected so tests use
/// an in-memory database and the app uses the SQLCipher-encrypted one (see
/// `connection.dart` / MANDATORY_INTEGRATION_SETUP.md).
@DriftDatabase(tables: [Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  /// Reads a raw value, or null when the key is unset.
  Future<String?> getValue(final String key) async {
    final row = await (select(
      settings,
    )..where((final t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Inserts or updates a value.
  Future<void> setValue(final String key, final String value) => into(
    settings,
  ).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  /// Removes a key.
  Future<void> deleteValue(final String key) =>
      (delete(settings)..where((final t) => t.key.equals(key))).go();
}
