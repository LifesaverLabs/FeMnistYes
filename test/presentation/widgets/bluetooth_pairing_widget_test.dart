// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import 'package:safeword/presentation/widgets/bluetooth_pairing.dart';
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import '../../helpers/pairing_flow_helpers.dart';
import '../../helpers/pairing_test_fakes.dart';

void main() {
  Widget wrap(final Widget child) => MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  /// Pumps the widget wired to [peripheral]/[store] with Bluetooth reported
  /// ready, taps "Advertise", and returns the advertised QR payload.
  Future<String> startAdvertising(
    final WidgetTester tester, {
    required final NoopPeripheralTransport peripheral,
    final PairingSecretStore? store,
  }) async {
    final controller = makeTestPairingController(
      peripheral: peripheral,
      store: store,
    );
    await tester.pumpWidget(
      wrap(
        BluetoothPairingWidget(
          controller: controller,
          bluetoothReadyOverride: () async => true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Pairing QR Code'));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    return controller.currentQrPayload!;
  }

  group('BluetoothPairingWidget advertising flow', () {
    testWidgets('shows a scannable QR code and advertising status', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final qrPayload = await startAdvertising(tester, peripheral: peripheral);

      expect(peripheral.advertising, isTrue);
      expect(find.text('Show this QR to your partner:'), findsOneWidget);
      expect(
        find.text('Waiting for your partner to scan the QR code…'),
        findsOneWidget,
      );
      // The QR payload is a valid protocol payload a scanner can ingest.
      final scanner = PairingProtocolService.scanner();
      await tester.runAsync(() => scanner.handleQrPayload(qrPayload));
      expect(qrPayload, contains('"pk"'));

      // Advertise button disabled while busy.
      final advertiseButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Show Pairing QR Code'),
      );
      expect(advertiseButton.onPressed, isNull);
    });

    testWidgets('completes the handshake and shows the paired state', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final qrPayload = await startAdvertising(tester, peripheral: peripheral);

      final scanner = await completeHandshake(tester, peripheral, qrPayload);

      expect(scanner.state, PairingProtocolState.paired);
      expect(
        find.text('✅ Paired! Secure channel established.'),
        findsOneWidget,
      );
      // Advertising stops once paired; paired controls appear.
      expect(peripheral.advertising, isFalse);
      expect(find.text('Forget Paired Device'), findsOneWidget);
      expect(find.text('Send an encrypted message'), findsOneWidget);
      // The QR is no longer shown after pairing completes.
      expect(find.byType(QrImageView), findsNothing);
    });

    testWidgets('invokes onPaired once when the handshake completes', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final controller = makeTestPairingController(peripheral: peripheral);
      final pairedCalls = <String?>[];
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: controller,
            bluetoothReadyOverride: () async => true,
            onPaired: (final id) async => pairedCalls.add(id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Pairing QR Code'));
      await tester.pumpAndSettle();

      await completeHandshake(tester, peripheral, controller.currentQrPayload!);

      // Fired exactly once; the advertiser never learns the remote id.
      expect(pairedCalls, [null]);
    });

    testWidgets('persists the session key on successful pairing', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final store = InMemoryPairingStore();
      final qrPayload = await startAdvertising(
        tester,
        peripheral: peripheral,
        store: store,
      );

      await completeHandshake(tester, peripheral, qrPayload);

      expect(
        store.values[PairingSessionController.storageKeySessionKey],
        isNotNull,
      );
      expect(
        store.values[PairingSessionController.storageKeyPartnerPublicKey],
        isNotEmpty,
      );
    });
  });

  group('BluetoothPairingWidget encrypted messaging', () {
    testWidgets('displays decrypted messages from the partner', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final qrPayload = await startAdvertising(tester, peripheral: peripheral);
      final scanner = await completeHandshake(tester, peripheral, qrPayload);

      await tester.runAsync(() async {
        peripheral.incoming.add(await scanner.sealData('hello from partner'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      expect(
        find.text('📨 Message from partner: hello from partner'),
        findsOneWidget,
      );
    });

    testWidgets('sends typed messages encrypted to the partner', (
      final tester,
    ) async {
      final peripheral = NoopPeripheralTransport();
      final qrPayload = await startAdvertising(tester, peripheral: peripheral);
      final scanner = await completeHandshake(tester, peripheral, qrPayload);

      final received = <String>[];
      peripheral.onSend = (final message) async {
        final result = await scanner.onMessageReceived(message);
        if (result.dataMessage != null) {
          received.add(result.dataMessage!);
        }
        return result.reply;
      };

      await tester.enterText(find.byType(TextField), 'checking in');
      await tester.tap(find.byIcon(Icons.send));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(received, ['checking in']);
      // Input clears after a successful send.
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );
    });
  });

  group('BluetoothPairingWidget persisted sessions', () {
    testWidgets('shows the paired section for a stored session', (
      final tester,
    ) async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(store: store),
            bluetoothReadyOverride: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paired with: device-42'), findsOneWidget);
      expect(find.text('Forget Paired Device'), findsOneWidget);
    });

    testWidgets('forgetting the device clears stored state and the UI', (
      final tester,
    ) async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(store: store),
            bluetoothReadyOverride: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forget Paired Device'));
      await tester.pumpAndSettle();

      expect(store.values, isEmpty);
      expect(find.text('Forget Paired Device'), findsNothing);
      expect(find.text('Paired with: device-42'), findsNothing);
    });

    testWidgets('advertiser-side session resumes advertising on entry', (
      final tester,
    ) async {
      // Advertiser pairings persist only the session key — resuming must
      // re-advertise so the partner's reconnect scan can find this device.
      final peripheral = NoopPeripheralTransport();
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
      });
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(
              peripheral: peripheral,
              store: store,
            ),
            bluetoothReadyOverride: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(peripheral.advertising, isTrue);
      expect(find.text('Reconnect'), findsOneWidget);
    });

    testWidgets(
      'resumed advertiser can send as soon as the partner subscribes',
      (final tester) async {
        final peripheral = NoopPeripheralTransport();
        final store = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: 'a2V5',
        });
        await tester.pumpWidget(
          wrap(
            BluetoothPairingWidget(
              controller: makeTestPairingController(
                peripheral: peripheral,
                store: store,
              ),
              bluetoothReadyOverride: () async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Send is locked while the partner is away…
        expect(
          tester
              .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send))
              .onPressed,
          isNull,
        );

        // …and unlocks the moment they reconnect and subscribe.
        peripheral.eventController.add(PeripheralEvent.centralSubscribed);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester
              .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send))
              .onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'failed scanner-side reconnect explains itself and offers Reconnect',
      (final tester) async {
        final store = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: 'a2V5',
          PairingSessionController.storageKeyDeviceId: 'device-42',
        });
        await tester.pumpWidget(
          wrap(
            BluetoothPairingWidget(
              controller: makeTestPairingController(store: store),
              bluetoothReadyOverride: () async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The inert central finds nothing, so the silent reconnect fails
        // with actionable guidance and a retry affordance.
        expect(find.textContaining('Ask your partner to open'), findsOneWidget);
        await tester.tap(find.text('Reconnect'));
        await tester.pumpAndSettle();
        expect(find.text('Reconnect'), findsOneWidget);
      },
    );

    testWidgets('invokes onForgotten after the paired device is forgotten', (
      final tester,
    ) async {
      final store = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: 'a2V5',
        PairingSessionController.storageKeyDeviceId: 'device-42',
      });
      var forgottenCalls = 0;
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(store: store),
            bluetoothReadyOverride: () async => true,
            onForgotten: () async => forgottenCalls++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forget Paired Device'));
      await tester.pumpAndSettle();

      // Local pairing state is cleared before the callback fires.
      expect(store.values, isEmpty);
      expect(forgottenCalls, 1);
    });
  });

  group('BluetoothPairingWidget shared controller', () {
    testWidgets(
      'uses the connection manager, holds the lease, and never disposes',
      (final tester) async {
        final controller = makeTestPairingController();
        final manager = PairingConnectionManager.forTest(controller);
        PairingConnectionManager.instance = manager;

        await tester.pumpWidget(
          wrap(
            BluetoothPairingWidget(bluetoothReadyOverride: () async => true),
          ),
        );
        await tester.pumpAndSettle();
        expect(manager.interactivePairingActive.value, isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(manager.interactivePairingActive.value, isFalse);

        // The shared controller survives the widget: its streams still work.
        expect(() => controller.statusStream.listen((_) {}), returnsNormally);
      },
    );

    testWidgets('an injected controller never touches the manager lease', (
      final tester,
    ) async {
      final manager = PairingConnectionManager.forTest(
        makeTestPairingController(),
      );
      PairingConnectionManager.instance = manager;

      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(),
            bluetoothReadyOverride: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(manager.interactivePairingActive.value, isFalse);
    });
  });

  group('BluetoothPairingWidget Bluetooth readiness', () {
    testWidgets('shows the Bluetooth Required dialog when not ready', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          BluetoothPairingWidget(
            controller: makeTestPairingController(),
            bluetoothReadyOverride: () async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Pairing QR Code'));
      await tester.pumpAndSettle();

      expect(find.text('Bluetooth Required'), findsOneWidget);
      expect(
        find.text('Please turn on Bluetooth to continue pairing.'),
        findsOneWidget,
      );
      // No advertising started, no QR shown.
      expect(find.byType(QrImageView), findsNothing);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Bluetooth Required'), findsNothing);
    });
  });
}
