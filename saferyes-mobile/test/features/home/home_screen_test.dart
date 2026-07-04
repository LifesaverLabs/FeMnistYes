// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/home/screens/home_screen.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/shell/cubit/nav_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Builds the exact cubit graph [HomeScreen] reads, seeded per test.
class _Harness {
  _Harness(final Scenario scenario) {
    identity = IdentityCubit(clock: clock);
    partnership = PartnershipCubit(scenario: scenario, clock: clock);
    onboarding = OnboardingCubit(
      identity: identity,
      planSnapshot: () {
        final PartnershipState p = partnership.state;
        return (plan: p.plan, paired: p.paired, trialActive: p.trialActive);
      },
    );
  }

  final FixedClock clock = FixedClock(DateTime(2026, 7, 2, 19));
  late final IdentityCubit identity;
  late final PartnershipCubit partnership;
  late final OnboardingCubit onboarding;
  final CheckInCubit checkIn = CheckInCubit();
  final StiCubit sti = StiCubit();
  final BirthControlCubit birthControl = BirthControlCubit();
  final JournalCubit journal = JournalCubit(
    clock: FixedClock(DateTime(2026, 7, 2)),
  );
  final ClosenessCubit closeness = ClosenessCubit();
  final NavCubit nav = NavCubit();

  Widget build() => Provider<Clock>.value(
    value: clock,
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: nav),
        BlocProvider.value(value: onboarding),
        BlocProvider.value(value: partnership),
        BlocProvider.value(value: checkIn),
        BlocProvider.value(value: sti),
        BlocProvider.value(value: birthControl),
        BlocProvider.value(value: journal),
        BlocProvider.value(value: closeness),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: HomeScreen()),
      ),
    ),
  );
}

void main() {
  testWidgets('paired scenario shows setup progress and the start hero', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber);
    await tester.pumpWidget(h.build());

    expect(find.textContaining('Good evening'), findsOneWidget);
    expect(find.text('Set up with your partner'), findsOneWidget);
    expect(
      find.text('Two left — birth control and the STI talk'),
      findsOneWidget,
    );
    expect(find.text('Start Safer Yes'), findsOneWidget);
    expect(find.text('How close, lately?'), findsOneWidget);
    expect(find.text('About last night'), findsOneWidget);
    expect(find.text('TRY THIS TOGETHER'), findsOneWidget);
    expect(find.text('No partner linked'), findsNothing);
  });

  testWidgets('unpaired scenario shows the no-partner card, no STI nudge', (
    final tester,
  ) async {
    final h = _Harness(Scenario.newUser);
    await tester.pumpWidget(h.build());

    expect(find.text('No partner linked'), findsOneWidget);
    expect(find.text('Pair'), findsOneWidget);
    expect(find.text('Set up with your partner'), findsNothing);
    expect(find.text('TRY THIS TOGETHER'), findsNothing);
  });

  testWidgets('tapping practice mode toggles the journal practice flag', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber);
    await tester.pumpWidget(h.build());

    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('Practice mode'));
    await tester.pump();
    expect(h.journal.state.practice, isTrue);
    expect(find.text('On'), findsOneWidget);
  });

  testWidgets('tapping the setup card navigates to the Partner tab', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber);
    await tester.pumpWidget(h.build());

    await tester.tap(find.text('Set up with your partner'));
    await tester.pump();
    expect(h.nav.state, SyTab.partner);
  });

  testWidgets('prepped consent replaces the start hero', (final tester) async {
    final h = _Harness(Scenario.subscriber);
    h.checkIn.savePreppedConsent();
    await tester.pumpWidget(h.build());

    expect(find.text('Consent prepped · with your partner'), findsOneWidget);
    expect(find.text('Start Safer Yes'), findsNothing);
  });

  testWidgets('completing the STI talk hides the nudge', (final tester) async {
    final h = _Harness(Scenario.subscriber);
    h.sti.complete();
    await tester.pumpWidget(h.build());

    expect(find.text('TRY THIS TOGETHER'), findsNothing);
  });
}
