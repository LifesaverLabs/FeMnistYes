// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/pairing_screen.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final PartnershipCubit cubit = PartnershipCubit(scenario: Scenario.newUser);

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showPairing(ctx),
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

  testWidgets('rejecting the received card returns to the menu', (
    final tester,
  ) async {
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

  testWidgets(
    'with a QR service injected, the QR step shows the real code + scan',
    (final tester) async {
      final store = InMemorySecureStore();
      final service = QrPairingService(
        keys: EcdhKeyService(store: store),
        store: store,
      );
      final partnership = PartnershipCubit(scenario: Scenario.newUser);
      final profile = ProfileCubit();
      final identity = IdentityCubit()..setDob('1994-03-21');

      await tester.pumpWidget(
        Provider<QrPairingService?>.value(
          value: service,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: partnership),
              BlocProvider.value(value: profile),
              BlocProvider.value(value: identity),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (final ctx) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => showPairing(ctx),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan a QR code'));
      await tester.pumpAndSettle();

      // Device path: the real scan affordance replaces the demo simulate button.
      expect(find.text('Scan their code'), findsOneWidget);
      expect(find.text('Simulate: partner scanned'), findsNothing);
    },
  );
}
