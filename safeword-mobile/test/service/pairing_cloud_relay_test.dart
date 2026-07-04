// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_cloud_relay.dart';
import 'package:safeword/service/pairing_session_controller.dart';

import '../helpers/pairing_test_fakes.dart';

/// In-memory [RelayStore] mirroring the Firestore document shape.
class InMemoryRelayStore implements RelayStore {
  final Map<String, Map<String, String>> docs = {};
  final Map<String, StreamController<Map<String, String>>> _watchers = {};

  void _emit(final String pairingId) {
    _watchers[pairingId]?.add(Map.of(docs[pairingId] ?? const {}));
  }

  @override
  Future<void> put({
    required final String pairingId,
    required final String side,
    required final String blob,
  }) async {
    docs.putIfAbsent(pairingId, () => {})[side] = blob;
    _emit(pairingId);
  }

  @override
  Stream<Map<String, String>> watch(final String pairingId) {
    // Stored in _watchers and closed in dispose() (called from tearDown);
    // the analyzer can't see across that map, hence the ignore.
    // ignore: close_sinks
    final controller = _watchers.putIfAbsent(
      pairingId,
      StreamController<Map<String, String>>.broadcast,
    );
    return controller.stream;
  }

  @override
  Future<void> clearSide({
    required final String pairingId,
    required final String side,
  }) async {
    docs[pairingId]?.remove(side);
    _emit(pairingId);
  }

  @override
  Future<void> deletePairing(final String pairingId) async {
    docs.remove(pairingId);
    _emit(pairingId);
  }

  /// Closes every watch controller the test opened.
  Future<void> dispose() async {
    for (final controller in _watchers.values) {
      await controller.close();
    }
  }
}

void main() {
  final sessionKey = List<int>.generate(32, (final i) => i + 1);
  final now = DateTime(2026, 6, 10, 21);

  group('PairingCloudRelay derivations', () {
    test('pairing id is deterministic and key-dependent', () async {
      final id1 = await PairingCloudRelay.derivePairingId(sessionKey);
      final id2 = await PairingCloudRelay.derivePairingId(sessionKey);
      final other = await PairingCloudRelay.derivePairingId(
        List<int>.generate(32, (final i) => 99 - i),
      );
      expect(id1, id2);
      expect(id1, isNot(other));
      // URL/document-id safe.
      expect(id1, isNot(contains('/')));
      expect(id1, isNot(contains('=')));
    });

    test('cloud key differs from the session key and the pairing id', () async {
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      expect(cloudKey, hasLength(32));
      expect(cloudKey, isNot(sessionKey));
    });

    test('status blobs round-trip and reject a wrong key', () async {
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final blob = await PairingCloudRelay.sealStatus(
        cloudKey: cloudKey,
        status: ProceptivityStatus.darkGreen,
        at: now,
      );

      final opened = await PairingCloudRelay.openStatus(
        cloudKey: cloudKey,
        blob: blob,
      );
      expect(opened?.status, ProceptivityStatus.darkGreen);
      expect(opened?.at, now);

      final wrongKey = await PairingCloudRelay.deriveCloudKey(
        List<int>.generate(32, (final i) => 50 + i),
      );
      expect(
        await PairingCloudRelay.openStatus(cloudKey: wrongKey, blob: blob),
        isNull,
      );
      expect(
        await PairingCloudRelay.openStatus(
          cloudKey: cloudKey,
          blob: 'not base64!!!',
        ),
        isNull,
      );
    });
  });

  group('PairingCloudRelay service', () {
    late InMemoryRelayStore store;
    late InMemoryPairingStore secrets;
    late List<(ProceptivityStatus, DateTime)> partnerUpdates;
    late PairingCloudRelay relay;

    setUp(() {
      store = InMemoryRelayStore();
      secrets = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: base64Encode(sessionKey),
        PairingSessionController.storageKeyDeviceId: 'device-1', // scanner
      });
      partnerUpdates = [];
      relay = PairingCloudRelay(
        store: store,
        secrets: secrets,
        onPartnerStatus: (final status, final at) async =>
            partnerUpdates.add((status, at)),
        clock: () => now,
      );
    });

    tearDown(() async {
      await relay.stop();
      await store.dispose();
    });

    test('publish is a no-op until opted in', () async {
      await relay.publish(ProceptivityStatus.darkGreen);
      expect(store.docs, isEmpty);
    });

    test('publish writes a sealed blob under my side', () async {
      await relay.setEnabled(enabled: true);
      await relay.publish(ProceptivityStatus.lightGreen);

      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
      final blob = store.docs[pairingId]?['scanner'];
      expect(blob, isNotNull);
      // Opaque on the server, decryptable with the derived key.
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final opened = await PairingCloudRelay.openStatus(
        cloudKey: cloudKey,
        blob: blob!,
      );
      expect(opened?.status, ProceptivityStatus.lightGreen);
    });

    test('watch decrypts partner updates and drops stale ones', () async {
      await relay.setEnabled(enabled: true);
      await relay.start();

      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);

      // Partner (the advertiser side) publishes dark green.
      await store.put(
        pairingId: pairingId,
        side: 'advertiser',
        blob: await PairingCloudRelay.sealStatus(
          cloudKey: cloudKey,
          status: ProceptivityStatus.darkGreen,
          at: now,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(partnerUpdates, hasLength(1));
      expect(partnerUpdates.single.$1, ProceptivityStatus.darkGreen);

      // An older blob (replay / out-of-order) is ignored.
      await store.put(
        pairingId: pairingId,
        side: 'advertiser',
        blob: await PairingCloudRelay.sealStatus(
          cloudKey: cloudKey,
          status: ProceptivityStatus.red,
          at: now.subtract(const Duration(minutes: 5)),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(partnerUpdates, hasLength(1));

      // My own side's updates do not echo back.
      await store.put(
        pairingId: pairingId,
        side: 'scanner',
        blob: await PairingCloudRelay.sealStatus(
          cloudKey: cloudKey,
          status: ProceptivityStatus.yellow,
          at: now.add(const Duration(minutes: 1)),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(partnerUpdates, hasLength(1));
    });

    test(
      'an advertiser-side phone publishes under the advertiser label',
      () async {
        // No stored device id: this side was the pairing-time advertiser.
        final advertiserSecrets = InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        });
        final advertiserRelay = PairingCloudRelay(
          store: store,
          secrets: advertiserSecrets,
          onPartnerStatus: (_, _) async {},
          clock: () => now,
        );
        await advertiserRelay.setEnabled(enabled: true);
        await advertiserRelay.publish(ProceptivityStatus.darkGreen);

        final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
        expect(store.docs[pairingId]?.keys, ['advertiser']);
      },
    );

    test('a truncated blob is rejected, not crashed on', () async {
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final blob = await PairingCloudRelay.sealStatus(
        cloudKey: cloudKey,
        status: ProceptivityStatus.darkGreen,
        at: now,
      );
      final truncated = blob.substring(0, 8);
      expect(
        await PairingCloudRelay.openStatus(cloudKey: cloudKey, blob: truncated),
        isNull,
      );
    });

    test('republishing overwrites rather than accumulating blobs', () async {
      await relay.setEnabled(enabled: true);
      await relay.publish(ProceptivityStatus.lightGreen);
      await relay.publish(ProceptivityStatus.darkGreen);

      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
      final doc = store.docs[pairingId]!;
      expect(doc.keys, ['scanner']);
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final opened = await PairingCloudRelay.openStatus(
        cloudKey: cloudKey,
        blob: doc['scanner']!,
      );
      expect(opened?.status, ProceptivityStatus.darkGreen);
    });

    test('push topic follows the relay lifecycle', () async {
      final subscribed = <String>[];
      final unsubscribed = <String>[];
      final pushRelay = PairingCloudRelay(
        store: store,
        secrets: secrets,
        onPartnerStatus: (_, _) async {},
        subscribeTopic: (final t) async => subscribed.add(t),
        unsubscribeTopic: (final t) async => unsubscribed.add(t),
        clock: () => now,
      );
      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);

      await pushRelay.setEnabled(enabled: true);
      await pushRelay.start();
      expect(subscribed, [PairingCloudRelay.topicFor(pairingId)]);

      await pushRelay.setEnabled(enabled: false);
      expect(unsubscribed, [PairingCloudRelay.topicFor(pairingId)]);
    });

    test('disabling clears my side; forget deletes the document', () async {
      await relay.setEnabled(enabled: true);
      await relay.publish(ProceptivityStatus.darkGreen);
      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
      expect(store.docs[pairingId], isNotEmpty);

      await relay.setEnabled(enabled: false);
      expect(store.docs[pairingId]?['scanner'], isNull);

      await relay.setEnabled(enabled: true);
      await relay.publish(ProceptivityStatus.darkGreen);
      await relay.deletePairingData();
      expect(store.docs[pairingId], isNull);
    });
  });

  group('unpair tombstones (APP-308 cheating-aware unpair)', () {
    late InMemoryRelayStore store;
    late InMemoryPairingStore secrets;
    late List<DateTime> unpairNotices;
    late PairingCloudRelay relay;

    setUp(() {
      store = InMemoryRelayStore();
      secrets = InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: base64Encode(sessionKey),
        PairingSessionController.storageKeyDeviceId: 'device-1', // scanner
      });
      unpairNotices = [];
      relay = PairingCloudRelay(
        store: store,
        secrets: secrets,
        onPartnerStatus: (final status, final at) async {},
        onPartnerUnpaired: (final at) async => unpairNotices.add(at),
        clock: () => now,
      );
    });

    tearDown(() async {
      await relay.stop();
      await store.dispose();
    });

    test('tombstones round-trip and are never mistaken for statuses', () async {
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final tombstone = await PairingCloudRelay.sealTombstone(
        cloudKey: cloudKey,
        at: now,
      );

      expect(
        await PairingCloudRelay.openTombstone(
          cloudKey: cloudKey,
          blob: tombstone,
        ),
        now,
      );
      // A tombstone must never decode as a proceptivity status…
      expect(
        await PairingCloudRelay.openStatus(cloudKey: cloudKey, blob: tombstone),
        isNull,
      );
      // …and a status must never decode as a tombstone.
      final status = await PairingCloudRelay.sealStatus(
        cloudKey: cloudKey,
        status: ProceptivityStatus.darkGreen,
        at: now,
      );
      expect(
        await PairingCloudRelay.openTombstone(cloudKey: cloudKey, blob: status),
        isNull,
      );
    });

    test(
      'announceUnpair leaves a sealed goodbye instead of deleting',
      () async {
        // The unpairer writes a tombstone even without cloud opt-in — the
        // former partner deserves to hear it if they ARE watching.
        await relay.announceUnpair();

        final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
        final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
        final blob = store.docs[pairingId]?['scanner'];
        expect(blob, isNotNull);
        expect(
          await PairingCloudRelay.openTombstone(
            cloudKey: cloudKey,
            blob: blob!,
          ),
          now,
        );
      },
    );

    test('a partner tombstone notifies, then deletes the document', () async {
      await relay.setEnabled(enabled: true);
      await relay.start();

      final pairingId = await PairingCloudRelay.derivePairingId(sessionKey);
      final cloudKey = await PairingCloudRelay.deriveCloudKey(sessionKey);
      final leftAt = now.subtract(const Duration(hours: 3));
      await store.put(
        pairingId: pairingId,
        side: 'advertiser', // the partner's side
        blob: await PairingCloudRelay.sealTombstone(
          cloudKey: cloudKey,
          at: leftAt,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // The former partner hears about it exactly once…
      expect(unpairNotices, [leftAt]);
      // …and acknowledges by removing the couple's document.
      expect(store.docs[pairingId], isNull);
    });
  });
}
