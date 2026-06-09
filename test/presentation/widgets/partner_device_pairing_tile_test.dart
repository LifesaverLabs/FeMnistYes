// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/widgets/partner_device_pairing_tile.dart';
import 'package:safeword/service/pairing_session_controller.dart';

import '../../helpers/pairing_test_fakes.dart';

void main() {
  PartnerProfile makePartner() => PartnerProfile(
    partnerId: 7,
    userId: 'user-1',
    displayName: 'Alex',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  Object? capturedArguments;

  Widget wrap(final Widget child) => MaterialApp(
    home: Scaffold(body: child),
    onGenerateRoute: (final settings) {
      capturedArguments = settings.arguments;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (final context) =>
            Scaffold(body: Text('route:${settings.name}')),
      );
    },
  );

  setUp(() => capturedArguments = null);

  group('PartnerDevicePairingTile', () {
    testWidgets('directs to add a partner when no partner exists', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingTile(
            partner: null,
            store: InMemoryPairingStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add a partner to pair devices'), findsOneWidget);

      await tester.tap(find.byType(PartnerDevicePairingTile));
      await tester.pumpAndSettle();
      expect(find.text('route:/partnerProfile'), findsOneWidget);
    });

    testWidgets('shows not-paired state and navigates with the partner id', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingTile(
            partner: makePartner(),
            store: InMemoryPairingStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pair partner device'), findsOneWidget);
      expect(find.text('Not paired — tap to pair'), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth), findsOneWidget);

      await tester.tap(find.byType(PartnerDevicePairingTile));
      await tester.pumpAndSettle();
      expect(find.text('route:/pairPartnerDevice'), findsOneWidget);
      expect(capturedArguments, {'partnerId': 7});
    });

    testWidgets('shows paired state when a session is persisted', (
      final tester,
    ) async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      await tester.pumpWidget(
        wrap(PartnerDevicePairingTile(partner: makePartner(), store: store)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Partner device paired'), findsOneWidget);
      expect(find.textContaining('device-42'), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth_connected), findsOneWidget);
    });
  });
}
