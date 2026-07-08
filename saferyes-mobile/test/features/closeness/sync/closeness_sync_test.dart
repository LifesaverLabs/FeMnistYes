// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';
import 'package:saferyes/features/closeness/sync/closeness_sync_handler.dart';

/// In-memory [SyncTransport]; two cross-wired instances emulate the two
/// phones' link (same double as bond/clip sync tests). [sent] records every
/// outbound frame so the no-echo assertions can count broadcasts.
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

void main() {
  final sessionKey = List<int>.generate(32, (final i) => (i * 7) % 256);
  final sentAt = DateTime(2026, 7, 7, 21, 30);

  late FakeSyncTransport aliceTransport;
  late FakeSyncTransport bobTransport;
  late CoupleSyncService aliceService;
  late CoupleSyncService bobService;
  late ClosenessCubit alice;
  late ClosenessCubit bob;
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

    alice = ClosenessCubit(clock: FixedClock(sentAt));
    bob = ClosenessCubit(clock: FixedClock(sentAt));
    aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [ClosenessSyncHandler(alice)],
    );
    bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [ClosenessSyncHandler(bob)],
    );

    aliceTransport.setConnected(connected: true);
    bobTransport.setConnected(connected: true);
  });

  tearDown(() async {
    await aliceCoord.dispose();
    await bobCoord.dispose();
    await aliceService.dispose();
    await bobService.dispose();
    await alice.close();
    await bob.close();
    await aliceTransport.dispose();
    await bobTransport.dispose();
  });

  test('a sent signal lands as the PARTNER fields on the other phone, with '
      "the receiver's own dial untouched", () async {
    alice
      ..open()
      ..wantTap(ClosenessWant.more)
      ..toggleCue(1)
      ..toggleCue(3)
      ..toggleDay('Fri')
      ..toggleDay('Mon')
      ..send();
    await pumpUntil(() async => bob.state.hasPartnerSignal);

    // Bob sees Alice's signal, perspective-swapped into the partner fields.
    expect(bob.state.partnerWant, ClosenessWant.more);
    expect(bob.state.partnerCues, [1, 3]);
    expect(bob.state.partnerDays, ['Fri', 'Mon']);
    expect(bob.state.partnerSharedAt, sentAt);

    // Bob's OWN dial is untouched — the delivery never edits his side.
    expect(bob.state.want, ClosenessWant.none);
    expect(bob.state.cues, isEmpty);
    expect(bob.state.zones, isEmpty);
    expect(bob.state.done, isFalse);
  });

  test('drafting never leaves the phone: nothing is broadcast until send',
      () async {
    alice
      ..open()
      ..wantTap(ClosenessWant.less)
      ..toggleCue(2);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(aliceTransport.sent, isEmpty);
    expect(bob.state.hasPartnerSignal, isFalse);
  });

  test('applying the inbound signal does not echo back (no loop)', () async {
    alice
      ..wantTap(ClosenessWant.same)
      ..send();
    await pumpUntil(() async => bob.state.hasPartnerSignal);

    // Let it settle: Alice sent exactly once; Bob (nothing sent himself)
    // broadcast nothing, and Alice's partner fields stay null.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(aliceTransport.sent.length, 1);
    expect(bobTransport.sent, isEmpty);
    expect(alice.state.partnerWant, isNull);
    expect(alice.state.partnerCues, isNull);
    expect(alice.state.partnerDays, isNull);
    expect(alice.state.hasPartnerSignal, isFalse);
  });

  test('both directions carry independently when both partners have sent',
      () async {
    alice
      ..wantTap(ClosenessWant.more)
      ..send();
    bob
      ..wantTap(ClosenessWant.less)
      ..toggleDay('Sat')
      ..send();
    await pumpUntil(
      () async => alice.state.hasPartnerSignal && bob.state.hasPartnerSignal,
    );

    expect(alice.state.partnerWant, ClosenessWant.less);
    expect(alice.state.partnerDays, ['Sat']);
    expect(alice.state.want, ClosenessWant.more, reason: 'own dial untouched');
    expect(bob.state.partnerWant, ClosenessWant.more);
    expect(bob.state.want, ClosenessWant.less, reason: 'own dial untouched');
  });

  test('malformed payloads are ignored, never applied and never thrown',
      () async {
    await aliceService.enqueue(ClosenessSyncHandler.kType, <String, Object?>{
      'want': 42, // not a want name
      'cues': [1],
      'days': ['Mon'],
    });
    await aliceService.enqueue(ClosenessSyncHandler.kType, <String, Object?>{
      'want': 'shrug', // not in the want vocabulary
      'cues': [1],
      'days': ['Mon'],
    });
    await aliceService.enqueue(ClosenessSyncHandler.kType, <String, Object?>{
      'want': 'more',
      'cues': ['one'], // cue indices must be ints
      'days': ['Mon'],
    });
    await aliceService.enqueue(ClosenessSyncHandler.kType, <String, Object?>{
      'want': 'more',
      'cues': [1],
      'days': [7], // days must be strings
    });
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bob.state.hasPartnerSignal, isFalse);
    expect(bob.state.partnerWant, isNull);
    expect(bob.state.partnerCues, isNull);
    expect(bob.state.partnerDays, isNull);
  });

  test('a missing sharedAt still delivers (null partnerSharedAt)', () async {
    await aliceService.enqueue(ClosenessSyncHandler.kType, <String, Object?>{
      'want': 'same',
      'cues': <int>[],
      'days': <String>[],
    });
    await pumpUntil(() async => bob.state.hasPartnerSignal);

    expect(bob.state.partnerWant, ClosenessWant.same);
    expect(bob.state.partnerSharedAt, isNull);
  });
}
