// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/app.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/l10n/app_localizations.dart';

void main() {
  testWidgets('verifying runs the armed action and closes the gate', (
    final tester,
  ) async {
    // A timer factory that fires immediately collapses the scan/hold delays.
    final gate = BiometricGateCubit(
      timerFactory: (final _, final cb) {
        cb();
        return Timer(Duration.zero, () {})..cancel();
      },
    );
    addTearDown(gate.close);
    var ran = false;
    gate.arm(BiometricAction.end, () => ran = true);

    await tester.pumpWidget(
      BlocProvider.value(
        value: gate,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Stack(children: [BiometricGateOverlay()])),
        ),
      ),
    );

    expect(find.text('Verify — Face ID / fingerprint'), findsOneWidget);
    await tester.tap(find.text('Verify — Face ID / fingerprint'));
    await tester.pump();

    expect(ran, isTrue);
    expect(gate.state.isOpen, isFalse);
    expect(find.text('Verify — Face ID / fingerprint'), findsNothing);
  });

  testWidgets('ending a session opens the gate over the live screen', (
    final tester,
  ) async {
    await tester.pumpWidget(
      SaferYesApp(
        clock: FixedClock(DateTime(2026, 7, 2, 19)),
        enableSessionTicker: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Start Safer Yes'));
    await tester.tap(find.text('Start Safer Yes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick start'));
    // Pump discrete frames (not pumpAndSettle): the live screen's ambient
    // consent-glow breathes forever, so it never "settles".
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.ensureVisible(find.text('End session'));
    await tester.tap(find.text('End session'));
    await tester.pump();

    // The gate is up; the session hasn't ended yet.
    expect(find.text('Verify — Face ID / fingerprint'), findsOneWidget);
    expect(find.text('Listening for your safewords'), findsOneWidget);
  });
}
