// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_feedback_screen.dart';
import 'package:saferyes/features/profile/screens/profile_preferences_screen.dart';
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
  group('feedback screen', () {
    testWidgets(
      'choosing a category + text enables Send, which shows the confirmation',
      (final WidgetTester tester) async {
        final ProfileCubit cubit = ProfileCubit();
        await tester.pumpWidget(_host(cubit, const ProfileFeedbackScreen()));

        // Compose view is up; confirmation not yet shown.
        expect(find.text('Send feedback'), findsOneWidget);
        expect(find.text('Sent — thank you'), findsNothing);

        // Send is gated: tapping with no category/text does nothing.
        await tester.tap(find.text('Send'));
        await tester.pump();
        expect(find.text('Sent — thank you'), findsNothing);

        // Pick a category and type enough text to arm Send.
        await tester.tap(find.text('Idea'));
        await tester.pump();
        await tester.enterText(find.byType(TextField), 'Love this app');
        await tester.pump();

        await tester.tap(find.text('Send'));
        await tester.pump();

        // Confirmation replaces the compose view.
        expect(find.text('Sent — thank you'), findsOneWidget);
        expect(
          find.text('Every note gets read — your ideas often ship.'),
          findsOneWidget,
        );
        expect(cubit.state.feedbackSent, isTrue);
      },
    );
  });

  group('preferences screen', () {
    testWidgets('tapping a picker advances to the next value', (
      final WidgetTester tester,
    ) async {
      final ProfileCubit cubit = ProfileCubit();
      await tester.pumpWidget(_host(cubit, const ProfilePreferencesScreen()));

      // Language starts on the first option.
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Español'), findsNothing);

      await tester.tap(find.text('Language'));
      await tester.pump();

      expect(find.text('Español'), findsOneWidget);
      expect(cubit.prefLanguageValue, 'Español');

      // A second picker cycles independently.
      expect(find.text('Every 3 months'), findsOneWidget);
      await tester.tap(find.text('Drill nudge'));
      await tester.pump();
      expect(find.text('Monthly'), findsOneWidget);
    });
  });
}
