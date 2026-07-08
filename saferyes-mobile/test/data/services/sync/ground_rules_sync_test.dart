// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/sync/ground_rules_sync_handler.dart';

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
  late GroundRulesCubit aliceCubit;
  late GroundRulesCubit bobCubit;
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

    // Real clocks (not the bare-demo 'today' fallback) so the ceremony
    // stamps a genuine confirm date that must match on both phones.
    aliceCubit = GroundRulesCubit(clock: FixedClock(DateTime(2026, 7, 7)));
    bobCubit = GroundRulesCubit(clock: FixedClock(DateTime(2026, 7, 7)));
    aliceCoord = CoupleSyncCoordinator(
      service: aliceService,
      handlers: [GroundRulesSyncHandler(aliceCubit)],
    );
    bobCoord = CoupleSyncCoordinator(
      service: bobService,
      handlers: [GroundRulesSyncHandler(bobCubit)],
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

  /// Alice edits a rule in and sends it — the outbound half of the ceremony.
  Future<void> aliceEditsAndSends(final String rule) async {
    aliceCubit
      ..newRuleChanged(rule)
      ..addRule()
      ..send();
    await pump();
  }

  group('proposal (spec 07 §4.19 — nothing changes until the partner '
      'confirms)', () {
    test('an unsent edit stays on this phone — nothing is broadcast', () async {
      aliceCubit
        ..newRuleChanged('No phones in the room')
        ..addRule();
      await pump();

      expect(aliceTransport.sent, isEmpty);
      expect(bobCubit.state.rules, groundRulesDefaultRules);
      expect(bobCubit.state.incomingProposal, isNull);
    });

    test('send surfaces a proposal on the partner; their rules are '
        'untouched', () async {
      await aliceEditsAndSends('No phones in the room');

      expect(aliceCubit.state.awaitingPartner, isTrue);
      expect(
        bobCubit.state.incomingProposal,
        contains('No phones in the room'),
      );
      // The inbound proposal alone changes no durable data.
      expect(bobCubit.state.rules, groundRulesDefaultRules);
      expect(bobCubit.state.confirmStamp, groundRulesDefaultStamp);
    });

    test('surfacing a proposal does not echo anything back', () async {
      await aliceEditsAndSends('No phones in the room');
      await pump(20);

      expect(aliceTransport.sent.length, 1);
      expect(bobTransport.sent, isEmpty);
    });
  });

  group('confirm', () {
    test("the partner's confirm adopts the rules on BOTH phones with the "
        'same real stamp', () async {
      await aliceEditsAndSends('No phones in the room');

      bobCubit.confirmIncomingProposal();
      expect(bobCubit.state.rules, contains('No phones in the room'));
      expect(bobCubit.state.confirmStamp, 'Jul 7');
      expect(bobCubit.state.incomingProposal, isNull);

      await pump();
      // The requester learns the partner confirmed: awaiting clears and the
      // partner's confirm stamp comes back with it.
      expect(aliceCubit.state.awaitingPartner, isFalse);
      expect(aliceCubit.state.confirmStamp, 'Jul 7');
      expect(aliceCubit.state.rules, bobCubit.state.rules);
    });

    test('the full ceremony is exactly two frames — no echo storm', () async {
      await aliceEditsAndSends('No phones in the room');
      bobCubit.confirmIncomingProposal();
      await pump(20);

      // One frame out for the proposal, one back for the confirm.
      expect(aliceTransport.sent.length, 1);
      expect(bobTransport.sent.length, 1);
      expect(aliceCubit.state.awaitingPartner, isFalse);
    });

    test('the ceremony works in the other direction too', () async {
      bobCubit
        ..newRuleChanged('Safeword check every hour')
        ..addRule()
        ..send();
      await pump();
      expect(
        aliceCubit.state.incomingProposal,
        contains('Safeword check every hour'),
      );

      aliceCubit.confirmIncomingProposal();
      await pump();
      expect(bobCubit.state.awaitingPartner, isFalse);
      expect(bobCubit.state.rules, contains('Safeword check every hour'));
      expect(aliceCubit.state.rules, bobCubit.state.rules);
    });
  });

  group('decline', () {
    test('"not now" clears the proposal locally, changes nothing durable, '
        'and sends nothing', () async {
      await aliceEditsAndSends('No phones in the room');

      bobCubit.declineIncomingProposal();
      await pump(20);

      expect(bobCubit.state.incomingProposal, isNull);
      expect(bobCubit.state.rules, groundRulesDefaultRules);
      expect(bobTransport.sent, isEmpty);
      // Alice's edit is still hers, still waiting on her partner.
      expect(aliceCubit.state.rules, contains('No phones in the room'));
      expect(aliceCubit.state.awaitingPartner, isTrue);
      expect(aliceTransport.sent.length, 1);
    });
  });

  group('malformed payloads (applied directly to a handler)', () {
    test('are ignored without touching state or throwing', () {
      final handler = GroundRulesSyncHandler(bobCubit);
      final before = bobCubit.state;

      handler.apply(<String, Object?>{});
      handler.apply(<String, Object?>{'rules': 'not-a-list'});
      handler.apply(<String, Object?>{'awaiting': true});

      expect(bobCubit.state, before);
    });

    test('a proposal identical to the local rules is not surfaced', () {
      final handler = GroundRulesSyncHandler(bobCubit);

      handler.apply(<String, Object?>{
        'rules': bobCubit.state.rules,
        'stamp': bobCubit.state.confirmStamp,
        'awaiting': true,
      });

      expect(bobCubit.state.incomingProposal, isNull);
    });
  });

  test('a draft edit (no rule committed) is not broadcast', () async {
    aliceCubit.newRuleChanged('typing…');
    await pump();
    expect(aliceTransport.sent, isEmpty);
    expect(bobCubit.state.rules, aliceCubit.state.rules); // unchanged defaults
  });
}
