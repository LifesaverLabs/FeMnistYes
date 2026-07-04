// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_voice_check_screen.dart';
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
  group('voice check screen', () {
    testWidgets('menu → test → result marks the voiceprint freshly verified', (
      final WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit cubit = ProfileCubit()..voiceCheckOpen();
      await tester.pumpWidget(_host(cubit, const ProfileVoiceCheckScreen()));

      // Menu shows the user's voiceprint row with the stale status.
      expect(find.text('Voice check'), findsOneWidget);
      expect(find.text('Jess — your voiceprint'), findsOneWidget);
      expect(find.text('Verified 3 days ago · strong match'), findsOneWidget);

      await tester.tap(find.text('Run a 20-second check'));
      await tester.pump();
      expect(find.text('Say it like you mean it'), findsOneWidget);

      await tester.tap(find.text('Simulate the check'));
      await tester.pump();
      expect(find.text("Matched — that's you"), findsOneWidget);
      expect(cubit.state.voiceCheckFresh, isTrue);

      // Returning to the menu now reads the fresh status.
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(find.text('Verified just now · strong match'), findsOneWidget);
    });
  });
}
