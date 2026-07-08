// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';

/// Durable home for REAL journal entries (sessions that actually happened on
/// this device). The demo seeds never pass through here — they live in code
/// as preview/widget-test affordances.
abstract class JournalEntryStore {
  /// All stored entries, newest first.
  Future<List<JournalEntry>> list();

  /// Inserts or replaces one entry.
  Future<void> upsert(final JournalEntry entry);

  /// The partner-scoped bulk delete (spec 03 §10): removes every entry
  /// recorded with [partner]. Biometric-gated upstream.
  Future<void> deleteAllForPartner(final String partner);
}

/// [JournalEntryStore] backed by the SQLCipher-encrypted drift database —
/// entries survive restarts, encrypted at rest. The full [JournalEntry] rides
/// as JSON with partner + end time lifted out for the bulk-delete query and
/// newest-first ordering.
class DriftJournalEntryStore implements JournalEntryStore {
  DriftJournalEntryStore(this._db);

  final AppDatabase _db;

  @override
  Future<List<JournalEntry>> list() async {
    final rows = await (_db.select(
      _db.journalEntryRows,
    )..orderBy([(final t) => OrderingTerm.desc(t.endedAtMillis)])).get();
    return [
      for (final r in rows)
        JournalEntry.fromJson(jsonDecode(r.entryJson) as Map<String, Object?>),
    ];
  }

  @override
  Future<void> upsert(final JournalEntry entry) => _db
      .into(_db.journalEntryRows)
      .insertOnConflictUpdate(
        JournalEntryRowsCompanion.insert(
          id: entry.id,
          partner: entry.partner,
          endedAtMillis: entry.endedAt?.millisecondsSinceEpoch ?? 0,
          entryJson: jsonEncode(entry.toJson()),
        ),
      );

  @override
  Future<void> deleteAllForPartner(final String partner) => (_db.delete(
    _db.journalEntryRows,
  )..where((final t) => t.partner.equals(partner))).go();
}
