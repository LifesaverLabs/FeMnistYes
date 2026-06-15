// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:typed_data';

// Project imports:
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_session_controller.dart';

/// In-memory [PairingSecretStore] used in place of flutter_secure_storage.
class InMemoryPairingStore implements PairingSecretStore {
  InMemoryPairingStore([final Map<String, String>? seed]) : values = {...?seed};

  final Map<String, String> values;

  @override
  Future<String?> read(final String key) async => values[key];

  @override
  Future<void> write(final String key, final String value) async =>
      values[key] = value;

  @override
  Future<void> delete(final String key) async => values.remove(key);
}

/// A central transport that discovers nothing and connects to nothing.
class NoopCentralTransport implements CentralPairingTransport {
  @override
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  }) => const Stream.empty();

  @override
  Future<void> stopScan() async {}

  @override
  Future<PairingChannel> connect(
    final DiscoveredPairingDevice candidate,
  ) async => throw StateError('NoopCentralTransport cannot connect');

  @override
  Future<void> dispose() async {}
}

/// A peripheral transport that records calls and lets tests script the
/// remote central's behavior.
///
/// Push the central's writes into [incoming]; every notification the
/// controller sends is passed to [onSend], whose non-null return is
/// delivered back as the central's next write.
class NoopPeripheralTransport implements PeripheralPairingTransport {
  bool advertising = false;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> eventController =
      StreamController<PeripheralEvent>.broadcast();

  /// Scripted remote-central behavior; null drops outgoing notifications.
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
    if (reply != null && !incoming.isClosed) {
      incoming.add(reply);
    }
  }

  @override
  Future<void> dispose() async {
    await incoming.close();
    await eventController.close();
  }
}

/// A [PairingSessionController] wired to inert transports and an in-memory
/// store, safe to construct inside widget tests (no platform channels).
PairingSessionController makeTestPairingController({
  final PairingSecretStore? store,
  final NoopPeripheralTransport? peripheral,
}) => PairingSessionController(
  centralTransport: NoopCentralTransport(),
  peripheralTransport: peripheral ?? NoopPeripheralTransport(),
  store: store ?? InMemoryPairingStore(),
);
