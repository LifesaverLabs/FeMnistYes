// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';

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
    'rules and stamp persist across cubit instances via the store',
    () async {
      final first = GroundRulesCubit(store: store);
      await _settle();
      first
        ..newRuleChanged('No phones in the room')
        ..addRule() // appends a rule
        ..deleteRule(0) // drops the first default
        ..partnerConfirm(); // stamps "today"
      await _settle();
      final expectedRules = List<String>.of(first.state.rules);
      await first.close();

      // Persisted to the store.
      expect(await store.getString('groundRules.rules'), isNotNull);
      expect(
        await store.getString('groundRules.confirmStamp'),
        groundRulesStampToday,
      );

      // A fresh cubit hydrates the durable rule set from the store.
      final second = GroundRulesCubit(store: store);
      await _settle();
      expect(second.state.rules, expectedRules);
      expect(second.state.confirmStamp, groundRulesStampToday);
      await second.close();
    },
  );

  test('applyRemoteRules persists the synced rule set', () async {
    final first = GroundRulesCubit(store: store);
    await _settle();
    first.applyRemoteRules(const ['Lights on', 'Water nearby'], stamp: 'today');
    await _settle();
    await first.close();

    final second = GroundRulesCubit(store: store);
    await _settle();
    expect(second.state.rules, ['Lights on', 'Water nearby']);
    expect(second.state.confirmStamp, 'today');
    await second.close();
  });

  test('a never-saved store keeps the seed default rules', () async {
    final cubit = GroundRulesCubit(store: store);
    await _settle();
    // Nothing persisted yet ⇒ the defaults stand (not wiped to empty).
    expect(cubit.state.rules, groundRulesDefaultRules);
    expect(cubit.state.confirmStamp, groundRulesDefaultStamp);
    await cubit.close();
  });

  test('an explicitly-saved empty rule set hydrates as empty', () async {
    await store.setString('groundRules.rules', '[]');
    final cubit = GroundRulesCubit(store: store);
    await _settle();
    expect(cubit.state.rules, isEmpty);
    await cubit.close();
  });

  test('without a store the cubit keeps its in-memory defaults', () async {
    final cubit = GroundRulesCubit();
    await _settle();
    expect(cubit.state.rules, groundRulesDefaultRules);
    expect(cubit.state.confirmStamp, groundRulesDefaultStamp);
    cubit
      ..newRuleChanged('No phones')
      ..addRule();
    // Nothing was written.
    expect(await store.getString('groundRules.rules'), isNull);
    await cubit.close();
  });
}
