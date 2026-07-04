// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';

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

  test('identity facts persist across cubit instances via the store', () async {
    final first = IdentityCubit(
      clock: FixedClock(DateTime(2026, 7, 3)),
      store: store,
    );
    await _settle();
    first
      ..setDob('2000-01-15')
      ..setMyState('CA')
      ..setMySex('male')
      ..setPartnerSex('female')
      ..setOrientation('gay');
    await _settle();
    await first.close();

    // Persisted to the store.
    expect(await store.getString('identity.dob'), '2000-01-15');
    expect(await store.getString('identity.myState'), 'CA');
    expect(await store.getString('identity.mySex'), 'male');
    expect(await store.getString('identity.partnerSex'), 'female');
    expect(await store.getString('identity.orientation'), 'gay');

    // A fresh cubit hydrates from the store.
    final second = IdentityCubit(
      clock: FixedClock(DateTime(2026, 7, 3)),
      store: store,
    );
    await _settle();
    expect(second.state.dob, '2000-01-15');
    expect(second.state.myState, 'CA');
    expect(second.state.mySex, 'male');
    expect(second.state.partnerSex, 'female');
    expect(second.state.orientation, 'gay');
    await second.close();
  });

  test('an unset dob hydrates as absent (null)', () async {
    final first = IdentityCubit(store: store)..setMyState('NY');
    await _settle();
    await first.close();

    // Nothing was written for dob.
    expect(await store.getString('identity.dob'), isNull);

    final second = IdentityCubit(store: store);
    await _settle();
    expect(second.state.dob, isNull);
    expect(second.state.myState, 'NY');
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = IdentityCubit(clock: FixedClock(DateTime(2026, 7, 3)));
    await _settle();
    expect(cubit.state.dob, isNull);
    expect(cubit.state.myState, '');
    expect(cubit.state.mySex, 'female');
    expect(cubit.state.partnerSex, 'male');
    expect(cubit.state.orientation, 'straight');

    cubit.setMyState('CA');
    expect(cubit.state.myState, 'CA');
    // Nothing was written.
    expect(await store.getString('identity.myState'), isNull);
    await cubit.close();
  });
}
