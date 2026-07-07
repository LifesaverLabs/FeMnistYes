// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/data/services/sync/voiceprint_sync_handler.dart';
import 'package:saferyes/domain/common.dart';

/// In-memory [SyncTransport]; two instances cross-wired via [peer] emulate
/// the two phones' BLE link (same double as bond_sync_test).
class FakeSyncTransport implements SyncTransport {
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();

  final List<Uint8List> sent = [];
  FakeSyncTransport? peer;
  bool _connected = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;

  @override
  Stream<bool> get connectionStates => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> send(final SealedMessage message) async {
    sent.add(message.bytes);
    peer?._inbound.add(message.bytes);
  }

  void setConnected({required final bool connected}) {
    _connected = connected;
    _connection.add(connected);
  }

  Future<void> dispose() async {
    await _inbound.close();
    await _connection.close();
  }
}

/// Polls [ready] until it returns true or the deadline passes. Fixed
/// event-loop-turn pumping is flaky here: the stores do real file I/O,
/// which under a loaded test machine outlives any fixed number of turns.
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
  // Let the expectations report the actual state.
}

Voiceprint _ownPrint(final List<List<double>> embeddings) =>
    Voiceprint(speaker: Speaker.you, embeddings: embeddings);

void main() {
  final sessionKey = List<int>.generate(32, (final i) => (i * 7) % 256);

  late Directory aliceDir;
  late Directory bobDir;
  late VoiceprintStore aliceStore;
  late VoiceprintStore bobStore;
  late FakeSyncTransport aliceTransport;
  late FakeSyncTransport bobTransport;
  late CoupleSyncService aliceService;
  late CoupleSyncService bobService;
  late CoupleSyncCoordinator aliceCoord;
  late CoupleSyncCoordinator bobCoord;

  setUp(() async {
    aliceDir = await Directory.systemTemp.createTemp('vp_sync_alice');
    bobDir = await Directory.systemTemp.createTemp('vp_sync_bob');
    aliceStore = VoiceprintStore(directoryProvider: () async => aliceDir);
    bobStore = VoiceprintStore(directoryProvider: () async => bobDir);

    aliceTransport = FakeSyncTransport();
    bobTransport = FakeSyncTransport();
    aliceTransport.peer = bobTransport;
    bobTransport.peer = aliceTransport;

    aliceService = CoupleSyncService(
      transport: aliceTransport,
      cipher: SessionCipher(sessionKey),
    );
    bobService = CoupleSyncService(
      transport: bobTransport,
      cipher: SessionCipher(sessionKey),
    );
    aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [VoiceprintSyncHandler(aliceStore)],
    );
    bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [VoiceprintSyncHandler(bobStore)],
    );

    aliceTransport.setConnected(connected: true);
    bobTransport.setConnected(connected: true);
  });

  tearDown(() async {
    await aliceCoord.dispose();
    await bobCoord.dispose();
    await aliceService.dispose();
    await bobService.dispose();
    await aliceTransport.dispose();
    await bobTransport.dispose();
    for (final dir in [aliceDir, bobDir]) {
      if (dir.existsSync()) {
        await dir.delete(recursive: true);
      }
    }
  });

  test("enrolling on one phone lands as the partner's print on the other "
      'phone', () async {
    await aliceStore.save(
      _ownPrint([
        [0.1, 0.2, 0.3],
        [0.4, 0.5, 0.6],
      ]),
    );
    await pumpUntil(() async => (await bobStore.load()).isNotEmpty);

    final bobPrints = await bobStore.load();
    expect(bobPrints, hasLength(1));
    expect(bobPrints.single.speaker, Speaker.partner);
    expect(bobPrints.single.embeddings, [
      [0.1, 0.2, 0.3],
      [0.4, 0.5, 0.6],
    ]);
    // Alice keeps only her own print — the inbound apply on Bob's side never
    // echoes a print back.
    final alicePrints = await aliceStore.load();
    expect(alicePrints, hasLength(1));
    expect(alicePrints.single.speaker, Speaker.you);
  });

  test('both phones end up holding BOTH voices (the margin rule can arm)',
      () async {
    await aliceStore.save(
      _ownPrint([
        [1.0, 0.0],
      ]),
    );
    await bobStore.save(
      _ownPrint([
        [0.0, 1.0],
      ]),
    );
    await pumpUntil(
      () async =>
          (await aliceStore.load()).length == 2 &&
          (await bobStore.load()).length == 2,
    );

    final alicePrints = await aliceStore.load();
    final bobPrints = await bobStore.load();
    expect(
      alicePrints.map((final p) => p.speaker).toSet(),
      {Speaker.you, Speaker.partner},
    );
    expect(
      bobPrints.map((final p) => p.speaker).toSet(),
      {Speaker.you, Speaker.partner},
    );
    // Perspective swap: Alice's "partner" is Bob's own embedding.
    expect(
      alicePrints
          .firstWhere((final p) => p.speaker == Speaker.partner)
          .embeddings,
      [
        [0.0, 1.0],
      ],
    );
  });

  test('a re-enrolment replaces the partner print rather than stacking',
      () async {
    await aliceStore.save(
      _ownPrint([
        [0.1, 0.1],
      ]),
    );
    await pumpUntil(() async => (await bobStore.load()).isNotEmpty);
    await aliceStore.save(
      _ownPrint([
        [0.9, 0.9],
      ]),
    );
    await pumpUntil(() async {
      final prints = await bobStore.load();
      return prints.isNotEmpty && prints.first.embeddings.first[0] == 0.9;
    });

    final bobPrints = await bobStore.load();
    expect(bobPrints, hasLength(1));
    expect(bobPrints.single.embeddings, [
      [0.9, 0.9],
    ]);
  });

  test('a malformed payload is ignored', () async {
    VoiceprintSyncHandler(bobStore).applyRemote(<String, Object?>{
      'embeddings': 'garbage',
    });
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await bobStore.load(), isEmpty);
  });
}
