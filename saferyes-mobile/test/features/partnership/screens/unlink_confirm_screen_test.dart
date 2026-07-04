// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/unlink_confirm_screen.dart';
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
                onPressed: () => showUnlinkConfirm(ctx),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('primary: shows the license-continuation line for the partner', (
    final tester,
  ) async {
    await tester.pumpWidget(_app(PartnershipCubit()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Unlink partner?'), findsOneWidget);
    expect(
      find.text(
        'Your partner keeps Safer Yes free for 30 days, then can start '
        'their own plan',
      ),
      findsOneWidget,
    );
  });

  testWidgets('secondary: shows the own-coverage continuation line', (
    final tester,
  ) async {
    await tester.pumpWidget(_app(PartnershipCubit(scenario: Scenario.covered)));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your free coverage continues 30 days — then you can start your '
        'own plan',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Unlink severs the pairing and pops', (final tester) async {
    final cubit = PartnershipCubit();
    expect(cubit.state.paired, isTrue);
    await tester.pumpWidget(_app(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Unlink'));
    await tester.pumpAndSettle();

    expect(cubit.state.paired, isFalse);
    expect(find.text('open'), findsOneWidget); // popped back
  });

  testWidgets('Keep the pairing pops without unlinking', (final tester) async {
    final cubit = PartnershipCubit();
    await tester.pumpWidget(_app(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keep the pairing'));
    await tester.pumpAndSettle();

    expect(cubit.state.paired, isTrue);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a custom onUnlink callback is used instead of cubit.unlink', (
    final tester,
  ) async {
    final cubit = PartnershipCubit();
    var called = false;
    await tester.pumpWidget(
      BlocProvider<PartnershipCubit>.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (final ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      showUnlinkConfirm(ctx, onUnlink: () => called = true),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlink'));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(cubit.state.paired, isTrue); // cubit.unlink was NOT called
  });
}
