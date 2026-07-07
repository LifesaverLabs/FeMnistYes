// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/partner_screen.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

class _Harness {
  _Harness(final Scenario scenario) {
    partnership = PartnershipCubit(
      scenario: scenario,
      clock: FixedClock(DateTime(2026, 7, 2)),
    );
  }

  late final PartnershipCubit partnership;
  final IdentityCubit identity = IdentityCubit();
  final StiCubit sti = StiCubit();
  final BirthControlCubit birthControl = BirthControlCubit();
  final GroundRulesCubit groundRules = GroundRulesCubit();
  BondCubit bond = BondCubit();

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: partnership),
      BlocProvider.value(value: sti),
      BlocProvider.value(value: birthControl),
      BlocProvider.value(value: groundRules),
      BlocProvider.value(value: bond),
    ],
    child: const MaterialApp(home: Scaffold(body: PartnerScreen())),
  );
}

void main() {
  testWidgets('paired view: identity, checklist, anniversary, locked bond', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber);
    await tester.pumpWidget(h.build());

    expect(find.text('You & Partner'), findsOneWidget);
    expect(find.text('Partner'), findsWidgets); // identity card name
    expect(find.text('Linked · phone paired'), findsOneWidget);
    expect(find.text('SET UP TOGETHER'), findsOneWidget);
    expect(find.text('Ground rules'), findsOneWidget);
    expect(find.text('10 rules · confirmed May 12'), findsOneWidget);
    expect(find.text('STI conversation'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget); // STI not done → Start pill
    expect(find.textContaining('Six months together'), findsOneWidget);
    expect(find.text('BEDROOM BOND · IN PROGRESS'), findsOneWidget);
    expect(find.text('Earn it together'), findsOneWidget);
  });

  testWidgets('unpaired view: no-partner card and fresh-start notice', (
    final tester,
  ) async {
    final h = _Harness(Scenario.newUser);
    await tester.pumpWidget(h.build());

    expect(find.text('You'), findsOneWidget);
    expect(find.text('No partner linked'), findsOneWidget);
    expect(find.text('Pair'), findsOneWidget);
    expect(
      find.textContaining('Nothing carries over from before'),
      findsOneWidget,
    );
    expect(find.text('SET UP TOGETHER'), findsNothing);
  });

  testWidgets('completing STI shows the shared-health card and marks the row', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber);
    h.sti.complete();
    await tester.pumpWidget(h.build());

    expect(find.text('Shared health status'), findsOneWidget);
    expect(
      find.text('Done · both tested this year, shared privately'),
      findsOneWidget,
    );
    expect(find.text('Start'), findsNothing);
  });

  testWidgets('a certified bond renders the certified card', (
    final tester,
  ) async {
    final h = _Harness(Scenario.subscriber)..bond = BondCubit();
    h.bond.certify(allMet: true);
    await tester.pumpWidget(h.build());

    expect(find.text('Certified'), findsOneWidget);
    expect(find.text('You & Partner'), findsNWidgets(2)); // header + certificate line
    expect(find.text('BEDROOM BOND · IN PROGRESS'), findsNothing);
  });
}
