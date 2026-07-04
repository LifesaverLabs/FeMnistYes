// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/screens/birth_control_screen.dart';

class _Harness {
  final BirthControlCubit cubit = BirthControlCubit()..open();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: const MaterialApp(home: BirthControlScreen()),
  );
}

void main() {
  testWidgets('preventing: layering a method enables save and climbs the nines', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    expect(find.text('Birth control'), findsOneWidget);
    expect(find.text('Together, over 12 years'), findsOneWidget);
    expect(find.textContaining('No layers yet'), findsOneWidget);

    FilledButton save() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save our plan'));
    expect(save().onPressed, isNull); // preventing with no method

    await tester.tap(find.text('Implant'));
    await tester.pump();
    expect(h.cubit.state.selectedIds, contains('implant'));
    expect(save().onPressed, isNotNull);
    expect(find.textContaining('Add another independent layer'), findsOneWidget);
  });

  testWidgets('switching to Trying shows cycle care and enables save', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    await tester.tap(find.text('Trying'));
    await tester.pump();
    expect(find.text('Trying to conceive'), findsOneWidget);

    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save our plan'),
    );
    expect(save.onPressed, isNotNull);
  });
}
