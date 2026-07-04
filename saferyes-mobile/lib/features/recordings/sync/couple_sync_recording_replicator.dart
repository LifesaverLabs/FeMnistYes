// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_replicator.dart';

/// A [RecordingReplicator] that carries a sealed clip to the partner over
/// [CoupleSyncService] (see `docs/sealed_recording_sync.md` §6).
///
/// The clip's already-encrypted bytes are framed as a signed `recording_manifest`
/// (metadata + size + a transport hash of the ciphertext) followed by ordered
/// `recording_chunk`s, each enqueued through `CoupleSyncService.enqueue` — so
/// every frame is AES-256-GCM-sealed and device-signed by the transport, exactly
/// like every other envelope. The receiver reassembles, verifies the ciphertext
/// hash, emits the clip on [incoming], and `recording_ack`s; a missing-chunk
/// `recording_resume` lets a dropped BLE link resume rather than restart.
///
/// The transport hash proves the *blob arrived intact*; the audio-content tamper
/// anchor ([SealedRecording.sha256], of the plaintext) is verified later, after
/// decryption, and is out of scope here.
class CoupleSyncRecordingReplicator implements RecordingReplicator {
  CoupleSyncRecordingReplicator(
    final CoupleSyncService service, {
    final int chunkSize = 8192,
  }) : _service = service,
       _chunkSize = chunkSize {
    _subscription = _service.inbound.listen(_onInbound);
  }

  static const String typeManifest = 'recording_manifest';
  static const String typeChunk = 'recording_chunk';
  static const String typeAck = 'recording_ack';
  static const String typeResume = 'recording_resume';

  final CoupleSyncService _service;
  final int _chunkSize;

  StreamSubscription<SyncEnvelope>? _subscription;
  final StreamController<ReceivedRecording> _incoming =
      StreamController<ReceivedRecording>.broadcast();

  /// Receiver side: partially-assembled inbound clips, by recording id.
  final Map<String, _Incoming> _inbound = {};

  /// Sender side: bytes + completer kept until the partner acks, so a resume
  /// request can be answered without re-reading the source.
  final Map<String, _Outbound> _outbound = {};

  @override
  Stream<ReceivedRecording> get incoming => _incoming.stream;

  @override
  Future<void> replicate(
    final SealedRecording recording,
    final Uint8List encryptedBytes,
  ) async {
    final int chunks = max(1, (encryptedBytes.length / _chunkSize).ceil());
    final completer = Completer<void>();
    _outbound[recording.id] = _Outbound(encryptedBytes, chunks, completer);

    await _service.enqueue(typeManifest, {
      'recording': recording.toJson(),
      'size': encryptedBytes.length,
      'chunkSize': _chunkSize,
      'chunks': chunks,
      'blobSha256': sha256.convert(encryptedBytes).toString(),
    });
    for (var i = 0; i < chunks; i++) {
      await _sendChunk(recording.id, i);
    }
    return completer.future;
  }

  Future<void> _sendChunk(final String id, final int index) async {
    final out = _outbound[id];
    if (out == null) {
      return;
    }
    final int start = index * _chunkSize;
    final int end = min(start + _chunkSize, out.bytes.length);
    await _service.enqueue(typeChunk, {
      'id': id,
      'index': index,
      'data': base64Encode(out.bytes.sublist(start, end)),
    });
  }

  Future<void> _onInbound(final SyncEnvelope envelope) async {
    switch (envelope.type) {
      case typeManifest:
        _onManifest(envelope.payload);
      case typeChunk:
        await _onChunk(envelope.payload);
      case typeAck:
        _onAck(envelope.payload);
      case typeResume:
        await _onResume(envelope.payload);
    }
  }

  void _onManifest(final Map<String, Object?> payload) {
    final recording = SealedRecording.fromJson(
      payload['recording']! as Map<String, Object?>,
    );
    _inbound[recording.id] = _Incoming(
      metadata: recording,
      chunks: payload['chunks']! as int,
      blobSha256: payload['blobSha256']! as String,
    );
  }

  Future<void> _onChunk(final Map<String, Object?> payload) async {
    final String id = payload['id']! as String;
    final incoming = _inbound[id];
    if (incoming == null) {
      return; // Chunk without a manifest — drop; a resume will recover it.
    }
    incoming.received[payload['index']! as int] = base64Decode(
      payload['data']! as String,
    );
    if (incoming.received.length < incoming.chunks) {
      return;
    }
    // All chunks present: assemble in order and verify the transport hash.
    final builder = BytesBuilder(copy: false);
    for (var i = 0; i < incoming.chunks; i++) {
      builder.add(incoming.received[i]!);
    }
    final assembled = builder.toBytes();
    _inbound.remove(id);
    if (sha256.convert(assembled).toString() != incoming.blobSha256) {
      await _service.enqueue(typeAck, {
        'id': id,
        'ok': false,
        'reason': 'hash',
      });
      return;
    }
    _incoming.add(
      ReceivedRecording(metadata: incoming.metadata, encryptedBytes: assembled),
    );
    await _service.enqueue(typeAck, {'id': id, 'ok': true});
  }

  void _onAck(final Map<String, Object?> payload) {
    final String id = payload['id']! as String;
    final out = _outbound.remove(id);
    if (out == null || out.completer.isCompleted) {
      return;
    }
    if (payload['ok'] == true) {
      out.completer.complete();
    } else {
      out.completer.completeError(
        StateError('Partner rejected clip $id: ${payload['reason']}'),
      );
    }
  }

  Future<void> _onResume(final Map<String, Object?> payload) async {
    final String id = payload['id']! as String;
    if (!_outbound.containsKey(id)) {
      return;
    }
    final missing = (payload['missing']! as List<Object?>).cast<int>();
    for (final index in missing) {
      await _sendChunk(id, index);
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _incoming.close();
  }
}

class _Incoming {
  _Incoming({
    required this.metadata,
    required this.chunks,
    required this.blobSha256,
  });

  final SealedRecording metadata;
  final int chunks;
  final String blobSha256;
  final Map<int, Uint8List> received = {};
}

class _Outbound {
  _Outbound(this.bytes, this.chunks, this.completer);

  final Uint8List bytes;
  final int chunks;
  final Completer<void> completer;
}
