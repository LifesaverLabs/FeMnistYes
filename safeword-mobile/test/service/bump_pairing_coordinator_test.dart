// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/bump_detector.dart';
import 'package:safeword/service/bump_pairing_coordinator.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';

import '../helpers/pairing_test_fakes.dart';

/// Channel whose outgoing messages are answered by a scripted peer.
class _FakeChannel implements PairingChannel {
  _FakeChannel(this.onSend);

  final Future<Uint8List?> Function(Uint8List message) onSend;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  bool closed = false;

  /// Delivered right after the scanner connects (the advertiser's
  /// bump_hello) — mirrors the real peripheral sending on subscribe.
  Uint8List? greeting;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Future<int?> readRssi() async => -40;

  @override
  Future<void> send(final Uint8List message) async {
    final reply = await onSend(message);
    if (reply != null && !closed) {
      incoming.add(reply);
    }
  }

  @override
  Future<void> close() async {
    closed = true;
    await incoming.close();
  }
}

class _FakeCentral implements CentralPairingTransport {
  _FakeCentral(this.candidates);

  final Map<String, _FakeChannel> candidates;
  bool scanned = false;

  @override
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  }) {
    scanned = true;
    return Stream.fromIterable(
      candidates.keys.map(
        (final id) => DiscoveredPairingDevice(remoteId: id, rssi: -40),
      ),
    );
  }

  @override
  Future<void> stopScan() async {}

  @override
  Future<PairingChannel> connect(
    final DiscoveredPairingDevice candidate,
  ) async {
    final channel = candidates[candidate.remoteId]!;
    final greeting = channel.greeting;
    if (greeting != null) {
      // After the caller's listen (microtasks) but promptly.
      Future<void>.delayed(Duration.zero, () {
        if (!channel.closed) {
          channel.incoming.add(greeting);
        }
      });
    }
    return channel;
  }

  @override
  Future<void> dispose() async {}
}

class _FakePeripheral implements PeripheralPairingTransport {
  bool advertising = false;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> events_ =
      StreamController<PeripheralEvent>.broadcast();

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Stream<PeripheralEvent> get events => events_.stream;

  @override
  Future<void> startAdvertising() async => advertising = true;

  @override
  Future<void> stopAdvertising() async => advertising = false;

  @override
  Future<void> send(final Uint8List message) async {}

  @override
  Future<void> dispose() async {
    await incoming.close();
    await events_.close();
  }
}

void main() {
  final bumpAt = DateTime(2026, 7, 1, 21, 30);

  late StreamController<BumpSample> samples;
  late BumpDetector detector;
  late InMemoryPairingStore store;
  late _FakePeripheral peripheral;

  setUp(() {
    samples = StreamController<BumpSample>.broadcast();
    detector = BumpDetector(samples: samples.stream, clock: () => bumpAt);
    store = InMemoryPairingStore({});
    peripheral = _FakePeripheral();
  });

  tearDown(() async {
    await detector.dispose();
    await samples.close();
  });

  /// A scripted remote advertiser: answers handshake messages and greets
  /// the scanner with a bump_hello as soon as it connects.
  Future<(_FakeCentral, PairingProtocolService)> remoteAdvertiser({
    required final DateTime advertiserBumpAt,
  }) async {
    final advertiser = PairingProtocolService.advertiser();
    final qr = await advertiser.createQrPayload();
    final channel = _FakeChannel((final message) async {
      final result = await advertiser.onMessageReceived(message);
      return result.reply;
    });
    channel.greeting = Uint8List.fromList(
      utf8.encode(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.bumpHello,
          payload: {'qr': qr, 'bumpAt': advertiserBumpAt.toIso8601String()},
          timestamp: advertiserBumpAt,
          seq: 0,
        ),
      ),
    );
    return (_FakeCentral({'device-partner': channel}), advertiser);
  }

  BumpPairingCoordinator coordinatorWith(
    final CentralPairingTransport central, {
    final Duration jitter = const Duration(milliseconds: 30),
    final bool enabled = true,
  }) {
    final controller = PairingSessionController(
      centralTransport: central,
      peripheralTransport: peripheral,
      store: store,
    );
    return BumpPairingCoordinator(
      detector: detector,
      manager: PairingConnectionManager.forTest(controller),
      store: store,
      scanJitter: jitter,
      scanJitterSpread: Duration.zero,
      enabled: enabled,
    );
  }

  Future<void> bump() async {
    samples.add((x: 0, y: 0, z: 30));
    await Future<void>.delayed(Duration.zero);
  }

  group('BumpPairingCoordinator', () {
    test('a bump starts advertising right away', () async {
      final coordinator = coordinatorWith(
        _FakeCentral({}),
        jitter: const Duration(seconds: 30), // never fires in this test
      );
      await coordinator.arm();
      expect(coordinator.phase.value, BumpPairingPhase.armed);

      await bump();

      expect(coordinator.phase.value, BumpPairingPhase.bumped);
      expect(peripheral.advertising, isTrue);
      await coordinator.dispose();
    });

    test('a subscribing central cancels the scanner fallback', () async {
      final central = _FakeCentral({});
      final coordinator = coordinatorWith(
        central,
        jitter: const Duration(milliseconds: 20),
      );
      await coordinator.arm();
      await bump();

      // The partner's phone connects to our advertisement before the
      // jitter elapses — we stay the advertiser.
      peripheral.events_.add(PeripheralEvent.centralSubscribed);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(central.scanned, isFalse);
      await coordinator.dispose();
    });

    test('with nobody subscribing, the jitter flips us to scanner and '
        'the ceremony reaches the SAS confirmation', () async {
      final (central, advertiser) = await remoteAdvertiser(
        advertiserBumpAt: bumpAt.add(const Duration(seconds: 1)),
      );
      final coordinator = coordinatorWith(central);
      await coordinator.arm();

      await bump();
      // Let the jitter elapse and the handshake complete.
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(coordinator.phase.value, BumpPairingPhase.confirming);
      final code = coordinator.sasCode.value;
      expect(code, isNotNull);
      expect(RegExp(r'^\d{6}$').hasMatch(code!), isTrue);
      // Both screens show the same code.
      expect(
        code,
        await PairingProtocolService.deriveSasCode(advertiser.sessionKey!),
      );

      await coordinator.confirmSas();
      expect(coordinator.phase.value, BumpPairingPhase.paired);
      await coordinator.dispose();
    });

    test('declining the code wipes the pairing', () async {
      final (central, _) = await remoteAdvertiser(advertiserBumpAt: bumpAt);
      final coordinator = coordinatorWith(central);
      await coordinator.arm();
      await bump();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(coordinator.phase.value, BumpPairingPhase.confirming);

      await coordinator.declineSas();

      expect(coordinator.phase.value, BumpPairingPhase.failed);
      expect(coordinator.failureCode, 'sas_declined');
      // The session keys are gone — nothing was trusted.
      expect(
        await store.read(PairingSessionController.storageKeySessionKey),
        isNull,
      );
      await coordinator.dispose();
    });

    test('a disabled coordinator never arms or reacts', () async {
      final central = _FakeCentral({});
      final coordinator = coordinatorWith(central, enabled: false);
      await coordinator.arm();
      await bump();

      expect(coordinator.phase.value, BumpPairingPhase.idle);
      expect(peripheral.advertising, isFalse);
      expect(central.scanned, isFalse);
      await coordinator.dispose();
    });
  });
}
