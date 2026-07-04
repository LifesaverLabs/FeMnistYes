// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_link_manager.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

class _FakeTransport implements DisposableSyncTransport {
  _FakeTransport() {
    scheduleMicrotask(() => _conn.add(true));
  }

  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _conn = StreamController<bool>.broadcast();
  final List<Uint8List> sent = [];
  bool _connected = true;
  bool disposed = false;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _conn.stream;
  @override
  bool get isConnected => _connected;
  @override
  Future<void> send(final SealedMessage message) async =>
      sent.add(message.bytes);

  void drop() {
    _connected = false;
    _conn.add(false);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    if (!_inbound.isClosed) {
      await _inbound.close();
    }
    if (!_conn.isClosed) {
      await _conn.close();
    }
  }
}

Future<void> pump([final int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final key = List<int>.generate(32, (final i) => (i * 5) % 256);

  late GroundRulesCubit groundRules;
  late BondCubit bond;
  late SessionCubit session;

  setUp(() {
    groundRules = GroundRulesCubit();
    bond = BondCubit();
    session = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 4)),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );
  });
  tearDown(() async {
    await groundRules.close();
    await bond.close();
    await session.close();
  });

  CoupleLinkManager manager(
    final _FakeTransport transport, {
    final void Function(CoupleSyncService)? onConnected,
    final void Function()? onDisconnected,
  }) => CoupleLinkManager(
    openTransport: () async => transport,
    sessionKey: () async => key,
    groundRules: groundRules,
    bond: bond,
    session: session,
    onConnected: onConnected,
    onDisconnected: onDisconnected,
  );

  test('connect assembles a working link; a drop tears it down once', () async {
    final transport = _FakeTransport();
    CoupleSyncService? liveService;
    var disconnects = 0;
    final mgr = manager(
      transport,
      onConnected: (final s) => liveService = s,
      onDisconnected: () => disconnects++,
    );

    await mgr.connect();
    expect(mgr.isConnected, isTrue);
    expect(liveService, isNotNull);

    // The live service is wired to the handlers — a rule change is sealed out.
    groundRules
      ..newRuleChanged('No phones')
      ..addRule();
    await pump();
    expect(transport.sent, isNotEmpty);

    // Losing the link tears everything down and fires onDisconnected once.
    transport.drop();
    await pump();
    expect(mgr.isConnected, isFalse);
    expect(disconnects, 1);
    expect(transport.disposed, isTrue);
  });

  test('explicit disconnect disposes the transport', () async {
    final transport = _FakeTransport();
    var disconnects = 0;
    final mgr = manager(transport, onDisconnected: () => disconnects++);

    await mgr.connect();
    await pump();
    await mgr.disconnect();

    expect(mgr.isConnected, isFalse);
    expect(transport.disposed, isTrue);
    expect(disconnects, 1);
  });
}
