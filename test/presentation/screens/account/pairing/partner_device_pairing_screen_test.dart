// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/screens/account/pairing/partner_device_pairing_screen.dart';
import 'package:safeword/presentation/widgets/bluetooth_pairing.dart';

import '../../../../helpers/pairing_test_fakes.dart';

void main() {
  Widget wrap(final Widget child) => MaterialApp(
    home: child,
    routes: {
      '/partnerProfile': (final context) =>
          const Scaffold(body: Text('partner-profile-screen')),
    },
  );

  group('PartnerDevicePairingScreen', () {
    testWidgets('shows the pairing widget when a partner id is provided', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingScreen(
            partnerId: 1,
            controller: makeTestPairingController(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pair Partner Device'), findsOneWidget);
      expect(find.byType(BluetoothPairingWidget), findsOneWidget);
      expect(find.text('Advertise My Device for Pairing'), findsOneWidget);
      expect(find.text("Scan Partner's QR Code"), findsOneWidget);
    });

    testWidgets(
      'blocks pairing and directs to add a partner when none exists',
      (final tester) async {
        await tester.pumpWidget(wrap(const PartnerDevicePairingScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(BluetoothPairingWidget), findsNothing);
        expect(find.text('Add a partner first'), findsOneWidget);
        expect(
          find.text(
            'Device pairing links your partner’s phone to their profile. '
            'Add a partner before pairing.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Add Partner'));
        await tester.pumpAndSettle();
        expect(find.text('partner-profile-screen'), findsOneWidget);
      },
    );

    testWidgets('fromRoute reads the partner id from route arguments', (
      final tester,
    ) async {
      // Null-partner variant via route (the blocked view builds no
      // platform-channel transports, so it is safe without injection).
      await tester.pumpWidget(
        MaterialApp(
          routes: {
            '/pairPartnerDevice': PartnerDevicePairingScreen.fromRoute,
            '/partnerProfile': (final context) =>
                const Scaffold(body: Text('partner-profile-screen')),
          },
          home: Builder(
            builder: (final context) => TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/pairPartnerDevice'),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.text('Add a partner first'), findsOneWidget);
    });
  });
}
