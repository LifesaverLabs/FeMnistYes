// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';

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

  test(
    'the saved plan persists across cubit instances via the store',
    () async {
      final first = BirthControlCubit(store: store);
      await _settle();
      first
        ..modeTap(BirthControlMode.prevent)
        ..methodTap('implant') // hormonal
        ..methodTap('condom') // barrier
        ..save();
      await _settle();
      await first.close();

      // Persisted to the store.
      expect(await store.getBool('birthControl.done'), isTrue);
      expect(await store.getString('birthControl.mode'), 'prevent');
      expect(
        await store.getString('birthControl.selectedIds'),
        'implant,condom',
      );

      // A fresh cubit hydrates from the store.
      final second = BirthControlCubit(store: store);
      await _settle();
      expect(second.state.done, isTrue);
      expect(second.state.mode, BirthControlMode.prevent);
      expect(second.state.selectedIds, ['implant', 'condom']);
      // Transient sheet state is never restored.
      expect(second.state.detailOpen, isFalse);
      await second.close();
    },
  );

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = BirthControlCubit();
    await _settle();
    expect(cubit.state.done, isFalse);
    expect(cubit.state.selectedIds, isEmpty);
    cubit
      ..methodTap('implant')
      ..save();
    expect(cubit.state.done, isTrue);
    // Nothing was written to the store.
    expect(await store.getBool('birthControl.done'), isFalse);
    expect(await store.getString('birthControl.selectedIds'), isNull);
    await cubit.close();
  });
}
