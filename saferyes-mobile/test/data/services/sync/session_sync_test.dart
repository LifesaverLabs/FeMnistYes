// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/sync/session_sync_handler.dart';

/// In-memory [SyncTransport]; two instances cross-wired via [peer] emulate
/// the two phones' BLE link.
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

Future<void> pump([final int turns = 8]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final sessionKey = List<int>.generate(32, (final i) => (i * 7) % 256);
  final DateTime t0 = DateTime(2026, 7, 3, 22);

  late FakeSyncTransport aliceTransport;
  late FakeSyncTransport bobTransport;
  late CoupleSyncService aliceService;
  late CoupleSyncService bobService;
  late SessionCubit aliceCubit;
  late SessionCubit bobCubit;
  late CoupleSyncCoordinator aliceCoord;
  late CoupleSyncCoordinator bobCoord;

  setUp(() {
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

    aliceCubit = SessionCubit(
      clock: FixedClock(t0),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );
    bobCubit = SessionCubit(
      clock: FixedClock(t0),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );
    aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [SessionSyncHandler(aliceCubit)],
    );
    bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [SessionSyncHandler(bobCubit)],
    );

    aliceTransport.setConnected(connected: true);
    bobTransport.setConnected(connected: true);

    // Both phones are in a live session.
    aliceCubit.startQuick();
    bobCubit.startQuick();
  });

  tearDown(() async {
    await aliceCoord.dispose();
    await bobCoord.dispose();
    await aliceService.dispose();
    await bobService.dispose();
    await aliceCubit.close();
    await bobCubit.close();
    await aliceTransport.dispose();
    await bobTransport.dispose();
  });

  test('a red spoken on Alice stops Bob as a partner-called red', () async {
    aliceCubit.speakRed(Speaker.you);
    await pump();

    expect(bobCubit.state.stopped, isTrue);
    expect(bobCubit.state.stopBy, Speaker.partner);
  });

  test('applying a partner safeword does not echo back (no loop)', () async {
    aliceCubit.speakRed(Speaker.you);
    await pump();

    // Alice broadcast exactly once; Bob applied it and never echoed back.
    expect(aliceTransport.sent.length, 1);
    expect(bobTransport.sent, isEmpty);

    // Let it settle further — still no ping-pong.
    await pump(20);
    expect(aliceTransport.sent.length, 1);
    expect(bobTransport.sent, isEmpty);
  });

  test('a green spoken on Alice lifts as a partner green on Bob', () async {
    aliceCubit.speakGo(Speaker.you);
    await pump();

    // A green raises the grade one step (2 → 3) and flashes green.
    expect(bobCubit.state.gradeIndex, 3);
    expect(bobCubit.state.flash, SyFlash.green);
  });

  test(
    'a yellow spoken on Alice opens a partner-owned caution on Bob',
    () async {
      aliceCubit.speakYellow(Speaker.you);
      await pump();

      expect(bobCubit.state.cautionActive, isTrue);
      expect(bobCubit.state.cautionBy, Speaker.partner);
      expect(bobCubit.state.gradeIndex, 0); // a yellow costs two grade steps
      expect(bobCubit.state.flash, SyFlash.yellow);
    },
  );

  test('sync is bidirectional (a red on Bob stops Alice)', () async {
    bobCubit.speakRed(Speaker.you);
    await pump();

    expect(aliceCubit.state.stopped, isTrue);
    expect(aliceCubit.state.stopBy, Speaker.partner);
    expect(bobTransport.sent.length, 1);
    expect(aliceTransport.sent, isEmpty);
  });
}
