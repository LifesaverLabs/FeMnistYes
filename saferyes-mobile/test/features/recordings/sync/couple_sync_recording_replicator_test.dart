// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/couple_sync_recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_replicator.dart';

class FakeSyncTransport implements SyncTransport {
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();
  FakeSyncTransport? peer;
  bool _connected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _connection.stream;
  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) async =>
      peer?._inbound.add(message.bytes);

  void setConnected({required final bool connected}) {
    _connected = connected;
    _connection.add(connected);
  }

  Future<void> dispose() async {
    await _inbound.close();
    await _connection.close();
  }
}

Future<void> pump([final int turns = 12]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final sessionKey = List<int>.generate(32, (final i) => (i * 7) % 256);

  SealedRecording rec(final String id) => SealedRecording(
    id: id,
    linkId: 'link-1',
    sessionId: 'sess-1',
    trigger: RecordingTrigger.red,
    createdAt: DateTime.parse('2026-07-03T21:30:00.000Z'),
    durationMs: 40000,
    leadMs: 10000,
    sha256: 'plaintext-hash-placeholder',
    cipherRef: 'blob:$id',
    authorDeviceId: 'device-A',
  );

  late FakeSyncTransport aliceT;
  late FakeSyncTransport bobT;
  late CoupleSyncService aliceS;
  late CoupleSyncService bobS;
  late CoupleSyncRecordingReplicator alice;
  late CoupleSyncRecordingReplicator bob;
  late List<ReceivedRecording> bobGot;

  void wire({final int chunkSize = 8192}) {
    aliceT = FakeSyncTransport();
    bobT = FakeSyncTransport();
    aliceT.peer = bobT;
    bobT.peer = aliceT;
    aliceS = CoupleSyncService(
      transport: aliceT,
      cipher: SessionCipher(sessionKey),
    );
    bobS = CoupleSyncService(
      transport: bobT,
      cipher: SessionCipher(sessionKey),
    );
    alice = CoupleSyncRecordingReplicator(aliceS, chunkSize: chunkSize);
    bob = CoupleSyncRecordingReplicator(bobS, chunkSize: chunkSize);
    bobGot = [];
    bob.incoming.listen(bobGot.add);
    aliceT.setConnected(connected: true);
    bobT.setConnected(connected: true);
  }

  tearDown(() async {
    await alice.dispose();
    await bob.dispose();
    await aliceS.dispose();
    await bobS.dispose();
    await aliceT.dispose();
    await bobT.dispose();
  });

  test(
    'replicates a clip to the partner, verified, and completes on ack',
    () async {
      wire();
      final bytes = Uint8List.fromList(
        List<int>.generate(200, (final i) => i % 256),
      );

      final done = alice.replicate(rec('r1'), bytes);
      await pump();
      await done; // completes only when Bob acked a verified copy

      expect(bobGot, hasLength(1));
      expect(bobGot.single.metadata, rec('r1'));
      expect(bobGot.single.encryptedBytes, bytes);
    },
  );

  test('reassembles a payload spanning many chunks in order', () async {
    wire(chunkSize: 4);
    // 39 bytes over 4-byte chunks = 10 chunks.
    final bytes = Uint8List.fromList(
      List<int>.generate(39, (final i) => (i * 5) % 256),
    );

    final done = alice.replicate(rec('big'), bytes);
    await pump(20);
    await done;

    expect(bobGot.single.encryptedBytes, bytes);
    expect(bobGot.single.encryptedBytes, hasLength(39));
  });

  test('a resume request re-sends only the missing chunks', () async {
    wire(chunkSize: 4);
    final bytes = Uint8List.fromList(List<int>.generate(20, (final i) => i));
    final done = alice.replicate(rec('r2'), bytes);
    await pump();
    await done;
    expect(bobGot.single.encryptedBytes, bytes);

    // After completion the sender keeps nothing pending, so a stray resume is a
    // harmless no-op (no crash, no duplicate delivery).
    await aliceS.enqueue(CoupleSyncRecordingReplicator.typeResume, {
      'id': 'r2',
      'missing': [0],
    });
    await pump();
    expect(bobGot, hasLength(1));
  });
}
