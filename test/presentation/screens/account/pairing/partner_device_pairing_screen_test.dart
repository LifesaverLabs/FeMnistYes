// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/screens/account/pairing/partner_device_pairing_screen.dart';
import 'package:safeword/presentation/widgets/bluetooth_pairing.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';
import '../../../../helpers/pairing_flow_helpers.dart';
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
      expect(find.text('Show Pairing QR Code'), findsOneWidget);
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

  group('PartnerDevicePairingScreen database integration', () {
    late SafewordDatabase database;
    late PartnerDeviceRepository repository;

    setUp(() {
      database = SafewordDatabase(NativeDatabase.memory());
      repository = PartnerDeviceRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    /// Inserts a minimal partner row and returns its id.
    Future<int> insertPartner() async {
      await database.customStatement(
        'INSERT INTO partners (user_id, display_name, verification_level, '
        'is_current_partner) VALUES (?, ?, ?, 1)',
        ['user-1', 'Alex', VerificationLevel.unverified.index],
      );
      final row = await database
          .customSelect('SELECT last_insert_rowid() AS id')
          .getSingle();
      return row.data['id'] as int;
    }

    Future<Map<String, dynamic>> readPartner(final int partnerId) async {
      final row = await database
          .customSelect(
            'SELECT * FROM partners WHERE partner_id = ?',
            variables: [Variable.withInt(partnerId)],
          )
          .getSingle();
      return row.data;
    }

    testWidgets(
      'resolves the current partner itself when launched without one',
      (final tester) async {
        await tester.runAsync(insertPartner);
        await tester.pumpWidget(
          wrap(
            PartnerDevicePairingScreen(
              controller: makeTestPairingController(),
              repository: repository,
              bluetoothReadyOverride: () async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // A partner exists, so pairing is available despite the missing
        // route argument.
        expect(find.byType(BluetoothPairingWidget), findsOneWidget);
        expect(find.text('Add a partner first'), findsNothing);
      },
    );

    testWidgets('unblocks after a partner is added via the Add Partner flow', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PartnerDevicePairingScreen(
            controller: makeTestPairingController(),
            repository: repository,
            bluetoothReadyOverride: () async => true,
          ),
          routes: {
            '/partnerProfile': (final context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  await insertPartner();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('create-partner'),
              ),
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add a partner first'), findsOneWidget);

      await tester.tap(find.text('Add Partner'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('create-partner'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      // Back on the pairing screen, the new partner is picked up.
      expect(find.byType(BluetoothPairingWidget), findsOneWidget);
      expect(find.text('Add a partner first'), findsNothing);
    });

    testWidgets('registers the device and upgrades verification on pairing', (
      final tester,
    ) async {
      late final int partnerId;
      await tester.runAsync(() async {
        partnerId = await insertPartner();
      });
      final peripheral = NoopPeripheralTransport();
      final controller = makeTestPairingController(peripheral: peripheral);
      await tester.pumpWidget(
        wrap(
          PartnerDevicePairingScreen(
            partnerId: partnerId,
            controller: controller,
            repository: repository,
            bluetoothReadyOverride: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Pairing QR Code'));
      await tester.pumpAndSettle();

      await completeHandshake(tester, peripheral, controller.currentQrPayload!);

      await tester.runAsync(() async {
        final device = await repository.activePairedDevice(
          partnerId: partnerId,
        );
        expect(device, isNotNull);
        expect(
          device!.trustLevel,
          PartnerDeviceRepository.pairedDeviceTrustLevel,
        );

        final partner = await readPartner(partnerId);
        expect(partner['verification_level'], VerificationLevel.standard.index);
        expect(
          partner['verification_method'],
          PartnerDeviceRepository.bluetoothQrVerificationMethod,
        );
      });
    });

    testWidgets(
      'pops a ConsentTopicConfig when pairing completes from consent setup',
      (final tester) async {
        late final int partnerId;
        await tester.runAsync(() async {
          partnerId = await insertPartner();
        });
        final peripheral = NoopPeripheralTransport();
        final controller = makeTestPairingController(peripheral: peripheral);

        ConsentTopicConfig? popped;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (final context) => TextButton(
                onPressed: () async {
                  popped = await Navigator.of(context).push<ConsentTopicConfig>(
                    MaterialPageRoute(
                      builder: (_) => PartnerDevicePairingScreen(
                        partnerId: partnerId,
                        fromConsentSetup: true,
                        controller: controller,
                        repository: repository,
                        bluetoothReadyOverride: () async => true,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Show Pairing QR Code'));
        await tester.pumpAndSettle();

        await completeHandshake(
          tester,
          peripheral,
          controller.currentQrPayload!,
        );
        await tester.pumpAndSettle();

        expect(popped, isNotNull);
        expect(popped!.topicId, 'partner_device_pairing');
        expect(popped!.partnerId, partnerId);
        expect(popped!.scoreContribution, 10);
        expect(popped!.refreshIntervalDays, 90);
        expect(popped!.completedAt, isNotNull);
        expect(popped!.summary, contains('Paired'));

        // The device registration still happened before the pop.
        await tester.runAsync(() async {
          expect(
            await repository.activePairedDevice(partnerId: partnerId),
            isNotNull,
          );
        });
      },
    );

    testWidgets(
      'stays on screen after pairing when opened from the Account flow',
      (final tester) async {
        late final int partnerId;
        await tester.runAsync(() async {
          partnerId = await insertPartner();
        });
        final peripheral = NoopPeripheralTransport();
        final controller = makeTestPairingController(peripheral: peripheral);
        await tester.pumpWidget(
          wrap(
            PartnerDevicePairingScreen(
              partnerId: partnerId,
              controller: controller,
              repository: repository,
              bluetoothReadyOverride: () async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Show Pairing QR Code'));
        await tester.pumpAndSettle();

        await completeHandshake(
          tester,
          peripheral,
          controller.currentQrPayload!,
        );
        // Bounded pump: the confetti animation never settles.
        await tester.pump(const Duration(seconds: 1));

        // No auto-pop: the paired controls remain visible.
        expect(find.text('Forget Paired Device'), findsOneWidget);
      },
    );

    testWidgets(
      'forgetting the device deactivates it and reverts verification',
      (final tester) async {
        late final int partnerId;
        await tester.runAsync(() async {
          partnerId = await insertPartner();
          await repository.registerPairedDevice(
            partnerId: partnerId,
            deviceIdentifier: 'device-42',
          );
          await repository.upgradeVerificationForPairing(partnerId: partnerId);
        });
        final store = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: 'a2V5',
          PairingSessionController.storageKeyDeviceId: 'device-42',
        });
        await tester.pumpWidget(
          wrap(
            PartnerDevicePairingScreen(
              partnerId: partnerId,
              controller: makeTestPairingController(store: store),
              repository: repository,
              bluetoothReadyOverride: () async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Forget Paired Device'));
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          expect(
            await repository.activePairedDevice(partnerId: partnerId),
            isNull,
          );
          final partner = await readPartner(partnerId);
          expect(
            partner['verification_level'],
            VerificationLevel.unverified.index,
          );
          expect(partner['verification_method'], isNull);
        });
      },
    );
  });
}
