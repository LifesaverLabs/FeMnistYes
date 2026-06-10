// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/service/partner_message_codec.dart';

/// Splits the paired channel's decrypted text stream into legacy free text
/// and typed [PartnerMessage]s, dropping stale or replayed messages.
///
/// AES-GCM gives integrity but not replay protection; every typed message
/// here is a last-write-wins status hint, so the defense is simply to drop
/// anything older than the newest already seen for its type, or outside
/// the clock-skew window.
class PartnerMessageRouter {
  PartnerMessageRouter({
    required final Stream<String> source,
    final DateTime Function()? clock,
    this.maxSkew = const Duration(minutes: 5),
  }) : _clock = clock ?? DateTime.now {
    _sub = source.listen(_onText);
  }

  final DateTime Function() _clock;

  /// Maximum tolerated |now − message ts|.
  final Duration maxSkew;

  final StreamController<String> _legacyController =
      StreamController<String>.broadcast();
  final StreamController<PartnerMessage> _messageController =
      StreamController<PartnerMessage>.broadcast();
  final Map<PartnerMessageType, DateTime> _newestSeen = {};
  StreamSubscription<String>? _sub;

  /// Messages that are not envelopes (the original demo messaging).
  Stream<String> get legacyText => _legacyController.stream;

  /// Fresh typed messages, all types.
  Stream<PartnerMessage> get messages => _messageController.stream;

  /// Fresh typed messages of one [type].
  Stream<PartnerMessage> ofType(final PartnerMessageType type) =>
      messages.where((final m) => m.type == type);

  void _onText(final String text) {
    final message = PartnerMessageCodec.decode(text);
    if (message == null) {
      _legacyController.add(text);
      return;
    }
    if (message.type == PartnerMessageType.unknown) {
      debugPrint('Ignoring unknown partner message "${message.rawType}"');
      return;
    }
    final now = _clock();
    if (now.difference(message.timestamp).abs() > maxSkew) {
      debugPrint('Dropping out-of-window ${message.rawType} message');
      return;
    }
    final newest = _newestSeen[message.type];
    if (newest != null && !message.timestamp.isAfter(newest)) {
      debugPrint('Dropping stale ${message.rawType} message');
      return;
    }
    _newestSeen[message.type] = message.timestamp;
    _messageController.add(message);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    await _legacyController.close();
    await _messageController.close();
  }
}
