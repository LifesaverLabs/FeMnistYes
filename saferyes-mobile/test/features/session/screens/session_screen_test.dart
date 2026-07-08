// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/screens/session_screen.dart';

class _Harness {
  _Harness() {
    session = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 2, 21)),
      tickerEnabled: false,
    )..startQuick();
  }

  late final SessionCubit session;
  final BondCubit bond = BondCubit();

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: session),
      BlocProvider.value(value: bond),
    ],
    child: const MaterialApp(home: SessionScreen()),
  );

  Future<void> tapEvent(final WidgetTester tester, final String label) async {
    // The full safeword phrase is now also echoed in the reminder pills
    // above the demo controls, so a bare text finder can match the wrong
    // widget. Scope to the tappable demo-control button.
    final Finder button = find.widgetWithText(GestureDetector, label).first;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }
}

void main() {
  testWidgets('live screen shows the kind, grade note, and demo controls', (
    final tester,
  ) async {
    await tester.pumpWidget(_Harness().build());

    expect(find.text('Listening for your safewords'), findsOneWidget);
    expect(find.text('Quick start'), findsOneWidget);
    expect(find.text('SESSION SCORE · LIVE'), findsOneWidget);
    expect(find.text('All green · steady'), findsOneWidget);
  });

  testWidgets('a yellow opens the caution and a matching go lifts it', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await h.tapEvent(tester, 'Yellow'); // You (first row)
    expect(
      find.text('You said “Yellow” — slowing down. Only You can lift it.'),
      findsOneWidget,
    );
    expect(h.session.state.cautionActive, isTrue);
    expect(h.session.state.gradeIndex, 0); // A(2) → B(0), yellow costs 2

    await h.tapEvent(tester, 'Yes, yes'); // You lifts own yellow
    expect(h.session.state.cautionActive, isFalse);
    expect(
      find.text('You said “Yellow” — slowing down. Only You can lift it.'),
      findsNothing,
    );
  });

  testWidgets('a red switches to the stop screen', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await h.tapEvent(tester, 'Red light');
    expect(find.text('Everything stopped'), findsOneWidget);
    expect(find.text('Get help now — SOS'), findsOneWidget);
    expect(find.text('Listening for your safewords'), findsNothing);
  });
}
