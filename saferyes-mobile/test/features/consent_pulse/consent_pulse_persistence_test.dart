// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';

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

  test('settings persist across cubit instances via the store', () async {
    final first = ConsentPulseCubit(store: store);
    await _settle();
    first
      ..toggle() // on: true → false
      ..cycleInterval(); // 5 → 10
    await _settle();
    await first.close();

    // Persisted to the store.
    expect(await store.getBool('consentPulse.on'), isFalse);
    expect(await store.getInt('consentPulse.intervalMin'), 10);

    // A fresh cubit hydrates from the store.
    final second = ConsentPulseCubit(store: store);
    await _settle();
    expect(second.state.on, isFalse);
    expect(second.state.intervalMin, 10);
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = ConsentPulseCubit();
    await _settle();
    expect(cubit.state.on, isTrue);
    expect(cubit.state.intervalMin, 5);
    cubit.toggle();
    expect(cubit.state.on, isFalse);
    // Nothing was written.
    expect(await store.getBool('consentPulse.on', fallback: true), isTrue);
    await cubit.close();
  });
}
