// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/screens/bond_screen.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

class _Harness {
  _Harness({required this.allMet}) {
    bond = allMet
        ? (BondCubit(initialGreens: 5)..markDrillComplete())
        : BondCubit();
    if (allMet) {
      birthControl
        ..modeTap(BirthControlMode.notApplicable)
        ..save();
      sti.complete();
    }
  }

  final bool allMet;
  late final BondCubit bond;
  final BirthControlCubit birthControl = BirthControlCubit();
  final StiCubit sti = StiCubit();

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: bond),
      BlocProvider.value(value: birthControl),
      BlocProvider.value(value: sti),
    ],
    child: const MaterialApp(home: BondScreen()),
  );
}

void main() {
  testWidgets('while building, the certify button is disabled', (
    final tester,
  ) async {
    await tester.pumpWidget(_Harness(allMet: false).build());

    expect(find.text('Building your bond'), findsOneWidget);
    final certify = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Certify our bond'),
    );
    expect(certify.onPressed, isNull);
  });

  testWidgets('when all met, certifying shows the certificate', (
    final tester,
  ) async {
    final h = _Harness(allMet: true);
    await tester.pumpWidget(h.build());

    expect(find.text('What you’ve built together'), findsOneWidget);
    final certify = find.widgetWithText(FilledButton, 'Certify our bond');
    expect(tester.widget<FilledButton>(certify).onPressed, isNotNull);

    await tester.ensureVisible(certify);
    await tester.tap(certify);
    await tester.pumpAndSettle();

    expect(h.bond.state.certified, isTrue);
    expect(h.bond.state.journaled, isTrue);
    expect(find.text('Certified'), findsOneWidget);
    expect(find.text('You & Partner · July 2, 2026'), findsOneWidget);
  });
}
