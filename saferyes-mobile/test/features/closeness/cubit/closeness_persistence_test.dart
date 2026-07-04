// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';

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

  test('durable closeness fields persist across cubit instances', () async {
    final first = ClosenessCubit(store: store);
    await _settle();
    first
      ..open()
      ..wantTap(ClosenessWant.more)
      ..noteChanged('Just tired lately')
      ..talkToggle()
      ..toggleCue(3)
      ..toggleCue(1)
      ..toggleDay('Fri')
      ..toggleDay('Mon')
      ..send();
    await _settle();
    await first.close();

    // Persisted to the store, serialized per the agreed encoding.
    expect(await store.getBool('closeness.done'), isTrue);
    expect(await store.getString('closeness.want'), 'more');
    expect(await store.getString('closeness.note'), 'Just tired lately');
    expect(await store.getBool('closeness.talk'), isTrue);
    expect(await store.getString('closeness.cues'), '[3,1]');
    expect(await store.getString('closeness.zones'), '["Fri","Mon"]');

    // A fresh cubit hydrates from the store.
    final second = ClosenessCubit(store: store);
    await _settle();
    expect(second.state.done, isTrue);
    expect(second.state.want, ClosenessWant.more);
    expect(second.state.note, 'Just tired lately');
    expect(second.state.talk, isTrue);
    expect(second.state.cues, [3, 1]);
    expect(second.state.zones, ['Fri', 'Mon']);
    // Transient sheet flag is never restored.
    expect(second.state.isOpen, isFalse);
    await second.close();
  });

  test('the transient sheet flag is not persisted', () async {
    final first = ClosenessCubit(store: store);
    await _settle();
    first.open();
    await _settle();
    await first.close();

    // Opening the sheet writes nothing.
    expect(await store.getString('closeness.want'), isNull);
    expect(await store.getBool('closeness.done', fallback: true), isTrue);

    final second = ClosenessCubit(store: store);
    await _settle();
    expect(second.state.isOpen, isFalse);
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = ClosenessCubit();
    await _settle();
    expect(cubit.state, const ClosenessState());
    cubit
      ..wantTap(ClosenessWant.less)
      ..send();
    expect(cubit.state.done, isTrue);
    expect(cubit.state.want, ClosenessWant.less);
    // Nothing was written to the store.
    expect(await store.getBool('closeness.done', fallback: false), isFalse);
    expect(await store.getString('closeness.want'), isNull);
    await cubit.close();
  });
}
