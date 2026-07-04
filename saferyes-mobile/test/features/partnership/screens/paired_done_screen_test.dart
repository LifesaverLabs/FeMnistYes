// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/paired_done_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

Widget _app(final PartnershipCubit cubit) =>
    BlocProvider<PartnershipCubit>.value(
      value: cubit,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (final ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showPairedDone(ctx),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('primary: shows the couples-coverage line', (final tester) async {
    await tester.pumpWidget(_app(PartnershipCubit()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Paired and ready'), findsOneWidget);
    expect(
      find.text(
        'Your Couples plan now covers you both — your partner is protected '
        'free for as long as you’re linked.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('secondary: shows the partner-covers-you line', (
    final tester,
  ) async {
    await tester.pumpWidget(_app(PartnershipCubit(scenario: Scenario.covered)));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your partner’s Couples plan now covers you both — you won’t be '
        'charged while you’re linked.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Done closes the flow and pops', (final tester) async {
    final cubit = PartnershipCubit();
    await tester.pumpWidget(_app(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(cubit.state.pairingScreen, PairingScreen.none);
    expect(find.text('open'), findsOneWidget);
  });
}
