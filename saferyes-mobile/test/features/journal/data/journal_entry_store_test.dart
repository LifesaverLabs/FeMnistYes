// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/features/journal/data/journal_entry_store.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';

void main() {
  late AppDatabase db;
  late DriftJournalEntryStore store;

  JournalEntry entry(
    final String id,
    final String partner,
    final DateTime at,
  ) => JournalEntry.fromSessionEnd(
    id: id,
    partner: partner,
    endedAt: at,
    practice: false,
    wasRed: false,
    yellowOpen: false,
    pauseHonored: false,
    grade: 'A',
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftJournalEntryStore(db);
  });
  tearDown(() => db.close());

  test('entries round-trip through JSON intact', () async {
    final e = JournalEntry.fromSessionEnd(
      id: 'session-1',
      partner: 'Alex',
      endedAt: DateTime(2026, 7, 8, 21, 30),
      practice: true,
      wasRed: false,
      yellowOpen: false,
      pauseHonored: true,
      grade: 'A−',
    );
    await store.upsert(e);
    final all = await store.list();
    expect(all, [e]);
    expect(all.single.endedAt, DateTime(2026, 7, 8, 21, 30));
    expect(all.single.grade, 'A−');
    expect(all.single.kind, 'Practice');
    expect(all.single.statusText, 'One yellow');
  });

  test('list returns newest first regardless of insert order', () async {
    final older = entry('a', 'Alex', DateTime(2026, 6, 2));
    final newest = entry('b', 'Alex', DateTime(2026, 7, 8));
    final middle = entry('c', 'Alex', DateTime(2026, 6, 20));
    await store.upsert(older);
    await store.upsert(newest);
    await store.upsert(middle);
    expect((await store.list()).map((final e) => e.id).toList(), [
      'b',
      'c',
      'a',
    ]);
  });

  test('upsert with the same id replaces, never duplicates', () async {
    await store.upsert(entry('a', 'Alex', DateTime(2026, 7, 2)));
    await store.upsert(entry('a', 'Alex', DateTime(2026, 7, 2, 9)));
    final all = await store.list();
    expect(all, hasLength(1));
    expect(all.single.endedAt, DateTime(2026, 7, 2, 9));
  });

  test("deleteAllForPartner removes exactly that partner's entries", () async {
    await store.upsert(entry('a', 'Alex', DateTime(2026, 7, 2)));
    await store.upsert(entry('b', 'a previous partner', DateTime(2026, 6, 2)));
    await store.upsert(entry('c', 'a previous partner', DateTime(2026, 5, 2)));
    await store.deleteAllForPartner('a previous partner');
    final all = await store.list();
    expect(all.map((final e) => e.id).toList(), ['a']);
  });

  test('eraseEverything (delete-account) clears journal entries too', () async {
    await store.upsert(entry('a', 'Alex', DateTime(2026, 7, 2)));
    await db.eraseEverything();
    expect(await store.list(), isEmpty);
  });
}
