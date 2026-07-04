// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  Widget harness(final OnboardingCubit onboarding) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<OnboardingCubit>.value(value: onboarding),
        BlocProvider<IdentityCubit>(
          create: (_) => IdentityCubit(clock: FixedClock(_now)),
        ),
      ],
      child: const OnboardingGate(
        child: Scaffold(body: Center(child: Text('SHELL'))),
      ),
    ),
  );

  testWidgets('first run shows onboarding, not the shell', (
    final tester,
  ) async {
    final OnboardingCubit onboarding = OnboardingCubit(
      identity: IdentityCubit(clock: FixedClock(_now)),
      store: store,
    );
    await tester.pumpWidget(harness(onboarding));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingHost), findsOneWidget);
    expect(find.text('SHELL'), findsNothing);
    await onboarding.close();
  });

  testWidgets('a completed install shows the shell, not onboarding', (
    final tester,
  ) async {
    await store.setBool('onboarding.completed', value: true);
    final OnboardingCubit onboarding = OnboardingCubit(
      identity: IdentityCubit(clock: FixedClock(_now)),
      store: store,
    );
    await tester.pumpWidget(harness(onboarding));
    await tester.pumpAndSettle();

    expect(find.text('SHELL'), findsOneWidget);
    expect(find.byType(OnboardingHost), findsNothing);
    await onboarding.close();
  });

  testWidgets('no store (demo) shows the shell directly', (final tester) async {
    final OnboardingCubit onboarding = OnboardingCubit(
      identity: IdentityCubit(clock: FixedClock(_now)),
    );
    await tester.pumpWidget(harness(onboarding));
    await tester.pumpAndSettle();

    expect(find.text('SHELL'), findsOneWidget);
    expect(find.byType(OnboardingHost), findsNothing);
    await onboarding.close();
  });
}

final DateTime _now = DateTime(2026, 7, 4);
