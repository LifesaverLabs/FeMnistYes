// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/safety/screens/safety_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final SafetyCubit safety = SafetyCubit();
  final ConsentPulseCubit pulse = ConsentPulseCubit();
  final PlacesCubit places = PlacesCubit(clock: FixedClock(DateTime(2026, 7, 2)));

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: safety),
      BlocProvider.value(value: pulse),
      BlocProvider.value(value: places),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SafetyScreen()),
    ),
  );
}

void main() {
  testWidgets('renders safewords, active place, and emergency rows', (
    final tester,
  ) async {
    await tester.pumpWidget(_Harness().build());

    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('YOUR SAFEWORDS'), findsOneWidget);
    expect(find.text('“Red light”'), findsOneWidget);
    expect(find.text('“Yellow”'), findsOneWidget);
    expect(find.text('Practice saying them'), findsOneWidget);

    // Default active place is "My bedroom" with the joined dispatch line.
    expect(find.text('My bedroom'), findsOneWidget);
    expect(find.text('Oakridge Court · Apt 4B · Floor 3'), findsOneWidget);

    expect(find.text('Emergency dispatch'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('On · gentle “Yes, yes” nudge every 5 min'), findsOneWidget);
    expect(find.text('Run the 30-second drill'), findsOneWidget);
  });

  testWidgets('VPN toggle flips the location-accuracy status', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    expect(find.text('No VPN detected — location is accurate'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('vpnToggle')));
    await tester.tap(find.byKey(const ValueKey('vpnToggle')));
    await tester.pump();
    expect(h.safety.state.vpnOn, isTrue);
    expect(find.text('VPN on — 911 location may be wrong'), findsOneWidget);
  });
}
