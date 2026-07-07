// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';
import 'package:saferyes/domain/common.dart';

/// Couple-syncs voiceprints so BOTH enrolled voices exist on BOTH phones:
/// it broadcasts this device's own ([Speaker.you]) voiceprint and stores the
/// partner's inbound print as [Speaker.partner]. Envelope type `voiceprint`.
///
/// This is what arms the [SpeakerDiscriminator]'s two-voice margin rule
/// during a session — with only one enrolled print a phone can never
/// attribute the partner's safeword, and a partner whose voice happens to
/// clear the single-profile bar would be silently misattributed.
///
/// Voiceprints are biometric data: like session safewords, they are synced
/// over the encrypted BLE link only (the composition root lists this type in
/// `directOnlyTypes`), never the cloud relay.
class VoiceprintSyncHandler implements FeatureSyncHandler {
  VoiceprintSyncHandler(this._store);

  static const String kType = 'voiceprint';

  final VoiceprintStore _store;
  CoupleSyncService? _service;
  StreamSubscription<void>? _subscription;

  /// Canonical JSON of the last payload sent (or applied): applying the
  /// partner's print mutates the store, which fires [VoiceprintStore.changes]
  /// — without this guard that echo would re-broadcast an unchanged own
  /// print on every inbound frame.
  String? _lastSentCanonical;

  @override
  String get type => kType;

  @override
  void bind(final CoupleSyncService service) {
    _service = service;
    _subscription = _store.changes.listen((_) => unawaited(_send()));
    // Catch the partner up with the current print on (re)connect.
    unawaited(_send());
  }

  Future<void> _send() async {
    final voiceprints = await _store.load();
    Voiceprint? own;
    for (final print in voiceprints) {
      if (print.speaker == Speaker.you) {
        own = print;
      }
    }
    if (own == null || own.embeddings.isEmpty) {
      return;
    }
    final payload = <String, Object?>{
      'embeddings': own.embeddings,
      'enrolledAt': own.enrolledAt?.toIso8601String(),
    };
    final canonical = jsonEncode(payload);
    if (canonical == _lastSentCanonical) {
      return;
    }
    _lastSentCanonical = canonical;
    unawaited(_service?.enqueue(type, payload));
  }

  @override
  void applyRemote(final Map<String, Object?> payload) {
    final Object? raw = payload['embeddings'];
    if (raw is! List) {
      return;
    }
    final embeddings = <List<double>>[
      for (final Object? sample in raw)
        if (sample is List)
          <double>[
            for (final Object? v in sample)
              if (v is num) v.toDouble(),
          ],
    ]..removeWhere((final s) => s.isEmpty);
    if (embeddings.isEmpty) {
      return;
    }
    final Object? enrolledAt = payload['enrolledAt'];
    // The sender's "you" is this phone's "partner".
    unawaited(
      _store.save(
        Voiceprint(
          speaker: Speaker.partner,
          embeddings: embeddings,
          enrolledAt: enrolledAt is String
              ? DateTime.tryParse(enrolledAt)
              : null,
        ),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
