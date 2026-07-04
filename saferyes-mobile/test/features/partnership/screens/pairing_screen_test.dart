// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/pairing_screen.dart';

class _Harness {
  final PartnershipCubit cubit = PartnershipCubit(scenario: Scenario.newUser);

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(onPressed: () => showPairing(ctx), child: const Text('open')),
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
  testWidgets('QR path: menu → scan → received card → confirm pairs', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    expect(h.cubit.state.paired, isFalse);

    await h.tap(tester, 'open');
    expect(find.text('Link a phone'), findsOneWidget);

    await h.tap(tester, 'Scan a QR code');
    expect(find.text('Scan to pair'), findsOneWidget);

    await h.tap(tester, 'Simulate: partner scanned');
    expect(find.text('Is this your partner?'), findsOneWidget);
    expect(find.text('Partner'), findsOneWidget);

    await h.tap(tester, 'Yes — this is my partner');
    expect(h.cubit.state.paired, isTrue);
    expect(find.text('open'), findsOneWidget); // popped back
  });

  testWidgets('rejecting the received card returns to the menu', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, 'Scan a QR code');
    await h.tap(tester, 'Simulate: partner scanned');
    expect(find.text('Is this your partner?'), findsOneWidget);

    await h.tap(tester, 'Not them — go back');
    expect(find.text('Link a phone'), findsOneWidget);
    expect(h.cubit.state.paired, isFalse);
  });

  testWidgets('bump-to-pair is hidden unless the feature flag is enabled', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    // Default build (no --dart-define=SAFERYES_BUMP_PAIRING) hides bump.
    expect(find.text('Scan a QR code'), findsOneWidget);
    expect(find.text('Bump phones together'), findsNothing);
  });
}
