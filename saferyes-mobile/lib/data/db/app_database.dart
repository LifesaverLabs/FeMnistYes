// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/drift.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart'
    show SealedRecording;

part 'app_database.g.dart';

/// A simple on-device key-value store for durable app state (spec: all
/// consent/journal/session data stays on-device, SQLCipher-encrypted).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Metadata for a sealed conflict recording (`docs/sealed_recording_sync.md`).
/// The full [SealedRecording] is stored as JSON in [metaJson]; [linkId] and
/// [cipherRef] are lifted out as columns for the "delete this link's history"
/// query and to reach the matching blob.
class RecordingMetas extends Table {
  TextColumn get id => text()();
  TextColumn get linkId => text()();
  TextColumn get cipherRef => text()();
  TextColumn get metaJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The encrypted audio blob for a sealed recording, keyed by its cipher ref.
class RecordingBlobs extends Table {
  TextColumn get cipherRef => text()();
  BlobColumn get bytes => blob()();

  @override
  Set<Column<Object>> get primaryKey => {cipherRef};
}

/// One real journal entry (a session that actually happened on this device).
/// The full `JournalEntry` is stored as JSON in [entryJson]; [partner] is
/// lifted out for the partner-scoped bulk delete and [endedAtMillis] for
/// newest-first ordering.
class JournalEntryRows extends Table {
  TextColumn get id => text()();
  TextColumn get partner => text()();
  IntColumn get endedAtMillis => integer()();
  TextColumn get entryJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The on-device drift database. The [QueryExecutor] is injected so tests use
/// an in-memory database and the app uses the SQLCipher-encrypted one (see
/// `connection.dart` / MANDATORY_INTEGRATION_SETUP.md).
@DriftDatabase(
  tables: [Settings, RecordingMetas, RecordingBlobs, JournalEntryRows],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (final Migrator m) => m.createAll(),
    onUpgrade: (final Migrator m, final int from, final int to) async {
      if (from < 2) {
        await m.createTable(recordingMetas);
        await m.createTable(recordingBlobs);
      }
      if (from < 3) {
        await m.createTable(journalEntryRows);
      }
    },
  );

  /// Deletes EVERY row in EVERY table (delete-account): settings, recording
  /// metadata, and encrypted clip blobs. One transaction — all or nothing.
  Future<void> eraseEverything() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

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
