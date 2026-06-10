// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/widgets/partner_device_pairing_tile.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';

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

    testWidgets('flips back to unpaired after the device is forgotten on the '
        'pairing screen', (final tester) async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      var returned = 0;
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingTile(
            partner: makePartner(),
            store: store,
            onReturned: () async => returned++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Partner device paired'), findsOneWidget);

      // Visit the pairing screen and forget the device while there.
      await tester.tap(find.byType(PartnerDevicePairingTile));
      await tester.pumpAndSettle();
      store.values.clear();

      // Coming back must re-probe, not show the stale paired state.
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.text('Pair partner device'), findsOneWidget);
      expect(find.text('Partner device paired'), findsNothing);
      expect(returned, 1);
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

  group('PartnerDevicePairingTile device metadata (FR-3.1)', () {
    late SafewordDatabase database;
    late PartnerDeviceRepository repository;

    setUp(() {
      database = SafewordDatabase(NativeDatabase.memory());
      repository = PartnerDeviceRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    Future<void> registerDevice({final String? deviceName}) async {
      await database.customStatement(
        'INSERT INTO partners (partner_id, user_id, display_name, '
        'is_current_partner) VALUES (7, ?, ?, 1)',
        ['user-1', 'Alex'],
      );
      await repository.registerPairedDevice(
        partnerId: 7,
        deviceIdentifier: 'device-42',
        deviceName: deviceName,
      );
    }

    InMemoryPairingStore pairedStore() => InMemoryPairingStore({
      PairingSessionController.storageKeySessionKey: 'a2V5',
      PairingSessionController.storageKeyDeviceId: 'device-42',
    });

    testWidgets('shows the device name and last-seen from the database', (
      final tester,
    ) async {
      await tester.runAsync(() => registerDevice(deviceName: "Alex's phone"));
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingTile(
            partner: makePartner(),
            store: pairedStore(),
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Partner device paired'), findsOneWidget);
      expect(find.textContaining("Alex's phone"), findsOneWidget);
      expect(find.textContaining('Last seen today'), findsOneWidget);
    });

    testWidgets('falls back to the identifier when the device has no name', (
      final tester,
    ) async {
      await tester.runAsync(registerDevice);
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingTile(
            partner: makePartner(),
            store: pairedStore(),
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('device-42'), findsOneWidget);
      expect(find.textContaining('Last seen today'), findsOneWidget);
    });

    testWidgets(
      'keeps the secure-storage subtitle when no database row exists',
      (final tester) async {
        // Legacy pairing persisted before database registration existed.
        await tester.pumpWidget(
          wrap(
            PartnerDevicePairingTile(
              partner: makePartner(),
              store: pairedStore(),
              repository: repository,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('device-42'), findsOneWidget);
        expect(find.textContaining('Last seen'), findsNothing);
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
