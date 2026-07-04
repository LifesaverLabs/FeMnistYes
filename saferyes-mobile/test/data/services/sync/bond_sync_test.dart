// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/sync/bond_sync_handler.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

/// A clean green end grows the streak by one (spec 07 §4.2) — the local
/// mutation the tests use to originate a genuine greens change.
const SessionEndOutcome _cleanGreen = SessionEndOutcome(
  wasRed: false,
  yellowOpen: false,
  practice: false,
);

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

  late FakeSyncTransport aliceTransport;
  late FakeSyncTransport bobTransport;
  late CoupleSyncService aliceService;
  late CoupleSyncService bobService;
  late BondCubit aliceCubit;
  late BondCubit bobCubit;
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

    aliceCubit = BondCubit();
    bobCubit = BondCubit();
    aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [BondSyncHandler(aliceCubit)],
    );
    bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [BondSyncHandler(bobCubit)],
    );

    aliceTransport.setConnected(connected: true);
    bobTransport.setConnected(connected: true);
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

  test('a greens change on one phone appears on the partner', () async {
    aliceCubit.applySessionEnd(_cleanGreen); // 4 → 5
    await pump();

    expect(aliceCubit.state.greens, 5);
    expect(bobCubit.state.greens, 5);
  });

  test('sync is bidirectional', () async {
    bobCubit.applySessionEnd(_cleanGreen); // 4 → 5
    await pump();

    expect(bobCubit.state.greens, 5);
    expect(aliceCubit.state.greens, 5);
  });

  test('applying a partner change does not echo back (no loop)', () async {
    aliceCubit.applySessionEnd(_cleanGreen); // 4 → 5
    await pump();

    // Alice sent exactly once; Bob applied it and never echoed anything back.
    expect(aliceTransport.sent.length, 1);
    expect(bobTransport.sent, isEmpty);
    expect(bobCubit.state.greens, 5);

    // Let it settle further — still no ping-pong.
    await pump(20);
    expect(aliceTransport.sent.length, 1);
    expect(bobTransport.sent, isEmpty);
  });
}
