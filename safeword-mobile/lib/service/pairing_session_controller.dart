// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Project imports:
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/partner_message_codec.dart';

/// High-level lifecycle states surfaced to the UI.
enum PairingSessionStatus {
  idle,
  advertising,
  scanning,
  connecting,
  handshaking,
  paired,
  failed,
}

/// Minimal key-value secret storage, implemented by flutter_secure_storage in
/// production and an in-memory map in tests.
abstract class PairingSecretStore {
  Future<String?> read(final String key);
  Future<void> write(final String key, final String value);
  Future<void> delete(final String key);
}

/// [PairingSecretStore] backed by the platform keychain/keystore.
class SecureStoragePairingStore implements PairingSecretStore {
  const SecureStoragePairingStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(final String key) => _storage.read(key: key);

  @override
  Future<void> write(final String key, final String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(final String key) => _storage.delete(key: key);
}

/// Orchestrates the pairing protocol over the BLE transports and owns
/// session persistence.
///
/// Scanner side: [pairWithQr] iterates scan candidates, runs the handshake
/// against each until one proves possession of the scanned QR secret, then
/// persists the session. Advertiser side: [startAdvertising] returns the QR
/// payload to display and completes the handshake driven by incoming writes.
class PairingSessionController {
  PairingSessionController({
    required final CentralPairingTransport centralTransport,
    required final PeripheralPairingTransport peripheralTransport,
    final PairingSecretStore? store,
    final PairingProtocolService Function(PairingRole role)? protocolFactory,
  }) : _central = centralTransport,
       _peripheral = peripheralTransport,
       _store = store ?? const SecureStoragePairingStore(),
       _protocolFactory = protocolFactory ?? _defaultProtocolFactory;

  static const String storageKeyDeviceId = 'safeword_paired_device_remote_id';
  static const String storageKeySessionKey = 'safeword_pairing_session_key';
  static const String storageKeyPartnerPublicKey =
      'safeword_pairing_partner_public_key';

  /// Keys written by the pre-protocol implementation; cleared on forget.
  static const List<String> _legacyStorageKeys = [
    'safeword_paired_device_id',
    'safeword_paired_token',
    'safeword_partner_public_key',
  ];

  final CentralPairingTransport _central;
  final PeripheralPairingTransport _peripheral;
  final PairingSecretStore _store;
  final PairingProtocolService Function(PairingRole role) _protocolFactory;

  final StreamController<PairingSessionStatus> _statusController =
      StreamController<PairingSessionStatus>.broadcast();
  final StreamController<String> _incomingDataController =
      StreamController<String>.broadcast();

  PairingSessionStatus _status = PairingSessionStatus.idle;
  PairingProtocolService? _protocol;
  PairingRole? _role;
  PairingChannel? _channel;
  StreamSubscription<Uint8List>? _channelSub;
  StreamSubscription<Uint8List>? _peripheralMsgSub;
  StreamSubscription<PeripheralEvent>? _peripheralEventSub;
  String? _pairedDeviceId;
  String? _failureCode;
  String? _currentQrPayload;
  int? _lastDiscoveryRssi;

  /// Bump-to-pair (APP-308): when set, the ceremony's credential travels
  /// in-band (bump_hello) instead of via the QR, and the local bump time
  /// gates candidates.
  bool _bumpMode = false;
  DateTime? _bumpAt;

  /// How far apart the two phones' bump timestamps may be. An intent
  /// gate against accidental rendezvous, not a security gate — that job
  /// belongs to the SAS confirmation.
  static const Duration bumpTimeTolerance = Duration(seconds: 3);

  static PairingProtocolService _defaultProtocolFactory(
    final PairingRole role,
  ) => role == PairingRole.advertiser
      ? PairingProtocolService.advertiser()
      : PairingProtocolService.scanner();

  /// Current lifecycle status.
  PairingSessionStatus get status => _status;

  /// Status changes, for driving UI state.
  Stream<PairingSessionStatus> get statusStream => _statusController.stream;

  /// Decrypted application messages from the paired partner.
  Stream<String> get incomingData => _incomingDataController.stream;

  /// Remote id of the paired device (scanner side only).
  String? get pairedDeviceId => _pairedDeviceId;

  /// Why the last pairing attempt failed, when [status] is `failed`.
  String? get failureCode => _failureCode;

  /// The QR payload currently being advertised (advertiser side), if any.
  String? get currentQrPayload => _currentQrPayload;

  /// Advertisement RSSI of the partner at the moment it was discovered
  /// (scanner side), if known. A calibration seed, not a live ranging value.
  int? get lastDiscoveryRssi => _lastDiscoveryRssi;

  /// Live link RSSI in dBm (scanner side only; null when not connected or
  /// on the peripheral side, which cannot measure it).
  Future<int?> readPartnerRssi() async => _channel?.readRssi();

  // ─── Advertiser side ────────────────────────────────────────────────────

  /// Generates the pairing QR payload, starts BLE advertising, and begins
  /// listening for the partner's handshake. Returns the QR JSON to display.
  Future<String> startAdvertising() async {
    final protocol = _protocolFactory(PairingRole.advertiser);
    final qrPayload = await protocol.createQrPayload();

    _peripheralMsgSub ??= _peripheral.messages.listen(_onPeripheralMessage);
    _peripheralEventSub ??= _peripheral.events.listen(_onPeripheralEvent);

    // Idempotent re-tap: stop any previous advertisement first (iOS
    // rejects starting while already advertising), and commit the new
    // protocol/QR only after the radio actually started — a throw must
    // never leave the displayed QR and the live protocol out of sync.
    await _peripheral.stopAdvertising();
    await _peripheral.startAdvertising();
    _role = PairingRole.advertiser;
    _protocol = protocol;
    _currentQrPayload = qrPayload;
    _setStatus(PairingSessionStatus.advertising);
    return qrPayload;
  }

  /// Advertiser side of bump-to-pair (APP-308 FR-3): advertises exactly
  /// like the QR flow, but nothing is displayed — when a central
  /// subscribes, the pairing payload travels in-band as a `bump_hello`
  /// (with [bumpAt] so the scanner can check the bumps happened
  /// together). The handshake then runs unchanged. Because the credential
  /// was never out-of-band, callers MUST gate persistence UX on the SAS
  /// confirmation (both users confirm matching codes) and forget the
  /// device on decline.
  Future<String> startBumpAdvertising({required final DateTime bumpAt}) async {
    _bumpMode = true;
    _bumpAt = bumpAt;
    return startAdvertising();
  }

  Future<void> stopAdvertising() async {
    await _peripheral.stopAdvertising();
    if (_status == PairingSessionStatus.advertising ||
        _status == PairingSessionStatus.handshaking) {
      _setStatus(PairingSessionStatus.idle);
    }
  }

  Future<void> _onPeripheralMessage(final Uint8List message) async {
    final protocol = _protocol;
    if (protocol == null || _role != PairingRole.advertiser) {
      return;
    }
    final result = await protocol.onMessageReceived(message);
    if (result.reply != null) {
      await _peripheral.send(result.reply!);
    }
    if (result.dataMessage != null) {
      _incomingDataController.add(result.dataMessage!);
    }
    if (result.state == PairingProtocolState.paired &&
        _status != PairingSessionStatus.paired) {
      await _persistSession();
      await _peripheral.stopAdvertising();
      _setStatus(PairingSessionStatus.paired);
    }
  }

  void _onPeripheralEvent(final PeripheralEvent event) {
    switch (event) {
      case PeripheralEvent.centralSubscribed:
        if (_protocol?.state == PairingProtocolState.paired &&
            _status != PairingSessionStatus.paired) {
          // Resumed session: the partner reconnected. The channel is live
          // as soon as they subscribe — without this, a resumed advertiser
          // sat at idle (send disabled) until the partner messaged first,
          // making messaging one-directional.
          _setStatus(PairingSessionStatus.paired);
        } else if (_status == PairingSessionStatus.advertising) {
          _setStatus(PairingSessionStatus.handshaking);
          if (_bumpMode) {
            // Bump mode: the scanner has no QR — hand the pairing payload
            // over the just-established link (the same data the QR flow
            // shows publicly on a screen; authenticity comes from the SAS
            // confirmation afterwards).
            unawaited(_sendBumpHello());
          }
        }
      case PeripheralEvent.centralDisconnected:
        if (_status == PairingSessionStatus.handshaking) {
          // Partner dropped mid-handshake; the QR/token remains valid.
          _setStatus(PairingSessionStatus.advertising);
        }
    }
  }

  /// Hands the bump-mode scanner the pairing payload plus our bump time.
  Future<void> _sendBumpHello() async {
    final qrPayload = _currentQrPayload;
    final bumpAt = _bumpAt;
    if (qrPayload == null || bumpAt == null) {
      return;
    }
    try {
      await _peripheral.send(
        Uint8List.fromList(
          utf8.encode(
            PartnerMessageCodec.encode(
              type: PartnerMessageType.bumpHello,
              payload: {'qr': qrPayload, 'bumpAt': bumpAt.toIso8601String()},
              timestamp: bumpAt,
              seq: 0,
            ),
          ),
        ),
      );
    } catch (e) {
      debugPrint('bump_hello send failed: $e');
    }
  }

  // ─── Scanner side ───────────────────────────────────────────────────────

  /// Pairs with the device that can prove possession of the scanned QR.
  ///
  /// Scans for devices advertising the pairing service, connects to each
  /// candidate in turn, and runs the authenticated handshake. A device that
  /// fails authentication (someone else's Safeword) is disconnected and the
  /// next candidate is tried. Returns true once paired.
  Future<bool> pairWithQr(
    final String qrJson, {
    final Duration scanTimeout = const Duration(seconds: 25),
    // A first Android-to-iOS connection (service discovery, MTU
    // negotiation, subscribe, chunked writes) routinely needs more than
    // the 5s this started at; timing out mid-handshake left the
    // advertiser awaiting pair_complete and the user retrying forever.
    final Duration perCandidateTimeout = const Duration(seconds: 15),
  }) async {
    _role = PairingRole.scanner;
    _failureCode = null;
    _bumpMode = false; // The QR flow never gates on bump timing.
    // A resumed advertiser-role session (entering this screen auto-resumes)
    // may still be advertising — and even holding a live central. Scanning
    // for a NEW partner while acting as a peripheral degrades or breaks
    // discovery on some chipsets; drop the peripheral role first.
    try {
      await _peripheral.stopAdvertising();
    } catch (e) {
      debugPrint('Pre-scan stopAdvertising failed: $e');
    }
    final protocol = _protocolFactory(PairingRole.scanner);
    _protocol = protocol;

    try {
      await protocol.handleQrPayload(qrJson);
    } on PairingProtocolException catch (e) {
      debugPrint('Pairing QR rejected: $e');
      _failureCode = e.code;
      _setStatus(PairingSessionStatus.failed);
      return false;
    }

    _setStatus(PairingSessionStatus.scanning);
    // The QR ceremony always runs screen-on and foregrounded, so Android
    // may scan open and match the service UUID in Dart — some chipsets'
    // hardware filters miss 128-bit UUIDs in iOS advertisements.
    final candidates = _central.scanForCandidates(
      timeout: scanTimeout,
      strictFilter: false,
    );
    var candidateCount = 0;

    await for (final candidate in candidates) {
      candidateCount++;
      debugPrint(
        '[Pairing] Candidate $candidateCount: ${candidate.remoteId} '
        '(rssi ${candidate.rssi})',
      );
      _setStatus(PairingSessionStatus.connecting);
      final PairingChannel channel;
      try {
        channel = await _central.connect(candidate);
      } catch (e) {
        debugPrint('Failed to connect to ${candidate.remoteId}: $e');
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }

      _setStatus(PairingSessionStatus.handshaking);
      final paired = await _runHandshake(
        protocol,
        channel,
        perCandidateTimeout,
      );
      if (paired) {
        await _central.stopScan();
        _channel = channel;
        _attachChannelListener(channel);
        _pairedDeviceId = candidate.remoteId;
        // Calibration seed: the phones are inches apart during the QR
        // ceremony, so this reading anchors the proximity zones.
        _lastDiscoveryRssi = candidate.rssi;
        await _persistSession();
        _setStatus(PairingSessionStatus.paired);
        return true;
      }

      debugPrint(
        '[Pairing] Handshake with ${candidate.remoteId} did not complete '
        '(protocol: ${protocol.failureCode ?? 'no reply / timeout'})',
      );
      await channel.close();
      _setStatus(PairingSessionStatus.scanning);
    }

    debugPrint(
      '[Pairing] Scan window closed: $candidateCount candidate(s) seen',
    );
    // Distinguish the radio layer from the crypto layer: zero candidates
    // means the partner's advertisement was never visible; candidates
    // that all failed mean the link worked but verification did not.
    _failureCode ??=
        protocol.failureCode ??
        (candidateCount == 0 ? 'no_device_found' : 'partner_not_verified');
    _setStatus(PairingSessionStatus.failed);
    return false;
  }

  /// Scanner side of bump-to-pair (APP-308 FR-3): like [pairWithQr], but
  /// with no QR in hand. For each candidate we connect and wait for its
  /// `bump_hello`; a candidate whose bump time is more than
  /// [bumpTimeTolerance] from ours is a coincidence, not our partner. The
  /// hello's payload then feeds the standard authenticated handshake.
  /// Callers MUST gate the persistence UX on the SAS confirmation and
  /// forget the device on decline.
  Future<bool> bumpPair({
    required final DateTime bumpAt,
    final Duration scanTimeout = const Duration(seconds: 10),
    final Duration perCandidateTimeout = const Duration(seconds: 15),
    final Duration helloTimeout = const Duration(seconds: 5),
  }) async {
    _role = PairingRole.scanner;
    _failureCode = null;
    _bumpMode = true;
    _bumpAt = bumpAt;
    // Scanning while advertising degrades discovery on some chipsets —
    // and in the same-platform rendezvous, dropping our advertisement is
    // exactly what makes the other phone stay the advertiser.
    try {
      await _peripheral.stopAdvertising();
    } catch (e) {
      debugPrint('Pre-scan stopAdvertising failed: $e');
    }
    final protocol = _protocolFactory(PairingRole.scanner);
    _protocol = protocol;

    _setStatus(PairingSessionStatus.scanning);
    // Foreground, screen-on ceremony: scan open like the QR flow.
    final candidates = _central.scanForCandidates(
      timeout: scanTimeout,
      strictFilter: false,
    );
    var candidateCount = 0;

    await for (final candidate in candidates) {
      candidateCount++;
      debugPrint(
        '[BumpPairing] Candidate $candidateCount: ${candidate.remoteId} '
        '(rssi ${candidate.rssi})',
      );
      _setStatus(PairingSessionStatus.connecting);
      final PairingChannel channel;
      try {
        channel = await _central.connect(candidate);
      } catch (e) {
        debugPrint('Failed to connect to ${candidate.remoteId}: $e');
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }

      final hello = await _awaitBumpHello(channel, helloTimeout);
      if (hello == null) {
        // Not in bump mode (or not a Safeword) — not our partner.
        await channel.close();
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }
      final drift = hello.bumpAt.difference(bumpAt).abs();
      if (drift > bumpTimeTolerance) {
        // Someone else's bump, somewhere nearby. Intent gate only — the
        // SAS confirmation is what actually authenticates.
        debugPrint(
          '[BumpPairing] Bump time drift ${drift.inMilliseconds}ms '
          'exceeds tolerance; skipping ${candidate.remoteId}',
        );
        _failureCode = 'bump_mismatch';
        await channel.close();
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }
      try {
        await protocol.handleQrPayload(hello.qrJson);
      } on PairingProtocolException catch (e) {
        debugPrint('Bump hello payload rejected: $e');
        _failureCode = e.code;
        await channel.close();
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }

      _setStatus(PairingSessionStatus.handshaking);
      final paired = await _runHandshake(
        protocol,
        channel,
        perCandidateTimeout,
      );
      if (paired) {
        await _central.stopScan();
        _channel = channel;
        _attachChannelListener(channel);
        _pairedDeviceId = candidate.remoteId;
        // Calibration seed: the phones just touched, so this reading
        // anchors the proximity zones even better than the QR ceremony.
        _lastDiscoveryRssi = candidate.rssi;
        await _persistSession();
        _setStatus(PairingSessionStatus.paired);
        return true;
      }

      debugPrint(
        '[BumpPairing] Handshake with ${candidate.remoteId} did not '
        'complete (protocol: ${protocol.failureCode ?? 'no reply'})',
      );
      await channel.close();
      _setStatus(PairingSessionStatus.scanning);
    }

    debugPrint(
      '[BumpPairing] Scan window closed: $candidateCount candidate(s) seen',
    );
    _failureCode ??=
        protocol.failureCode ??
        (candidateCount == 0 ? 'no_device_found' : 'partner_not_verified');
    _setStatus(PairingSessionStatus.failed);
    return false;
  }

  /// Waits for the advertiser's `bump_hello` on a fresh channel; null on
  /// timeout or if the peer never says hello.
  Future<({String qrJson, DateTime bumpAt})?> _awaitBumpHello(
    final PairingChannel channel,
    final Duration timeout,
  ) async {
    final completer = Completer<({String qrJson, DateTime bumpAt})?>();
    final sub = channel.messages.listen((final bytes) {
      if (completer.isCompleted) {
        return;
      }
      try {
        final message = PartnerMessageCodec.decode(utf8.decode(bytes));
        if (message == null || message.type != PartnerMessageType.bumpHello) {
          return; // Keep waiting within the timeout window.
        }
        final qrJson = message.payload['qr'] as String?;
        final bumpAt = DateTime.tryParse(
          message.payload['bumpAt'] as String? ?? '',
        );
        if (qrJson != null && bumpAt != null) {
          completer.complete((qrJson: qrJson, bumpAt: bumpAt));
        }
      } catch (_) {
        // Undecodable bytes pre-handshake: not a hello, keep waiting.
      }
    });
    try {
      return await completer.future.timeout(timeout, onTimeout: () => null);
    } finally {
      await sub.cancel();
    }
  }

  Future<bool> _runHandshake(
    final PairingProtocolService protocol,
    final PairingChannel channel,
    final Duration timeout,
  ) async {
    final completer = Completer<bool>();
    final sub = channel.messages.listen((final message) async {
      final result = await protocol.onMessageReceived(message);
      if (result.reply != null) {
        await channel.send(result.reply!);
      }
      if (completer.isCompleted) {
        return;
      }
      if (result.state == PairingProtocolState.paired) {
        completer.complete(true);
      } else if (result.state == PairingProtocolState.failed) {
        completer.complete(false);
      }
    });

    try {
      final pairRequest = await protocol.createPairRequest();
      await channel.send(pairRequest);
      return await completer.future.timeout(timeout, onTimeout: () => false);
    } catch (e) {
      debugPrint('Handshake error: $e');
      return false;
    } finally {
      await sub.cancel();
    }
  }

  // ─── Data channel ───────────────────────────────────────────────────────

  /// Encrypts and sends [text] to the paired partner.
  Future<void> sendData(final String text) async {
    final protocol = _protocol;
    if (protocol == null || protocol.state != PairingProtocolState.paired) {
      throw PairingProtocolException('not_paired', 'No paired session');
    }
    final sealed = await protocol.sealData(text);
    if (_role == PairingRole.scanner) {
      final channel = _channel;
      if (channel == null) {
        throw PairingProtocolException('not_paired', 'No active connection');
      }
      await channel.send(sealed);
    } else {
      await _peripheral.send(sealed);
    }
  }

  void _attachChannelListener(final PairingChannel channel) {
    _channelSub = channel.messages.listen((final message) async {
      final protocol = _protocol;
      if (protocol == null) {
        return;
      }
      final result = await protocol.onMessageReceived(message);
      if (result.dataMessage != null) {
        _incomingDataController.add(result.dataMessage!);
      }
      if (result.reply != null) {
        await channel.send(result.reply!);
      }
    });
  }

  // ─── Persistence ────────────────────────────────────────────────────────

  Future<void> _persistSession() async {
    final protocol = _protocol;
    final sessionKey = protocol?.sessionKey;
    if (protocol == null || sessionKey == null) {
      return;
    }
    await _store.write(storageKeySessionKey, base64Encode(sessionKey));
    if (_pairedDeviceId != null) {
      await _store.write(storageKeyDeviceId, _pairedDeviceId!);
    }
    final partnerKey = protocol.peerPublicKeyBase64;
    if (partnerKey != null) {
      await _store.write(storageKeyPartnerPublicKey, partnerKey);
    }
  }

  /// Returns the persisted paired device id when a pairing session exists
  /// (empty string when the session has no device id, e.g. advertiser side),
  /// or null when no pairing is persisted. Cheap status probe for UI tiles
  /// that must not construct BLE transports.
  static Future<String?> persistedDeviceId({
    final PairingSecretStore store = const SecureStoragePairingStore(),
  }) async {
    final sessionKey = await store.read(storageKeySessionKey);
    if (sessionKey == null) {
      return null;
    }
    return await store.read(storageKeyDeviceId) ?? '';
  }

  /// Loads a previously persisted session. Returns true when one exists.
  Future<bool> loadPersistedSession() async {
    final sessionKeyBase64 = await _store.read(storageKeySessionKey);
    if (sessionKeyBase64 == null) {
      return false;
    }
    _pairedDeviceId = await _store.read(storageKeyDeviceId);
    return true;
  }

  /// Restores a persisted pairing for whichever role this device held.
  ///
  /// Scanner side (a device id was stored): scans for and reconnects to the
  /// stored device. Advertiser side (session key only): restores the
  /// session and resumes advertising so the partner's reconnect scan can
  /// find this device again — without this, a scanner reconnect has nothing
  /// to discover and fails with `device_not_found`.
  Future<bool> resumePairedSession({
    final Duration scanTimeout = const Duration(seconds: 15),
  }) async {
    final sessionKeyBase64 = await _store.read(storageKeySessionKey);
    if (sessionKeyBase64 == null) {
      return false;
    }
    final deviceId = await _store.read(storageKeyDeviceId);
    if (deviceId != null && deviceId.isNotEmpty) {
      return reconnectToPairedDevice(scanTimeout: scanTimeout);
    }

    _role = PairingRole.advertiser;
    _protocol = _protocolFactory(PairingRole.advertiser)
      ..restoreSession(base64Decode(sessionKeyBase64));
    _peripheralMsgSub ??= _peripheral.messages.listen(_onPeripheralMessage);
    _peripheralEventSub ??= _peripheral.events.listen(_onPeripheralEvent);
    try {
      await _peripheral.startAdvertising();
    } catch (e) {
      debugPrint('Could not resume advertising for paired session: $e');
      return false;
    }
    return true;
  }

  /// Scans for the previously paired device and restores the encrypted
  /// session without a new QR ceremony (scanner side).
  Future<bool> reconnectToPairedDevice({
    final Duration scanTimeout = const Duration(seconds: 15),
  }) async {
    final sessionKeyBase64 = await _store.read(storageKeySessionKey);
    final deviceId = await _store.read(storageKeyDeviceId);
    if (sessionKeyBase64 == null || deviceId == null) {
      return false;
    }

    _role = PairingRole.scanner;
    _protocol = _protocolFactory(PairingRole.scanner)
      ..restoreSession(base64Decode(sessionKeyBase64));
    _pairedDeviceId = deviceId;
    _setStatus(PairingSessionStatus.scanning);

    await for (final candidate in _central.scanForCandidates(
      timeout: scanTimeout,
    )) {
      if (candidate.remoteId != deviceId) {
        continue;
      }
      _setStatus(PairingSessionStatus.connecting);
      try {
        final channel = await _central.connect(candidate);
        await _central.stopScan();
        _channel = channel;
        _attachChannelListener(channel);
        _lastDiscoveryRssi = candidate.rssi;
        _setStatus(PairingSessionStatus.paired);
        return true;
      } catch (e) {
        debugPrint('Reconnect to $deviceId failed: $e');
      }
    }

    _failureCode = 'device_not_found';
    _setStatus(PairingSessionStatus.failed);
    return false;
  }

  /// Ambient reconnect for whichever side is scanning, including a side
  /// that was the advertiser at pairing time and so has no usable stored
  /// device id (platform-assigned ambient roles).
  ///
  /// A candidate matching the stored device id is trusted directly (same
  /// as [reconnectToPairedDevice]). Any other candidate must prove it
  /// holds the pairing session key: we send [verifyPing] sealed and
  /// require a decryptable sealed reply within [verifyTimeout] — a
  /// stranger's Safeword cannot decrypt the ping, so it can never answer
  /// validly. The verified candidate's id is cached to speed up future
  /// scans (ids can rotate, especially on iOS; verification remains the
  /// fallback).
  Future<bool> ambientReconnect({
    required final String verifyPing,
    final Duration scanTimeout = const Duration(seconds: 10),
    final Duration verifyTimeout = const Duration(seconds: 3),
  }) async {
    final sessionKeyBase64 = await _store.read(storageKeySessionKey);
    if (sessionKeyBase64 == null) {
      return false;
    }
    final knownDeviceId = await _store.read(storageKeyDeviceId);

    _role = PairingRole.scanner;
    final protocol = _protocolFactory(PairingRole.scanner)
      ..restoreSession(base64Decode(sessionKeyBase64));
    _protocol = protocol;
    _setStatus(PairingSessionStatus.scanning);

    await for (final candidate in _central.scanForCandidates(
      timeout: scanTimeout,
    )) {
      final isKnown =
          knownDeviceId != null &&
          knownDeviceId.isNotEmpty &&
          candidate.remoteId == knownDeviceId;
      _setStatus(PairingSessionStatus.connecting);
      final PairingChannel channel;
      try {
        channel = await _central.connect(candidate);
      } catch (e) {
        debugPrint('Ambient connect to ${candidate.remoteId} failed: $e');
        _setStatus(PairingSessionStatus.scanning);
        continue;
      }

      final trusted =
          isKnown ||
          await _verifyPeerHoldsSession(
            protocol,
            channel,
            verifyPing,
            verifyTimeout,
          );
      if (trusted) {
        await _central.stopScan();
        _channel = channel;
        _attachChannelListener(channel);
        _pairedDeviceId = candidate.remoteId;
        _lastDiscoveryRssi = candidate.rssi;
        await _store.write(storageKeyDeviceId, candidate.remoteId);
        _setStatus(PairingSessionStatus.paired);
        return true;
      }

      await channel.close();
      _setStatus(PairingSessionStatus.scanning);
    }

    _failureCode = 'device_not_found';
    _setStatus(PairingSessionStatus.failed);
    return false;
  }

  Future<bool> _verifyPeerHoldsSession(
    final PairingProtocolService protocol,
    final PairingChannel channel,
    final String verifyPing,
    final Duration timeout,
  ) async {
    final completer = Completer<bool>();
    final sub = channel.messages.listen((final message) async {
      try {
        final result = await protocol.onMessageReceived(message);
        if (result.dataMessage != null && !completer.isCompleted) {
          completer.complete(true);
        }
      } catch (e) {
        // Undecryptable: not our partner. Let the timeout reject.
        debugPrint('Ambient verification message rejected: $e');
      }
    });
    try {
      await channel.send(await protocol.sealData(verifyPing));
      return await completer.future.timeout(timeout, onTimeout: () => false);
    } catch (e) {
      debugPrint('Ambient verification failed: $e');
      return false;
    } finally {
      await sub.cancel();
    }
  }

  /// Deletes all persisted pairing state (including legacy keys) and resets.
  Future<void> forgetPairedDevice() async {
    for (final key in [
      storageKeyDeviceId,
      storageKeySessionKey,
      storageKeyPartnerPublicKey,
      ..._legacyStorageKeys,
    ]) {
      await _store.delete(key);
    }
    await _channelSub?.cancel();
    _channelSub = null;
    await _channel?.close();
    _channel = null;
    _protocol = null;
    _pairedDeviceId = null;
    _failureCode = null;
    _currentQrPayload = null;
    _bumpMode = false;
    _bumpAt = null;
    _setStatus(PairingSessionStatus.idle);
  }

  Future<void> dispose() async {
    await _channelSub?.cancel();
    await _peripheralMsgSub?.cancel();
    await _peripheralEventSub?.cancel();
    await _channel?.close();
    await _central.dispose();
    await _peripheral.dispose();
    await _statusController.close();
    await _incomingDataController.close();
  }

  void _setStatus(final PairingSessionStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }
}
