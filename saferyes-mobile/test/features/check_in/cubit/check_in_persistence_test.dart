// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';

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
    'prepped consent persists across cubit instances via the store',
    () async {
      final first = CheckInCubit(store: store);
      await _settle();
      first.savePreppedConsent();
      await _settle();
      await first.close();

      // Persisted to the store.
      expect(await store.getBool('checkIn.preppedConsentSaved'), isTrue);

      // A fresh cubit hydrates from the store.
      final second = CheckInCubit(store: store);
      await _settle();
      expect(second.state.preppedConsentSaved, isTrue);

      // Consuming the prep clears the durable flag.
      second.freshSign();
      await _settle();
      expect(await store.getBool('checkIn.preppedConsentSaved'), isFalse);
      await second.close();

      // A third cubit hydrates the cleared value.
      final third = CheckInCubit(store: store);
      await _settle();
      expect(third.state.preppedConsentSaved, isFalse);
      await third.close();
    },
  );

  test('notTonight clears the durable flag', () async {
    final cubit = CheckInCubit(store: store);
    await _settle();
    cubit.savePreppedConsent();
    await _settle();
    expect(await store.getBool('checkIn.preppedConsentSaved'), isTrue);

    cubit.notTonight();
    await _settle();
    expect(await store.getBool('checkIn.preppedConsentSaved'), isFalse);
    await cubit.close();
  });

  test('without a store the cubit stays in-memory only', () async {
    final cubit = CheckInCubit();
    await _settle();
    expect(cubit.state.preppedConsentSaved, isFalse);
    cubit.savePreppedConsent();
    expect(cubit.state.preppedConsentSaved, isTrue);
    // Nothing was written.
    expect(await store.getBool('checkIn.preppedConsentSaved'), isFalse);
    await cubit.close();
  });
}
