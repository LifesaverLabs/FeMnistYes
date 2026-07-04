// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart';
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

  final StubDispatchService dispatch = StubDispatchService();
  late final SafetyCubit safety = SafetyCubit(dispatch: dispatch);
  final PlacesCubit places = PlacesCubit(
    clock: FixedClock(DateTime(2026, 7, 2)),
  );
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
      builder: (final ctx, final child) =>
          Stack(children: [?child, const BiometricGateOverlay()]),
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showSos(ctx),
              child: const Text('open'),
            ),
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
  testWidgets('SOS full flow: alert → send text → tips → stand-down', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    expect(find.text('Get help now'), findsOneWidget);

    // Choice → quiet alert → alerted (stage 2).
    await h.tap(tester, 'Alert Neighbor 911 quietly');
    expect(find.text('Neighbor 911 alerted'), findsOneWidget);
    expect(h.dispatch.calls.single.method, 'raiseAlert');
    expect(h.dispatch.calls.single.quiet, isTrue);

    // Stage 2 → user taps Send → tips (stage 3).
    await h.tap(tester, 'Send the 911 text now');
    expect(find.text('911 text sent'), findsOneWidget);
    expect(find.text('Put distance between you'), findsOneWidget);
    expect(
      h.dispatch.calls.any((final c) => c.method == 'sendText911'),
      isTrue,
    );

    // Tips → "I'm safe now — close" → stand-down confirm (stage 4).
    await h.tap(tester, 'I’m safe now — close');
    expect(find.text('Call it a false alarm?'), findsOneWidget);

    // Confirm arms the biometric gate before standConfirm runs.
    await tester.tap(find.text("Yes — I'm safe, send stand-down"));
    await tester.pump();
    expect(find.text('Verify — Face ID / fingerprint'), findsOneWidget);

    await tester.tap(find.text('Verify — Face ID / fingerprint'));
    await tester.pumpAndSettle();
    expect(h.safety.state.sos, 5);
    expect(find.text('Stood down'), findsOneWidget);
    expect(h.dispatch.calls.any((final c) => c.method == 'standDown'), isTrue);
  });

  testWidgets(
    'Call 911 dispatches an overt (non-quiet) raise, not the quiet path',
    (final tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.build());
      await h.tap(tester, 'open');

      await h.tap(tester, 'Call 911');
      expect(find.text('Neighbor 911 alerted'), findsOneWidget);
      expect(h.dispatch.calls.single.method, 'raiseAlert');
      expect(h.dispatch.calls.single.quiet, isFalse);
    },
  );
}
