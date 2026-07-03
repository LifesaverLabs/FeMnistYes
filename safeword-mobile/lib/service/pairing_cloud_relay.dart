// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_crypto_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';

/// End-to-end-encrypted status relay so partners see each other's Green
/// status even when one or both apps are closed (PRD FR-2.3).
///
/// The server can never read anything: payloads are AES-256-GCM sealed
/// under a key HKDF-derived from the pairing session key, and the couple
/// is addressed by a pairing ID likewise derived from the session key —
/// the server learns only that some pairing updated an opaque blob and
/// when. Separate opt-in from BLE proximity, off by default. Forgetting
/// the device deletes the relay document; re-pairing rotates both the key
/// and the ID.
class PairingCloudRelay {
  PairingCloudRelay({
    required final RelayStore store,
    required final PairingSecretStore secrets,
    required final Future<void> Function(
      ProceptivityStatus status,
      DateTime reportedAt,
    )
    onPartnerStatus,
    final Future<void> Function(DateTime at)? onPartnerUnpaired,
    final Future<void> Function(String topic)? subscribeTopic,
    final Future<void> Function(String topic)? unsubscribeTopic,
    final DateTime Function()? clock,
  }) : _store = store,
       _secrets = secrets,
       _onPartnerStatus = onPartnerStatus,
       _onPartnerUnpaired = onPartnerUnpaired,
       _subscribeTopic = subscribeTopic,
       _unsubscribeTopic = unsubscribeTopic,
       _clock = clock ?? DateTime.now;

  /// App-wide instance, created during startup; null during onboarding
  /// and in widget tests.
  static PairingCloudRelay? appInstance;

  /// Secret-store key holding the cloud opt-in ('true'/'false').
  static const String optInStorageKey = 'safeword_cloud_relay_opt_in';

  static const String _pairingIdInfo = 'safeword/cloud-relay/pairing-id';
  static const String _cloudKeyInfo = 'safeword/cloud-relay/key';
  static const String _tombstoneType = 'unpaired';

  final RelayStore _store;
  final PairingSecretStore _secrets;
  final Future<void> Function(ProceptivityStatus, DateTime) _onPartnerStatus;

  /// Fired when the partner's side turns out to be an unpair tombstone
  /// (APP-308): they ended the pairing while we were unreachable.
  final Future<void> Function(DateTime at)? _onPartnerUnpaired;

  /// FCM topic plumbing (injected from main.dart; null in tests/onboarding).
  /// The topic name derives from the pairing ID, so the push fan-out is as
  /// unlinkable as the document itself.
  final Future<void> Function(String topic)? _subscribeTopic;
  final Future<void> Function(String topic)? _unsubscribeTopic;
  final DateTime Function() _clock;

  StreamSubscription<Map<String, String>>? _watchSub;
  DateTime? _newestPartnerTs;

  /// FCM topic for a pairing.
  static String topicFor(final String pairingId) => 'pairing_$pairingId';

  // ─── Pure derivations ───────────────────────────────────────────────────

  /// Server-side address for the couple: derived from the shared session
  /// key, so both phones compute the same ID and nobody else can.
  /// URL-safe for use as a document id.
  static Future<String> derivePairingId(final List<int> sessionKey) async {
    final bytes = await PairingCryptoService.hkdfSha256(
      ikm: sessionKey,
      salt: const [],
      info: utf8.encode(_pairingIdInfo),
      length: 32,
    );
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Relay encryption key, distinct from the BLE session key.
  static Future<List<int>> deriveCloudKey(final List<int> sessionKey) =>
      PairingCryptoService.hkdfSha256(
        ikm: sessionKey,
        salt: const [],
        info: utf8.encode(_cloudKeyInfo),
        length: 32,
      );

  /// Seals {status, ts} into an opaque base64 blob.
  static Future<String> sealStatus({
    required final List<int> cloudKey,
    required final ProceptivityStatus status,
    required final DateTime at,
  }) async {
    final sealed = await PairingCryptoService.aesGcmSeal(
      key: cloudKey,
      plaintext: utf8.encode(
        jsonEncode({'status': status.wire, 'ts': at.millisecondsSinceEpoch}),
      ),
    );
    return base64Encode(sealed);
  }

  /// Opens a sealed status blob; null when the blob is malformed, was
  /// sealed under a different key (e.g. a stale doc from before re-pair),
  /// or is not a status at all (e.g. an unpair tombstone).
  static Future<({ProceptivityStatus status, DateTime at})?> openStatus({
    required final List<int> cloudKey,
    required final String blob,
  }) async {
    final decoded = await _openBlob(cloudKey: cloudKey, blob: blob);
    if (decoded == null || decoded.map['type'] != null) {
      return null; // Typed blobs (tombstones) are never statuses.
    }
    return (
      status: ProceptivityStatus.fromWire(decoded.map['status'] as String?),
      at: decoded.at,
    );
  }

  /// Seals an unpair tombstone (APP-308): the sealed goodbye an unpairer
  /// leaves on their side of the document instead of deleting it, so the
  /// former partner hears the pairing ended even while unreachable.
  static Future<String> sealTombstone({
    required final List<int> cloudKey,
    required final DateTime at,
  }) async {
    final sealed = await PairingCryptoService.aesGcmSeal(
      key: cloudKey,
      plaintext: utf8.encode(
        jsonEncode({'type': _tombstoneType, 'ts': at.millisecondsSinceEpoch}),
      ),
    );
    return base64Encode(sealed);
  }

  /// Opens an unpair tombstone; null for statuses or malformed blobs.
  static Future<DateTime?> openTombstone({
    required final List<int> cloudKey,
    required final String blob,
  }) async {
    final decoded = await _openBlob(cloudKey: cloudKey, blob: blob);
    if (decoded == null || decoded.map['type'] != _tombstoneType) {
      return null;
    }
    return decoded.at;
  }

  /// Shared open-and-validate for sealed relay blobs.
  static Future<({Map<String, dynamic> map, DateTime at})?> _openBlob({
    required final List<int> cloudKey,
    required final String blob,
  }) async {
    try {
      final clear = await PairingCryptoService.aesGcmOpen(
        key: cloudKey,
        sealed: base64Decode(blob),
      );
      final decoded = jsonDecode(utf8.decode(clear));
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final ts = decoded['ts'];
      if (ts is! int) {
        return null;
      }
      return (map: decoded, at: DateTime.fromMillisecondsSinceEpoch(ts));
    } catch (e) {
      debugPrint('Cloud relay blob rejected: $e');
      return null;
    }
  }

  // ─── Opt-in ─────────────────────────────────────────────────────────────

  Future<bool> get enabled async =>
      await _secrets.read(optInStorageKey) == 'true';

  /// Toggles the relay; disabling clears this side's blob from the server
  /// and drops the push topic.
  Future<void> setEnabled({required final bool enabled}) async {
    await _secrets.write(optInStorageKey, enabled ? 'true' : 'false');
    if (!enabled) {
      await stop();
      final session = await _session();
      if (session != null) {
        await _store.clearSide(
          pairingId: session.pairingId,
          side: session.side,
        );
        await _setTopicSubscribed(session.pairingId, subscribed: false);
      }
    }
  }

  // ─── Publishing and watching ────────────────────────────────────────────

  /// Publishes my current status (no-op when disabled or unpaired).
  Future<void> publish(final ProceptivityStatus status) async {
    if (!await enabled) {
      return;
    }
    final session = await _session();
    if (session == null) {
      return;
    }
    final blob = await sealStatus(
      cloudKey: session.cloudKey,
      status: status,
      at: _clock(),
    );
    await _store.put(
      pairingId: session.pairingId,
      side: session.side,
      blob: blob,
    );
  }

  /// Starts watching the partner's side (no-op when disabled or unpaired).
  Future<void> start() async {
    if (_watchSub != null || !await enabled) {
      return;
    }
    final session = await _session();
    if (session == null) {
      return;
    }
    final partnerSide = session.side == 'scanner' ? 'advertiser' : 'scanner';
    await _setTopicSubscribed(session.pairingId, subscribed: true);
    _watchSub = _store.watch(session.pairingId).listen((final sides) async {
      final blob = sides[partnerSide];
      if (blob == null) {
        return;
      }
      // An unpair tombstone (APP-308): the partner ended the pairing
      // while we were unreachable. Hear it once, acknowledge by deleting
      // the couple's document, and stop watching.
      final unpairedAt = await openTombstone(
        cloudKey: session.cloudKey,
        blob: blob,
      );
      if (unpairedAt != null) {
        await stop();
        await _store.deletePairing(session.pairingId);
        await _setTopicSubscribed(session.pairingId, subscribed: false);
        await _onPartnerUnpaired?.call(unpairedAt);
        return;
      }
      final opened = await openStatus(cloudKey: session.cloudKey, blob: blob);
      if (opened == null) {
        return;
      }
      final newest = _newestPartnerTs;
      if (newest != null && !opened.at.isAfter(newest)) {
        return; // Stale or replayed.
      }
      _newestPartnerTs = opened.at;
      await _onPartnerStatus(opened.status, opened.at);
    });
  }

  Future<void> stop() async {
    await _watchSub?.cancel();
    _watchSub = null;
  }

  /// I am ending the pairing (APP-308): leave a sealed tombstone on my
  /// side instead of deleting the document, so the former partner hears
  /// the goodbye on their next watch/app open. Written regardless of my
  /// own cloud opt-in — if they ARE watching, they deserve to hear it.
  /// The receiver acknowledges by deleting the document; an
  /// unacknowledged tombstone lingers as opaque ciphertext.
  Future<void> announceUnpair() async {
    await stop();
    final session = await _session();
    if (session == null) {
      return;
    }
    await _store.put(
      pairingId: session.pairingId,
      side: session.side,
      blob: await sealTombstone(cloudKey: session.cloudKey, at: _clock()),
    );
    await _setTopicSubscribed(session.pairingId, subscribed: false);
  }

  /// Removes the couple's relay document entirely (forget-device flow).
  Future<void> deletePairingData() async {
    await stop();
    final session = await _session();
    if (session != null) {
      await _store.deletePairing(session.pairingId);
      await _setTopicSubscribed(session.pairingId, subscribed: false);
    }
  }

  Future<void> _setTopicSubscribed(
    final String pairingId, {
    required final bool subscribed,
  }) async {
    final action = subscribed ? _subscribeTopic : _unsubscribeTopic;
    if (action == null) {
      return;
    }
    try {
      await action(topicFor(pairingId));
    } catch (e) {
      // Push is a wake-up optimization; the relay still syncs on app open.
      debugPrint('Push topic ${subscribed ? '' : 'un'}subscribe failed: $e');
    }
  }

  Future<({String pairingId, List<int> cloudKey, String side})?>
  _session() async {
    final sessionKeyBase64 = await _secrets.read(
      PairingSessionController.storageKeySessionKey,
    );
    if (sessionKeyBase64 == null) {
      return null;
    }
    final sessionKey = base64Decode(sessionKeyBase64);
    final deviceId = await _secrets.read(
      PairingSessionController.storageKeyDeviceId,
    );
    return (
      pairingId: await derivePairingId(sessionKey),
      cloudKey: await deriveCloudKey(sessionKey),
      // Only the pairing-time scanner stored a device id; the side label
      // just has to be stable and distinct per phone.
      side: deviceId != null && deviceId.isNotEmpty ? 'scanner' : 'advertiser',
    );
  }
}

/// Minimal server interface: opaque blobs keyed by pairing id and side.
abstract class RelayStore {
  Future<void> put({
    required final String pairingId,
    required final String side,
    required final String blob,
  });

  /// Emits the side→blob map whenever the pairing document changes.
  Stream<Map<String, String>> watch(final String pairingId);

  Future<void> clearSide({
    required final String pairingId,
    required final String side,
  });

  Future<void> deletePairing(final String pairingId);
}

/// Firestore-backed [RelayStore]: one document per pairing under
/// `pairings/{pairingId}` with `{side}_blob` string fields and server
/// timestamps. Security rules must restrict access to authenticated users;
/// content is opaque ciphertext either way.
class FirestoreRelayStore implements RelayStore {
  FirestoreRelayStore({final FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(final String pairingId) =>
      _firestore.collection('pairings').doc(pairingId);

  @override
  Future<void> put({
    required final String pairingId,
    required final String side,
    required final String blob,
  }) => _doc(pairingId).set({
    '${side}_blob': blob,
    '${side}_updated_at': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  @override
  Stream<Map<String, String>> watch(final String pairingId) =>
      _doc(pairingId).snapshots().map((final snapshot) {
        final data = snapshot.data() ?? const <String, dynamic>{};
        return {
          for (final entry in data.entries)
            if (entry.key.endsWith('_blob') && entry.value is String)
              entry.key.substring(0, entry.key.length - '_blob'.length):
                  entry.value as String,
        };
      });

  @override
  Future<void> clearSide({
    required final String pairingId,
    required final String side,
  }) => _doc(pairingId).set({
    '${side}_blob': FieldValue.delete(),
    '${side}_updated_at': FieldValue.delete(),
  }, SetOptions(merge: true));

  @override
  Future<void> deletePairing(final String pairingId) =>
      _doc(pairingId).delete();
}
