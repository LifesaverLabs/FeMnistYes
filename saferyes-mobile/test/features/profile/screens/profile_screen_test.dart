// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/profile/screens/profile_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness(final Scenario scenario) {
    partnership = PartnershipCubit(scenario: scenario);
    onboarding = OnboardingCubit(
      identity: identity,
      planSnapshot: () {
        final PartnershipState p = partnership.state;
        return (plan: p.plan, paired: p.paired, trialActive: p.trialActive);
      },
    );
  }

  final IdentityCubit identity = IdentityCubit();
  late final PartnershipCubit partnership;
  late final OnboardingCubit onboarding;

  Widget build({final ValueChanged<ProfileFlow>? onOpenFlow}) =>
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: partnership),
          BlocProvider.value(value: onboarding),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ProfileScreen(onOpenFlow: onOpenFlow)),
        ),
      );
}

void main() {
  testWidgets('renders account, plan, and the settings rows', (
    final tester,
  ) async {
    await tester.pumpWidget(_Harness(Scenario.subscriber).build());

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Jess Chen'), findsOneWidget);
    expect(find.text('jess@example.com'), findsOneWidget);
    expect(find.text('Safer Yes Plus · Couples'), findsOneWidget);
    expect(find.text('You’re the primary subscriber'), findsOneWidget);
    for (final String row in [
      'Security',
      'Privacy & legal',
      'Preferences',
      'Send feedback',
    ]) {
      expect(find.text(row), findsOneWidget);
    }
    expect(find.text('Replay welcome & setup'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('tapping sign out fires the sign-out flow', (final tester) async {
    ProfileFlow? opened;
    await tester.pumpWidget(
      _Harness(Scenario.subscriber).build(onOpenFlow: (final f) => opened = f),
    );

    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pump();
    expect(opened, ProfileFlow.signOut);
  });
}
