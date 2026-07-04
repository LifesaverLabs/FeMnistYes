// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:saferyes/data/services/pairing/ble_pairing_transport.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';

/// Bridges the BLE pairing transport to the [SyncTransport] that
/// [CoupleSyncService] consumes. The BLE layer already frames + chunks whole
/// logical messages; these adapters only map the connection lifecycle and hand
/// each [SealedMessage]'s bytes to the channel (nothing crosses unsealed —
/// [SyncTransport.send] takes only a [SealedMessage]).

/// Central (scanner) side: wraps a connected [PairingChannel]. The channel is
/// live from construction until the peer drops or [dispose].
class PairingChannelSyncTransport implements DisposableSyncTransport {
  PairingChannelSyncTransport(this._channel) {
    _messagesSub = _channel.messages.listen(
      _inbound.add,
      onError: _inbound.addError,
      onDone: _onDisconnect,
    );
    _connected = true;
    // Emit after construction so a [CoupleSyncService] built on this transport
    // catches the initial "connected" and flushes any queued envelopes.
    scheduleMicrotask(() {
      if (_connected && !_connection.isClosed) {
        _connection.add(true);
      }
    });
  }

  final PairingChannel _channel;
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection =
      StreamController<bool>.broadcast();
  StreamSubscription<Uint8List>? _messagesSub;
  bool _connected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) => _channel.send(message.bytes);

  void _onDisconnect() {
    if (!_connected) {
      return;
    }
    _connected = false;
    if (!_connection.isClosed) {
      _connection.add(false);
    }
  }

  @override
  Future<void> dispose() async {
    await _messagesSub?.cancel();
    _onDisconnect();
    await _channel.close();
    await _inbound.close();
    await _connection.close();
  }
}

/// Advertiser (peripheral) side: wraps a [PeripheralPairingTransport]. Not
/// connected until a central subscribes; drops when it disconnects.
class PeripheralSyncTransport implements DisposableSyncTransport {
  PeripheralSyncTransport(this._transport) {
    _messagesSub = _transport.messages.listen(
      _inbound.add,
      onError: _inbound.addError,
    );
    _eventsSub = _transport.events.listen((final event) {
      _setConnected(
        connected: event == PeripheralEvent.centralSubscribed,
      );
    });
  }

  final PeripheralPairingTransport _transport;
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection =
      StreamController<bool>.broadcast();
  StreamSubscription<Uint8List>? _messagesSub;
  StreamSubscription<PeripheralEvent>? _eventsSub;
  bool _connected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) =>
      _transport.send(message.bytes);

  void _setConnected({required final bool connected}) {
    if (_connected == connected) {
      return;
    }
    _connected = connected;
    if (!_connection.isClosed) {
      _connection.add(connected);
    }
  }

  @override
  Future<void> dispose() async {
    await _messagesSub?.cancel();
    await _eventsSub?.cancel();
    await _inbound.close();
    await _connection.close();
  }
}
