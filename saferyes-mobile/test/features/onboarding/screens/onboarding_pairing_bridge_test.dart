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
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/pairing_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

  Future<(OnboardingCubit, PartnershipCubit)> pumpToPairing(
    final WidgetTester tester,
  ) async {
    final OnboardingCubit onboarding = OnboardingCubit(
      identity: IdentityCubit(clock: FixedClock(_now)),
      store: store,
    );
    final PartnershipCubit partnership = PartnershipCubit(
      scenario: Scenario.newUser,
      clock: FixedClock(_now),
    );
    // Providers sit ABOVE MaterialApp (as in app.dart) so routes pushed onto
    // the Navigator — the real pairing flow — inherit the cubits.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<OnboardingCubit>.value(value: onboarding),
          BlocProvider<PartnershipCubit>.value(value: partnership),
          BlocProvider<IdentityCubit>(
            create: (_) => IdentityCubit(clock: FixedClock(_now)),
          ),
        ],
        child: MaterialApp(
          navigatorKey: navKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OnboardingGate(
            child: Scaffold(body: Center(child: Text('SHELL'))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Drop into the real pairing flow, as the onboarding pair step does.
    onboarding.pairQr();
    await tester.pumpAndSettle();
    expect(find.byType(PairingFlowScreen), findsOneWidget);
    return (onboarding, partnership);
  }

  testWidgets('closing pairing without linking returns to the pair step', (
    final tester,
  ) async {
    final (onboarding, partnership) = await pumpToPairing(tester);

    // Close the pairing flow WITHOUT confirming a match.
    navKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(partnership.state.paired, isFalse);
    expect(onboarding.state.step, OnboardingStep.pair);
    expect(onboarding.state.onboard, isTrue);

    await onboarding.close();
    await partnership.close();
  });

  testWidgets('linking a partner continues to the trial gate', (
    final tester,
  ) async {
    final (onboarding, partnership) = await pumpToPairing(tester);

    // Confirm a match (paired), then close the flow.
    partnership.confirmMatch(obResume: false);
    navKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(partnership.state.paired, isTrue);
    expect(onboarding.state.step, OnboardingStep.trial);
    expect(onboarding.state.onboard, isTrue);

    await onboarding.close();
    await partnership.close();
  });
}

final DateTime _now = DateTime(2026, 7, 4);
