// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:saferyes/features/recordings/models/sealed_recording.dart';

/// Design stub — see `docs/sealed_recording_sync.md`. Persistence seam for
/// sealed recordings: metadata plus the encrypted audio blob. The real
/// implementation stores metadata in the SQLCipher database and the blob under
/// [SealedRecording.cipherRef] (never a loose file), so raw disk access yields
/// only ciphertext. Not yet wired.
abstract interface class RecordingStore {
  /// Upserts a recording's metadata.
  Future<void> putMetadata(final SealedRecording recording);

  /// Metadata for [id], or null when unknown.
  Future<SealedRecording?> getMetadata(final String id);

  /// All known recordings (metadata only — no audio decrypted).
  Future<List<SealedRecording>> list();

  /// Stores the already-encrypted audio bytes under [cipherRef].
  Future<void> putBlob(final String cipherRef, final Uint8List encryptedBytes);

  /// The encrypted audio bytes for [cipherRef], or null when absent.
  Future<Uint8List?> getBlob(final String cipherRef);

  /// Destroys this device's copy — metadata and blob — of one clip. Always a
  /// LOCAL operation: it never touches the partner's copy. Used for a single
  /// clip delete and as the primitive the journal-entry cascade composes (§7).
  /// The ledger entries recording that this clip existed and was deleted are
  /// kept elsewhere and are not this store's concern.
  Future<void> delete({
    required final String id,
    required final String cipherRef,
  });

  /// Destroys this device's copies of EVERY clip belonging to [linkId] —
  /// "delete the entire relationship history of this partnered link from my
  /// phone" (§7). Local only; the partner's copies are untouched.
  Future<void> deleteAllForLink(final String linkId);
}

/// In-memory [RecordingStore] for tests and the design stub. Holds ciphertext
/// exactly as a real store would; it just never touches disk.
class InMemoryRecordingStore implements RecordingStore {
  final Map<String, SealedRecording> _metadata = {};
  final Map<String, Uint8List> _blobs = {};

  @override
  Future<void> putMetadata(final SealedRecording recording) async =>
      _metadata[recording.id] = recording;

  @override
  Future<SealedRecording?> getMetadata(final String id) async => _metadata[id];

  @override
  Future<List<SealedRecording>> list() async => _metadata.values.toList();

  @override
  Future<void> putBlob(
    final String cipherRef,
    final Uint8List encryptedBytes,
  ) async => _blobs[cipherRef] = encryptedBytes;

  @override
  Future<Uint8List?> getBlob(final String cipherRef) async => _blobs[cipherRef];

  @override
  Future<void> delete({
    required final String id,
    required final String cipherRef,
  }) async {
    _metadata.remove(id);
    _blobs.remove(cipherRef);
  }

  @override
  Future<void> deleteAllForLink(final String linkId) async {
    final doomed = _metadata.values
        .where((final r) => r.linkId == linkId)
        .toList();
    for (final r in doomed) {
      _metadata.remove(r.id);
      _blobs.remove(r.cipherRef);
    }
  }
}
