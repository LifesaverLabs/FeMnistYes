// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Package imports:
import 'package:drift/drift.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/partner_message_router.dart';
import 'package:safeword/service/secure_config.dart';

/// Cheating-aware disconnection (APP-308, PRD FR-4/FR-5): unpairing is
/// never silent, on either the QR or the bump pairing path.
///
/// Send side — [announceUnpair] tells the partner over the live sealed
/// channel (best-effort) and records the goodbye locally
/// (users.last_unpaired_at, partner_devices.unpaired_at). Receive side —
/// an incoming `unpair_notice` raises a warm local notification and
/// releases this side's keys too, so no phantom pairing lingers.
///
/// After any successful pairing, [shareDisclosure] sends this user's raw
/// last-unpair timestamp (or an honest null); an incoming disclosure
/// within [disclosureWindow] is stored and surfaced via
/// [partnerRecentUnpair] for the pairing screen's disclosure card.
///
/// Honesty boundary (PRD FR-6): these values are self-reported by the
/// app and travel only inside the E2EE channel. This raises the honesty
/// baseline between partners; it is not a forensic guarantee.
class UnpairNoticeService {
  UnpairNoticeService({
    required final SafewordDatabase database,
    required final PairingConnectionManager manager,
    this.notify,
    final String partnerName = '',
    final DateTime Function()? clock,
    this.enabled = SecureConfig.bumpToPairEnabled,
  }) : _database = database,
       _manager = manager,
       _partnerName = partnerName,
       _clock = clock ?? DateTime.now;

  /// App-wide instance, created during startup; null in widget tests and
  /// in builds without the BUMP_TO_PAIR flag.
  static UnpairNoticeService? appInstance;

  /// How recent a disclosed unpair must be to be surfaced to a new
  /// partner (PRD FR-5: "within the last week").
  static const Duration disclosureWindow = Duration(days: 7);

  /// Build gate — defaults to the compile-time BUMP_TO_PAIR flag; a
  /// disabled service is a set of no-ops.
  final bool enabled;

  /// Local-notification hook (injected so tests capture, production
  /// wires NotificationService.showNotification).
  final Future<void> Function({required String title, required String body})?
  notify;

  final SafewordDatabase _database;
  final PairingConnectionManager _manager;
  final String _partnerName;
  final DateTime Function() _clock;

  /// The partner's disclosed recent unpair, when it fell inside
  /// [disclosureWindow]; the pairing screen watches this for the
  /// disclosure card.
  final ValueNotifier<DateTime?> partnerRecentUnpair = ValueNotifier<DateTime?>(
    null,
  );

  int? _partnerId;
  PartnerMessageRouter? _router;
  StreamSubscription<PartnerMessage>? _noticeSub;
  StreamSubscription<PartnerMessage>? _disclosureSub;
  int _seq = 0;
  bool _running = false;

  /// Begins listening for unpair notices and disclosures for [partnerId].
  Future<void> start({required final int partnerId}) async {
    if (!enabled || _running) {
      return;
    }
    _running = true;
    _partnerId = partnerId;
    _router = PartnerMessageRouter(
      source: _manager.controller.incomingData,
      clock: _clock,
    );
    _noticeSub = _router!
        .ofType(PartnerMessageType.unpairNotice)
        .listen(_onUnpairNotice);
    _disclosureSub = _router!
        .ofType(PartnerMessageType.pairDisclosure)
        .listen(_onDisclosure);
  }

  /// I am ending the pairing: tell the partner (best-effort, while the
  /// channel is still up) and record the goodbye locally. Call BEFORE the
  /// forget-flow teardown. [partnerId] defaults to the partner this
  /// service was [start]ed for.
  Future<void> announceUnpair({final int? partnerId}) async {
    if (!enabled) {
      return;
    }
    final activePartnerId = partnerId ?? _partnerId;
    if (activePartnerId == null) {
      return;
    }
    final at = _clock();
    final controller = _manager.controller;
    if (controller.status == PairingSessionStatus.paired) {
      try {
        await controller.sendData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.unpairNotice,
            payload: {'at': at.toIso8601String()},
            timestamp: at,
            seq: ++_seq,
          ),
        );
      } catch (e) {
        // The notice is best-effort; the relay tombstone and the
        // partner's own next-open cleanup cover the offline case.
        debugPrint('Unpair notice send failed: $e');
      }
    }
    await _recordDisconnection(partnerId: activePartnerId, at: at);
  }

  /// Post-pairing honesty exchange: send my last unpair timestamp raw, or
  /// an honest null. The receiver applies the 7-day window — honesty
  /// lives in the protocol, presentation lives in the UI.
  Future<void> shareDisclosure() async {
    if (!enabled) {
      return;
    }
    final controller = _manager.controller;
    if (controller.status != PairingSessionStatus.paired) {
      return;
    }
    final row = await _database
        .customSelect('SELECT last_unpaired_at FROM users LIMIT 1')
        .getSingleOrNull();
    final lastUnpairAt = row?.data['last_unpaired_at'] as String?;
    try {
      await controller.sendData(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.pairDisclosure,
          payload: {'lastUnpairAt': lastUnpairAt},
          timestamp: _clock(),
          seq: ++_seq,
        ),
      );
    } catch (e) {
      debugPrint('Pair disclosure send failed: $e');
    }
  }

  /// They ended the pairing: hear it kindly, then release our side too.
  Future<void> _onUnpairNotice(final PartnerMessage message) async {
    final who = _partnerName.isEmpty ? 'Your partner' : _partnerName;
    await notify?.call(
      title: 'Your Safeword pairing ended',
      body:
          '$who disconnected your paired devices. '
          'Take care of yourself. 💙',
    );
    // No phantom pairing lingers on this side either.
    await _manager.controller.forgetPairedDevice();
    final partnerId = _partnerId;
    if (partnerId != null) {
      // Their goodbye is a disconnection in my history too — a future
      // partner of mine deserves the same honesty either way.
      await _recordDisconnection(partnerId: partnerId, at: _clock());
    }
  }

  Future<void> _onDisclosure(final PartnerMessage message) async {
    final raw = message.payload['lastUnpairAt'] as String?;
    final partnerId = _partnerId;
    if (raw == null || partnerId == null) {
      return; // Nothing to tell.
    }
    final at = DateTime.tryParse(raw);
    if (at == null) {
      return; // Unparseable — ignore rather than invent history.
    }
    if (_clock().difference(at) > disclosureWindow) {
      return; // Outside the window: not surfaced, not stored.
    }
    await _database.customUpdate(
      'UPDATE partners SET disclosed_last_unpair_at = ?, updated_at = ? '
      'WHERE partner_id = ?',
      variables: [
        Variable.withString(raw),
        Variable.withString(_clock().toIso8601String()),
        Variable.withInt(partnerId),
      ],
    );
    partnerRecentUnpair.value = at;
  }

  Future<void> _recordDisconnection({
    required final int partnerId,
    required final DateTime at,
  }) async {
    final iso = at.toIso8601String();
    await _database.customUpdate(
      'UPDATE users SET last_unpaired_at = ?, updated_at = ?',
      variables: [Variable.withString(iso), Variable.withString(iso)],
    );
    await _database.customUpdate(
      'UPDATE partner_devices SET unpaired_at = ? WHERE partner_id = ?',
      variables: [Variable.withString(iso), Variable.withInt(partnerId)],
    );
  }

  Future<void> dispose() async {
    _running = false;
    await _noticeSub?.cancel();
    _noticeSub = null;
    await _disclosureSub?.cancel();
    _disclosureSub = null;
    await _router?.dispose();
    _router = null;
    partnerRecentUnpair.dispose();
  }
}
