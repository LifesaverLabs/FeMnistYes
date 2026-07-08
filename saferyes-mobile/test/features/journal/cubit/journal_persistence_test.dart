// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/data/journal_entry_store.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late AppDatabase db;
  late SettingsStore store;
  final Clock clock = FixedClock(DateTime(2026, 7, 3));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test('practice mode persists across cubit instances via the store', () async {
    final first = JournalCubit(clock: clock, store: store);
    await _settle();
    first.togglePractice(); // false → true
    await _settle();
    await first.close();

    // Persisted to the store.
    expect(await store.getBool('journal.practice'), isTrue);

    // A fresh cubit hydrates from the store.
    final second = JournalCubit(clock: clock, store: store);
    await _settle();
    expect(second.state.practice, isTrue);
    await second.close();
  });

  test('without a store the cubit stays on its in-memory default', () async {
    final cubit = JournalCubit(clock: clock);
    await _settle();
    expect(cubit.state.practice, isFalse);
    cubit.togglePractice();
    expect(cubit.state.practice, isTrue);
    // Nothing was written.
    expect(await store.getBool('journal.practice'), isFalse);
    await cubit.close();
  });

  group('real entries + notes survive restarts (the device wiring)', () {
    const outcome = SessionEndOutcome(
      wasRed: false,
      yellowOpen: false,
      practice: false,
      gradeIndex: 3,
    );

    JournalCubit device({final Future<String?> Function()? partnerName}) =>
        JournalCubit(
          clock: clock,
          store: store,
          entries: const [],
          notes: const {},
          entryStore: DriftJournalEntryStore(db),
          partnerName: partnerName,
        );

    test('a recorded session end hydrates into a fresh cubit', () async {
      final first = device(partnerName: () async => 'Alex');
      await _settle();
      await first.recordSessionEnd(outcome);
      await first.close();

      final second = device(partnerName: () async => 'Alex');
      await _settle();
      expect(second.state.entries, hasLength(1));
      expect(second.state.entries.single.partner, 'Alex');
      expect(second.state.entries.single.statusText, 'All clear');
      expect(second.state.entries.single.grade, 'A+');
      expect(second.state.currentPartnerName, 'Alex');
      expect(second.state.trendSeries, hasLength(1));
      await second.close();
    });

    test('a saved note hydrates into a fresh cubit', () async {
      final first = device();
      await _settle();
      first
        ..openNote('clear')
        ..changeNoteDraft('gentle and easy tonight')
        ..saveNote();
      await _settle();
      await first.close();

      final second = device();
      await _settle();
      expect(second.state.noteText('clear'), 'gentle and easy tonight');
      expect(second.state.hasNote('clear'), isTrue);
      await second.close();
    });

    test('partner-scoped bulk delete is durable across restarts', () async {
      final entryStore = DriftJournalEntryStore(db);
      final first = device(partnerName: () async => 'a previous partner');
      await _settle();
      await first.recordSessionEnd(outcome);
      expect(await entryStore.list(), hasLength(1));
      first
        ..requestDelete('a previous partner')
        ..toggleDeleteAcknowledged()
        ..doDelete();
      await _settle();
      await first.close();

      expect(await entryStore.list(), isEmpty);
      final second = device();
      await _settle();
      expect(second.state.entries, isEmpty);
      await second.close();
    });
  });
}
