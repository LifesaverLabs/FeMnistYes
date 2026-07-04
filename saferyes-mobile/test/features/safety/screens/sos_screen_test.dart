// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/safety/screens/sos_screen.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness() {
    addTearDown(gate.close);
  }

  final SafetyCubit safety = SafetyCubit();
  final PlacesCubit places = PlacesCubit(clock: FixedClock(DateTime(2026, 7, 2)));
  final BiometricGateCubit gate = BiometricGateCubit(
    timerFactory: (final _, final cb) {
      cb();
      return Timer(Duration.zero, () {})..cancel();
    },
  );

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: safety),
      BlocProvider.value(value: places),
      BlocProvider.value(value: gate),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (final ctx, final child) => Stack(
        children: [?child, const BiometricGateOverlay()],
      ),
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(onPressed: () => showSos(ctx), child: const Text('open')),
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
  testWidgets('SOS: alert, then a biometric-gated stand-down', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    expect(find.text('Get help now'), findsOneWidget);

    await h.tap(tester, 'Alert Neighbor 911 quietly');
    expect(find.text('Neighbor 911 alerted'), findsOneWidget);

    await tester.tap(find.text("I'm safe — stand down"));
    await tester.pump();
    // The gate is up before the stand-down runs.
    expect(find.text('Verify — Face ID / fingerprint'), findsOneWidget);

    await tester.tap(find.text('Verify — Face ID / fingerprint'));
    await tester.pumpAndSettle();
    expect(h.safety.state.sos, 5);
    expect(find.text('Stood down'), findsOneWidget);
  });
}
