// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/partner_message_router.dart';
import 'package:safeword/service/proximity_estimator.dart';

/// Which transport role this side plays for ambient sensing.
enum AmbientRole { advertiser, scanner }

/// Point-in-time partner proximity as shown to the UI.
class ProximitySnapshot {
  const ProximitySnapshot({
    required this.zone,
    required this.bars,
    required this.connected,
    this.partnerOptIn,
    this.partnerGreenStatus,
  });

  static const ProximitySnapshot offline = ProximitySnapshot(
    zone: ProximityZone.outOfRange,
    bars: 0,
    connected: false,
  );

  final ProximityZone zone;
  final int bars;
  final bool connected;

  /// Partner's proximity opt-in as last reported via status_sync; null
  /// when never heard from.
  final bool? partnerOptIn;

  /// Partner's proceptivity status string (Phase 2), if relayed.
  final String? partnerGreenStatus;

  ProximitySnapshot copyWith({
    final ProximityZone? zone,
    final int? bars,
    final bool? connected,
    final bool? partnerOptIn,
    final String? partnerGreenStatus,
  }) => ProximitySnapshot(
    zone: zone ?? this.zone,
    bars: bars ?? this.bars,
    connected: connected ?? this.connected,
    partnerOptIn: partnerOptIn ?? this.partnerOptIn,
    partnerGreenStatus: partnerGreenStatus ?? this.partnerGreenStatus,
  );
}

/// Ambient partner-proximity monitor (PRD FR-1.1…FR-1.6).
///
/// Runs while the app is alive, gated on: local opt-in (double opt-in by
/// construction — the partner's monitor is equally gated), a persisted
/// pairing session, and the pairing screen's interactive lease being free.
/// Scanner side runs a scan/idle duty cycle with backoff and, when
/// connected, polls link RSSI into a [ProximityEstimator], sharing computed
/// zones over the sealed channel. Advertiser side advertises continuously
/// and renders the zones it receives; a staleness window guards against a
/// silently dead link. Zones and RSSI never persist anywhere.
class ProximityService {
  ProximityService({
    required final PairingConnectionManager manager,
    required final PartnerDeviceRepository repository,
    final DateTime Function()? clock,
    final String? localPlatform,
    this.scanWindow = const Duration(seconds: 10),
    this.idleBase = const Duration(seconds: 20),
    this.backoffFactor = 1.5,
    this.idleCapForeground = const Duration(seconds: 60),
    this.idleCapBackground = const Duration(seconds: 180),
    this.rssiPollForeground = const Duration(seconds: 2),
    this.rssiPollBackground = const Duration(seconds: 10),
    this.zoneHeartbeat = const Duration(seconds: 10),
    this.partnerZoneStaleness = const Duration(seconds: 30),
  }) : _manager = manager,
       _repository = repository,
       _clock = clock ?? DateTime.now,
       _localPlatform =
           localPlatform ?? (Platform.isAndroid ? 'android' : 'ios') {
    _manager.interactivePairingActive.addListener(_onLeaseChanged);
  }

  /// App-wide instance, created during startup in main.dart; null during
  /// onboarding and in widget tests (UI hides proximity surfaces then).
  static ProximityService? appInstance;

  final PairingConnectionManager _manager;
  final PartnerDeviceRepository _repository;
  final DateTime Function() _clock;
  final String _localPlatform;

  final Duration scanWindow;
  final Duration idleBase;
  final double backoffFactor;
  final Duration idleCapForeground;
  final Duration idleCapBackground;
  final Duration rssiPollForeground;
  final Duration rssiPollBackground;
  final Duration zoneHeartbeat;
  final Duration partnerZoneStaleness;

  final ValueNotifier<ProximitySnapshot> _snapshot =
      ValueNotifier<ProximitySnapshot>(ProximitySnapshot.offline);

  bool _running = false;
  bool _foreground = true;
  bool _disposed = false;
  int? _partnerId;
  AmbientRole? _role;
  ProximityEstimator? _estimator;
  PartnerMessageRouter? _router;
  StreamSubscription<PairingSessionStatus>? _statusSub;
  StreamSubscription<PartnerMessage>? _messageSub;
  Timer? _idleTimer;
  Timer? _pollTimer;
  Timer? _heartbeatTimer;
  Timer? _stalenessTimer;
  int _consecutiveMisses = 0;
  int _seq = 0;
  ProximityZone? _lastSentZone;
  bool _statusSyncSent = false;
  bool _cycleActive = false;

  /// Live snapshot for the UI.
  ValueListenable<ProximitySnapshot> get snapshot => _snapshot;

  /// Whether the monitor is currently active (gates passed at last start).
  bool get isRunning => _running;

  PairingSessionController get _controller => _manager.controller;

  // ─── Lifecycle ──────────────────────────────────────────────────────────

  /// Evaluates the gates and starts ambient sensing when they all hold.
  /// Safe to call repeatedly.
  Future<void> start() async {
    if (_running || _disposed) {
      return;
    }
    if (_manager.interactivePairingActive.value) {
      return; // The pairing UI holds the radios.
    }
    final partnerId = await _repository.currentPartnerId();
    if (partnerId == null) {
      return;
    }
    if (!await _repository.proximityOptIn(partnerId: partnerId)) {
      return; // Local opt-in is the hard gate (double opt-in).
    }
    if (!await _controller.loadPersistedSession()) {
      return; // Nothing paired to look for.
    }

    _partnerId = partnerId;
    _running = true;
    _consecutiveMisses = 0;
    _estimator = ProximityEstimator(
      referenceRssi:
          await _repository.referenceRssi(partnerId: partnerId) ??
          ProximityEstimator.defaultReferenceRssi,
    );
    _role = await _resolveAmbientRole(partnerId);
    _attachRouter();
    _statusSub = _controller.statusStream.listen(_onStatusChanged);
    debugPrint('ProximityService: starting as $_role');
    // Await the first cycle so callers observe sensing genuinely begun
    // (a scanner-side first cycle can take up to one scan window; app
    // callers fire-and-forget).
    await _runCycle();
  }

  /// Stops sensing and releases the radios (channel closes only via the
  /// controller's own flows; advertising stops here).
  Future<void> stop() async {
    if (!_running) {
      return;
    }
    _running = false;
    _cancelTimers();
    await _statusSub?.cancel();
    _statusSub = null;
    await _messageSub?.cancel();
    _messageSub = null;
    await _router?.dispose();
    _router = null;
    _estimator = null;
    _statusSyncSent = false;
    _lastSentZone = null;
    if (_role == AmbientRole.advertiser) {
      await _controller.stopAdvertising();
    }
    // Scanner-side scans end with their own timeout; the timers above are
    // what kept them recurring.
    _snapshot.value = ProximitySnapshot.offline;
  }

  /// App lifecycle hooks (called from main.dart).
  void onForeground() {
    _foreground = true;
    unawaited(start());
  }

  void onBackground() {
    // Background-alive cadence: keep running, just slower. Full stop only
    // happens when the OS ends the process.
    _foreground = false;
    if (_running) {
      _reschedulePoll();
    }
  }

  /// Toggles the local opt-in: persists it, tells a connected partner, and
  /// starts/stops the monitor accordingly.
  Future<void> setOptIn({required final bool enabled}) async {
    final partnerId = _partnerId ?? await _repository.currentPartnerId();
    if (partnerId == null) {
      return;
    }
    await _repository.setProximityOptIn(partnerId: partnerId, enabled: enabled);
    if (_controller.status == PairingSessionStatus.paired) {
      await _sendTyped(PartnerMessageType.optInState, {'proximity': enabled});
    }
    if (enabled) {
      await start();
    } else {
      await stop();
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _manager.interactivePairingActive.removeListener(_onLeaseChanged);
    await stop();
    _snapshot.dispose();
  }

  // ─── Duty cycle ─────────────────────────────────────────────────────────

  Future<void> _runCycle() async {
    if (!_running || _cycleActive) {
      return;
    }
    _cycleActive = true;
    try {
      if (_controller.status == PairingSessionStatus.paired) {
        await _onConnected();
        return;
      }
      if (_role == AmbientRole.advertiser) {
        final resumed = await _controller.resumePairedSession();
        if (!resumed) {
          _scheduleRetry();
        }
        // Connected handling continues via centralSubscribed → paired.
      } else {
        final connected = await _controller.ambientReconnect(
          verifyPing: _statusSyncEnvelope(),
          scanTimeout: scanWindow,
        );
        if (connected) {
          _consecutiveMisses = 0;
          await _onConnected();
        } else {
          _consecutiveMisses++;
          _scheduleRetry();
        }
      }
    } catch (e) {
      debugPrint('ProximityService cycle error: $e');
      _scheduleRetry();
    } finally {
      _cycleActive = false;
    }
  }

  void _scheduleRetry() {
    if (!_running) {
      return;
    }
    final cap = _foreground ? idleCapForeground : idleCapBackground;
    var idleMs = idleBase.inMilliseconds.toDouble();
    for (var i = 0; i < _consecutiveMisses; i++) {
      idleMs *= backoffFactor;
    }
    final idle = Duration(
      milliseconds: idleMs.clamp(0, cap.inMilliseconds.toDouble()).round(),
    );
    _idleTimer?.cancel();
    _idleTimer = Timer(idle, () => unawaited(_runCycle()));
  }

  Future<void> _onConnected() async {
    final partnerId = _partnerId;
    if (partnerId == null) {
      return;
    }
    await _repository.touchLastSeen(partnerId: partnerId);
    _snapshot.value = _snapshot.value.copyWith(connected: true);
    if (!_statusSyncSent) {
      _statusSyncSent = true;
      await _sendStatusSync();
    }
    if (_role == AmbientRole.scanner) {
      _reschedulePoll();
      _heartbeatTimer?.cancel();
      _heartbeatTimer = Timer.periodic(zoneHeartbeat, (_) {
        unawaited(_shareZone(force: true));
      });
    } else {
      _armStalenessTimer();
    }
  }

  void _onDisconnected() {
    _estimator?.reset();
    _statusSyncSent = false;
    _lastSentZone = null;
    _pollTimer?.cancel();
    _heartbeatTimer?.cancel();
    _stalenessTimer?.cancel();
    _snapshot.value = _snapshot.value.copyWith(
      connected: false,
      zone: ProximityZone.outOfRange,
      bars: 0,
    );
    if (_running) {
      _consecutiveMisses = 0;
      _scheduleRetry();
    }
  }

  void _onStatusChanged(final PairingSessionStatus status) {
    if (status == PairingSessionStatus.paired) {
      unawaited(_onConnected());
    } else if ((status == PairingSessionStatus.idle ||
            status == PairingSessionStatus.failed) &&
        _snapshot.value.connected) {
      _onDisconnected();
    }
  }

  void _onLeaseChanged() {
    if (_manager.interactivePairingActive.value) {
      // The pairing UI takes over: pause the duty cycle but leave a live
      // channel alone (the screen adopts it).
      _cancelTimers();
      _running = false;
    } else {
      unawaited(start());
    }
  }

  // ─── Scanner-side ranging ───────────────────────────────────────────────

  void _reschedulePoll() {
    if (_role != AmbientRole.scanner || !_running) {
      return;
    }
    _pollTimer?.cancel();
    final interval = _foreground ? rssiPollForeground : rssiPollBackground;
    _pollTimer = Timer.periodic(interval, (_) => unawaited(_pollRssi()));
  }

  Future<void> _pollRssi() async {
    if (_controller.status != PairingSessionStatus.paired) {
      return;
    }
    final rssi = await _controller.readPartnerRssi();
    final estimator = _estimator;
    if (rssi == null || estimator == null) {
      return;
    }
    final estimate = estimator.addSample(rssi);
    _snapshot.value = _snapshot.value.copyWith(
      zone: estimate.zone,
      bars: estimate.bars,
      connected: true,
    );
    await _shareZone();
  }

  Future<void> _shareZone({final bool force = false}) async {
    final estimate = _estimator?.current;
    if (estimate == null || _controller.status != PairingSessionStatus.paired) {
      return;
    }
    if (!force && estimate.zone == _lastSentZone) {
      return;
    }
    // Zones are shared only when both sides opted in (FR-1.4); the partner
    // flag arrives via status_sync.
    final partnerId = _partnerId;
    if (partnerId != null &&
        await _repository.partnerProximityOptIn(partnerId: partnerId) != true) {
      return;
    }
    _lastSentZone = estimate.zone;
    await _sendTyped(PartnerMessageType.proximityZone, {
      'zone': estimate.zone.name,
      'bars': estimate.bars,
    });
  }

  // ─── Messaging ──────────────────────────────────────────────────────────

  void _attachRouter() {
    _router = PartnerMessageRouter(
      source: _controller.incomingData,
      clock: _clock,
    );
    _messageSub = _router!.messages.listen(_onPartnerMessage);
  }

  Future<void> _onPartnerMessage(final PartnerMessage message) async {
    final partnerId = _partnerId;
    switch (message.type) {
      case PartnerMessageType.statusSync:
        if (partnerId != null) {
          await _repository.recordPartnerProximityState(
            partnerId: partnerId,
            optIn: message.payload['proximityOptIn'] as bool?,
            platform: message.payload['platform'] as String?,
          );
        }
        _snapshot.value = _snapshot.value.copyWith(
          partnerOptIn: message.payload['proximityOptIn'] as bool?,
          connected: true,
        );
        // Answer once so the peer's verification/sync completes too.
        if (!_statusSyncSent) {
          _statusSyncSent = true;
          await _sendStatusSync();
        }
      case PartnerMessageType.proximityZone:
        final zoneName = message.payload['zone'] as String?;
        final zone = ProximityZone.values.firstWhere(
          (final z) => z.name == zoneName,
          orElse: () => ProximityZone.outOfRange,
        );
        _snapshot.value = _snapshot.value.copyWith(
          zone: zone,
          bars: message.payload['bars'] as int? ?? 0,
          connected: true,
        );
        _armStalenessTimer();
      case PartnerMessageType.optInState:
        final enabled = message.payload['proximity'] as bool?;
        if (partnerId != null && enabled != null) {
          await _repository.recordPartnerProximityState(
            partnerId: partnerId,
            optIn: enabled,
          );
        }
        _snapshot.value = _snapshot.value.copyWith(partnerOptIn: enabled);
      case PartnerMessageType.greenStatus:
        _snapshot.value = _snapshot.value.copyWith(
          partnerGreenStatus: message.payload['status'] as String?,
        );
      case PartnerMessageType.roleSelect:
      case PartnerMessageType.divisionSync:
      case PartnerMessageType.bumpHello:
      case PartnerMessageType.unpairNotice:
      case PartnerMessageType.pairDisclosure:
      // Handled by their own services' routers (DivisionSyncService,
      // UnpairNoticeService, the bump ceremony); ignored here.
      case PartnerMessageType.unknown:
        break;
    }
  }

  Future<void> _sendStatusSync() async {
    final partnerId = _partnerId;
    final optIn =
        partnerId != null &&
        await _repository.proximityOptIn(partnerId: partnerId);
    await _sendTyped(PartnerMessageType.statusSync, {
      'proximityOptIn': optIn,
      'platform': _localPlatform,
    });
  }

  String _statusSyncEnvelope() => PartnerMessageCodec.encode(
    type: PartnerMessageType.statusSync,
    payload: {'proximityOptIn': true, 'platform': _localPlatform},
    timestamp: _clock(),
    seq: ++_seq,
  );

  Future<void> _sendTyped(
    final PartnerMessageType type,
    final Map<String, dynamic> payload,
  ) async {
    try {
      await _controller.sendData(
        PartnerMessageCodec.encode(
          type: type,
          payload: payload,
          timestamp: _clock(),
          seq: ++_seq,
        ),
      );
    } catch (e) {
      debugPrint('ProximityService send ${type.wire} failed: $e');
    }
  }

  // ─── Helpers ────────────────────────────────────────────────────────────

  void _armStalenessTimer() {
    _stalenessTimer?.cancel();
    _stalenessTimer = Timer(partnerZoneStaleness, () {
      _snapshot.value = _snapshot.value.copyWith(
        zone: ProximityZone.outOfRange,
        bars: 0,
      );
    });
  }

  void _cancelTimers() {
    _idleTimer?.cancel();
    _pollTimer?.cancel();
    _heartbeatTimer?.cancel();
    _stalenessTimer?.cancel();
  }

  /// Ambient role: pairing role by default; for known mixed-platform pairs
  /// the Android side advertises and the iOS side scans, because an iOS
  /// app advertising in background is invisible to Android scanners.
  Future<AmbientRole> _resolveAmbientRole(final int partnerId) async {
    final partnerPlatform = await _repository.partnerPlatform(
      partnerId: partnerId,
    );
    if (partnerPlatform != null && partnerPlatform != _localPlatform) {
      return _localPlatform == 'android'
          ? AmbientRole.advertiser
          : AmbientRole.scanner;
    }
    // loadPersistedSession() in start() populated pairedDeviceId from the
    // controller's store: only the pairing-time scanner has one.
    final deviceId = _controller.pairedDeviceId;
    final wasScanner = deviceId != null && deviceId.isNotEmpty;
    return wasScanner ? AmbientRole.scanner : AmbientRole.advertiser;
  }
}
