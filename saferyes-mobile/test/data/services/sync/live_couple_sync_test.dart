// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/live_couple_sync.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

class _FakeTransport implements SyncTransport {
  _FakeTransport() {
    scheduleMicrotask(() => _conn.add(true));
  }
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _conn = StreamController<bool>.broadcast();
  final List<Uint8List> sent = [];

  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _conn.stream;
  @override
  bool get isConnected => true;
  @override
  Future<void> send(final SealedMessage message) async =>
      sent.add(message.bytes);

  void deliver(final Uint8List bytes) => _inbound.add(bytes);
  Future<void> dispose() async {
    await _inbound.close();
    await _conn.close();
  }
}

Future<void> pump([final int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final key = List<int>.generate(32, (final i) => (i * 3) % 256);

  test('wires the feature handlers over a live transport (out + in)', () async {
    final transport = _FakeTransport();
    final groundRules = GroundRulesCubit();
    final bond = BondCubit();
    final session = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 3)),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );
    final live = LiveCoupleSync.connect(
      transport: transport,
      sessionKey: key,
      groundRules: groundRules,
      bond: bond,
      session: session,
    );
    addTearDown(() async {
      await live.dispose();
      await groundRules.close();
      await bond.close();
      await session.close();
    });

    // Outbound: a SENT local ground-rules change is sealed onto the
    // transport (a draft alone stays local until the user sends it).
    groundRules
      ..newRuleChanged('No phones in the room')
      ..addRule()
      ..send();
    await pump();
    expect(transport.sent, isNotEmpty);

    // Inbound: a bond-greens envelope from the partner updates the bond cubit.
    const envelope = SyncEnvelope(
      type: 'bond_greens',
      payload: {'greens': 7},
      signature: '',
    );
    final sealed = await SessionCipher(key).seal(envelope.encode());
    transport.deliver(sealed.bytes);
    await pump();
    expect(bond.state.greens, 7);
  });

  test('onPartnerFrame fires for an inbound partner frame, not local ones',
      () async {
    final transport = _FakeTransport();
    final groundRules = GroundRulesCubit();
    final bond = BondCubit();
    final session = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 3)),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );
    var partnerFrames = 0;
    final live = LiveCoupleSync.connect(
      transport: transport,
      sessionKey: key,
      groundRules: groundRules,
      bond: bond,
      session: session,
      onPartnerFrame: () => partnerFrames++,
    );
    addTearDown(() async {
      await live.dispose();
      await groundRules.close();
      await bond.close();
      await session.close();
    });

    // A local change broadcasts outbound but must NOT trigger a partner wake.
    groundRules
      ..newRuleChanged('No phones in the room')
      ..addRule()
      ..send();
    await pump();
    expect(partnerFrames, 0, reason: 'own changes never wake this phone');

    // An inbound partner frame does.
    const envelope = SyncEnvelope(
      type: 'bond_greens',
      payload: {'greens': 5},
      signature: '',
    );
    final sealed = await SessionCipher(key).seal(envelope.encode());
    transport.deliver(sealed.bytes);
    await pump();
    expect(partnerFrames, 1);
  });
}
