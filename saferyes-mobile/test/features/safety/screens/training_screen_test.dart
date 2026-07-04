// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/safety/cubit/training_cubit.dart';
import 'package:saferyes/features/safety/screens/training_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness({final void Function()? onDrillComplete})
    : training = TrainingCubit(onDrillComplete: onDrillComplete);

  final TrainingCubit training;

  Widget build() => BlocProvider.value(
    value: training,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showDrill(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> tap(final WidgetTester tester, final String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('training: intro → walk-through → gated drill → done', (
    final tester,
  ) async {
    var completed = 0;
    final h = _Harness(onDrillComplete: () => completed++);
    await tester.pumpWidget(h.build());

    // Launch resets to intro.
    await h.tap(tester, 'open');
    expect(
      find.text('When a safeword lands,\nwhat do you actually do?'),
      findsOneWidget,
    );
    expect(h.training.state.mode, TrainingMode.intro);

    // Intro → walk step 1.
    await h.tap(tester, 'Show me how it works');
    expect(h.training.state.mode, TrainingMode.walk);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('WATCH HOW IT WORKS'), findsOneWidget);

    // Walk steps 1–3 advance with "Next".
    await h.tap(tester, 'Next'); // → 2 Separate
    await h.tap(tester, 'Next'); // → 3 Settle
    await h.tap(tester, 'Next'); // → 4 Talk
    expect(h.training.state.step, 4);
    expect(find.text('Talk'), findsOneWidget);

    // End of walk → drill step 1.
    await h.tap(tester, 'Now drill it — for real');
    expect(h.training.state.mode, TrainingMode.drill);
    expect(h.training.state.step, 1);
    expect(find.text('DRILL — DO IT FOR REAL'), findsOneWidget);

    // Drill steps 1–2.
    await h.tap(tester, 'Done — next'); // → 2
    await h.tap(tester, 'Done — next'); // → 3 (breath gate)
    expect(h.training.state.step, 3);

    // The gate blocks advancing until five breaths.
    await h.tap(tester, 'Done — next');
    expect(h.training.state.step, 3, reason: 'blocked before 5 breaths');

    for (var i = 0; i < 5; i++) {
      await h.tap(tester, _breath(i));
    }
    expect(h.training.state.breaths, 5);
    expect(
      find.text('Five slow breaths — done — tap on each exhale'),
      findsOneWidget,
    );

    // Now the gate opens.
    await h.tap(tester, 'Done — next'); // → 4
    expect(h.training.state.step, 4);

    // End of drill → done + completion callback.
    await h.tap(tester, 'We talked — drill complete');
    expect(h.training.state.mode, TrainingMode.done);
    expect(completed, 1);
    expect(find.text('Drilled — it’s in your bones now'), findsOneWidget);

    // Done → dismiss.
    await h.tap(tester, 'Done');
    expect(find.text('open'), findsOneWidget);
  });
}

// Breath-button label for the nth (0-based) tap while counting up to 5.
String _breath(final int already) =>
    'Breath $already of 5 — tap on each exhale';
