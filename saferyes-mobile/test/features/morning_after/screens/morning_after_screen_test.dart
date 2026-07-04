// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_cubit.dart';
import 'package:saferyes/features/morning_after/screens/morning_after_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final MorningAfterCubit cubit = MorningAfterCubit()..open();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MorningAfterScreen(),
    ),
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
    expect(find.textContaining('A solid A.'), findsOneWidget); // Good sub copy
  });

  testWidgets(
    "'Not right' with no pressure shows the honest done view and its sub copy",
    (final tester) async {
      await tester.pumpWidget(_Harness().build());

      await tester.tap(find.text('Not right'));
      await tester.tap(find.text('None'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('B−'), findsOneWidget); // Not right → B−
      expect(find.text('Logged — thanks for being honest'), findsOneWidget);
      expect(
        find.textContaining('caps last night at B− before session cues'),
        findsOneWidget,
      );
    },
  );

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
    expect(find.text('Just record it for now'), findsOneWidget); // unsaved copy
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

  testWidgets('support hub → police → precompose reveals the 911 draft', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await tester.tap(find.text('Not right'));
    await tester.tap(find.text('Some — I want to say more'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Report a crime to police'));
    await tester.pumpAndSettle();
    expect(find.text('Draft ready · to 911'), findsNothing);

    await tester.tap(find.text('Precompose a 911 text'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.policeRequested, isTrue);
    expect(find.text('Draft ready · to 911'), findsOneWidget);
    expect(find.text('You send it — press to open Messages'), findsOneWidget);

    await tester.tap(find.text('Back to support'));
    await tester.pumpAndSettle();
    expect(find.text('Talk with a counselor'), findsOneWidget);
  });

  testWidgets('support hub → survivor → opt-in shows "Added privately"', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await tester.tap(find.text('Not right'));
    await tester.tap(find.text('Some — I want to say more'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('You may not be alone'));
    await tester.pumpAndSettle();
    expect(find.text('Added privately'), findsNothing);

    await tester.tap(find.text('Add my report privately'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.survivorRequested, isTrue);
    expect(find.text('Added privately'), findsOneWidget);
  });
}
