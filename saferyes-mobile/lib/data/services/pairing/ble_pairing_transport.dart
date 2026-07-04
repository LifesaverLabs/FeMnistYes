// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:flutter/foundation.dart';

import 'package:saferyes/data/services/pairing/message_framing.dart';

/// Fixed UUIDs for the Safer Yes pairing GATT service.
///
/// Generated fresh for Safer Yes and STABLE FOREVER — deployed phones
/// scan for exactly these 128-bit values, so they must never change.
/// They are deliberately distinct from safeword-mobile's `0000FEED-…`
/// UUIDs: a Safer Yes phone must never rendezvous with a Safeword phone.
///
/// Only the service UUID is ever advertised — never a device name,
/// manufacturer data, or service data — so the advertisement fits the
/// 31-byte legacy budget and works identically on iOS and Android.
class PairingBleUuids {
  PairingBleUuids._();

  static const String service = '4CC6AC87-9C5D-4C40-9D7B-01DE75EA92F8';
  static const String characteristic = 'E5E6DE15-9CE6-4F89-B666-3724FEF3432C';
}

/// Default ATT payload (23-byte MTU minus 3-byte header) used until the
/// link reports a larger value.
const int kDefaultBleChunkSize = 20;

/// Cap on chunk size even when the MTU allows more.
const int kMaxBleChunkSize = 180;

/// Waits until the Bluetooth radio is powered on, returning false on timeout
/// or when Bluetooth is unavailable/unauthorized.
Future<bool> ensureBluetoothPoweredOn({
  final BluetoothLowEnergyManager? manager,
  final Duration timeout = const Duration(seconds: 5),
}) async {
  final m = manager ?? CentralManager();
  if (m.state == BluetoothLowEnergyState.poweredOn) {
    return true;
  }
  if (Platform.isAndroid && m.state == BluetoothLowEnergyState.unauthorized) {
    try {
      await m.authorize();
    } catch (e) {
      debugPrint('Bluetooth authorize failed: $e');
    }
  }
  try {
    await m.stateChanged
        .firstWhere(
          (final args) => args.state == BluetoothLowEnergyState.poweredOn,
        )
        .timeout(timeout);
    return true;
  } on TimeoutException {
    return m.state == BluetoothLowEnergyState.poweredOn;
  }
}

/// A connected, message-oriented duplex channel to the pairing peer.
///
/// Carries whole logical messages (framed and chunked internally by
/// [MessageFraming]); encryption is layered on top by the callers via
/// [SessionCipher] once the pairing's session key exists.
abstract class PairingChannel {
  /// Reassembled logical messages from the peer.
  Stream<Uint8List> get messages;

  /// Sends one logical message (framed and chunked internally).
  Future<void> send(final Uint8List message);

  /// Current RSSI of the live link in dBm, or null when unavailable.
  /// Only the central side of a connection can measure this.
  Future<int?> readRssi();

  Future<void> close();
}

/// A device found while scanning for the pairing service.
class DiscoveredPairingDevice {
  DiscoveredPairingDevice({required this.remoteId, this.peripheral, this.rssi});

  /// Platform identifier of the remote device.
  final String remoteId;

  /// Underlying [Peripheral]; null in tests.
  final Peripheral? peripheral;

  /// Advertisement RSSI at discovery time in dBm, when known. On iOS this
  /// can be a single coalesced sample — use it as a seed, not for ranging.
  final int? rssi;
}

/// Scanner-side (GATT central) transport.
abstract class CentralPairingTransport {
  /// Scans for devices advertising the pairing service UUID, emitting each
  /// distinct device once. The stream closes when the scan ends.
  ///
  /// [strictFilter] controls WHERE the service-UUID match happens. True
  /// (default) asks the platform to filter — required for iOS background
  /// scanning and for Android screen-off scans. False scans open and
  /// matches the UUID from the advertisement in Dart — for the screen-on
  /// QR/bump ceremonies on Android, where some chipsets' hardware filters
  /// (notably MediaTek) miss 128-bit service UUIDs in iOS advertisements.
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  });

  Future<void> stopScan();

  /// Connects and prepares the pairing characteristic for messaging.
  Future<PairingChannel> connect(final DiscoveredPairingDevice candidate);

  /// Releases transport resources.
  Future<void> dispose();
}

/// Connection lifecycle events on the advertiser side.
enum PeripheralEvent { centralSubscribed, centralDisconnected }

/// Advertiser-side (GATT peripheral) transport.
abstract class PeripheralPairingTransport {
  Future<void> startAdvertising();

  Future<void> stopAdvertising();

  /// Reassembled logical messages written by the connected central.
  Stream<Uint8List> get messages;

  Stream<PeripheralEvent> get events;

  /// Sends one logical message to the subscribed central via notifications.
  Future<void> send(final Uint8List message);

  /// Releases transport resources.
  Future<void> dispose();
}

// ─── bluetooth_low_energy central implementation ───────────────────────────

/// [CentralPairingTransport] backed by the bluetooth_low_energy package.
class BleCentralPairingTransport implements CentralPairingTransport {
  BleCentralPairingTransport({final CentralManager? manager})
    : _manager = manager ?? CentralManager();

  static final UUID _serviceUuid = UUID.fromString(PairingBleUuids.service);
  static final UUID _characteristicUuid = UUID.fromString(
    PairingBleUuids.characteristic,
  );

  final CentralManager _manager;

  @override
  Stream<DiscoveredPairingDevice> scanForCandidates({
    required final Duration timeout,
    final bool strictFilter = true,
  }) {
    final controller = StreamController<DiscoveredPairingDevice>();
    final seen = <String>{};
    final allSeen = <String>{};
    StreamSubscription<DiscoveredEventArgs>? discoveredSub;
    Timer? timer;

    // Dart-side matching is only safe when the platform can deliver
    // unfiltered results: Android with the screen on (QR/bump ceremony).
    // iOS must always filter — background scanning and overflow-area
    // peripherals are invisible without it.
    final platformFilters = strictFilter || !Platform.isAndroid;

    var cleaned = false;
    Future<void> cleanUp() async {
      if (cleaned) {
        return; // Timer expiry and stream cancel both land here.
      }
      cleaned = true;
      timer?.cancel();
      await discoveredSub?.cancel();
      try {
        await _manager.stopDiscovery();
      } catch (e) {
        debugPrint('stopDiscovery failed: $e');
      }
      // Splits 'the radio delivered nothing' from 'devices were seen but
      // none carried the pairing service UUID' — different failures.
      debugPrint(
        '[Pairing] Discovery ended: ${allSeen.length} device(s) heard, '
        '${seen.length} matching',
      );
      if (!controller.isClosed) {
        await controller.close();
      }
    }

    controller.onCancel = cleanUp;

    unawaited(() async {
      try {
        if (!await ensureBluetoothPoweredOn(manager: _manager)) {
          throw StateError('Bluetooth is not powered on');
        }
        discoveredSub = _manager.discovered.listen((final args) {
          allSeen.add(args.peripheral.uuid.toString());
          if (!platformFilters &&
              !args.advertisement.serviceUUIDs.contains(_serviceUuid)) {
            return; // Unrelated device in the open scan.
          }
          final id = args.peripheral.uuid.toString();
          if (seen.add(id)) {
            controller.add(
              DiscoveredPairingDevice(
                remoteId: id,
                peripheral: args.peripheral,
                rssi: args.rssi,
              ),
            );
          }
        });
        await _manager.startDiscovery(
          serviceUUIDs: platformFilters ? [_serviceUuid] : null,
        );
        debugPrint(
          '[Pairing] Discovery started '
          '(${platformFilters ? 'platform-filtered' : 'open scan, Dart-side '
                    'UUID match'})',
        );
        timer = Timer(timeout, cleanUp);
      } catch (e) {
        if (!controller.isClosed) {
          controller.addError(e);
        }
        await cleanUp();
      }
    }());

    return controller.stream;
  }

  @override
  Future<void> stopScan() => _manager.stopDiscovery();

  @override
  Future<void> dispose() async {
    // Scan streams clean themselves up on cancel; nothing manager-wide to
    // release here.
  }

  @override
  Future<PairingChannel> connect(
    final DiscoveredPairingDevice candidate,
  ) async {
    final peripheral = candidate.peripheral;
    if (peripheral == null) {
      throw StateError('DiscoveredPairingDevice has no Peripheral');
    }

    await _manager.connect(peripheral);

    if (Platform.isAndroid) {
      // Android 14+ negotiates 517 automatically; older versions need a
      // request. Failure is harmless — we fall back to 20-byte chunks.
      try {
        await _manager.requestMTU(peripheral, mtu: 512);
      } catch (e) {
        debugPrint('MTU negotiation failed, using default: $e');
      }
    }

    final services = await _manager.discoverGATT(peripheral);
    final service = services.firstWhere(
      (final s) => s.uuid == _serviceUuid,
      orElse: () => throw StateError('Pairing service not found on device'),
    );
    final characteristic = service.characteristics.firstWhere(
      (final c) => c.uuid == _characteristicUuid,
      orElse: () =>
          throw StateError('Pairing characteristic not found on device'),
    );

    await _manager.setCharacteristicNotifyState(
      peripheral,
      characteristic,
      state: true,
    );
    return _CentralPairingChannel(_manager, peripheral, characteristic);
  }
}

class _CentralPairingChannel implements PairingChannel {
  _CentralPairingChannel(
    this._manager,
    this._peripheral,
    this._characteristic,
  ) {
    _notifySub = _manager.characteristicNotified.listen((final args) {
      if (args.peripheral.uuid != _peripheral.uuid ||
          args.characteristic.uuid != _characteristic.uuid) {
        return;
      }
      try {
        _assembler.addChunk(args.value).forEach(_messages.add);
      } on FormatException catch (e) {
        _messages.addError(e);
        _assembler.reset();
      }
    });
  }

  final CentralManager _manager;
  final Peripheral _peripheral;
  final GATTCharacteristic _characteristic;
  final FrameAssembler _assembler = FrameAssembler();
  final StreamController<Uint8List> _messages =
      StreamController<Uint8List>.broadcast();
  late final StreamSubscription<GATTCharacteristicNotifiedEventArgs> _notifySub;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Future<int?> readRssi() async {
    try {
      return await _manager.readRSSI(_peripheral);
    } catch (e) {
      debugPrint('readRSSI failed: $e');
      return null;
    }
  }

  @override
  Future<void> send(final Uint8List message) async {
    int chunkSize;
    try {
      final maxLength = await _manager.getMaximumWriteLength(
        _peripheral,
        type: GATTCharacteristicWriteType.withResponse,
      );
      chunkSize = maxLength.clamp(kDefaultBleChunkSize, kMaxBleChunkSize);
    } catch (_) {
      chunkSize = kDefaultBleChunkSize;
    }
    for (final chunk in MessageFraming.encode(message, chunkSize: chunkSize)) {
      // Write with response: ordered, acknowledged delivery for each chunk.
      await _manager.writeCharacteristic(
        _peripheral,
        _characteristic,
        value: chunk,
        type: GATTCharacteristicWriteType.withResponse,
      );
    }
  }

  @override
  Future<void> close() async {
    await _notifySub.cancel();
    await _messages.close();
    try {
      await _manager.disconnect(_peripheral);
    } catch (e) {
      debugPrint('Disconnect failed: $e');
    }
  }
}

// ─── bluetooth_low_energy peripheral implementation ────────────────────────

/// [PeripheralPairingTransport] backed by the bluetooth_low_energy package:
/// advertising, the GATT server, write forwarding, and the notification
/// queue are all handled by the package.
class BlePeripheralPairingTransport implements PeripheralPairingTransport {
  BlePeripheralPairingTransport({final PeripheralManager? manager})
    : _manager = manager ?? PeripheralManager() {
    _writeSub = _manager.characteristicWriteRequested.listen(_onWriteRequested);
    _notifyStateSub = _manager.characteristicNotifyStateChanged.listen(
      _onNotifyStateChanged,
    );
    // connectionStateChanged is Android-only; accessing it throws elsewhere.
    // On iOS a disconnect surfaces as a notify-state-changed(false) event.
    if (Platform.isAndroid) {
      _connectionSub = _manager.connectionStateChanged.listen((final args) {
        if (args.state == ConnectionState.disconnected) {
          _onCentralGone(args.central);
        }
      });
    }
  }

  static final UUID _serviceUuid = UUID.fromString(PairingBleUuids.service);
  static final UUID _characteristicUuid = UUID.fromString(
    PairingBleUuids.characteristic,
  );

  final PeripheralManager _manager;
  final FrameAssembler _assembler = FrameAssembler();
  final StreamController<Uint8List> _messages =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> _events =
      StreamController<PeripheralEvent>.broadcast();

  StreamSubscription<GATTCharacteristicWriteRequestedEventArgs>? _writeSub;
  StreamSubscription<GATTCharacteristicNotifyStateChangedEventArgs>?
  _notifyStateSub;
  StreamSubscription<CentralConnectionStateChangedEventArgs>? _connectionSub;

  GATTCharacteristic? _characteristic;
  Central? _subscribedCentral;
  int _notifyChunkSize = kDefaultBleChunkSize;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Stream<PeripheralEvent> get events => _events.stream;

  @override
  Future<void> startAdvertising() async {
    if (!await ensureBluetoothPoweredOn(manager: _manager)) {
      throw StateError('Bluetooth is not powered on');
    }

    await _manager.removeAllServices();
    final characteristic = GATTCharacteristic.mutable(
      uuid: _characteristicUuid,
      properties: [
        GATTCharacteristicProperty.write,
        GATTCharacteristicProperty.notify,
      ],
      permissions: [GATTCharacteristicPermission.write],
      descriptors: [],
    );
    _characteristic = characteristic;
    await _manager.addService(
      GATTService(
        uuid: _serviceUuid,
        isPrimary: true,
        includedServices: [],
        characteristics: [characteristic],
      ),
    );

    // Advertise the service UUID only: no name (the device name must never
    // change), no service data, no manufacturer data.
    await _manager.startAdvertising(
      Advertisement(serviceUUIDs: [_serviceUuid]),
    );
    debugPrint(
      '[Pairing] Advertising started (manager state: ${_manager.state})',
    );
  }

  @override
  Future<void> stopAdvertising() async {
    // Stop being discoverable ONLY. The GATT service and any subscribed
    // central must stay up: callers stop advertising the moment a
    // handshake completes, and tearing the service down here would kill
    // the just-established channel (notifications had no subscribed
    // central; the peer wrote into a removed service). Full teardown
    // happens in [dispose], and [startAdvertising] rebuilds the service
    // from scratch.
    try {
      await _manager.stopAdvertising();
    } catch (e) {
      debugPrint('stopAdvertising failed: $e');
    }
  }

  @override
  Future<void> send(final Uint8List message) async {
    final central = _subscribedCentral;
    final characteristic = _characteristic;
    if (central == null || characteristic == null) {
      throw StateError('No subscribed central to notify');
    }
    for (final chunk in MessageFraming.encode(
      message,
      chunkSize: _notifyChunkSize,
    )) {
      await _manager.notifyCharacteristic(
        central,
        characteristic,
        value: chunk,
      );
    }
  }

  Future<void> _onWriteRequested(
    final GATTCharacteristicWriteRequestedEventArgs args,
  ) async {
    if (args.characteristic.uuid != _characteristicUuid) {
      await _manager.respondWriteRequestWithError(
        args.request,
        error: GATTError.writeNotPermitted,
      );
      return;
    }
    await _manager.respondWriteRequest(args.request);
    try {
      _assembler.addChunk(args.request.value).forEach(_messages.add);
    } on FormatException catch (e) {
      _messages.addError(e);
      _assembler.reset();
    }
  }

  Future<void> _onNotifyStateChanged(
    final GATTCharacteristicNotifyStateChangedEventArgs args,
  ) async {
    if (args.characteristic.uuid != _characteristicUuid) {
      return;
    }
    if (args.state) {
      _subscribedCentral = args.central;
      try {
        final maxLength = await _manager.getMaximumNotifyLength(args.central);
        _notifyChunkSize = maxLength.clamp(
          kDefaultBleChunkSize,
          kMaxBleChunkSize,
        );
      } catch (_) {
        _notifyChunkSize = kDefaultBleChunkSize;
      }
      _events.add(PeripheralEvent.centralSubscribed);
    } else {
      _onCentralGone(args.central);
    }
  }

  void _onCentralGone(final Central central) {
    if (_subscribedCentral?.uuid != central.uuid) {
      return;
    }
    _subscribedCentral = null;
    _notifyChunkSize = kDefaultBleChunkSize;
    _assembler.reset();
    _events.add(PeripheralEvent.centralDisconnected);
  }

  @override
  Future<void> dispose() async {
    await _writeSub?.cancel();
    await _notifyStateSub?.cancel();
    await _connectionSub?.cancel();
    try {
      await _manager.removeAllServices();
    } catch (e) {
      debugPrint('removeAllServices failed: $e');
    }
    _characteristic = null;
    _subscribedCentral = null;
    _notifyChunkSize = kDefaultBleChunkSize;
    _assembler.reset();
    await _messages.close();
    await _events.close();
  }
}
