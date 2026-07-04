// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';

/// A durable [LedgerStore] backed by the SQLCipher-encrypted on-device
/// [SettingsStore]. The whole append-only, hash-chained record set is held as a
/// JSON array under a single settings key, so ledger entries (SOS raises,
/// sealed clips, …) survive restarts and stay encrypted at rest — without a
/// dedicated drift table/migration.
///
/// Volume is low (a handful of events per session), so rewriting the array on
/// each [append] is acceptable. The chain integrity itself is enforced by
/// [AuditLedger]; this layer only persists what it is handed, in order.
class SettingsBackedLedgerStore implements LedgerStore {
  const SettingsBackedLedgerStore(this._store, {this.key = _defaultKey});

  static const String _defaultKey = 'ledger.records';

  final SettingsStore _store;
  final String key;

  Future<List<AuditRecord>> _load() async {
    final String? raw = await _store.getString(key);
    if (raw == null || raw.isEmpty) {
      return <AuditRecord>[];
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) {
      return <AuditRecord>[];
    }
    return decoded
        .map(
          (final Object? e) =>
              AuditRecord.fromJson((e! as Map).cast<String, Object?>()),
        )
        .toList();
  }

  Future<void> _save(final List<AuditRecord> records) => _store.setString(
    key,
    jsonEncode(<Object?>[for (final AuditRecord r in records) r.toJson()]),
  );

  @override
  Future<void> append(final AuditRecord record) async {
    final List<AuditRecord> records = await _load()
      ..add(record);
    await _save(records);
  }

  @override
  Future<AuditRecord?> last() async {
    final List<AuditRecord> records = await _load();
    return records.isEmpty ? null : records.last;
  }

  @override
  Future<List<AuditRecord>> all() => _load();
}
