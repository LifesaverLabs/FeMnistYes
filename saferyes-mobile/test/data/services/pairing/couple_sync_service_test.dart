// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';

/// In-memory [SyncTransport]; two instances wired together via [peer]
/// emulate the two phones' BLE link.
class FakeSyncTransport implements SyncTransport {
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();

  final List<Uint8List> sent = [];
  FakeSyncTransport? peer;
  bool failSends = false;
  bool _connected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) async {
    if (!_connected) {
      throw StateError('send while disconnected');
    }
    if (failSends) {
      throw StateError('simulated radio drop');
    }
    sent.add(message.bytes);
    peer?._inbound.add(message.bytes);
  }

  void setConnected({required final bool connected}) {
    _connected = connected;
    _connection.add(connected);
  }

  /// Injects raw bytes as if a (possibly hostile) peer sent them.
  void deliver(final Uint8List bytes) => _inbound.add(bytes);

  Future<void> dispose() async {
    await _inbound.close();
    await _connection.close();
  }
}

Future<void> pump([final int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final sessionKey = List<int>.generate(32, (final i) => i * 7 % 256);
  final wrongKey = List<int>.generate(32, (final i) => i * 11 % 256);

  group('CoupleSyncService (unsigned envelopes)', () {
    late FakeSyncTransport aliceTransport;
    late FakeSyncTransport bobTransport;
    late CoupleSyncService alice;
    late CoupleSyncService bob;
    late List<SyncEnvelope> bobReceived;

    setUp(() {
      aliceTransport = FakeSyncTransport();
      bobTransport = FakeSyncTransport();
      aliceTransport.peer = bobTransport;
      bobTransport.peer = aliceTransport;
      alice = CoupleSyncService(
        transport: aliceTransport,
        cipher: SessionCipher(sessionKey),
      );
      bob = CoupleSyncService(
        transport: bobTransport,
        cipher: SessionCipher(sessionKey),
      );
      bobReceived = [];
      bob.inbound.listen(bobReceived.add);
    });

    tearDown(() async {
      await alice.dispose();
      await bob.dispose();
      await aliceTransport.dispose();
      await bobTransport.dispose();
    });

    test('envelopes queue while disconnected', () async {
      await alice.enqueue('ground_rules_changed', {'ruleCount': 3});
      await pump();

      expect(alice.pendingCount, 1);
      expect(aliceTransport.sent, isEmpty);
      expect(bobReceived, isEmpty);
    });

    test('queued envelopes flush on connect and arrive decoded', () async {
      await alice.enqueue('ground_rules_changed', {'ruleCount': 3});
      await alice.enqueue('consent_pulse', {'ok': true});
      expect(alice.pendingCount, 2);

      aliceTransport.setConnected(connected: true);
      await pump();

      expect(alice.pendingCount, 0);
      expect(bobReceived, hasLength(2));
      // Queue order is preserved.
      expect(bobReceived[0].type, 'ground_rules_changed');
      expect(bobReceived[0].payload, {'ruleCount': 3});
      expect(bobReceived[1].type, 'consent_pulse');
      expect(bobReceived[1].payload, {'ok': true});
    });

    test('enqueue while connected delivers immediately', () async {
      aliceTransport.setConnected(connected: true);
      await pump();

      await alice.enqueue('session_started', {'sessionId': 's-1'});
      await pump();

      expect(alice.pendingCount, 0);
      expect(bobReceived.single.type, 'session_started');
    });

    test('frames are encrypted on the wire, not plaintext JSON', () async {
      aliceTransport.setConnected(connected: true);
      await alice.enqueue('secret_thing', {'note': 'between us'});
      await pump();

      final wire = String.fromCharCodes(aliceTransport.sent.single);
      expect(wire.contains('secret_thing'), isFalse);
      expect(wire.contains('between us'), isFalse);
    });

    test(
      'a failed send keeps the envelope queued for the next connect',
      () async {
        aliceTransport
          ..failSends = true
          ..setConnected(connected: true);
        await alice.enqueue('sos_raised', {'level': 'red'});
        await pump();

        expect(alice.pendingCount, 1);
        expect(bobReceived, isEmpty);

        aliceTransport
          ..failSends = false
          ..setConnected(connected: true);
        await pump();

        expect(alice.pendingCount, 0);
        expect(bobReceived.single.type, 'sos_raised');
      },
    );

    test('frames sealed with the wrong session key are dropped', () async {
      final mallory = CoupleSyncService(
        transport: aliceTransport,
        cipher: SessionCipher(wrongKey),
      );
      aliceTransport.setConnected(connected: true);
      await mallory.enqueue('spoof', {'x': 1});
      await pump();

      expect(bobReceived, isEmpty);
      await mallory.dispose();
    });

    test('undecryptable garbage and malformed envelopes are dropped', () async {
      bobTransport.deliver(Uint8List.fromList([1, 2, 3]));
      // Well-encrypted, but not an envelope.
      bobTransport.deliver(
        (await SessionCipher(sessionKey).seal('not json'.codeUnits)).bytes,
      );
      await pump();

      expect(bobReceived, isEmpty);
    });
  });

  group('CoupleSyncService (signed envelopes)', () {
    late FakeSyncTransport aliceTransport;
    late FakeSyncTransport bobTransport;
    late EcdhKeyService aliceKeys;
    late EcdhKeyService bobKeys;

    setUp(() async {
      aliceTransport = FakeSyncTransport();
      bobTransport = FakeSyncTransport();
      aliceTransport.peer = bobTransport;
      bobTransport.peer = aliceTransport;
      aliceKeys = EcdhKeyService(store: InMemorySecureStore());
      bobKeys = EcdhKeyService(store: InMemorySecureStore());
      await aliceKeys.initialize();
      await bobKeys.initialize();
    });

    tearDown(() async {
      await aliceTransport.dispose();
      await bobTransport.dispose();
    });

    test(
      'signed envelope from the real partner verifies and arrives',
      () async {
        final alice = CoupleSyncService(
          transport: aliceTransport,
          cipher: SessionCipher(sessionKey),
          keys: aliceKeys,
        );
        final bob = CoupleSyncService(
          transport: bobTransport,
          cipher: SessionCipher(sessionKey),
          keys: bobKeys,
          partnerSigningKeyBase64: await aliceKeys.signingPublicKeyBase64(),
        );
        final received = <SyncEnvelope>[];
        bob.inbound.listen(received.add);

        aliceTransport.setConnected(connected: true);
        await alice.enqueue('bond_certified', {'tier': 'gold'});
        await pump();

        expect(received.single.type, 'bond_certified');
        expect(received.single.signature, isNotEmpty);

        await alice.dispose();
        await bob.dispose();
      },
    );

    test('envelope signed by an impostor key is dropped', () async {
      final impostorKeys = EcdhKeyService(store: InMemorySecureStore());
      await impostorKeys.initialize();
      // The impostor somehow has the session key, but not Alice's
      // signing key.
      final impostor = CoupleSyncService(
        transport: aliceTransport,
        cipher: SessionCipher(sessionKey),
        keys: impostorKeys,
      );
      final bob = CoupleSyncService(
        transport: bobTransport,
        cipher: SessionCipher(sessionKey),
        keys: bobKeys,
        partnerSigningKeyBase64: await aliceKeys.signingPublicKeyBase64(),
      );
      final received = <SyncEnvelope>[];
      bob.inbound.listen(received.add);

      aliceTransport.setConnected(connected: true);
      await impostor.enqueue('bond_certified', {'tier': 'gold'});
      await pump();

      expect(received, isEmpty);

      await impostor.dispose();
      await bob.dispose();
    });

    test(
      'tampered payload no longer matches its signature and is dropped',
      () async {
        final bob = CoupleSyncService(
          transport: bobTransport,
          cipher: SessionCipher(sessionKey),
          keys: bobKeys,
          partnerSigningKeyBase64: await aliceKeys.signingPublicKeyBase64(),
        );
        final received = <SyncEnvelope>[];
        bob.inbound.listen(received.add);

        // Sign one payload, then deliver a different one under that
        // signature, correctly sealed with the session key.
        final signature = await aliceKeys.sign(
          SyncEnvelope.signedBytes('bond_certified', {'tier': 'gold'}),
        );
        final forged = SyncEnvelope(
          type: 'bond_certified',
          payload: const {'tier': 'platinum'},
          signature: base64UrlEncode(signature),
        );
        bobTransport.deliver(
          (await SessionCipher(sessionKey).seal(forged.encode())).bytes,
        );
        await pump();

        expect(received, isEmpty);
        await bob.dispose();
      },
    );
  });

  group('direct-only types (safewords are never relayed cross-distance)', () {
    const String kSafeword = 'session_safeword';

    test('outbound: never relayed — held while apart, sent once co-present',
        () async {
      final transport = _FakeRelayAwareTransport()
        ..relayConnected = true
        ..directConnected = false; // apart: only the relay is up
      final service = CoupleSyncService(
        transport: transport,
        cipher: SessionCipher(sessionKey),
        directOnlyTypes: const <String>{kSafeword},
      );
      addTearDown(service.dispose);

      // A durable frame flows over the relay; a safeword does not.
      await service.enqueue('bond_greens', const {'greens': 3});
      await service.enqueue(kSafeword, const {'kind': 'red'});
      await pump();
      expect(transport.directSent, isEmpty);
      expect(
        transport.sent,
        hasLength(1),
        reason: 'only the durable frame reached the relay',
      );
      expect(service.pendingCount, 1, reason: 'the safeword is held, not sent');

      // Come co-present: the held safeword now goes over the DIRECT link only.
      transport.directConnected = true;
      await service.flush();
      await pump();
      expect(transport.directSent, hasLength(1));
      expect(service.pendingCount, 0);
    });

    test('inbound: a synced safeword is honored, not gated on live presence',
        () async {
      // Reaction is never gated on BLE presence: an inbound safeword is
      // surfaced even when the transport reports no direct link right now.
      final transport = _FakeRelayAwareTransport()..directConnected = false;
      final service = CoupleSyncService(
        transport: transport,
        cipher: SessionCipher(sessionKey),
        directOnlyTypes: const <String>{kSafeword},
      );
      final List<SyncEnvelope> received = <SyncEnvelope>[];
      service.inbound.listen(received.add);
      addTearDown(service.dispose);

      transport.deliver(
        (await SessionCipher(sessionKey).seal(
          const SyncEnvelope(
            type: kSafeword,
            payload: {'kind': 'red'},
            signature: '',
          ).encode(),
        ))
            .bytes,
      );
      await pump();
      expect(received, hasLength(1), reason: 'safeword honored regardless');
    });
  });
}

/// A [RelayAwareTransport] fake whose direct/relay connectivity toggle
/// independently, and which records direct-only vs any sends separately.
class _FakeRelayAwareTransport implements RelayAwareTransport {
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();

  bool directConnected = false;
  bool relayConnected = false;
  final List<Uint8List> sent = <Uint8List>[];
  final List<Uint8List> directSent = <Uint8List>[];

  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _connection.stream;
  @override
  bool get isConnected => directConnected || relayConnected;
  @override
  bool get isDirectConnected => directConnected;
  @override
  Future<void> send(final SealedMessage message) async =>
      sent.add(message.bytes);
  @override
  Future<void> sendDirectOnly(final SealedMessage message) async {
    if (directConnected) {
      directSent.add(message.bytes);
    }
  }

  void deliver(final Uint8List bytes) => _inbound.add(bytes);
  Future<void> dispose() async {
    await _inbound.close();
    await _connection.close();
  }
}
