// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/screens/sti_screen.dart';

class _Harness {
  final StiCubit cubit = StiCubit();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(onPressed: () => showSti(ctx), child: const Text('open')),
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
    FilledButton cont() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));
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
    final sealFinder = find.widgetWithText(FilledButton, "You're both satisfied — continue");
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

  testWidgets('reporting partners since the last test shows the retest warning', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Start — about 10 minutes');
    await h.tap(tester, "I've had partners");
    expect(find.textContaining('get tested again'), findsOneWidget);
  });
}
