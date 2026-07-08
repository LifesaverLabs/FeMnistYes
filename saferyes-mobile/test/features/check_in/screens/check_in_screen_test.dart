// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/check_in/screens/check_in_screen.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final CheckInCubit checkIn = CheckInCubit();
  final SessionCubit session = SessionCubit(
    clock: FixedClock(DateTime(2026, 7, 2, 21)),
    tickerEnabled: false,
  );
  final BondCubit bond = BondCubit();

  Widget build(final CheckInKind kind) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: checkIn),
      BlocProvider.value(value: session),
      BlocProvider.value(value: bond),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CheckInScreen(kind: kind),
    ),
  );
}

void main() {
  testWidgets('standard flow gates on sobriety, then starts the session', (
    final tester,
  ) async {
    final h = _Harness()..checkIn.startStandard();
    await tester.pumpWidget(h.build(CheckInKind.standard));

    expect(find.text('Clear of alcohol & drugs?'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);

    // Gate: the sign button is disabled until both attest sobriety.
    FilledButton signButton() => tester.widget<FilledButton>(
      find.widgetWithText(
        FilledButton,
        'Sign for both — Face ID / fingerprint',
      ),
    );
    expect(signButton().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('sober_You')));
    await tester.tap(find.byKey(const ValueKey('sober_Partner')));
    await tester.pump();
    expect(signButton().onPressed, isNotNull);

    await tester.tap(find.text('Sign for both — Face ID / fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text('Your ground rules'), findsOneWidget);

    await tester.tap(find.text('Still good — continue'));
    await tester.pumpAndSettle();
    expect(find.text('Say them out loud'), findsOneWidget);

    await tester.tap(find.text('We said them'));
    await tester.pumpAndSettle();
    expect(find.text("You're both green"), findsOneWidget);

    await tester.tap(find.text('Begin listening now'));
    // Pump discrete frames (not pumpAndSettle): the live screen's ambient
    // consent-glow breathes forever, so it never "settles".
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Listening for your safewords'), findsOneWidget);
    expect(find.text('Standard · check-in done in 1m 40s'), findsOneWidget);
  });

  testWidgets('full flow step 2 gates until a feeling is chosen', (
    final tester,
  ) async {
    final h = _Harness()..checkIn.startFull();
    await tester.pumpWidget(h.build(CheckInKind.full));

    // Step 1 sobriety.
    await tester.tap(find.byKey(const ValueKey('sober_You')));
    await tester.tap(find.byKey(const ValueKey('sober_Partner')));
    await tester.pump();
    await tester.tap(find.text('Sign for both — Face ID / fingerprint'));
    await tester.pumpAndSettle();

    // Step 2 feeling gate.
    expect(find.text('How are you feeling?'), findsOneWidget);
    FilledButton continueButton() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(continueButton().onPressed, isNull);

    await tester.tap(find.text('Comfortable'));
    await tester.pump();
    expect(continueButton().onPressed, isNotNull);
  });

  testWidgets('save for later returns prepped consent to Home', (
    final tester,
  ) async {
    final h = _Harness()..checkIn.startStandard();
    await tester.pumpWidget(h.build(CheckInKind.standard));

    // Advance to the final step.
    await tester.tap(find.byKey(const ValueKey('sober_You')));
    await tester.tap(find.byKey(const ValueKey('sober_Partner')));
    await tester.pump();
    await tester.tap(find.text('Sign for both — Face ID / fingerprint'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Still good — continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('We said them'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save for later tonight'));
    await tester.pumpAndSettle();
    expect(h.checkIn.state.preppedConsentSaved, isTrue);
  });
}
