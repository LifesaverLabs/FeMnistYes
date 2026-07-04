// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/ble_pairing_transport.dart';
import 'package:saferyes/data/services/pairing/ble_sync_transport.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';

class _FakeChannel implements PairingChannel {
  final StreamController<Uint8List> _messages =
      StreamController<Uint8List>.broadcast();
  final List<Uint8List> sent = [];

  @override
  Stream<Uint8List> get messages => _messages.stream;
  @override
  Future<void> send(final Uint8List message) async => sent.add(message);
  @override
  Future<int?> readRssi() async => null;
  @override
  Future<void> close() async {}

  void emit(final Uint8List bytes) => _messages.add(bytes);
  Future<void> end() => _messages.close();
}

class _FakePeripheral implements PeripheralPairingTransport {
  final StreamController<Uint8List> _messages =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> _events =
      StreamController<PeripheralEvent>.broadcast();
  final List<Uint8List> sent = [];

  @override
  Stream<Uint8List> get messages => _messages.stream;
  @override
  Stream<PeripheralEvent> get events => _events.stream;
  @override
  Future<void> send(final Uint8List message) async => sent.add(message);
  @override
  Future<void> startAdvertising() async {}
  @override
  Future<void> stopAdvertising() async {}
  @override
  Future<void> dispose() async {}

  void emitEvent(final PeripheralEvent e) => _events.add(e);
  void emit(final Uint8List bytes) => _messages.add(bytes);
}

Future<void> pump([final int turns = 4]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final key = List<int>.generate(32, (final i) => i);

  group('PairingChannelSyncTransport (central)', () {
    test(
      'connected from construction; emits an initial connected state',
      () async {
        final channel = _FakeChannel();
        final t = PairingChannelSyncTransport(channel);
        final states = <bool>[];
        t.connectionStates.listen(states.add);
        expect(t.isConnected, isTrue);
        await pump();
        expect(states, [true]);
      },
    );

    test(
      'send() writes the sealed bytes; inbound relays channel messages',
      () async {
        final channel = _FakeChannel();
        final t = PairingChannelSyncTransport(channel);
        final got = <Uint8List>[];
        t.inbound.listen(got.add);

        final sealed = await SessionCipher(key).seal([1, 2, 3]);
        await t.send(sealed);
        expect(channel.sent.single, sealed.bytes);

        channel.emit(Uint8List.fromList([9, 9]));
        await pump();
        expect(got.single, [9, 9]);
      },
    );

    test('peer drop marks disconnected', () async {
      final channel = _FakeChannel();
      final t = PairingChannelSyncTransport(channel);
      final states = <bool>[];
      t.connectionStates.listen(states.add);
      await pump();
      await channel.end();
      await pump();
      expect(t.isConnected, isFalse);
      expect(states, [true, false]);
    });
  });

  group('PeripheralSyncTransport (advertiser)', () {
    test(
      'disconnected until a central subscribes, then reconnects/drops',
      () async {
        final peri = _FakePeripheral();
        final t = PeripheralSyncTransport(peri);
        final states = <bool>[];
        t.connectionStates.listen(states.add);
        expect(t.isConnected, isFalse);

        peri.emitEvent(PeripheralEvent.centralSubscribed);
        await pump();
        expect(t.isConnected, isTrue);

        peri.emitEvent(PeripheralEvent.centralDisconnected);
        await pump();
        expect(t.isConnected, isFalse);
        expect(states, [true, false]);
      },
    );
  });

  test(
    'end-to-end: CoupleSyncService over the adapter flushes + decrypts',
    () async {
      final channel = _FakeChannel();
      final t = PairingChannelSyncTransport(channel);
      final service = CoupleSyncService(
        transport: t,
        cipher: SessionCipher(key),
      );
      final received = <SyncEnvelope>[];
      service.inbound.listen(received.add);

      // Outbound: enqueue flushes on the initial connect and reaches the channel.
      await service.enqueue('greeting', {'a': 1});
      await pump();
      expect(channel.sent, hasLength(1));

      // Inbound: a sealed envelope from the peer is decrypted + surfaced.
      const envelope = SyncEnvelope(
        type: 'x',
        payload: {'b': 2},
        signature: '',
      );
      final sealedIn = await SessionCipher(key).seal(envelope.encode());
      channel.emit(sealedIn.bytes);
      await pump();
      expect(received.single.type, 'x');
      expect(received.single.payload, {'b': 2});

      await service.dispose();
    },
  );
}
