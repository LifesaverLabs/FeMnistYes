// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/db/app_database.dart';

/// Typed façade over the on-device [AppDatabase] settings table for durable
/// app flags and small values (practice mode, plan, consent-pulse, etc.).
class SettingsStore {
  const SettingsStore(this._db);

  final AppDatabase _db;

  /// The underlying on-device database. Exposed so other on-device stores that
  /// share the same encrypted [AppDatabase] (e.g. `DriftRecordingStore`) can be
  /// built from the single store the composition root already opened, without
  /// re-opening or re-wiring the connection.
  AppDatabase get db => _db;

  Future<bool> getBool(final String key, {final bool fallback = false}) async {
    final String? value = await _db.getValue(key);
    return value == null ? fallback : value == 'true';
  }

  Future<void> setBool(final String key, {required final bool value}) =>
      _db.setValue(key, value ? 'true' : 'false');

  Future<String?> getString(final String key) => _db.getValue(key);

  Future<void> setString(final String key, final String value) =>
      _db.setValue(key, value);

  Future<int> getInt(final String key, {final int fallback = 0}) async {
    final String? value = await _db.getValue(key);
    return value == null ? fallback : (int.tryParse(value) ?? fallback);
  }

  Future<void> setInt(final String key, final int value) =>
      _db.setValue(key, '$value');

  Future<void> remove(final String key) => _db.deleteValue(key);
}
