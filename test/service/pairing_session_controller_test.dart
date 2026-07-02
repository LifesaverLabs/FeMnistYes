// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';

/// In-memory [PairingSecretStore] used in place of flutter_secure_storage.
class InMemoryStore implements PairingSecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(final String key) async => values[key];

  @override
  Future<void> write(final String key, final String value) async =>
      values[key] = value;

  @override
  Future<void> delete(final String key) async => values.remove(key);
}

/// A duplex channel whose peer behavior is scripted by [onSend].
class FakeChannel implements PairingChannel {
  FakeChannel(this.onSend);

  /// Invoked for every outgoing message; a non-null return is delivered back
  /// as the peer's response.
  final Future<Uint8List?> Function(Uint8List message) onSend;

  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  bool closed = false;

  /// Link RSSI reported by [readRssi].
  int? rssi = -50;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Future<int?> readRssi() async => rssi;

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

class FakeCentralTransport implements CentralPairingTransport {
  FakeCentralTransport(this.candidates, {this.discoveryRssi = const {}});

  /// Candidate device ids mapped to the channel returned on connect.
  final Map<String, FakeChannel> candidates;

  /// Optional advertisement RSSI per candidate id.
  final Map<String, int> discoveryRssi;
  bool stopScanCalled = false;
  final List<String> connectedTo = [];

  @override
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  }) => Stream.fromIterable(
    candidates.keys.map(
      (final id) =>
          DiscoveredPairingDevice(remoteId: id, rssi: discoveryRssi[id]),
    ),
  );

  @override
  Future<void> stopScan() async => stopScanCalled = true;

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

class FakePeripheralTransport implements PeripheralPairingTransport {
  bool advertising = false;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> eventController =
      StreamController<PeripheralEvent>.broadcast();

  /// Invoked for every notification the controller sends to the central; a
  /// non-null return is delivered back as the central's next write.
  Future<Uint8List?> Function(Uint8List message)? onSend;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Stream<PeripheralEvent> get events => eventController.stream;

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
    await eventController.close();
  }
}

/// Scripts a real advertiser protocol as the remote peer of a fake channel.
FakeChannel channelToAdvertiser(final PairingProtocolService advertiser) =>
    FakeChannel((final message) async {
      final result = await advertiser.onMessageReceived(message);
      return result.reply;
    });

/// A central transport whose connect() throws for one candidate id.
class _ConnectFailsOnceFakeCentral extends FakeCentralTransport {
  _ConnectFailsOnceFakeCentral(super.candidates, {required this.failFor});

  final String failFor;

  @override
  Future<PairingChannel> connect(
    final DiscoveredPairingDevice candidate,
  ) async {
    if (candidate.remoteId == failFor) {
      connectedTo.add(candidate.remoteId);
      throw StateError('simulated connect failure');
    }
    return super.connect(candidate);
  }
}

void main() {
  late InMemoryStore store;
  late FakePeripheralTransport peripheral;

  PairingSessionController makeController(
    final CentralPairingTransport central,
  ) => PairingSessionController(
    centralTransport: central,
    peripheralTransport: peripheral,
    store: store,
  );

  setUp(() {
    store = InMemoryStore();
    peripheral = FakePeripheralTransport();
  });

  /// A real advertiser protocol plus the QR payload it generated.
  Future<(PairingProtocolService, String)> makeAdvertiser() async {
    final advertiser = PairingProtocolService.advertiser();
    final qr = await advertiser.createQrPayload();
    return (advertiser, qr);
  }

  group('scanner pairing', () {
    test(
      'pairs via the second candidate when the first rejects the MAC',
      () async {
        // Candidate A advertises a *different* QR (foreign Safeword device).
        final (foreignAdvertiser, _) = await makeAdvertiser();
        final (rightAdvertiser, qr) = await makeAdvertiser();
        final wrongChannel = channelToAdvertiser(foreignAdvertiser);
        final rightChannel = channelToAdvertiser(rightAdvertiser);
        final central = FakeCentralTransport({
          'device-wrong': wrongChannel,
          'device-right': rightChannel,
        });
        final controller = makeController(central);

        final ok = await controller.pairWithQr(qr);

        expect(ok, isTrue);
        expect(controller.status, PairingSessionStatus.paired);
        expect(controller.pairedDeviceId, 'device-right');
        expect(central.connectedTo, ['device-wrong', 'device-right']);
        expect(wrongChannel.closed, isTrue);
        expect(rightChannel.closed, isFalse);
        expect(central.stopScanCalled, isTrue);
        expect(rightAdvertiser.state, PairingProtocolState.paired);
      },
    );

    test(
      'times out on an unresponsive candidate and fails when none remain',
      () async {
        final silent = FakeChannel((_) async => null);
        final central = FakeCentralTransport({'device-silent': silent});
        final controller = makeController(central);
        final (_, qr) = await makeAdvertiser();

        final ok = await controller.pairWithQr(
          qr,
          perCandidateTimeout: const Duration(milliseconds: 100),
        );

        expect(ok, isFalse);
        expect(controller.status, PairingSessionStatus.failed);
        expect(silent.closed, isTrue);
        // A candidate WAS seen: report the verification layer, not the
        // radio layer, so the user fixes the right thing.
        expect(controller.failureCode, 'partner_not_verified');
      },
    );

    test('an empty scan reports no_device_found', () async {
      final central = FakeCentralTransport({});
      final controller = makeController(central);
      final (_, qr) = await makeAdvertiser();

      final ok = await controller.pairWithQr(qr);

      expect(ok, isFalse);
      expect(controller.status, PairingSessionStatus.failed);
      expect(controller.failureCode, 'no_device_found');
    });

    test('persists the session to the store on success', () async {
      final (advertiser, qr) = await makeAdvertiser();
      final central = FakeCentralTransport({
        'device-1': channelToAdvertiser(advertiser),
      });
      final controller = makeController(central);

      await controller.pairWithQr(qr);

      expect(
        store.values[PairingSessionController.storageKeyDeviceId],
        'device-1',
      );
      final storedKey =
          store.values[PairingSessionController.storageKeySessionKey];
      expect(storedKey, isNotNull);
      expect(base64Decode(storedKey!), advertiser.sessionKey);
      expect(
        store.values[PairingSessionController.storageKeyPartnerPublicKey],
        isNotEmpty,
      );
    });

    test('fails fast on a stale QR without scanning', () async {
      final central = FakeCentralTransport({});
      final controller = makeController(central);
      final staleQr = jsonEncode({
        'v': 1,
        't': base64UrlEncode(List.filled(16, 1)),
        'pk': base64Encode(List.filled(32, 2)),
        'ts': DateTime.now()
            .subtract(const Duration(minutes: 10))
            .millisecondsSinceEpoch,
      });

      final ok = await controller.pairWithQr(staleQr);

      expect(ok, isFalse);
      expect(controller.status, PairingSessionStatus.failed);
      expect(controller.failureCode, 'stale');
      expect(central.connectedTo, isEmpty);
    });

    test('paired scanner can exchange application data', () async {
      final (advertiser, qr) = await makeAdvertiser();
      final advertiserReceived = <String>[];
      final channel = FakeChannel((final message) async {
        final result = await advertiser.onMessageReceived(message);
        if (result.dataMessage != null) {
          advertiserReceived.add(result.dataMessage!);
        }
        return result.reply;
      });
      final central = FakeCentralTransport({'device-1': channel});
      final controller = makeController(central);
      await controller.pairWithQr(qr);

      // Outgoing: the advertiser peer decrypts what the controller sends.
      await controller.sendData('ping from scanner');
      expect(advertiserReceived, ['ping from scanner']);

      // Incoming: data sealed by the advertiser arrives decrypted.
      final incoming = controller.incomingData.first;
      channel.incoming.add(await advertiser.sealData('pong from advertiser'));
      expect(await incoming, 'pong from advertiser');
    });
  });

  group('advertiser pairing', () {
    test('completes the handshake and receives data', () async {
      final central = FakeCentralTransport({});
      final controller = makeController(central);

      final qr = await controller.startAdvertising();
      expect(peripheral.advertising, isTrue);
      expect(controller.status, PairingSessionStatus.advertising);

      // A real scanner protocol plays the remote central.
      final scanner = PairingProtocolService.scanner();
      await scanner.handleQrPayload(qr);
      peripheral.onSend = (final message) async {
        final result = await scanner.onMessageReceived(message);
        return result.reply;
      };

      final pairedStatus = controller.statusStream.firstWhere(
        (final s) => s == PairingSessionStatus.paired,
      );
      peripheral.incoming.add(await scanner.createPairRequest());
      await pairedStatus;

      expect(scanner.state, PairingProtocolState.paired);
      expect(peripheral.advertising, isFalse);
      expect(
        store.values[PairingSessionController.storageKeySessionKey],
        isNotNull,
      );

      final incoming = controller.incomingData.first;
      peripheral.incoming.add(await scanner.sealData('hello advertiser'));
      expect(await incoming, 'hello advertiser');
    });
  });

  group('persistence and reconnect', () {
    test('reconnects to the stored device and restores the session', () async {
      // Simulate a previous pairing persisted to the store.
      final (advertiser, qr) = await makeAdvertiser();
      final firstCentral = FakeCentralTransport({
        'device-1': channelToAdvertiser(advertiser),
      });
      await makeController(firstCentral).pairWithQr(qr);

      // New controller instance (fresh app launch), same store.
      final peerProtocol = PairingProtocolService.scanner()
        ..restoreSession(advertiser.sessionKey!);
      final reconnectChannel = FakeChannel((_) async => null);
      final central = FakeCentralTransport({
        'device-other': FakeChannel((_) async => null),
        'device-1': reconnectChannel,
      });
      final controller = makeController(central);

      final ok = await controller.reconnectToPairedDevice();

      expect(ok, isTrue);
      expect(controller.status, PairingSessionStatus.paired);
      expect(central.connectedTo, ['device-1']);

      // Data channel works with the restored session key.
      final incoming = controller.incomingData.first;
      reconnectChannel.incoming.add(await peerProtocol.sealData('still here'));
      expect(await incoming, 'still here');
    });

    test('reconnect returns false when nothing is persisted', () async {
      final controller = makeController(FakeCentralTransport({}));
      expect(await controller.reconnectToPairedDevice(), isFalse);
    });

    test(
      'advertiser-side resume re-advertises and accepts the partner again',
      () async {
        // An advertiser-side pairing persists only the session key — the
        // advertiser never learns the central's id.
        final sessionKey = List<int>.generate(32, (final i) => i);
        store.values[PairingSessionController.storageKeySessionKey] =
            base64Encode(sessionKey);

        final controller = makeController(FakeCentralTransport({}));
        expect(await controller.resumePairedSession(), isTrue);
        // Discoverable again, so the partner's reconnect scan can find us.
        expect(peripheral.advertising, isTrue);

        // The partner reconnects with the same restored session key.
        final partner = PairingProtocolService.scanner()
          ..restoreSession(sessionKey);
        final incoming = controller.incomingData.first;
        final pairedStatus = controller.statusStream.firstWhere(
          (final s) => s == PairingSessionStatus.paired,
        );
        peripheral.incoming.add(await partner.sealData('back again'));
        expect(await incoming, 'back again');
        await pairedStatus;
        expect(controller.status, PairingSessionStatus.paired);
      },
    );

    test('scanner-side resume reconnects to the stored device', () async {
      final (advertiser, qr) = await makeAdvertiser();
      final firstCentral = FakeCentralTransport({
        'device-1': channelToAdvertiser(advertiser),
      });
      await makeController(firstCentral).pairWithQr(qr);

      final central = FakeCentralTransport({
        'device-1': FakeChannel((_) async => null),
      });
      final controller = makeController(central);

      expect(await controller.resumePairedSession(), isTrue);
      expect(controller.status, PairingSessionStatus.paired);
      expect(central.connectedTo, ['device-1']);
    });

    test('resume returns false when nothing is persisted', () async {
      final controller = makeController(FakeCentralTransport({}));
      expect(await controller.resumePairedSession(), isFalse);
      expect(peripheral.advertising, isFalse);
    });

    test(
      'resumed advertiser becomes paired when the partner subscribes',
      () async {
        final sessionKey = List<int>.generate(32, (final i) => i);
        store.values[PairingSessionController.storageKeySessionKey] =
            base64Encode(sessionKey);

        final controller = makeController(FakeCentralTransport({}));
        await controller.resumePairedSession();
        expect(controller.status, isNot(PairingSessionStatus.paired));

        // The partner's reconnect subscribes to notifications; the channel
        // is live from that moment, so sending must be possible without
        // waiting for an incoming message first.
        final pairedStatus = controller.statusStream.firstWhere(
          (final s) => s == PairingSessionStatus.paired,
        );
        peripheral.eventController.add(PeripheralEvent.centralSubscribed);
        await pairedStatus;

        final partner = PairingProtocolService.scanner()
          ..restoreSession(sessionKey);
        final received = <String>[];
        peripheral.onSend = (final message) async {
          final result = await partner.onMessageReceived(message);
          if (result.dataMessage != null) {
            received.add(result.dataMessage!);
          }
          return result.reply;
        };
        await controller.sendData('first move from advertiser');
        expect(received, ['first move from advertiser']);
      },
    );

    test('captures discovery RSSI and reads live link RSSI', () async {
      final (advertiser, qr) = await makeAdvertiser();
      final channel = channelToAdvertiser(advertiser)..rssi = -58;
      final central = FakeCentralTransport(
        {'device-1': channel},
        discoveryRssi: {'device-1': -42},
      );
      final controller = makeController(central);

      expect(await controller.readPartnerRssi(), isNull);
      await controller.pairWithQr(qr);

      // Calibration seed from the QR ceremony, then live readings.
      expect(controller.lastDiscoveryRssi, -42);
      expect(await controller.readPartnerRssi(), -58);
    });

    test('ambientReconnect trusts the stored device id directly', () async {
      final (advertiser, qr) = await makeAdvertiser();
      await makeController(
        FakeCentralTransport({'device-1': channelToAdvertiser(advertiser)}),
      ).pairWithQr(qr);

      // The known device never answers pings; the id match must suffice.
      final silent = FakeChannel((_) async => null);
      final central = FakeCentralTransport({'device-1': silent});
      final controller = makeController(central);

      expect(
        await controller.ambientReconnect(
          verifyPing: 'ping',
          verifyTimeout: const Duration(milliseconds: 200),
        ),
        isTrue,
      );
      expect(controller.status, PairingSessionStatus.paired);
    });

    test(
      'ambientReconnect verifies an unknown candidate by session key',
      () async {
        // Advertiser-side phone: session key persisted, no device id.
        final sessionKey = List<int>.generate(32, (final i) => i + 1);
        store.values[PairingSessionController.storageKeySessionKey] =
            base64Encode(sessionKey);

        // An imposter that cannot decrypt our ping...
        final strangerProtocol = PairingProtocolService.advertiser()
          ..restoreSession(List<int>.generate(32, (final i) => 99 - i));
        final imposter = FakeChannel((final message) async {
          try {
            await strangerProtocol.onMessageReceived(message);
          } catch (_) {}
          return null;
        });
        // ...and the true partner, who decrypts and answers sealed.
        final partnerProtocol = PairingProtocolService.advertiser()
          ..restoreSession(sessionKey);
        final partner = FakeChannel((final message) async {
          final result = await partnerProtocol.onMessageReceived(message);
          if (result.dataMessage != null) {
            return partnerProtocol.sealData('pong');
          }
          return result.reply;
        });

        final central = FakeCentralTransport({
          'imposter': imposter,
          'partner': partner,
        });
        final controller = makeController(central);

        final ok = await controller.ambientReconnect(
          verifyPing: 'ping',
          verifyTimeout: const Duration(milliseconds: 200),
        );

        expect(ok, isTrue);
        expect(central.connectedTo, ['imposter', 'partner']);
        expect(imposter.closed, isTrue);
        expect(controller.status, PairingSessionStatus.paired);
        // The verified id is cached for faster future scans.
        expect(
          store.values[PairingSessionController.storageKeyDeviceId],
          'partner',
        );
      },
    );

    test(
      'ambientReconnect survives a candidate that fails to connect',
      () async {
        final sessionKey = List<int>.generate(32, (final i) => i + 1);
        store.values[PairingSessionController.storageKeySessionKey] =
            base64Encode(sessionKey);

        final partnerProtocol = PairingProtocolService.advertiser()
          ..restoreSession(sessionKey);
        final partner = FakeChannel((final message) async {
          final result = await partnerProtocol.onMessageReceived(message);
          if (result.dataMessage != null) {
            return partnerProtocol.sealData('pong');
          }
          return result.reply;
        });

        final central = _ConnectFailsOnceFakeCentral({
          'flaky': FakeChannel((_) async => null),
          'partner': partner,
        }, failFor: 'flaky');
        final controller = makeController(central);

        expect(
          await controller.ambientReconnect(
            verifyPing: 'ping',
            verifyTimeout: const Duration(milliseconds: 200),
          ),
          isTrue,
        );
        expect(controller.pairedDeviceId, 'partner');
      },
    );

    test('a peer answering garbage is not verified', () async {
      final sessionKey = List<int>.generate(32, (final i) => i + 1);
      store.values[PairingSessionController.storageKeySessionKey] =
          base64Encode(sessionKey);

      // Replies with random bytes that cannot decrypt under our key.
      final babbler = FakeChannel(
        (_) async => Uint8List.fromList(List<int>.generate(64, (final i) => i)),
      );
      final controller = makeController(
        FakeCentralTransport({'babbler': babbler}),
      );

      expect(
        await controller.ambientReconnect(
          verifyPing: 'ping',
          verifyTimeout: const Duration(milliseconds: 200),
        ),
        isFalse,
      );
      expect(babbler.closed, isTrue);
    });

    test('discovery without an RSSI reading is tolerated', () async {
      final (advertiser, qr) = await makeAdvertiser();
      final central = FakeCentralTransport({
        'device-1': channelToAdvertiser(advertiser),
      }); // no discoveryRssi map
      final controller = makeController(central);

      await controller.pairWithQr(qr);

      expect(controller.status, PairingSessionStatus.paired);
      expect(controller.lastDiscoveryRssi, isNull);
    });

    test('ambientReconnect fails when no candidate holds the key', () async {
      final sessionKey = List<int>.generate(32, (final i) => i + 1);
      store.values[PairingSessionController.storageKeySessionKey] =
          base64Encode(sessionKey);

      final central = FakeCentralTransport({
        'imposter': FakeChannel((_) async => null),
      });
      final controller = makeController(central);

      expect(
        await controller.ambientReconnect(
          verifyPing: 'ping',
          verifyTimeout: const Duration(milliseconds: 200),
        ),
        isFalse,
      );
      expect(controller.status, PairingSessionStatus.failed);
      expect(controller.failureCode, 'device_not_found');
    });

    test('forgetPairedDevice clears current and legacy storage keys', () async {
      store.values[PairingSessionController.storageKeyDeviceId] = 'x';
      store.values[PairingSessionController.storageKeySessionKey] = 'y';
      store.values[PairingSessionController.storageKeyPartnerPublicKey] = 'z';
      store.values['safeword_paired_device_id'] = 'legacy';
      store.values['safeword_paired_token'] = 'legacy';
      store.values['safeword_partner_public_key'] = 'legacy';
      final controller = makeController(FakeCentralTransport({}));

      await controller.forgetPairedDevice();

      expect(store.values, isEmpty);
      expect(controller.status, PairingSessionStatus.idle);
      expect(controller.pairedDeviceId, isNull);
    });
  });

  group('bump pairing (APP-308)', () {
    final bumpAt = DateTime(2026, 7, 1, 21, 30);

    /// Wraps an advertiser-scripted channel so the first thing the scanner
    /// hears after connecting is the advertiser's bump_hello.
    FakeChannel bumpChannelToAdvertiser(
      final PairingProtocolService advertiser,
      final String qr, {
      required final DateTime advertiserBumpAt,
    }) {
      final channel = channelToAdvertiser(advertiser);
      // Delivered after the controller subscribes to channel.messages.
      Future<void>.delayed(Duration.zero, () {
        if (!channel.closed) {
          channel.incoming.add(
            Uint8List.fromList(
              utf8.encode(
                PartnerMessageCodec.encode(
                  type: PartnerMessageType.bumpHello,
                  payload: {
                    'qr': qr,
                    'bumpAt': advertiserBumpAt.toIso8601String(),
                  },
                  timestamp: advertiserBumpAt,
                  seq: 0,
                ),
              ),
            ),
          );
        }
      });
      return channel;
    }

    test('advertiser sends bump_hello once a central subscribes', () async {
      final controller = makeController(FakeCentralTransport({}));
      final sent = <String>[];
      peripheral.onSend = (final message) async {
        sent.add(utf8.decode(message));
        return null;
      };

      final qr = await controller.startBumpAdvertising(bumpAt: bumpAt);
      peripheral.eventController.add(PeripheralEvent.centralSubscribed);
      await Future<void>.delayed(Duration.zero);

      final hellos = sent
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .where((final m) => m.type == PartnerMessageType.bumpHello)
          .toList();
      expect(hellos, hasLength(1));
      expect(hellos.single.payload['qr'], qr);
      expect(hellos.single.payload['bumpAt'], bumpAt.toIso8601String());
    });

    test('the QR flow never volunteers a bump_hello', () async {
      final controller = makeController(FakeCentralTransport({}));
      final sent = <String>[];
      peripheral.onSend = (final message) async {
        sent.add(utf8.decode(message));
        return null;
      };

      await controller.startAdvertising();
      peripheral.eventController.add(PeripheralEvent.centralSubscribed);
      await Future<void>.delayed(Duration.zero);

      expect(sent, isEmpty);
    });

    test('bumpPair pairs off the in-band hello and both sides agree on '
        'the SAS code', () async {
      final advertiser = PairingProtocolService.advertiser();
      final qr = await advertiser.createQrPayload();
      final channel = bumpChannelToAdvertiser(
        advertiser,
        qr,
        advertiserBumpAt: bumpAt.add(const Duration(seconds: 1)),
      );
      final controller = makeController(
        FakeCentralTransport({'device-bump': channel}),
      );

      final ok = await controller.bumpPair(bumpAt: bumpAt);

      expect(ok, isTrue);
      expect(controller.status, PairingSessionStatus.paired);
      expect(controller.pairedDeviceId, 'device-bump');

      // Both phones derive the same 6-digit confirmation code.
      final storedKey = await store.read(
        PairingSessionController.storageKeySessionKey,
      );
      final scannerSas = await PairingProtocolService.deriveSasCode(
        base64Decode(storedKey!),
      );
      final advertiserSas = await PairingProtocolService.deriveSasCode(
        advertiser.sessionKey!,
      );
      expect(scannerSas, advertiserSas);
    });

    test('a bump too far apart in time is rejected, not paired', () async {
      final advertiser = PairingProtocolService.advertiser();
      final qr = await advertiser.createQrPayload();
      final channel = bumpChannelToAdvertiser(
        advertiser,
        qr,
        advertiserBumpAt: bumpAt.add(const Duration(seconds: 10)),
      );
      final controller = makeController(
        FakeCentralTransport({'device-stranger': channel}),
      );

      final ok = await controller.bumpPair(bumpAt: bumpAt);

      expect(ok, isFalse);
      expect(controller.status, PairingSessionStatus.failed);
      expect(controller.failureCode, 'bump_mismatch');
    });

    test('a candidate that never says hello times out politely', () async {
      final silent = FakeChannel((final message) async => null);
      final controller = makeController(
        FakeCentralTransport({'device-mute': silent}),
      );

      final ok = await controller.bumpPair(
        bumpAt: bumpAt,
        helloTimeout: const Duration(milliseconds: 50),
      );

      expect(ok, isFalse);
      expect(controller.status, PairingSessionStatus.failed);
    });
  });
}
