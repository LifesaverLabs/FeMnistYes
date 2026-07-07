// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/sync/clip_sync_handler.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

/// In-memory [SyncTransport]; two cross-wired instances emulate the BLE link
/// (same double as bond/voiceprint sync tests).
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

Future<void> pumpUntil(
  final Future<bool> Function() ready, {
  final Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (await ready()) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

SealedRecording _meta(final String id) => SealedRecording(
  id: id,
  linkId: 'link-1',
  sessionId: 'session-1',
  trigger: RecordingTrigger.red,
  createdAt: DateTime(2026, 7, 7, 21, 42),
  durationMs: 32000,
  leadMs: 10000,
  sha256: 'unused',
  cipherRef: 'blob-$id',
  authorDeviceId: 'device-a',
  signature: 'sig',
  replication: ReplicationState.mirrored,
);

void main() {
  final sessionKey = List<int>.generate(32, (final i) => (i * 7) % 256);
  final clipKey = List<int>.generate(32, (final i) => (i * 3) % 256);

  test('the own-copy delete round trip: request over the link, partner '
      'agrees, both reach gone with both stores empty', () async {
    final aliceStore = InMemoryRecordingStore();
    final bobStore = InMemoryRecordingStore();
    final cipher = ClipCipher(clipKey);
    final sealed = await cipher.encrypt(List<int>.filled(320, 5));
    for (final store in [aliceStore, bobStore]) {
      await store.putMetadata(_meta('clip-1'));
      await store.putBlob('blob-clip-1', sealed);
    }

    final alice = ClipCubit(store: aliceStore, cipher: cipher);
    final bob = ClipCubit(store: bobStore, cipher: cipher);
    await pumpUntil(() async => alice.state.hasClip && bob.state.hasClip);

    final aliceTransport = FakeSyncTransport();
    final bobTransport = FakeSyncTransport();
    aliceTransport.peer = bobTransport;
    bobTransport.peer = aliceTransport;
    final aliceService = CoupleSyncService(
      transport: aliceTransport,
      cipher: SessionCipher(sessionKey),
    );
    final bobService = CoupleSyncService(
      transport: bobTransport,
      cipher: SessionCipher(sessionKey),
    );
    final aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [ClipSyncHandler(alice)],
    );
    final bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [ClipSyncHandler(bob)],
    );
    aliceTransport.setConnected(connected: true);
    bobTransport.setConnected(connected: true);

    // Alice deletes her copy — Bob's phone surfaces the request but his
    // copy is untouched until HE agrees.
    await alice.delSend();
    await pumpUntil(() async => bob.state.partnerDeleteRequested);
    expect(await aliceStore.getMetadata('clip-1'), isNull);
    expect(await bobStore.getMetadata('clip-1'), isNotNull);
    expect(alice.state.stage, ClipStage.delSent);

    // Bob agrees: his copy goes, and Alice's phone reaches gone.
    await bob.agreeToPartnerDelete();
    await pumpUntil(() async => alice.state.stage == ClipStage.gone);
    expect(await bobStore.getMetadata('clip-1'), isNull);
    expect(bob.state.stage, ClipStage.gone);
    expect(alice.state.stage, ClipStage.gone);

    await aliceCoord.dispose();
    await bobCoord.dispose();
    await aliceService.dispose();
    await bobService.dispose();
    await aliceTransport.dispose();
    await bobTransport.dispose();
    await alice.close();
    await bob.close();
  });
}
