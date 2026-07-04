// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

/// [RecordingStore] backed by the SQLCipher-encrypted drift database — clips
/// survive restarts, encrypted at rest (see `docs/sealed_recording_sync.md`).
/// Metadata rides in `recording_metas` (the full record as JSON, with linkId +
/// cipherRef lifted out for querying); the encrypted audio lives in
/// `recording_blobs`.
class DriftRecordingStore implements RecordingStore {
  DriftRecordingStore(this._db);

  final AppDatabase _db;

  @override
  Future<void> putMetadata(final SealedRecording recording) => _db
      .into(_db.recordingMetas)
      .insertOnConflictUpdate(
        RecordingMetasCompanion.insert(
          id: recording.id,
          linkId: recording.linkId,
          cipherRef: recording.cipherRef,
          metaJson: jsonEncode(recording.toJson()),
        ),
      );

  @override
  Future<SealedRecording?> getMetadata(final String id) async {
    final row = await (_db.select(
      _db.recordingMetas,
    )..where((final t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _decode(row.metaJson);
  }

  @override
  Future<List<SealedRecording>> list() async {
    final rows = await _db.select(_db.recordingMetas).get();
    return rows.map((final r) => _decode(r.metaJson)).toList();
  }

  @override
  Future<void> putBlob(
    final String cipherRef,
    final Uint8List encryptedBytes,
  ) => _db
      .into(_db.recordingBlobs)
      .insertOnConflictUpdate(
        RecordingBlobsCompanion.insert(
          cipherRef: cipherRef,
          bytes: encryptedBytes,
        ),
      );

  @override
  Future<Uint8List?> getBlob(final String cipherRef) async {
    final row = await (_db.select(
      _db.recordingBlobs,
    )..where((final t) => t.cipherRef.equals(cipherRef))).getSingleOrNull();
    return row?.bytes;
  }

  @override
  Future<void> delete({
    required final String id,
    required final String cipherRef,
  }) async {
    await (_db.delete(
      _db.recordingMetas,
    )..where((final t) => t.id.equals(id))).go();
    await (_db.delete(
      _db.recordingBlobs,
    )..where((final t) => t.cipherRef.equals(cipherRef))).go();
  }

  @override
  Future<void> deleteAllForLink(final String linkId) async {
    final metas = await (_db.select(
      _db.recordingMetas,
    )..where((final t) => t.linkId.equals(linkId))).get();
    for (final meta in metas) {
      await (_db.delete(
        _db.recordingBlobs,
      )..where((final t) => t.cipherRef.equals(meta.cipherRef))).go();
    }
    await (_db.delete(
      _db.recordingMetas,
    )..where((final t) => t.linkId.equals(linkId))).go();
  }

  SealedRecording _decode(final String metaJson) =>
      SealedRecording.fromJson(jsonDecode(metaJson) as Map<String, Object?>);
}
