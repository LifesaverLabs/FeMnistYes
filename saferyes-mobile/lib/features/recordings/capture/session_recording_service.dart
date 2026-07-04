// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:crypto/crypto.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

/// The capture entry points a session binder drives (session start, a yellow/
/// red safeword, session end). [SessionRecordingService] implements it.
abstract interface class SessionRecordingSink {
  Future<bool> onSessionStart();
  Future<SealedRecording?> onSafeword(
    final RecordingTrigger trigger, {
    required final String sessionId,
  });
  Future<void> onSessionEnd();
}

/// Orchestrates conflict-recording capture across a session (see
/// `docs/sealed_recording_sync.md`). It is the single place that:
///
/// 1. starts the rolling pre-roll buffer at session start — **only** when the
///    recording-consent gate (via [RecordingAuthorization]) authorizes it;
/// 2. on a yellow/red safeword, seals the pre-roll + tail into one contiguous
///    clip, hashes the plaintext (the tamper anchor), encrypts it, stores the
///    ciphertext blob + metadata, ledgers `clipSealed`, and replicates to the
///    partner (mirrors when the link is next available);
/// 3. discards the buffer on a clean/green end so nothing is persisted.
///
/// The three entry points are declared on [SessionRecordingSink] so a session
/// binder can drive them without depending on the concrete service.
class SessionRecordingService implements SessionRecordingSink {
  SessionRecordingService({
    required final RollingAudioBuffer buffer,
    required final ClipCipher cipher,
    required final RecordingStore store,
    required final RecordingAuthorization authorization,
    required final String Function() linkId,
    required final String deviceId,
    required final String Function() newId,
    required final Clock clock,
    final RecordingReplicator? replicator,
    final AuditLedger? ledger,
    final Duration tail = const Duration(seconds: 30),
  }) : _buffer = buffer,
       _cipher = cipher,
       _store = store,
       _authorization = authorization,
       _linkId = linkId,
       _deviceId = deviceId,
       _newId = newId,
       _clock = clock,
       _replicator = replicator,
       _ledger = ledger,
       _tail = tail;

  final RollingAudioBuffer _buffer;
  final ClipCipher _cipher;
  final RecordingStore _store;
  final RecordingAuthorization _authorization;
  final String Function() _linkId;
  final String _deviceId;
  final String Function() _newId;
  final Clock _clock;
  final RecordingReplicator? _replicator;
  final AuditLedger? _ledger;
  final Duration _tail;

  /// Starts pre-roll buffering for a new session — but only if conflict
  /// recording is currently authorized for this link. Returns whether it
  /// started (false = not authorized, so nothing is captured).
  @override
  Future<bool> onSessionStart() async {
    final eligibility = await _authorization.evaluate(_linkId());
    if (!eligibility.allowed) {
      return false;
    }
    _buffer.start();
    return true;
  }

  /// Seals a clip around a [trigger] (yellow/red) fired during [sessionId].
  /// No-op (returns null) when buffering isn't running (unauthorized session).
  /// The buffer keeps running afterward, so a later safeword seals again.
  @override
  Future<SealedRecording?> onSafeword(
    final RecordingTrigger trigger, {
    required final String sessionId,
  }) async {
    if (!_buffer.isRunning) {
      return null;
    }
    final PreRolledCapture capture = await _buffer.sealFrom(tail: _tail);

    final String plaintextSha = sha256.convert(capture.pcm).toString();
    final cipherBytes = await _cipher.encrypt(capture.pcm);

    final String id = _newId();
    final String cipherRef = 'clip_$id';
    final recording = SealedRecording(
      id: id,
      linkId: _linkId(),
      sessionId: sessionId,
      trigger: trigger,
      createdAt: _clock.now(),
      durationMs: capture.total.inMilliseconds,
      leadMs: capture.lead.inMilliseconds,
      sha256: plaintextSha,
      cipherRef: cipherRef,
      authorDeviceId: _deviceId,
    );

    await _store.putMetadata(recording);
    await _store.putBlob(cipherRef, cipherBytes);
    await _ledger?.record(AuditEventType.clipSealed, {
      'id': id,
      'linkId': recording.linkId,
      'sessionId': sessionId,
      'trigger': trigger.name,
      'sha256': plaintextSha,
    });

    // Mirror to the partner when the link is available (fire-and-forget — a
    // failure just leaves the clip localOnly until the next reconnect).
    final replicator = _replicator;
    if (replicator != null) {
      unawaited(
        replicator
            .replicate(recording, cipherBytes)
            .catchError((final Object _) {}),
      );
    }
    return recording;
  }

  /// Discards the buffer at a clean/green session end — nothing persists.
  @override
  Future<void> onSessionEnd() => _buffer.discard();
}
