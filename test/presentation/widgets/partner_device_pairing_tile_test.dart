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

    testWidgets('paired tile still navigates to the pairing screen', (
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

      await tester.tap(find.byType(PartnerDevicePairingTile));
      await tester.pumpAndSettle();
      expect(find.text('route:/pairPartnerDevice'), findsOneWidget);
      expect(capturedArguments, {'partnerId': 7});
    });

    testWidgets(
      'advertiser-side session without a device id shows a generic label',
      (final tester) async {
        // The advertiser never learns the central's id; the session persists
        // with an empty device id.
        final store = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: 'a2V5',
        });
        await tester.pumpWidget(
          wrap(PartnerDevicePairingTile(partner: makePartner(), store: store)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Partner device paired'), findsOneWidget);
        expect(find.text('Encrypted channel ready'), findsOneWidget);
      },
    );
  });

  group('PairingSessionController.persistedDeviceId', () {
    test('returns null when no session is persisted', () async {
      expect(
        await PairingSessionController.persistedDeviceId(
          store: InMemoryPairingStore(),
        ),
        isNull,
      );
    });

    test('returns the device id when a scanner-side session exists', () async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      expect(
        await PairingSessionController.persistedDeviceId(store: store),
        'device-42',
      );
    });

    test(
      'returns an empty id for an advertiser-side session with no device id',
      () async {
        final store = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: 'a2V5',
        });
        expect(
          await PairingSessionController.persistedDeviceId(store: store),
          isEmpty,
        );
      },
    );

    test('ignores a stored device id without a session key', () async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      expect(
        await PairingSessionController.persistedDeviceId(store: store),
        isNull,
      );
    });
  });
}
