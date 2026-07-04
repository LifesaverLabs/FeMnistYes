// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:meta/meta.dart';

import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';

/// One unit of couple sync: a typed JSON payload with a device-key
/// signature.
///
/// The envelope is what per-feature sync handlers (consent state, ground
/// rules, session events — landing later) produce and consume; this layer
/// only moves it. On the wire it travels AES-GCM-sealed with the pairing
/// session key, so the signature is defense in depth: it proves which
/// device authored the envelope even if a session key were ever shared
/// more widely than one pairing.
@immutable
class SyncEnvelope {
  const SyncEnvelope({
    required this.type,
    required this.payload,
    required this.signature,
  });

  /// Parses the JSON map produced by [toJson]; throws [FormatException]
  /// on missing or mistyped fields.
  factory SyncEnvelope.fromJson(final Map<String, Object?> json) {
    final type = json['type'];
    final payload = json['payload'];
    final signature = json['sig'];
    if (json['v'] != wireVersion ||
        type is! String ||
        payload is! Map<String, Object?> ||
        signature is! String) {
      throw const FormatException('Sync envelope fields missing or mistyped');
    }
    return SyncEnvelope(type: type, payload: payload, signature: signature);
  }

  /// Wire format version; bump on breaking changes.
  static const int wireVersion = 1;

  /// Feature-defined message type, e.g. `ground_rules_changed`.
  final String type;

  /// Feature-defined JSON payload.
  final Map<String, Object?> payload;

  /// Base64url Ed25519 signature over [signedBytes]; empty when unsigned.
  final String signature;

  /// Canonical bytes covered by [signature]: type + payload with sorted
  /// payload keys. Kept stable forever — verification depends on it.
  static Uint8List signedBytes(
    final String type,
    final Map<String, Object?> payload,
  ) {
    final sorted = Map<String, Object?>.fromEntries(
      payload.entries.toList()
        ..sort((final a, final b) => a.key.compareTo(b.key)),
    );
    return Uint8List.fromList(
      utf8.encode(jsonEncode({'type': type, 'payload': sorted})),
    );
  }

  Map<String, Object?> toJson() => {
    'v': wireVersion,
    'type': type,
    'payload': payload,
    'sig': signature,
  };

  Uint8List encode() => Uint8List.fromList(utf8.encode(jsonEncode(toJson())));
}

/// What [CoupleSyncService] needs from the connection layer: a duplex
/// byte-message pipe plus connectivity signal.
///
/// The BLE side adapts `PairingChannel` (central) or
/// `PeripheralPairingTransport` (advertiser) to this; tests use an
/// in-memory fake.
abstract class SyncTransport {
  /// Raw inbound bytes off the wire (a hostile peer can send anything, so the
  /// service always [SessionCipher.open]s + verifies before surfacing them).
  Stream<Uint8List> get inbound;

  /// Sends one [SealedMessage]; only valid while [isConnected]. Taking only a
  /// [SealedMessage] — which nothing but [SessionCipher.seal] can produce —
  /// makes it impossible to put plaintext on the pairing channel.
  Future<void> send(final SealedMessage message);

  /// Emits true on connect and false on disconnect.
  Stream<bool> get connectionStates;

  bool get isConnected;
}

/// A [SyncTransport] whose owner is responsible for tearing it down (the BLE
/// adapters, whose underlying channel must be closed). Lets a link manager
/// dispose the transport it opened.
abstract interface class DisposableSyncTransport implements SyncTransport {
  Future<void> dispose();
}

/// A transport that distinguishes its DIRECT (co-present, e.g. BLE) links from
/// RELAY (cross-distance, e.g. cloud) ones. This lets [CoupleSyncService] confine
/// *presence-only* frames — safewords, spoken only in a partner's direct presence
/// during intimacy — to the direct link, so they can NEVER cross a relay.
abstract interface class RelayAwareTransport implements SyncTransport {
  /// True while at least one DIRECT (co-present) sub-transport is connected.
  bool get isDirectConnected;

  /// Sends only over a connected DIRECT sub-transport — never a relay. A no-op
  /// when no direct link is connected.
  Future<void> sendDirectOnly(final SealedMessage message);
}

/// Moves [SyncEnvelope]s between the two paired phones over BLE.
///
/// Transport-complete skeleton: it (a) queues outbound envelopes while
/// the partner is out of range, (b) seals and flushes the queue whenever
/// the transport reports connected, and (c) exposes verified inbound
/// envelopes as a stream. Per-feature handlers subscribe to [inbound]
/// and call [enqueue]; none of them exist yet by design.
///
/// Every frame is AES-256-GCM sealed with the pairing session key
/// ([SessionCipher]); frames that fail to open, parse, or verify are
/// dropped (with a debug note), never surfaced.
class CoupleSyncService {
  CoupleSyncService({
    required final SyncTransport transport,
    required final SessionCipher cipher,
    final EcdhKeyService? keys,
    final String? partnerSigningKeyBase64,
    final Set<String> directOnlyTypes = const <String>{},
  }) : _transport = transport,
       _cipher = cipher,
       _keys = keys,
       _partnerSigningKeyBase64 = partnerSigningKeyBase64,
       _directOnlyTypes = directOnlyTypes {
    _inboundSub = transport.inbound.listen(_onInbound);
    _connectionSub = transport.connectionStates.listen((final connected) {
      if (connected) {
        unawaited(flush());
      }
    });
  }

  final SyncTransport _transport;
  final SessionCipher _cipher;

  /// Types that must NEVER be sent over a relay — safewords. They are momentary,
  /// co-present events; there is no reason to push one cross-distance via the
  /// cloud/FCM, so on the outbound side they go only over a direct link (BLE).
  /// This does NOT gate reaction: a phone recognizes and reacts to a safeword
  /// on-device (SessionCubit) whenever a session is active, and honors any
  /// inbound synced safeword — independent of live BLE presence.
  final Set<String> _directOnlyTypes;

  /// Whether a co-present (direct) link is connected right now. With a plain
  /// (non-relay) transport — BLE-only builds, tests — the sole transport IS the
  /// direct link, so its connection state answers this.
  bool get _directConnected {
    final SyncTransport t = _transport;
    return t is RelayAwareTransport ? t.isDirectConnected : t.isConnected;
  }

  /// Sends a sealed frame over a DIRECT link only, never a relay.
  Future<void> _sendDirect(final SealedMessage message) {
    final SyncTransport t = _transport;
    return t is RelayAwareTransport
        ? t.sendDirectOnly(message)
        : t.send(message);
  }

  /// Signs outbound envelopes when provided; unsigned otherwise.
  final EcdhKeyService? _keys;

  /// When set, inbound envelopes must verify against this partner key or
  /// they are dropped.
  final String? _partnerSigningKeyBase64;

  final Queue<SyncEnvelope> _outbound = Queue<SyncEnvelope>();
  final StreamController<SyncEnvelope> _inbound =
      StreamController<SyncEnvelope>.broadcast();

  StreamSubscription<Uint8List>? _inboundSub;
  StreamSubscription<bool>? _connectionSub;
  bool _flushing = false;

  /// Verified envelopes from the partner.
  Stream<SyncEnvelope> get inbound => _inbound.stream;

  /// Envelopes waiting for the partner to come into range.
  int get pendingCount => _outbound.length;

  /// Builds, signs, and queues an envelope; delivers immediately when the
  /// transport is connected.
  Future<void> enqueue(
    final String type,
    final Map<String, Object?> payload,
  ) async {
    final keys = _keys;
    var signature = '';
    if (keys != null) {
      await keys.initialize();
      signature = base64UrlEncode(
        await keys.sign(SyncEnvelope.signedBytes(type, payload)),
      );
    }
    _outbound.add(
      SyncEnvelope(type: type, payload: payload, signature: signature),
    );
    if (_transport.isConnected) {
      await flush();
    }
  }

  /// Seals and sends every queued envelope while the transport stays
  /// connected. Send failures leave the envelope queued for the next
  /// connection.
  ///
  /// Routing: a *direct-only* envelope (a safeword) is sent ONLY over a direct
  /// (co-present, BLE) link and is otherwise held in the queue — it is never put
  /// on a relay. Every other envelope goes to the first connected link (direct
  /// when near, relay when apart).
  Future<void> flush() async {
    if (_flushing) {
      return; // A concurrent flush is already draining the queue.
    }
    _flushing = true;
    final Queue<SyncEnvelope> held = Queue<SyncEnvelope>();
    try {
      while (_outbound.isNotEmpty) {
        final SyncEnvelope envelope = _outbound.removeFirst();
        final bool directOnly = _directOnlyTypes.contains(envelope.type);
        try {
          final SealedMessage sealed = await _cipher.seal(envelope.encode());
          if (directOnly) {
            if (_directConnected) {
              await _sendDirect(sealed);
            } else {
              // Apart: never relay a safeword. Hold it for a co-present link.
              held.add(envelope);
            }
          } else if (_transport.isConnected) {
            await _transport.send(sealed);
          } else {
            held.add(envelope);
            break; // Nothing connected — stop draining.
          }
        } catch (e) {
          debugPrint('[CoupleSync] Send failed, keeping envelope queued: $e');
          held.add(envelope);
          break;
        }
      }
    } finally {
      // Re-queue anything held/undrained, preserving order.
      while (_outbound.isNotEmpty) {
        held.add(_outbound.removeFirst());
      }
      _outbound.addAll(held);
      _flushing = false;
    }
  }

  Future<void> _onInbound(final Uint8List sealed) async {
    final Uint8List clear;
    try {
      clear = await _cipher.open(sealed);
    } catch (e) {
      debugPrint('[CoupleSync] Dropping undecryptable frame: $e');
      return;
    }

    final SyncEnvelope envelope;
    try {
      final Object? decoded = jsonDecode(utf8.decode(clear));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('not a JSON object');
      }
      envelope = SyncEnvelope.fromJson(decoded);
    } on FormatException catch (e) {
      debugPrint('[CoupleSync] Dropping malformed envelope: $e');
      return;
    }

    final partnerKey = _partnerSigningKeyBase64;
    final keys = _keys;
    if (partnerKey != null && keys != null) {
      final List<int> signatureBytes;
      try {
        signatureBytes = base64Url.decode(envelope.signature);
      } on FormatException {
        debugPrint('[CoupleSync] Dropping envelope with malformed signature');
        return;
      }
      final verified = await keys.verify(
        message: SyncEnvelope.signedBytes(envelope.type, envelope.payload),
        signature: signatureBytes,
        signingPublicKeyBase64: partnerKey,
      );
      if (!verified) {
        debugPrint('[CoupleSync] Dropping envelope with bad signature');
        return;
      }
    }

    // Inbound frames are always surfaced. A safeword synced from the partner is
    // honored regardless of how "present" the link looks — reacting to a safeword
    // is never gated on live BLE presence. (Safewords simply never travel over
    // the relay in the first place; see [_directOnlyTypes] on the outbound side.)
    _inbound.add(envelope);
  }

  Future<void> dispose() async {
    await _inboundSub?.cancel();
    await _connectionSub?.cancel();
    await _inbound.close();
  }
}
