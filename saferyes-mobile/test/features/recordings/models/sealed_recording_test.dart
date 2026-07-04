// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/recordings/models/sealed_recording.dart';

void main() {
  SealedRecording sample() => SealedRecording(
    id: 'rec-1',
    linkId: 'link-7',
    sessionId: 'sess-9',
    trigger: RecordingTrigger.red,
    createdAt: DateTime.parse('2026-07-03T21:30:00.000Z'),
    durationMs: 40000,
    leadMs: 10000,
    sha256: 'abc123',
    cipherRef: 'blob:rec-1',
    authorDeviceId: 'device-A',
    signature: 'sig',
    replication: ReplicationState.mirrored,
  );

  test('JSON round-trip preserves every field', () {
    final restored = SealedRecording.fromJson(sample().toJson());
    expect(restored, sample());
  });

  test(
    'signedFields excludes the local replication view and the signature',
    () {
      final fields = sample().signedFields();
      expect(fields.containsKey('replication'), isFalse);
      expect(fields.containsKey('signature'), isFalse);
      // Provenance the signature must cover, including the pre-roll length.
      expect(fields['sha256'], 'abc123');
      expect(fields['leadMs'], 10000);
      expect(fields['durationMs'], 40000);
    },
  );

  test('leadMs records the pre-safeword portion of a lead+tail clip', () {
    final r = sample();
    // 10s pre-roll + 30s tail = 40s total, contiguous.
    expect(r.leadMs, 10000);
    expect(r.durationMs - r.leadMs, 30000);
  });

  test('copyWith only changes signature / replication view', () {
    final updated = sample().copyWith(replication: ReplicationState.localOnly);
    expect(updated.replication, ReplicationState.localOnly);
    expect(updated.signedFields(), sample().signedFields());
  });
}
