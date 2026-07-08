// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:saferyes/features/recordings/models/sealed_recording.dart';

/// See `docs/sealed_recording_sync.md`. The chunked, resumable transfer seam
/// that carries a sealed recording to the partner phone so both hold an equal
/// copy.
///
/// The real implementation (`CoupleSyncRecordingReplicator`) frames the
/// recording as a signed `recording_manifest` plus ordered, individually
/// AES-256-GCM-sealed `recording_chunk`s over the pairing channel, with
/// `recording_ack` / `recording_resume` for backpressure and reconnect.
abstract interface class RecordingReplicator {
  /// Sends [recording] and its already-encrypted [encryptedBytes] to the
  /// partner. Completes when the partner has acknowledged a verified copy
  /// (its SHA-256 rehashes to [SealedRecording.sha256]); until then the clip
  /// stays [ReplicationState.replicating] on the sealing phone.
  Future<void> replicate(
    final SealedRecording recording,
    final Uint8List encryptedBytes,
  );

  /// Recordings fully received from the partner (manifest verified + bytes
  /// rehashed). The receiving side stores the blob, ledgers its own
  /// `clipSealed`, and marks the clip [ReplicationState.mirrored].
  Stream<ReceivedRecording> get incoming;

  Future<void> dispose();
}

/// A recording that arrived from the partner, with its verified ciphertext.
class ReceivedRecording {
  const ReceivedRecording({
    required this.metadata,
    required this.encryptedBytes,
  });

  final SealedRecording metadata;
  final Uint8List encryptedBytes;
}
