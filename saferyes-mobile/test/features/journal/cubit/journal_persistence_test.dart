// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';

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
    expect(await store.getBool('journal.practice', fallback: false), isFalse);
    await cubit.close();
  });
}
