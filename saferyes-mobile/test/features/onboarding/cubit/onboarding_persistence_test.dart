// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

/// Lets async hydrate + the fire-and-forget progress writes settle.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });
  tearDown(() => db.close());

  OnboardingCubit build() =>
      OnboardingCubit(identity: IdentityCubit(), store: store);

  test('resumes at the saved position after a relaunch (process death)',
      () async {
    final OnboardingCubit c = build();
    await _settle(); // first run → welcome
    expect(c.state.step, OnboardingStep.welcome);
    expect(c.state.onboard, isTrue);

    // Make some progress, then background → OS kills the process (close).
    c
      ..welcomeSkip() // → account
      ..accountEmailOpen()
      ..nameChanged('Jess Chen')
      ..emailChanged('jess@example.com');
    await _settle();
    await c.close();

    // Relaunch: a fresh cubit on the SAME store resumes where we left off.
    final OnboardingCubit c2 = build();
    await _settle();
    expect(c2.state.step, OnboardingStep.account, reason: 'not back to welcome');
    expect(c2.state.accountStep, OnboardingAccountStep.email);
    expect(c2.state.nameInput, 'Jess Chen');
    expect(c2.state.emailInput, 'jess@example.com');
    expect(c2.state.onboard, isTrue);
    expect(c2.state.completed, isFalse);
    await c2.close();
  });

  test('a completed onboarding does not resume onboarding', () async {
    final OnboardingCubit c = build();
    await _settle();
    c.finish();
    await _settle();
    await c.close();

    final OnboardingCubit c2 = build();
    await _settle();
    expect(c2.state.completed, isTrue);
    expect(c2.state.onboard, isFalse, reason: 'shell shows, not onboarding');
    await c2.close();
  });

  test('a corrupt snapshot falls back to a fresh welcome start', () async {
    await store.setBool('onboarding.completed', value: false);
    await store.setString('onboarding.progress', '{not valid json');
    final OnboardingCubit c = build();
    await _settle();
    expect(c.state.step, OnboardingStep.welcome);
    expect(c.state.onboard, isTrue);
    expect(c.state.completed, isFalse);
    await c.close();
  });
}
