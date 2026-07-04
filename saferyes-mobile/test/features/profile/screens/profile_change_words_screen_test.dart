// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_change_words_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

Widget _host(final ProfileCubit cubit, final Widget child) =>
    BlocProvider<ProfileCubit>.value(
      value: cubit,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  group('change safewords screen', () {
    testWidgets(
      'a too-short word blocks Send; valid words reach the sent view',
      (final WidgetTester tester) async {
        tester.view.physicalSize = const Size(1000, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final ProfileCubit cubit = ProfileCubit()..changeWordsOpen();
        await tester.pumpWidget(_host(cubit, const ProfileChangeWordsScreen()));

        expect(find.text('Change your safewords'), findsOneWidget);
        // Fields seed with the effective defaults.
        expect(find.text('Red light'), findsOneWidget);
        expect(find.text('Yellow'), findsOneWidget);

        // A single-character stop word disables Send.
        await tester.enterText(find.byType(TextField).first, 'R');
        await tester.pump();
        expect(cubit.changeWordsReady, isFalse);
        await tester.tap(find.text('Send to partner to confirm'));
        await tester.pump();
        expect(cubit.state.changeWordsStep, ChangeWordsStep.edit);

        // A valid stop word re-enables Send and reaches the sent confirmation.
        await tester.enterText(find.byType(TextField).first, 'Pineapple');
        await tester.pump();
        expect(cubit.changeWordsReady, isTrue);
        await tester.tap(find.text('Send to partner to confirm'));
        await tester.pump();

        expect(find.text('Sent to partner'), findsOneWidget);
        expect(find.textContaining('Pineapple'), findsOneWidget);
        expect(find.text('Practice them now'), findsOneWidget);
        expect(cubit.state.changeWordsStep, ChangeWordsStep.saved);
      },
    );
  });
}
