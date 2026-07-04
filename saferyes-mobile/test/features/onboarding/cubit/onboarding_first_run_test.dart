// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late AppDatabase db;
  late SettingsStore store;

  OnboardingCubit build() => OnboardingCubit(
    identity: IdentityCubit(clock: FixedClock(_now)),
    store: store,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test('fresh install hydrates into onboarding (first run)', () async {
    final OnboardingCubit cubit = build();
    await _settle();
    expect(cubit.state.hydrated, isTrue);
    expect(cubit.state.completed, isFalse);
    expect(cubit.state.onboard, isTrue);
    expect(cubit.state.step, OnboardingStep.welcome);
    await cubit.close();
  });

  test(
    'finish persists completion; a later instance skips onboarding',
    () async {
      final OnboardingCubit first = build();
      await _settle();
      first.finish();
      expect(first.state.completed, isTrue);
      expect(first.state.onboard, isFalse);
      await _settle();
      await first.close();

      // A fresh instance over the same store hydrates as already-completed.
      final OnboardingCubit second = build();
      await _settle();
      expect(second.state.hydrated, isTrue);
      expect(second.state.completed, isTrue);
      expect(second.state.onboard, isFalse);
      await second.close();
    },
  );

  test('sign-out clears completion so onboarding shows again', () async {
    final OnboardingCubit first = build();
    await _settle();
    first.finish();
    await _settle();
    await first.close();

    final OnboardingCubit second = build();
    await _settle();
    second.restartAfterSignOut();
    expect(second.state.completed, isFalse);
    expect(second.state.onboard, isTrue);
    await _settle();
    await second.close();

    final OnboardingCubit third = build();
    await _settle();
    expect(third.state.completed, isFalse);
    expect(third.state.onboard, isTrue);
    await third.close();
  });

  test('no store (demo/tests) never hydrates → gate stays on the shell', () {
    final OnboardingCubit cubit = OnboardingCubit(
      identity: IdentityCubit(clock: FixedClock(_now)),
    );
    expect(cubit.state.hydrated, isFalse);
    expect(cubit.state.onboard, isFalse);
    cubit.close();
  });

  test('pair step latches which flow to launch', () async {
    final OnboardingCubit cubit = build();
    await _settle();
    cubit.pairQr();
    expect(cubit.state.pendingPairLaunch, PairLaunch.qr);
    expect(cubit.state.resumeAfterPairing, isTrue);
    expect(cubit.state.onboard, isFalse);
    cubit.resumeFromPairing(needsTrial: true);
    expect(cubit.state.onboard, isTrue);
    expect(cubit.state.step, OnboardingStep.trial);
    await cubit.close();
  });

  test(
    'resumeToPairStep returns to the pair step (cancelled pairing)',
    () async {
      final OnboardingCubit cubit = build();
      await _settle();
      cubit.pairQr();
      cubit.resumeToPairStep();
      expect(cubit.state.onboard, isTrue);
      expect(cubit.state.step, OnboardingStep.pair);
      expect(cubit.state.pairSubStep, PairSubStep.ask);
      expect(cubit.state.resumeAfterPairing, isFalse);
      await cubit.close();
    },
  );
}

final DateTime _now = DateTime(2026, 7, 4);
