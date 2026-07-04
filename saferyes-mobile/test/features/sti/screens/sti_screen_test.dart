// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/screens/sti_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness({final StiTimerStart? startTimer})
    : cubit = StiCubit(startTimer: startTimer);

  final StiCubit cubit;

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showSti(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> tap(final WidgetTester tester, final String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('walks the guided conversation and completes the topic', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');

    expect(find.text('The STI conversation'), findsOneWidget);
    await h.tap(tester, 'Start — about 10 minutes');

    // Mine: gate on both answers.
    expect(find.text('Your status — private for now'), findsOneWidget);
    FilledButton cont() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(cont().onPressed, isNull);
    await h.tap(tester, 'Within a year');
    await h.tap(tester, 'Celibate since');
    expect(cont().onPressed, isNotNull);
    await h.tap(tester, 'Continue');

    // Share: gate on a level.
    expect(find.text('How much to share?'), findsOneWidget);
    await h.tap(tester, 'Full results');
    await h.tap(tester, 'Continue');

    // Talk.
    expect(find.text('Now talk — phones down'), findsOneWidget);
    await h.tap(tester, 'We talked it through');

    // Satisfy: gate on both saying yes.
    expect(find.text('Are you each satisfied?'), findsOneWidget);
    final sealFinder = find.widgetWithText(
      FilledButton,
      "You're both satisfied — continue",
    );
    expect(tester.widget<FilledButton>(sealFinder).onPressed, isNull);
    await h.tap(tester, "I'm satisfied");
    await h.tap(tester, 'Satisfied');
    expect(tester.widget<FilledButton>(sealFinder).onPressed, isNotNull);
    await h.tap(tester, "You're both satisfied — continue");

    // Finish.
    await h.tap(tester, 'Complete the topic');
    expect(h.cubit.state.done, isTrue);
    expect(find.text('open'), findsOneWidget); // popped back
  });

  testWidgets(
    'reporting partners since the last test shows the retest warning',
    (final tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.build());
      await h.tap(tester, 'open');
      await h.tap(tester, 'Start — about 10 minutes');
      await h.tap(tester, "I've had partners");
      expect(find.textContaining('get tested again'), findsOneWidget);
    },
  );

  testWidgets('verify → search health records reaches the verified panel', (
    final tester,
  ) async {
    final h = _Harness();
    addTearDown(h.cubit.close);
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Start — about 10 minutes');

    // Enter the verify sub-flow from the mine step.
    expect(find.text('Your status — private for now'), findsOneWidget);
    await h.tap(tester, 'Verify from my medical records');
    expect(find.text('Pull from your health records'), findsOneWidget);

    // Import via the health-records search (no parse timer involved).
    await h.tap(tester, 'Search Apple Health');
    expect(find.text('Use these results'), findsOneWidget);
    expect(find.text('HIV'), findsOneWidget);
    expect(find.text('Chlamydia'), findsOneWidget);

    // Accepting the panel returns to the mine step.
    await h.tap(tester, 'Use these results');
    expect(find.text('Your status — private for now'), findsOneWidget);
  });

  testWidgets('verify → upload PDF parses immediately into the panel', (
    final tester,
  ) async {
    final h = _Harness(
      startTimer: (final d, final cb) {
        cb();
        return Timer(Duration.zero, () {})..cancel();
      },
    );
    addTearDown(h.cubit.close);
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Start — about 10 minutes');

    await h.tap(tester, 'Verify from my medical records');
    await h.tap(tester, 'Or upload a lab report instead');
    expect(find.text('Choose a PDF'), findsOneWidget);

    // Picking a PDF starts the (immediate) parse and lands on the panel.
    await h.tap(tester, 'Choose a PDF');
    expect(find.text('Use these results'), findsOneWidget);
    expect(find.text('HIV'), findsOneWidget);
  });

  testWidgets('verified panel renders the title, provenance badge, and row '
      'status/source labels', (final tester) async {
    final h = _Harness();
    addTearDown(h.cubit.close);
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Start — about 10 minutes');
    await h.tap(tester, 'Verify from my medical records');
    await h.tap(tester, 'Search Apple Health');

    // Records import covers 4 of 8 panels → the "with gaps" verified card.
    expect(find.text('Verified — with gaps'), findsOneWidget);
    expect(find.text('Verified from records'), findsOneWidget);
    // Verified rows show the negative status and the records source line.
    expect(find.text('Negative'), findsWidgets);
    expect(find.text('From records · Apple Health'), findsWidgets);
    // Missing rows show the not-on-file status and source.
    expect(find.text('Not on file'), findsWidgets);
    expect(find.text('No result on file'), findsWidgets);
  });

  testWidgets(
    'mine step surfaces testing help that opens the appointment flow',
    (final tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.build());
      await h.tap(tester, 'open');
      await h.tap(tester, 'Start — about 10 minutes');

      // The "Testing help" affordance lives on the private-status step.
      expect(find.text('Your status — private for now'), findsOneWidget);
      expect(find.text('See testing options'), findsOneWidget);

      // Tapping it pushes the testing-appointment screen.
      await h.tap(tester, 'See testing options');
      expect(find.text('Log a testing appointment'), findsOneWidget);
      expect(find.text("I've made an appointment"), findsOneWidget);
    },
  );

  testWidgets('satisfy step renders the "more testing first" sentence', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Start — about 10 minutes');
    await h.tap(tester, 'Within a year');
    await h.tap(tester, 'Celibate since');
    await h.tap(tester, 'Continue');
    await h.tap(tester, 'Full results');
    await h.tap(tester, 'Continue');
    await h.tap(tester, 'We talked it through');

    expect(find.text('Are you each satisfied?'), findsOneWidget);
    // Two chips read "More testing first" (you / partner); the first is yours.
    await tester.tap(find.text('More testing first').first);
    await tester.pumpAndSettle();
    expect(find.text('You want more testing first.'), findsOneWidget);
  });
}
