// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/proximity_estimator.dart';
import 'package:safeword/service/proximity_service.dart';

import '../helpers/pairing_test_fakes.dart';

/// A channel whose peer behavior is scripted by [onSend].
class FakeChannel implements PairingChannel {
  FakeChannel([this.onSend]);

  Future<Uint8List?> Function(Uint8List message)? onSend;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  int? rssi = -50;
  bool closed = false;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Future<int?> readRssi() async => rssi;

  @override
  Future<void> send(final Uint8List message) async {
    final reply = await onSend?.call(message);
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

class FakeCentralTransport implements CentralPairingTransport {
  FakeCentralTransport(this.candidates);

  final Map<String, FakeChannel> candidates;
  final List<String> connectedTo = [];

  @override
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  }) => Stream.fromIterable(
    candidates.keys.map((final id) => DiscoveredPairingDevice(remoteId: id)),
  );

  @override
  Future<void> stopScan() async {}

  @override
  Future<PairingChannel> connect(
    final DiscoveredPairingDevice candidate,
  ) async {
    connectedTo.add(candidate.remoteId);
    return candidates[candidate.remoteId]!;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  final sessionKey = List<int>.generate(32, (final i) => i + 1);
  late SafewordDatabase database;
  late PartnerDeviceRepository repository;
  late int partnerId;

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = PartnerDeviceRepository(database);
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-1', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
    await repository.registerPairedDevice(
      partnerId: partnerId,
      deviceIdentifier: 'device-1',
    );
  });

  tearDown(() async {
    await database.close();
  });

  ProximityService makeService({
    required final PairingConnectionManager manager,
    final String platform = 'android',
  }) => ProximityService(
    manager: manager,
    repository: repository,
    localPlatform: platform,
    scanWindow: const Duration(milliseconds: 50),
    idleBase: const Duration(milliseconds: 40),
    idleCapForeground: const Duration(milliseconds: 120),
    idleCapBackground: const Duration(milliseconds: 240),
    rssiPollForeground: const Duration(milliseconds: 25),
    rssiPollBackground: const Duration(milliseconds: 80),
    zoneHeartbeat: const Duration(milliseconds: 100),
    partnerZoneStaleness: const Duration(milliseconds: 150),
  );

  group('ProximityService gating', () {
    test('does not start without local opt-in', () async {
      final peripheral = FakePeripheralTransportForProximity();
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );

      await service.start();

      expect(service.isRunning, isFalse);
      expect(peripheral.advertising, isFalse);
      await service.dispose();
    });

    test('does not start while the pairing UI holds the lease', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: FakePeripheralTransportForProximity(),
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final manager = PairingConnectionManager.forTest(controller);
      manager.interactivePairingActive.value = true;
      final service = makeService(manager: manager);

      await service.start();

      expect(service.isRunning, isFalse);
      await service.dispose();
    });
  });

  group('ProximityService advertiser role', () {
    test('advertises and exchanges status_sync with the partner', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      final peripheral = FakePeripheralTransportForProximity();
      // Session key only — this side was the pairing-time advertiser.
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );

      await service.start();
      expect(service.isRunning, isTrue);
      expect(peripheral.advertising, isTrue);

      // The partner reconnects and sends a sealed status_sync.
      final partnerProtocol = PairingProtocolService.scanner()
        ..restoreSession(sessionKey);
      final replies = <String>[];
      peripheral.onSend = (final message) async {
        final result = await partnerProtocol.onMessageReceived(message);
        if (result.dataMessage != null) {
          replies.add(result.dataMessage!);
        }
        return null;
      };
      peripheral.incoming.add(
        await partnerProtocol.sealData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.statusSync,
            payload: {'proximityOptIn': true, 'platform': 'ios'},
            timestamp: DateTime.now(),
            seq: 1,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Partner state recorded, and our own status_sync went back.
      expect(
        await repository.partnerProximityOptIn(partnerId: partnerId),
        isTrue,
      );
      expect(await repository.partnerPlatform(partnerId: partnerId), 'ios');
      expect(replies, isNotEmpty);
      final reply = PartnerMessageCodec.decode(replies.first);
      expect(reply?.type, PartnerMessageType.statusSync);
      expect(service.snapshot.value.partnerOptIn, isTrue);

      // Zones arrive as messages and go stale into out-of-range.
      peripheral.incoming.add(
        await partnerProtocol.sealData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.proximityZone,
            payload: {'zone': 'sameRoom', 'bars': 3},
            timestamp: DateTime.now(),
            seq: 2,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(service.snapshot.value.zone, ProximityZone.sameRoom);
      expect(service.snapshot.value.bars, 3);

      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(service.snapshot.value.zone, ProximityZone.outOfRange);

      await service.dispose();
    });
  });

  group('ProximityService scanner role', () {
    test('connects, ranges with RSSI polls, and shares zones', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      // The partner has opted in too (heard previously via status_sync).
      await repository.recordPartnerProximityState(
        partnerId: partnerId,
        optIn: true,
      );

      final partnerProtocol = PairingProtocolService.advertiser()
        ..restoreSession(sessionKey);
      final received = <String>[];
      final channel = FakeChannel((final message) async {
        final result = await partnerProtocol.onMessageReceived(message);
        if (result.dataMessage != null) {
          received.add(result.dataMessage!);
        }
        return null;
      })..rssi = -50;

      final central = FakeCentralTransport({'device-1': channel});
      final controller = PairingSessionController(
        centralTransport: central,
        peripheralTransport: FakePeripheralTransportForProximity(),
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
          PairingSessionController.storageKeyDeviceId: 'device-1',
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );

      final before = (await repository.activePairedDevice(
        partnerId: partnerId,
      ))!.lastSeen;

      await service.start();
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(central.connectedTo, contains('device-1'));
      expect(service.snapshot.value.connected, isTrue);
      // -50 dBm against the default -45 reference: touching, strong bars.
      expect(service.snapshot.value.zone, ProximityZone.touching);
      expect(service.snapshot.value.bars, greaterThanOrEqualTo(3));

      // The partner received our status_sync and at least one zone share.
      final types = received
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .map((final m) => m.type)
          .toSet();
      expect(types, contains(PartnerMessageType.statusSync));
      expect(types, contains(PartnerMessageType.proximityZone));

      // Reconnect refreshed last_seen.
      final after = (await repository.activePairedDevice(
        partnerId: partnerId,
      ))!.lastSeen;
      expect(
        before == null || after!.isAfter(before) || after == before,
        isTrue,
      );
      expect(after, isNotNull);

      await service.dispose();
    });
  });

  group('ProximityService opt-in lifecycle', () {
    test('setOptIn(false) persists, stops sensing, and goes offline', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      final peripheral = FakePeripheralTransportForProximity();
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );
      await service.start();
      expect(service.isRunning, isTrue);

      await service.setOptIn(enabled: false);

      expect(service.isRunning, isFalse);
      expect(peripheral.advertising, isFalse);
      expect(await repository.proximityOptIn(partnerId: partnerId), isFalse);
      expect(service.snapshot.value.zone, ProximityZone.outOfRange);
      await service.dispose();
    });

    test('setOptIn(true) persists and starts sensing', () async {
      final peripheral = FakePeripheralTransportForProximity();
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );
      await service.start();
      expect(service.isRunning, isFalse); // opt-in still off

      await service.setOptIn(enabled: true);

      expect(await repository.proximityOptIn(partnerId: partnerId), isTrue);
      expect(service.isRunning, isTrue);
      expect(peripheral.advertising, isTrue);
      await service.dispose();
    });

    test('zones are not shared while the partner has not opted in', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      // Partner opt-in NEVER heard (null): zone sharing must stay quiet.

      final partnerProtocol = PairingProtocolService.advertiser()
        ..restoreSession(sessionKey);
      final received = <String>[];
      final channel = FakeChannel((final message) async {
        final result = await partnerProtocol.onMessageReceived(message);
        if (result.dataMessage != null) {
          received.add(result.dataMessage!);
        }
        return null;
      })..rssi = -50;
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({'device-1': channel}),
        peripheralTransport: FakePeripheralTransportForProximity(),
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
          PairingSessionController.storageKeyDeviceId: 'device-1',
        }),
      );
      final service = makeService(
        manager: PairingConnectionManager.forTest(controller),
      );

      await service.start();
      await Future<void>.delayed(const Duration(milliseconds: 200));

      // Ranging runs locally...
      expect(service.snapshot.value.zone, ProximityZone.touching);
      // ...but no proximity_zone message left this phone.
      final types = received
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .map((final m) => m.type)
          .toSet();
      expect(types, isNot(contains(PartnerMessageType.proximityZone)));

      await service.dispose();
    });
  });

  group('ProximityService lease handling', () {
    test('suspends while the pairing UI is open and resumes after', () async {
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      final peripheral = FakePeripheralTransportForProximity();
      final controller = PairingSessionController(
        centralTransport: FakeCentralTransport({}),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      final manager = PairingConnectionManager.forTest(controller);
      final service = makeService(manager: manager);

      await service.start();
      expect(service.isRunning, isTrue);

      manager.interactivePairingActive.value = true;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.isRunning, isFalse);

      manager.interactivePairingActive.value = false;
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(service.isRunning, isTrue);

      await service.dispose();
    });
  });
}

/// Peripheral fake mirroring the controller test's, locally named to avoid
/// clashing with the shared Noop version (which never delivers messages).
class FakePeripheralTransportForProximity
    implements PeripheralPairingTransport {
  bool advertising = false;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> events_ =
      StreamController<PeripheralEvent>.broadcast();
  Future<Uint8List?> Function(Uint8List message)? onSend;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Stream<PeripheralEvent> get events => events_.stream;

  @override
  Future<void> startAdvertising() async => advertising = true;

  @override
  Future<void> stopAdvertising() async => advertising = false;

  @override
  Future<void> send(final Uint8List message) async {
    final reply = await onSend?.call(message);
    if (reply != null) {
      incoming.add(reply);
    }
  }

  @override
  Future<void> dispose() async {
    await incoming.close();
    await events_.close();
  }
}
