// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';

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

  test('durable settings persist across cubit instances via the store',
      () async {
    final first = SafetyCubit(store: store);
    await _settle();
    first
      ..vpnToggle() // vpnOn: false → true
      ..trustedContactInvite()
      ..trustedContactLinkAccepted() // set: true, toggles → true
      ..trustedContactToggleAlarm(); // alarm true → false
    await _settle();
    await first.close();

    // Persisted to the store.
    expect(await store.getBool('safety.vpnOn'), isTrue);
    expect(await store.getBool('safety.trustedContactSet'), isTrue);
    expect(await store.getString('safety.trustedContactOnAlarm'), 'false');
    expect(await store.getString('safety.trustedContactOnRed'), 'true');
    expect(await store.getString('safety.trustedContactOnWake'), 'true');

    // A fresh cubit hydrates from the store.
    final second = SafetyCubit(store: store);
    await _settle();
    expect(second.state.vpnOn, isTrue);
    expect(second.state.trustedContactSet, isTrue);
    expect(second.state.trustedContactOnAlarm, isFalse);
    expect(second.state.alarmOn, isFalse);
    expect(second.state.trustedContactOnRed, isTrue);
    expect(second.state.trustedContactOnWake, isTrue);
    await second.close();
  });

  test('a null toggle is stored as absent (unset), not "false"', () async {
    final first = SafetyCubit(store: store);
    await _settle();
    // Turn alarm off then back on: null → false → true, never null again.
    first
      ..trustedContactToggleAlarm()
      ..trustedContactToggleAlarm();
    await _settle();
    await first.close();

    // The red/wake keys were never touched, so they stay absent.
    expect(await store.getString('safety.trustedContactOnRed'), isNull);
    expect(await store.getString('safety.trustedContactOnWake'), isNull);
    expect(await store.getString('safety.trustedContactOnAlarm'), 'true');

    final second = SafetyCubit(store: store);
    await _settle();
    // Absent keys hydrate back to null (treated as on).
    expect(second.state.trustedContactOnRed, isNull);
    expect(second.state.trustedContactOnWake, isNull);
    expect(second.state.redOn, isTrue);
    expect(second.state.trustedContactOnAlarm, isTrue);
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = SafetyCubit();
    await _settle();
    expect(cubit.state.vpnOn, isFalse);
    expect(cubit.state.trustedContactSet, isFalse);
    expect(cubit.state.trustedContactOnAlarm, isNull);
    cubit
      ..vpnToggle()
      ..trustedContactToggleAlarm();
    expect(cubit.state.vpnOn, isTrue);
    expect(cubit.state.trustedContactOnAlarm, isFalse);
    // Nothing was written.
    expect(await store.getBool('safety.vpnOn'), isFalse);
    expect(await store.getString('safety.trustedContactOnAlarm'), isNull);
    await cubit.close();
  });
}
