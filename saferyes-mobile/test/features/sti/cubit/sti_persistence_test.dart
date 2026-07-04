// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test('saved outcome persists across cubit instances via the store', () async {
    final first = StiCubit(store: store);
    await _settle();
    first
      ..lastTestedTap(LastTested.year)
      ..celibacyTap(Celibacy.yes)
      ..shareLevelTap(ShareLevel.date)
      ..complete();
    await _settle();
    await first.close();

    // Persisted to the store as enum names / bool.
    expect(await store.getBool('sti.done'), isTrue);
    expect(await store.getString('sti.lastTested'), 'year');
    expect(await store.getString('sti.celibacy'), 'yes');
    expect(await store.getString('sti.shareLevel'), 'date');

    // A fresh cubit hydrates the durable answers (but not transient step/nav).
    final second = StiCubit(store: store);
    await _settle();
    expect(second.state.done, isTrue);
    expect(second.state.lastTested, LastTested.year);
    expect(second.state.celibacy, Celibacy.yes);
    expect(second.state.shareLevel, ShareLevel.date);
    expect(second.state.step, StiStep.none);
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = StiCubit();
    await _settle();
    expect(cubit.state.done, isFalse);
    expect(cubit.state.lastTested, LastTested.none);
    expect(cubit.state.celibacy, Celibacy.none);
    expect(cubit.state.shareLevel, ShareLevel.none);

    cubit
      ..lastTestedTap(LastTested.recent)
      ..complete();
    expect(cubit.state.done, isTrue);

    // Nothing was written to the store.
    expect(await store.getBool('sti.done', fallback: false), isFalse);
    expect(await store.getString('sti.lastTested'), isNull);
    await cubit.close();
  });
}
