// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/drift_recording_store.dart';

void main() {
  late AppDatabase db;
  late DriftRecordingStore store;

  SealedRecording rec(final String id, final String linkId) => SealedRecording(
    id: id,
    linkId: linkId,
    sessionId: 'sess-$id',
    trigger: RecordingTrigger.red,
    createdAt: DateTime.parse('2026-07-03T21:30:00.000Z'),
    durationMs: 40000,
    leadMs: 10000,
    sha256: 'h-$id',
    cipherRef: 'blob-$id',
    authorDeviceId: 'device-A',
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftRecordingStore(db);
  });
  tearDown(() => db.close());

  test('metadata + blob round-trip and survive as separate rows', () async {
    final r = rec('1', 'A');
    await store.putMetadata(r);
    await store.putBlob(r.cipherRef, Uint8List.fromList([1, 2, 3, 4]));

    expect(await store.getMetadata('1'), r);
    expect(await store.getBlob('blob-1'), Uint8List.fromList([1, 2, 3, 4]));
    expect(await store.getMetadata('missing'), isNull);
  });

  test('list returns all stored metadata', () async {
    await store.putMetadata(rec('1', 'A'));
    await store.putMetadata(rec('2', 'B'));
    final all = await store.list();
    expect(all.map((final r) => r.id).toSet(), {'1', '2'});
  });

  test('delete removes only that clip and its blob', () async {
    await store.putMetadata(rec('1', 'A'));
    await store.putBlob('blob-1', Uint8List.fromList([9]));
    await store.putMetadata(rec('2', 'A'));
    await store.putBlob('blob-2', Uint8List.fromList([8]));

    await store.delete(id: '1', cipherRef: 'blob-1');
    expect(await store.getMetadata('1'), isNull);
    expect(await store.getBlob('blob-1'), isNull);
    expect(await store.getMetadata('2'), isNotNull);
    expect(await store.getBlob('blob-2'), isNotNull);
  });

  test('deleteAllForLink wipes that link only', () async {
    for (final r in [rec('1', 'A'), rec('2', 'A'), rec('3', 'B')]) {
      await store.putMetadata(r);
      await store.putBlob(r.cipherRef, Uint8List.fromList([0]));
    }
    await store.deleteAllForLink('A');

    expect((await store.list()).map((final r) => r.id), ['3']);
    expect(await store.getBlob('blob-1'), isNull);
    expect(await store.getBlob('blob-2'), isNull);
    expect(await store.getBlob('blob-3'), isNotNull);
  });
}
