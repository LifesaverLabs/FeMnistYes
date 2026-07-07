// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_rerecord_screen.dart';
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
  group('re-record voiceprint screen', () {
    testWidgets('captures three phrases then shows the replaced-done state', (
      final WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit cubit = ProfileCubit()..openReRecord();
      await tester.pumpWidget(_host(cubit, const ProfileReRecordScreen()));

      // First phrase + hold-to-record prompt.
      expect(find.text('Re-record your voiceprint'), findsOneWidget);
      expect(find.text('“Safeword, safeword — this is my voice, and I want Safer Yes to know it well.”'), findsOneWidget);
      expect(find.text('Hold to record'), findsOneWidget);

      // Capture 1 → the slow word, and the button becomes "record next".
      await tester.tap(find.text('Hold to record'));
      await tester.pump();
      expect(find.text('“Yellow. Yellow.”'), findsOneWidget);
      expect(find.text('Record next phrase'), findsOneWidget);

      // Capture 2 → the stop word.
      await tester.tap(find.text('Record next phrase'));
      await tester.pump();
      expect(find.text('“Red light. Red light.” — then once more in a whisper'), findsOneWidget);

      // Capture 3 → all captured; done button replaces the recorder.
      await tester.tap(find.text('Record next phrase'));
      await tester.pump();
      expect(find.text('All three re-captured'), findsOneWidget);
      expect(find.text('Voiceprint replaced — done'), findsOneWidget);
      expect(cubit.reRecordDone, isTrue);
      expect(cubit.state.reRecordCount, 3);
    });
  });
}
