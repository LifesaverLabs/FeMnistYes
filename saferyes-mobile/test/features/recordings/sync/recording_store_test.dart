// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

void main() {
  SealedRecording rec(final String id, final String linkId) => SealedRecording(
    id: id,
    linkId: linkId,
    sessionId: 'sess-$id',
    trigger: RecordingTrigger.yellow,
    createdAt: DateTime.parse('2026-07-03T21:30:00.000Z'),
    durationMs: 40000,
    leadMs: 10000,
    sha256: 'h-$id',
    cipherRef: 'blob-$id',
    authorDeviceId: 'device-A',
  );

  Future<InMemoryRecordingStore> seeded() async {
    final store = InMemoryRecordingStore();
    for (final r in [rec('1', 'A'), rec('2', 'A'), rec('3', 'B')]) {
      await store.putMetadata(r);
      await store.putBlob(r.cipherRef, Uint8List.fromList([1, 2, 3]));
    }
    return store;
  }

  test(
    'unilateral single delete removes only that clip and its blob',
    () async {
      final store = await seeded();
      await store.delete(id: '1', cipherRef: 'blob-1');

      expect(await store.getMetadata('1'), isNull);
      expect(await store.getBlob('blob-1'), isNull);
      // Siblings untouched.
      expect(await store.getMetadata('2'), isNotNull);
      expect(await store.getBlob('blob-3'), isNotNull);
    },
  );

  test(
    'deleteAllForLink wipes the whole relationship history for that link',
    () async {
      final store = await seeded();
      await store.deleteAllForLink('A');

      // Every clip for link A (and its audio) is gone.
      expect(await store.getMetadata('1'), isNull);
      expect(await store.getMetadata('2'), isNull);
      expect(await store.getBlob('blob-1'), isNull);
      expect(await store.getBlob('blob-2'), isNull);
      // The other link's clip is untouched — this is a local, scoped delete.
      final remaining = await store.list();
      expect(remaining.map((final r) => r.id), ['3']);
      expect(await store.getBlob('blob-3'), isNotNull);
    },
  );
}
