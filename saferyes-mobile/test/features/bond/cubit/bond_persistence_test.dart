// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

/// A clean green end grows the streak by one (spec 07 §4.2).
const SessionEndOutcome _cleanGreen = SessionEndOutcome(
  wasRed: false,
  yellowOpen: false,
  practice: false,
);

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

  test('durable bond progress persists across cubit instances', () async {
    // A previously persisted 4-night streak (fresh installs hydrate to ZERO
    // — the 4-green demo seed never leaks onto a device).
    await store.setInt('bond.greens', 4);
    final first = BondCubit(store: store);
    await _settle();
    first
      ..applySessionEnd(_cleanGreen) // greens 4 → 5
      ..markDrillComplete() // drill → true
      ..certify(allMet: true) // certified → true
      ..saveToJournal(); // journaled → true
    await _settle();
    await first.close();

    // Persisted to the store.
    expect(await store.getInt('bond.greens'), 5);
    expect(await store.getBool('bond.certified'), isTrue);
    expect(await store.getBool('bond.drill'), isTrue);
    expect(await store.getBool('bond.journaled'), isTrue);

    // A fresh cubit hydrates from the store.
    final second = BondCubit(store: store);
    await _settle();
    expect(second.state.greens, 5);
    expect(second.state.certified, isTrue);
    expect(second.state.drill, isTrue);
    expect(second.state.journaled, isTrue);
    await second.close();
  });

  test('a sever resets and persists the wiped progress', () async {
    final first = BondCubit(store: store);
    await _settle();
    first
      ..applySessionEnd(_cleanGreen) // greens 4 → 5
      ..markDrillComplete()
      ..certify(allMet: true)
      ..saveToJournal()
      ..sever(); // everything durable resets to 0/false
    await _settle();
    await first.close();

    final second = BondCubit(store: store);
    await _settle();
    expect(second.state.greens, 0);
    expect(second.state.certified, isFalse);
    expect(second.state.drill, isFalse);
    expect(second.state.journaled, isFalse);
    // Transient severed banner is NOT persisted.
    expect(second.state.severed, isFalse);
    await second.close();
  });

  test('hydrated greens are clamped to the cap', () async {
    await store.setInt('bond.greens', 99);
    final cubit = BondCubit(store: store);
    await _settle();
    expect(cubit.state.greens, BondState.greensCap);
    await cubit.close();
  });

  test(
    'without a store the cubit stays in-memory and writes nothing',
    () async {
      final cubit = BondCubit();
      await _settle();
      expect(cubit.state.greens, 4);
      cubit.applySessionEnd(_cleanGreen); // 4 → 5
      expect(cubit.state.greens, 5);
      // Nothing was written to the store.
      expect(await store.getInt('bond.greens', fallback: -1), -1);
      await cubit.close();
    },
  );
}
