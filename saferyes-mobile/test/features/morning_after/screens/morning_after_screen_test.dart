// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_cubit.dart';
import 'package:saferyes/features/morning_after/screens/morning_after_screen.dart';

class _Harness {
  final MorningAfterCubit cubit = MorningAfterCubit()..open();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: const MaterialApp(home: MorningAfterScreen()),
  );
}

void main() {
  testWidgets('form gates on both answers, then shows the graded done view', (
    final tester,
  ) async {
    await tester.pumpWidget(_Harness().build());

    expect(find.text('About last night'), findsOneWidget);
    FilledButton done() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Done'));
    expect(done().onPressed, isNull);

    await tester.tap(find.text('Good'));
    await tester.tap(find.text('None'));
    await tester.pump();
    expect(done().onPressed, isNotNull);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget); // Good → A
    expect(find.text('Logged — all clear'), findsOneWidget);
  });

  testWidgets('flagging pressure routes to support and sealing a record', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await tester.tap(find.text('Not right'));
    await tester.tap(find.text('Some — I want to say more'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.textContaining('You set the pace now'), findsOneWidget);
    expect(find.text('Talk with a counselor'), findsOneWidget);

    await tester.ensureVisible(find.text('Seal it to my record'));
    await tester.tap(find.text('Seal it to my record'));
    await tester.pump();
    expect(h.cubit.state.recordSaved, isTrue);
    expect(find.text('Recorded and sealed'), findsOneWidget);
  });

  testWidgets('override lets you set the grade yourself', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await tester.tap(find.text('Good'));
    await tester.tap(find.text('None'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Doesn't feel right? Set the grade yourself"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B+'));
    await tester.pump();
    expect(h.cubit.state.grade, 'B+');
    expect(find.text('B+'), findsWidgets); // grade badge + chip
  });
}
