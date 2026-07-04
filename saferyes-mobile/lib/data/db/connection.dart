// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/db/sqlcipher_executor.dart';

/// Provides the SQLCipher passphrase for the on-device database.
///
/// The passphrase is a random 256-bit value minted once on first launch and
/// held in the platform keychain/keystore (via `flutter_secure_storage`), so
/// it never lives in source or in the database file. Losing it makes the
/// database unreadable — which is the point.
class DatabasePasswordProvider {
  DatabasePasswordProvider({
    final FlutterSecureStorage? storage,
    final Random? random,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _random = random ?? Random.secure();

  static const String _storageKey = 'saferyes_db_passphrase';

  final FlutterSecureStorage _storage;
  final Random _random;

  Future<String> getPassword() async {
    final String? existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final List<int> bytes = List<int>.generate(32, (final _) => _random.nextInt(256));
    final String passphrase = base64UrlEncode(bytes);
    await _storage.write(key: _storageKey, value: passphrase);
    return passphrase;
  }
}

/// Opens the SQLCipher-encrypted on-device [AppDatabase] (spec: all durable
/// app state stays on-device, encrypted). The schema is created here on first
/// open so the drift executor runs no DDL of its own.
///
/// Device-only: the encrypted database needs the platform keychain + SQLite,
/// so this is called from `main`. Tests and the demo construct `SaferYesApp`
/// without a store and run entirely in memory.
Future<AppDatabase> openEncryptedAppDatabase({
  final DatabasePasswordProvider? passwordProvider,
}) async {
  const int schemaVersion = 1;
  final String password =
      await (passwordProvider ?? DatabasePasswordProvider()).getPassword();

  final directory = await getApplicationDocumentsDirectory();
  final String path = p.join(directory.path, 'saferyes.db');

  final sqflite.Database db = await sqflite.openDatabase(
    path,
    password: password,
    version: schemaVersion,
    onConfigure: (final sqflite.Database db) =>
        db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (final sqflite.Database db, final int version) async {
      // Matches the drift-generated `Settings` schema (see app_database.dart).
      await db.execute(
        'CREATE TABLE IF NOT EXISTS "settings" '
        '("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"));',
      );
    },
  );

  return AppDatabase(SqlCipherExecutor(db, schemaVersion: schemaVersion));
}
