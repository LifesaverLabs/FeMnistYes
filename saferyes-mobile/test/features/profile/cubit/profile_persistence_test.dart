// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';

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

  test('durable profile settings persist across cubit instances', () async {
    final first = ProfileCubit(store: store);
    await _settle();
    first
      ..prefLanguageTap() // 0 → 1
      ..prefLanguageTap() // 1 → 2
      ..prefCoachTap() // 0 → 1
      ..prefMorningAfterTimeTap() // 0 → 1
      ..prefMorningAfterTimeTap() // 1 → 2
      ..prefMorningAfterTimeTap() // 2 → 3
      ..prefDrillTap() // 0 → 1
      ..prefDrillTap() // 1 → 2
      ..prefNotificationsTap() // 0 → 1
      ..researchSharingTap() // false → true
      ..crashReportsTap() // (on) true → false
      ..editOpenPronouns()
      ..editChanged('she/her')
      ..editSave();
    await _settle();
    await first.close();

    // Persisted to the store under the profile.* keys.
    expect(await store.getInt('profile.prefLanguage'), 2);
    expect(await store.getInt('profile.prefCoach'), 1);
    expect(await store.getInt('profile.prefMorningAfterTime'), 3);
    expect(await store.getInt('profile.prefDrill'), 2);
    expect(await store.getInt('profile.prefNotifications'), 1);
    expect(await store.getBool('profile.researchSharing'), isTrue);
    expect(
      await store.getBool('profile.crashReports', fallback: true),
      isFalse,
    );
    expect(await store.getString('profile.accountPronouns'), 'she/her');

    // A fresh cubit hydrates the same values from the store.
    final second = ProfileCubit(store: store);
    await _settle();
    expect(second.state.prefLanguage, 2);
    expect(second.state.prefCoach, 1);
    expect(second.state.prefMorningAfterTime, 3);
    expect(second.state.prefDrill, 2);
    expect(second.state.prefNotifications, 1);
    expect(second.state.researchSharing, isTrue);
    expect(second.state.crashOn, isFalse);
    expect(second.state.accountPronouns, 'she/her');
    await second.close();
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final cubit = ProfileCubit();
    await _settle();
    expect(cubit.state.prefLanguage, 0);
    expect(cubit.state.researchSharing, isFalse);
    expect(cubit.state.crashOn, isTrue);

    cubit
      ..prefLanguageTap()
      ..researchSharingTap();
    expect(cubit.state.prefLanguage, 1);
    expect(cubit.state.researchSharing, isTrue);

    // Nothing was written to the store.
    expect(await store.getInt('profile.prefLanguage', fallback: -1), -1);
    expect(
      await store.getBool('profile.researchSharing', fallback: true),
      isTrue,
    );
    await cubit.close();
  });
}
