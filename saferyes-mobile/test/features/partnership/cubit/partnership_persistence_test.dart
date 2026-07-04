// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';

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
    'durable plan/billing/pairing state persists across instances',
    () async {
      // Start fresh (no partner, no plan) so the mutations below are visible.
      final first = PartnershipCubit(scenario: Scenario.newUser, store: store);
      await _settle();
      await first.startTrialAsPrimary(); // plan → primary, trialActive → true
      await first.billSetMonthly(); // billCycle → monthly
      first.confirmMatch(obResume: false); // paired → true
      await _settle();
      await first.close();

      // Persisted to the store.
      expect(await store.getString('partnership.plan'), 'primary');
      expect(await store.getBool('partnership.trialActive'), isTrue);
      expect(await store.getString('partnership.billCycle'), 'monthly');
      expect(await store.getBool('partnership.paired'), isTrue);

      // A fresh cubit with the SAME scenario hydrates the persisted overrides,
      // beating the scenario defaults (newUser ⇒ plan none, unpaired, annual).
      final second = PartnershipCubit(scenario: Scenario.newUser, store: store);
      await _settle();
      expect(second.state.plan, PlanRole.primary);
      expect(second.state.trialActive, isTrue);
      expect(second.state.billCycle, BillCycle.monthly);
      expect(second.state.paired, isTrue);
      await second.close();
    },
  );

  test('a persisted plan wins over the scenario default', () async {
    // Persist a secondary plan for what would otherwise default to primary.
    final first = PartnershipCubit(
      store: store,
    ); // Scenario.subscriber ⇒ primary
    await _settle();
    expect(first.state.plan, PlanRole.primary);
    await first.becomeSecondary(); // plan → secondary, persisted
    await _settle();
    await first.close();

    final second = PartnershipCubit(store: store);
    await _settle();
    expect(second.state.plan, PlanRole.secondary); // override, not primary
    await second.close();
  });

  test('without a store the cubit stays on its scenario defaults', () async {
    final cubit = PartnershipCubit();
    await _settle();
    expect(cubit.state.plan, PlanRole.primary);
    expect(cubit.state.paired, isTrue);
    expect(cubit.state.billCycle, BillCycle.annual);

    await cubit.billSetMonthly();
    expect(cubit.state.billCycle, BillCycle.monthly);
    // Nothing was written to the store.
    expect(await store.getString('partnership.billCycle'), isNull);
    await cubit.close();
  });
}
