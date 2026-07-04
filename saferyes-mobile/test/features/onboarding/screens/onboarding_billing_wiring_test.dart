// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Wires OnboardingHost over a real PartnershipCubit and checks the trial-gate
/// choice is applied to the partnership plan (the fix for the dropped
/// TrialChoice return value).
class _Harness {
  _Harness() {
    identity = IdentityCubit();
    partnership = PartnershipCubit(scenario: Scenario.newUser);
    onboarding = OnboardingCubit(
      identity: identity,
      // The trial gate shows the choose branch (plan none, paired).
      planSnapshot: () => (
        plan: partnership.state.plan,
        paired: true,
        trialActive: partnership.state.trialActive,
      ),
    );
  }

  late final IdentityCubit identity;
  late final PartnershipCubit partnership;
  late final OnboardingCubit onboarding;

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider<OnboardingCubit>.value(value: onboarding),
      BlocProvider<IdentityCubit>.value(value: identity),
      BlocProvider<PartnershipCubit>.value(value: partnership),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const OnboardingHost(),
    ),
  );

  Future<void> pumpAtTrial(final WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    onboarding
      ..start()
      ..toTrial();
    await tester.pumpWidget(build());
    await tester.pumpAndSettle();
  }
}

Future<void> _tapText(final WidgetTester tester, final String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('subscribe on the trial gate starts the trial as primary', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pumpAtTrial(tester);
    expect(find.text('7 days free'), findsOneWidget);
    expect(h.partnership.state.plan, PlanRole.none);

    await _tapText(tester, 'Start 7-day free trial');

    expect(h.onboarding.state.pendingTrialChoice, isNotNull);
    expect(h.partnership.state.plan, PlanRole.primary);
    expect(h.partnership.state.trialActive, isTrue);
  });

  testWidgets('"partner subscribes" makes this device the secondary', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pumpAtTrial(tester);

    // The partner-covers link (paired + plan none shows it).
    await _tapText(tester, 'Your partner is subscribing instead');

    expect(h.partnership.state.plan, PlanRole.secondary);
  });
}
