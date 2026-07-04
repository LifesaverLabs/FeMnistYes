// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Design stub — see `docs/sealed_recording_sync.md`. This models a sealed
/// conflict recording's METADATA; the audio bytes live encrypted in the blob
/// store keyed by `cipherRef`, never on this object and never as a loose file.
/// Not yet wired to real capture or replication.
library;

import 'package:equatable/equatable.dart';

/// What caused a clip to be sealed. Green never seals (spec: capture only
/// around a yellow/red safeword).
enum RecordingTrigger { yellow, red }

/// Per-copy replication view: is the partner known to hold a copy yet?
enum ReplicationState {
  /// Sealed on this phone only; the partner does not have it yet.
  localOnly,

  /// Transfer to the partner is in progress (UI shows "sealing…").
  replicating,

  /// Both phones hold a verified copy — the clip is equally owned.
  mirrored,
}

/// Immutable metadata for one sealed recording.
class SealedRecording extends Equatable {
  const SealedRecording({
    required this.id,
    required this.linkId,
    required this.sessionId,
    required this.trigger,
    required this.createdAt,
    required this.durationMs,
    required this.leadMs,
    required this.sha256,
    required this.cipherRef,
    required this.authorDeviceId,
    this.signature = '',
    this.replication = ReplicationState.localOnly,
  });

  factory SealedRecording.fromJson(final Map<String, Object?> json) =>
      SealedRecording(
        id: json['id']! as String,
        linkId: json['linkId']! as String,
        sessionId: json['sessionId']! as String,
        trigger: RecordingTrigger.values.byName(json['trigger']! as String),
        createdAt: DateTime.parse(json['createdAt']! as String),
        durationMs: json['durationMs']! as int,
        leadMs: json['leadMs']! as int,
        sha256: json['sha256']! as String,
        cipherRef: json['cipherRef']! as String,
        authorDeviceId: json['authorDeviceId']! as String,
        signature: (json['signature'] as String?) ?? '',
        replication: ReplicationState.values.byName(
          (json['replication'] as String?) ?? ReplicationState.localOnly.name,
        ),
      );

  /// UUID minted on the sealing device.
  final String id;

  /// The partnered link (pairing) this recording belongs to — the scope for
  /// "delete the entire relationship history of this link" (§7).
  final String linkId;

  /// The session this recording belongs to.
  final String sessionId;

  final RecordingTrigger trigger;

  /// Seal time (from the injected clock).
  final DateTime createdAt;

  /// Total length of the clip, in ms — the contiguous lead + tail.
  final int durationMs;

  /// How much of [durationMs] precedes the safeword (the pre-roll drawn from
  /// the rolling buffer). Provenance: the clip includes the lead-up to, and the
  /// utterance of, the safeword — not just audio after detection. The tail is
  /// `durationMs - leadMs`, and the two are one contiguous stream (no overlap).
  final int leadMs;

  /// SHA-256 of the plaintext audio — the tamper anchor. The receiving phone
  /// rehashes the transferred bytes against this before accepting the clip.
  final String sha256;

  /// Key into the encrypted blob store (never a filesystem path).
  final String cipherRef;

  /// The device that sealed this recording.
  final String authorDeviceId;

  /// Base64url Ed25519 signature over the manifest fields; empty until signed.
  final String signature;

  /// This copy's replication view. Excluded from [signedFields] — it is local
  /// bookkeeping, not part of the authenticated manifest.
  final ReplicationState replication;

  /// The fields covered by [signature] and carried in the replication manifest
  /// (everything identity/content-bearing, excluding the local [replication]
  /// view and the signature itself). Kept stable — verification depends on it.
  Map<String, Object?> signedFields() => {
    'id': id,
    'linkId': linkId,
    'sessionId': sessionId,
    'trigger': trigger.name,
    'createdAt': createdAt.toIso8601String(),
    'durationMs': durationMs,
    'leadMs': leadMs,
    'sha256': sha256,
    'cipherRef': cipherRef,
    'authorDeviceId': authorDeviceId,
  };

  Map<String, Object?> toJson() => {
    ...signedFields(),
    'signature': signature,
    'replication': replication.name,
  };

  SealedRecording copyWith({
    final String? signature,
    final ReplicationState? replication,
  }) => SealedRecording(
    id: id,
    linkId: linkId,
    sessionId: sessionId,
    trigger: trigger,
    createdAt: createdAt,
    durationMs: durationMs,
    leadMs: leadMs,
    sha256: sha256,
    cipherRef: cipherRef,
    authorDeviceId: authorDeviceId,
    signature: signature ?? this.signature,
    replication: replication ?? this.replication,
  );

  @override
  List<Object?> get props => [
    id,
    linkId,
    sessionId,
    trigger,
    createdAt,
    durationMs,
    leadMs,
    sha256,
    cipherRef,
    authorDeviceId,
    signature,
    replication,
  ];
}
