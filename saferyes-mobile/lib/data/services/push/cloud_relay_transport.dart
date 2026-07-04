// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';

/// Moves the couple's **already-sealed** sync frames through the cloud so they
/// reach the partner when the phones are apart and BLE can't connect (APP-316).
///
/// The gateway only ever sees `SealedMessage.bytes` — AES-256-GCM ciphertext the
/// server cannot read; encryption/verification stays in [CoupleSyncService] /
/// SessionCipher, exactly as on the BLE path. A frame is authored by one device
/// and consumed (and cleaned up) by the other, so it is delivered once.
abstract interface class CloudRelayGateway {
  /// Append one sealed frame authored by [fromDeviceId] to the couple's relay.
  Future<void> publish({
    required final String fromDeviceId,
    required final Uint8List sealed,
  });

  /// Sealed frames authored by the OTHER device (own echoes are skipped).
  Stream<Uint8List> incoming({required final String ownDeviceId});
}

/// A [DisposableSyncTransport] over a [CloudRelayGateway]. Always reports
/// connected — the cloud queues writes offline — so the composite falls back to
/// it whenever BLE is down.
class CloudRelaySyncTransport implements DisposableSyncTransport {
  CloudRelaySyncTransport({
    required final CloudRelayGateway gateway,
    required final String ownDeviceId,
  }) : _gateway = gateway,
       _ownDeviceId = ownDeviceId {
    _incomingSub = _gateway
        .incoming(ownDeviceId: _ownDeviceId)
        .listen(_inbound.add, onError: _inbound.addError);
    scheduleMicrotask(() {
      if (!_connection.isClosed) {
        _connection.add(true);
      }
    });
  }

  final CloudRelayGateway _gateway;
  final String _ownDeviceId;
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();
  StreamSubscription<Uint8List>? _incomingSub;
  bool _connected = true;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) =>
      _gateway.publish(fromDeviceId: _ownDeviceId, sealed: message.bytes);

  @override
  Future<void> dispose() async {
    _connected = false;
    await _incomingSub?.cancel();
    await _inbound.close();
    await _connection.close();
  }
}

/// Runs several transports as one: inbound frames from any are merged; an
/// outbound frame goes to the FIRST connected transport only (`direct` links are
/// tried before `relay` ones, so a near partner gets it over BLE and an apart
/// partner falls through to the cloud relay — never both, so no double-apply).
///
/// Direct vs relay is tracked so direct-only frames (safewords) can be pinned to
/// a co-present link via [sendDirectOnly] and never cross a relay.
class CompositeSyncTransport
    implements DisposableSyncTransport, RelayAwareTransport {
  CompositeSyncTransport({
    required final List<DisposableSyncTransport> direct,
    final List<DisposableSyncTransport> relay =
        const <DisposableSyncTransport>[],
  }) : _direct = direct,
       _transports = <DisposableSyncTransport>[...direct, ...relay] {
    for (final DisposableSyncTransport t in _transports) {
      _inSubs.add(
        t.inbound.listen(_inbound.add, onError: _inbound.addError),
      );
      _connSubs.add(t.connectionStates.listen((final _) => _emitConnection()));
    }
    scheduleMicrotask(_emitConnection);
  }

  final List<DisposableSyncTransport> _direct;
  final List<DisposableSyncTransport> _transports;
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();
  final List<StreamSubscription<Uint8List>> _inSubs =
      <StreamSubscription<Uint8List>>[];
  final List<StreamSubscription<bool>> _connSubs = <StreamSubscription<bool>>[];
  bool _lastConnected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _transports.any((final t) => t.isConnected);

  @override
  bool get isDirectConnected => _direct.any((final t) => t.isConnected);

  @override
  Future<void> sendDirectOnly(final SealedMessage message) async {
    for (final DisposableSyncTransport t in _direct) {
      if (t.isConnected) {
        await t.send(message);
        return;
      }
    }
  }

  void _emitConnection() {
    final bool now = isConnected;
    if (now != _lastConnected && !_connection.isClosed) {
      _lastConnected = now;
      _connection.add(now);
    }
  }

  @override
  Future<void> send(final SealedMessage message) async {
    for (final DisposableSyncTransport t in _transports) {
      if (t.isConnected) {
        await t.send(message);
        return;
      }
    }
  }

  @override
  Future<void> dispose() async {
    for (final StreamSubscription<Uint8List> s in _inSubs) {
      await s.cancel();
    }
    for (final StreamSubscription<bool> s in _connSubs) {
      await s.cancel();
    }
    for (final DisposableSyncTransport t in _transports) {
      await t.dispose();
    }
    await _inbound.close();
    await _connection.close();
  }
}
