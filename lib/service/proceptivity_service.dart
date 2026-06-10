// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/partner_message_router.dart';
import 'package:safeword/service/proceptivity_repository.dart';

/// Green-mode engine (PRD FR-2.1/FR-2.2): computes the effective
/// proceptivity status, re-evaluates it on a timer (manual expiries and
/// schedule windows change it without user input), records the partner's
/// relayed status, and pushes changes over the sealed BLE channel when
/// connected. Cloud relay publishing hooks in via [onStatusChanged].
class ProceptivityService {
  ProceptivityService({
    required final ProceptivityRepository repository,
    required final PairingConnectionManager manager,
    final DateTime Function()? clock,
    this.reevalInterval = const Duration(minutes: 1),
  }) : _repository = repository,
       _manager = manager,
       _clock = clock ?? DateTime.now;

  /// App-wide instance, created during startup; null during onboarding
  /// and in widget tests.
  static ProceptivityService? appInstance;

  final ProceptivityRepository _repository;
  final PairingConnectionManager _manager;
  final DateTime Function() _clock;
  final Duration reevalInterval;

  final ValueNotifier<ProceptivityStatus> _myStatus =
      ValueNotifier<ProceptivityStatus>(ProceptivityStatus.red);
  final ValueNotifier<ProceptivityStatus?> _partnerStatus =
      ValueNotifier<ProceptivityStatus?>(null);

  /// Listeners invoked whenever my effective status changes (the cloud
  /// relay publishes from here in Phase 2c; suggestions hook in Phase 3).
  final List<Future<void> Function(ProceptivityStatus status)> onStatusChanged =
      [];

  int? _partnerId;
  Timer? _reevalTimer;
  PartnerMessageRouter? _router;
  StreamSubscription<PartnerMessage>? _messageSub;
  int _seq = 0;
  bool _running = false;

  /// My current effective status.
  ValueListenable<ProceptivityStatus> get myStatus => _myStatus;

  /// Partner's last known status (BLE or relay), null when never heard.
  ValueListenable<ProceptivityStatus?> get partnerStatus => _partnerStatus;

  /// Pure effective-status computation: an unexpired manual selection
  /// wins; otherwise the first schedule window containing [now] yields
  /// its green intensity; otherwise red. (A window cannot cross midnight —
  /// model that as two windows.)
  static ProceptivityStatus computeEffective({
    required final ProceptivityState state,
    required final List<ProceptivityWindow> windows,
    required final DateTime now,
  }) {
    if (state.mode == ProceptivityMode.manual) {
      final expiry = state.manualExpiresAt;
      if (expiry == null || now.isBefore(expiry)) {
        return state.myStatus;
      }
    }
    for (final window in windows) {
      if (window.contains(now)) {
        return window.status;
      }
    }
    return ProceptivityStatus.red;
  }

  /// Begins re-evaluation and partner-status listening for [partnerId].
  Future<void> start({required final int partnerId}) async {
    if (_running) {
      return;
    }
    _running = true;
    _partnerId = partnerId;
    final state = await _repository.state(partnerId: partnerId);
    _partnerStatus.value = state.partnerStatus;
    _router = PartnerMessageRouter(
      source: _manager.controller.incomingData,
      clock: _clock,
    );
    _messageSub = _router!
        .ofType(PartnerMessageType.greenStatus)
        .listen(_onPartnerGreenStatus);
    await _reevaluate(push: false);
    _reevalTimer = Timer.periodic(
      reevalInterval,
      (_) => unawaited(_reevaluate()),
    );
  }

  Future<void> stop() async {
    _running = false;
    _reevalTimer?.cancel();
    _reevalTimer = null;
    await _messageSub?.cancel();
    _messageSub = null;
    await _router?.dispose();
    _router = null;
  }

  Future<void> dispose() async {
    await stop();
    _myStatus.dispose();
    _partnerStatus.dispose();
  }

  /// The effective status right now (also refreshes [myStatus]).
  Future<ProceptivityStatus> effectiveStatus({
    required final int partnerId,
  }) async {
    final state = await _repository.state(partnerId: partnerId);
    final windows = await _repository.windows(partnerId: partnerId);
    return computeEffective(state: state, windows: windows, now: _clock());
  }

  /// Sets a manual status for [duration] (null = until changed) and
  /// propagates the change.
  Future<void> setManual({
    required final int partnerId,
    required final ProceptivityStatus status,
    final Duration? duration,
  }) async {
    await _repository.setManualStatus(
      partnerId: partnerId,
      status: status,
      expiresAt: duration == null ? null : _clock().add(duration),
    );
    await _reevaluate();
  }

  /// Hands status control to the weekly schedule.
  Future<void> useSchedule({required final int partnerId}) async {
    await _repository.setScheduleMode(partnerId: partnerId);
    await _reevaluate();
  }

  Future<void> _reevaluate({final bool push = true}) async {
    final partnerId = _partnerId;
    if (partnerId == null) {
      return;
    }
    final effective = await effectiveStatus(partnerId: partnerId);
    final changed = effective != _myStatus.value;
    _myStatus.value = effective;
    if (!changed || !push) {
      return;
    }
    await _pushOverBle(effective);
    for (final listener in List.of(onStatusChanged)) {
      try {
        await listener(effective);
      } catch (e) {
        debugPrint('Proceptivity status listener failed: $e');
      }
    }
  }

  Future<void> _pushOverBle(final ProceptivityStatus status) async {
    final controller = _manager.controller;
    if (controller.status != PairingSessionStatus.paired) {
      return;
    }
    try {
      await controller.sendData(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.greenStatus,
          payload: {'status': status.wire},
          timestamp: _clock(),
          seq: ++_seq,
        ),
      );
    } catch (e) {
      debugPrint('Proceptivity BLE push failed: $e');
    }
  }

  Future<void> _onPartnerGreenStatus(final PartnerMessage message) =>
      recordRelayedPartnerStatus(
        ProceptivityStatus.fromWire(message.payload['status'] as String?),
        message.timestamp,
      );

  /// Records a partner status delivered out-of-band (BLE message or cloud
  /// relay) and refreshes [partnerStatus].
  Future<void> recordRelayedPartnerStatus(
    final ProceptivityStatus status,
    final DateTime reportedAt,
  ) async {
    final partnerId = _partnerId;
    if (partnerId == null) {
      return;
    }
    await _repository.recordPartnerStatus(
      partnerId: partnerId,
      status: status,
      reportedAt: reportedAt,
    );
    _partnerStatus.value = status;
  }
}
