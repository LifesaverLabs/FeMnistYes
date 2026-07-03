// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:math';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/service/bump_detector.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/secure_config.dart';

/// Where the bump ceremony stands (APP-308 FR-3).
enum BumpPairingPhase {
  /// Not armed (or the build flag is off).
  idle,

  /// Listening for a bump; nothing on the radio yet.
  armed,

  /// Bump detected — advertising, with the scanner fallback pending.
  bumped,

  /// Acting as the scanner: hunting for the partner's advertisement.
  connecting,

  /// Handshake done; both users must confirm the SAS codes match.
  confirming,

  /// Both users confirmed — the pairing is trusted and persisted.
  paired,

  /// The ceremony failed or a user declined the SAS code.
  failed,
}

/// Runs the bump-to-pair ceremony end to end (APP-308 FR-3): arms the
/// [BumpDetector], and on a bump starts the radio rendezvous — advertise
/// immediately, then flip to scanner after a random jitter unless a
/// central subscribed first. Whoever scans receives the advertiser's
/// `bump_hello`, the standard handshake runs, and the ceremony parks at
/// [BumpPairingPhase.confirming] until BOTH users confirm the matching
/// 6-digit SAS code. Declining wipes the session — nothing is trusted
/// without the couple's mutual confirmation.
///
/// The rendezvous is symmetric across platforms: the ceremony is always
/// foreground and screen-on, where every platform can both advertise and
/// scan. A jitter collision (both phones flip to scanner) simply fails
/// the round; the couple bumps again.
class BumpPairingCoordinator {
  BumpPairingCoordinator({
    required this.detector,
    required final PairingConnectionManager manager,
    required final PairingSecretStore store,
    this.scanJitter = const Duration(milliseconds: 700),
    this.scanJitterSpread = const Duration(milliseconds: 1000),
    final Random? random,
    this.enabled = SecureConfig.bumpToPairEnabled,
  }) : _manager = manager,
       _store = store,
       _random = random ?? Random.secure();

  /// App-wide instance, created by the bump screen; null in un-flagged
  /// builds and widget tests.
  static BumpPairingCoordinator? appInstance;

  /// Build gate — defaults to the compile-time BUMP_TO_PAIR flag.
  final bool enabled;

  final BumpDetector detector;
  final PairingConnectionManager _manager;
  final PairingSecretStore _store;
  final Random _random;

  /// Minimum wait before giving up on being found and scanning instead.
  final Duration scanJitter;

  /// Random extra wait on top of [scanJitter], so two identical phones
  /// rarely flip to scanner at the same moment.
  final Duration scanJitterSpread;

  /// Ceremony phase, for driving the bump screen.
  final ValueNotifier<BumpPairingPhase> phase = ValueNotifier<BumpPairingPhase>(
    BumpPairingPhase.idle,
  );

  /// The 6-digit confirmation code, set while [phase] is `confirming`.
  final ValueNotifier<String?> sasCode = ValueNotifier<String?>(null);

  /// Why the ceremony failed, when [phase] is `failed`.
  String? failureCode;

  /// Remote id of the paired device once the ceremony completes (the
  /// scanner side knows it; the advertiser side reports null and the
  /// registration path falls back to its empty-id handling, exactly as
  /// the QR advertiser does).
  String? get pairedDeviceId => _manager.controller.pairedDeviceId;

  StreamSubscription<BumpEvent>? _bumpSub;
  StreamSubscription<PairingSessionStatus>? _statusSub;
  Timer? _scanTimer;
  DateTime? _bumpAt;
  bool _confirmed = false;

  /// Starts listening for a bump. Idempotent; a no-op when [enabled] is
  /// false (un-flagged builds).
  Future<void> arm() async {
    if (!enabled || phase.value != BumpPairingPhase.idle) {
      return;
    }
    detector.arm();
    _bumpSub ??= detector.bumps.listen(_onBump);
    _statusSub ??= _manager.controller.statusStream.listen(_onStatus);
    phase.value = BumpPairingPhase.armed;
  }

  Future<void> _onBump(final BumpEvent bump) async {
    if (phase.value != BumpPairingPhase.armed) {
      return; // Mid-ceremony bounces are the detector's business, not ours.
    }
    phase.value = BumpPairingPhase.bumped;
    _bumpAt = bump.at;
    try {
      await _manager.controller.startBumpAdvertising(bumpAt: bump.at);
    } catch (e) {
      debugPrint('Bump advertising failed: $e');
      _fail('advertise_failed');
      return;
    }
    // Scanner fallback: if nobody connects to our advertisement within
    // the jitter, we go looking for theirs instead.
    final spreadMs = scanJitterSpread.inMilliseconds;
    final jitter =
        scanJitter +
        Duration(milliseconds: spreadMs == 0 ? 0 : _random.nextInt(spreadMs));
    _scanTimer = Timer(jitter, () => unawaited(_becomeScanner()));
  }

  void _onStatus(final PairingSessionStatus status) {
    switch (status) {
      case PairingSessionStatus.handshaking:
        // A central subscribed to our advertisement — we stay the
        // advertiser; cancel the scanner fallback.
        _scanTimer?.cancel();
      case PairingSessionStatus.paired:
        if (phase.value == BumpPairingPhase.bumped ||
            phase.value == BumpPairingPhase.connecting) {
          _scanTimer?.cancel();
          unawaited(_enterConfirming());
        }
      case PairingSessionStatus.failed:
        if (phase.value == BumpPairingPhase.bumped ||
            phase.value == BumpPairingPhase.connecting) {
          _fail(_manager.controller.failureCode ?? 'pairing_failed');
        }
      case PairingSessionStatus.idle:
      case PairingSessionStatus.advertising:
      case PairingSessionStatus.scanning:
      case PairingSessionStatus.connecting:
        break;
    }
  }

  Future<void> _becomeScanner() async {
    if (phase.value != BumpPairingPhase.bumped) {
      return;
    }
    final bumpAt = _bumpAt;
    if (bumpAt == null) {
      return;
    }
    phase.value = BumpPairingPhase.connecting;
    final ok = await _manager.controller.bumpPair(bumpAt: bumpAt);
    if (!ok && phase.value == BumpPairingPhase.connecting) {
      _fail(_manager.controller.failureCode ?? 'pairing_failed');
    }
    // Success flows through _onStatus(paired) → _enterConfirming.
  }

  /// Handshake complete — derive the code and wait for both humans.
  Future<void> _enterConfirming() async {
    final sessionKeyBase64 = await _store.read(
      PairingSessionController.storageKeySessionKey,
    );
    if (sessionKeyBase64 == null) {
      _fail('session_missing');
      return;
    }
    sasCode.value = await PairingProtocolService.deriveSasCode(
      base64Decode(sessionKeyBase64),
    );
    phase.value = BumpPairingPhase.confirming;
  }

  /// The user says the codes match. Only now is the pairing trusted.
  Future<void> confirmSas() async {
    if (phase.value != BumpPairingPhase.confirming) {
      return;
    }
    _confirmed = true;
    phase.value = BumpPairingPhase.paired;
  }

  /// The user says the codes DON'T match (or won't confirm): wipe the
  /// session — a mismatch means someone sat in the middle.
  Future<void> declineSas() async {
    if (phase.value != BumpPairingPhase.confirming) {
      return;
    }
    await _manager.controller.forgetPairedDevice();
    sasCode.value = null;
    _fail('sas_declined');
  }

  /// Stops listening; an unconfirmed handshake is wiped, never trusted.
  Future<void> dispose() async {
    detector.disarm();
    _scanTimer?.cancel();
    await _bumpSub?.cancel();
    await _statusSub?.cancel();
    if (phase.value == BumpPairingPhase.confirming && !_confirmed) {
      await _manager.controller.forgetPairedDevice();
    }
    phase.dispose();
    sasCode.dispose();
  }

  void _fail(final String code) {
    failureCode = code;
    phase.value = BumpPairingPhase.failed;
  }
}
