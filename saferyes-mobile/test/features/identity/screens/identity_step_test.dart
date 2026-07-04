// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness() {
    identity = IdentityCubit();
    onboarding = OnboardingCubit(identity: identity);
  }

  late final IdentityCubit identity;
  late final OnboardingCubit onboarding;

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider<OnboardingCubit>.value(value: onboarding),
      BlocProvider<IdentityCubit>.value(value: identity),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OnboardingHost(),
    ),
  );

  /// Renders straight into the account step's identity sub-step.
  Future<void> pumpAtIdentity(final WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    onboarding
      ..start()
      ..welcomeSkip()
      ..toggleTerms();
    await onboarding.accountApple();
    await tester.pumpWidget(build());
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('renders the identity fields and reflects a chosen DOB', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pumpAtIdentity(tester);

    expect(find.text('A few things about you'), findsOneWidget);
    expect(find.text('Choose your birthdate'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Straight'), findsOneWidget);

    h.identity.setDob('1990-01-01');
    await tester.pumpAndSettle();
    expect(find.text('1990-01-01'), findsOneWidget);
  });

  testWidgets('blocks under-14 with the too-young card', (final tester) async {
    final h = _Harness();
    await h.pumpAtIdentity(tester);

    h.identity
      ..setDob('2015-01-01')
      ..setMyState('CA');
    await tester.pumpAndSettle();

    expect(find.textContaining('too young for Safer Yes'), findsWidgets);
    expect(h.onboarding.identityReady, isFalse);

    await tester.tap(find.text('Too young for Safer Yes'));
    await tester.pumpAndSettle();
    expect(h.onboarding.state.step, OnboardingStep.account); // still gated
  });

  testWidgets('shows minor + guardian notes for a 14–17 birthdate', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pumpAtIdentity(tester);

    h.identity
      ..setDob('2010-01-01')
      ..setMyState('CA');
    await tester.pumpAndSettle();

    expect(find.textContaining('under 18'), findsWidgets);
    expect(find.textContaining('parent or legal guardian'), findsOneWidget);
  });

  testWidgets('adult identity passes the gate and advances to how', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pumpAtIdentity(tester);

    h.identity
      ..setDob('1990-01-01')
      ..setMyState('CA')
      ..setMySex('female');
    await tester.pumpAndSettle();
    expect(h.onboarding.identityReady, isTrue);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(h.onboarding.state.step, OnboardingStep.how);
  });
}
