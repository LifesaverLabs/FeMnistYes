// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/push/cloud_relay_transport.dart';

class _FakeGateway implements CloudRelayGateway {
  // Closed by the test's tearDown, not this fake.
  // ignore: close_sinks
  final StreamController<Uint8List> incomingCtrl =
      StreamController<Uint8List>.broadcast();
  final List<({String from, Uint8List sealed})> published =
      <({String from, Uint8List sealed})>[];

  @override
  Future<void> publish({
    required final String fromDeviceId,
    required final Uint8List sealed,
  }) async => published.add((from: fromDeviceId, sealed: sealed));

  @override
  Stream<Uint8List> incoming({required final String ownDeviceId}) =>
      incomingCtrl.stream;
}

class _FakeTransport implements DisposableSyncTransport {
  _FakeTransport({this.isConnected = true});

  final StreamController<Uint8List> inboundCtrl =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> connCtrl = StreamController<bool>.broadcast();
  final List<SealedMessage> sent = <SealedMessage>[];

  @override
  bool isConnected;

  @override
  Stream<Uint8List> get inbound => inboundCtrl.stream;

  @override
  Stream<bool> get connectionStates => connCtrl.stream;

  @override
  Future<void> send(final SealedMessage message) async => sent.add(message);

  @override
  Future<void> dispose() async {
    await inboundCtrl.close();
    await connCtrl.close();
  }
}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  final List<int> key = List<int>.filled(32, 7);
  Future<SealedMessage> seal() => SessionCipher(key).seal(<int>[1, 2, 3]);

  group('CloudRelaySyncTransport', () {
    test('send publishes the sealed bytes; incoming surfaces on inbound', () async {
      final _FakeGateway gw = _FakeGateway();
      addTearDown(gw.incomingCtrl.close);
      final CloudRelaySyncTransport t = CloudRelaySyncTransport(
        gateway: gw,
        ownDeviceId: 'A',
      );
      expect(t.isConnected, isTrue);

      final SealedMessage msg = await seal();
      await t.send(msg);
      expect(gw.published.single.from, 'A');
      expect(gw.published.single.sealed, msg.bytes);

      final List<Uint8List> got = <Uint8List>[];
      t.inbound.listen(got.add);
      gw.incomingCtrl.add(Uint8List.fromList(<int>[9, 9]));
      await _tick();
      expect(got.single, <int>[9, 9]);
      await t.dispose();
    });
  });

  group('CompositeSyncTransport', () {
    test('inbound merges both; send goes to the first CONNECTED (BLE over cloud)', () async {
      final _FakeTransport ble = _FakeTransport();
      final _FakeTransport cloud = _FakeTransport();
      final CompositeSyncTransport composite = CompositeSyncTransport(
        direct: <DisposableSyncTransport>[ble],
        relay: <DisposableSyncTransport>[cloud],
      );

      final List<Uint8List> got = <Uint8List>[];
      composite.inbound.listen(got.add);
      ble.inboundCtrl.add(Uint8List.fromList(<int>[1]));
      cloud.inboundCtrl.add(Uint8List.fromList(<int>[2]));
      await _tick();
      expect(got, containsAll(<List<int>>[<int>[1], <int>[2]]));

      await composite.send(await seal());
      expect(ble.sent, hasLength(1), reason: 'BLE is first + connected');
      expect(cloud.sent, isEmpty);
      await composite.dispose();
    });

    test('falls through to cloud when BLE is down', () async {
      final _FakeTransport ble = _FakeTransport(isConnected: false);
      final _FakeTransport cloud = _FakeTransport();
      final CompositeSyncTransport composite = CompositeSyncTransport(
        direct: <DisposableSyncTransport>[ble],
        relay: <DisposableSyncTransport>[cloud],
      );
      expect(composite.isConnected, isTrue, reason: 'any transport connected');

      await composite.send(await seal());
      expect(ble.sent, isEmpty);
      expect(cloud.sent, hasLength(1), reason: 'cloud is the fallback');
      await composite.dispose();
    });

    test('presence-only frames never cross the relay; direct-only send', () async {
      final _FakeTransport ble = _FakeTransport(isConnected: false);
      final _FakeTransport cloud = _FakeTransport();
      final CompositeSyncTransport composite = CompositeSyncTransport(
        direct: <DisposableSyncTransport>[ble],
        relay: <DisposableSyncTransport>[cloud],
      );

      // BLE down → no direct link, so a direct-only send goes nowhere.
      expect(composite.isDirectConnected, isFalse);
      await composite.sendDirectOnly(await seal());
      expect(ble.sent, isEmpty);
      expect(cloud.sent, isEmpty, reason: 'a safeword must never hit the relay');

      // BLE up → direct-only send lands on BLE only.
      ble.isConnected = true;
      expect(composite.isDirectConnected, isTrue);
      await composite.sendDirectOnly(await seal());
      expect(ble.sent, hasLength(1));
      expect(cloud.sent, isEmpty);
      await composite.dispose();
    });
  });
}
