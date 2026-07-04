// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_link.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/couple_sync_recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

class _FakeTransport implements DisposableSyncTransport {
  _FakeTransport() {
    scheduleMicrotask(() => _conn.add(true));
  }
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _conn = StreamController<bool>.broadcast();

  /// When wired, `send` delivers sealed bytes into the peer's inbound — lets a
  /// test stand up the "partner phone" side of the link.
  _FakeTransport? peer;

  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _conn.stream;
  @override
  bool get isConnected => true;
  @override
  Future<void> send(final SealedMessage message) async =>
      peer?._inbound.add(message.bytes);
  @override
  Future<void> dispose() async {
    await _inbound.close();
    await _conn.close();
  }
}

class _FakeBuffer implements RollingAudioBuffer {
  bool started = false;
  @override
  bool get isRunning => started;
  @override
  Duration get window => const Duration(seconds: 10);
  @override
  void start() => started = true;
  @override
  Future<void> discard() async => started = false;
  @override
  Future<PreRolledCapture> sealFrom({required final Duration tail}) async =>
      PreRolledCapture(
        pcm: Uint8List.fromList(List<int>.generate(32, (final i) => i)),
        lead: const Duration(milliseconds: 10),
        total: const Duration(milliseconds: 40),
      );
}

Future<void> pump([final int turns = 8]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'a live link + a safeword seals a clip into the store (full wiring)',
    () async {
      final now = DateTime.utc(2026, 7, 4);
      final db = AppDatabase(NativeDatabase.memory());
      final auth = RecordingAuthorization(
        RecordingConsentRepository(SettingsStore(db)),
      );
      await auth.acceptTerms(termsVersion: 'v1', now: now);
      await auth.recordPartnerConsent(
        'link-1',
        const RecordingConsent(accepted: true, termsVersion: 'v1'),
      );

      final store = InMemoryRecordingStore();
      final groundRules = GroundRulesCubit();
      final bond = BondCubit();
      final session = SessionCubit(
        clock: FixedClock(now),
        tickerEnabled: false,
        listening: SimulatedListeningService(),
      );
      var counter = 0;

      final link = CoupleLink(
        openTransport: () async => _FakeTransport(),
        sessionKey: () async => List<int>.generate(32, (final i) => i),
        groundRules: groundRules,
        bond: bond,
        session: session,
        buildBuffer: _FakeBuffer.new,
        recordingStore: store,
        authorization: auth,
        clipKey: List<int>.generate(32, (final i) => i + 1),
        linkId: 'link-1',
        deviceId: 'device-A',
        newId: () => 'clip${counter++}',
        clock: FixedClock(now),
      );
      addTearDown(() async {
        await link.disconnect();
        await groundRules.close();
        await bond.close();
        await session.close();
        await db.close();
      });

      await link.connect();
      expect(link.isConnected, isTrue);

      // A session + a red safeword seals a clip through the whole composition.
      // (Start first so the async consent check resolves + the buffer starts,
      // as it would in the seconds before a real safeword.)
      session.startQuick();
      await pump();
      session.speakRed(Speaker.you);
      await pump();

      final clips = await store.list();
      expect(clips, hasLength(1));
      expect(clips.single.linkId, 'link-1');
      expect(clips.single.trigger, RecordingTrigger.red);
      // The stored blob is the encrypted PCM (decrypts back with the clip key).
      final blob = await store.getBlob(clips.single.cipherRef);
      expect(
        await ClipCipher(
          List<int>.generate(32, (final i) => i + 1),
        ).decrypt(blob!),
        Uint8List.fromList(List<int>.generate(32, (final i) => i)),
      );
    },
  );

  test('an inbound partner clip is persisted + ledgered on this phone '
      '(equal ownership)', () async {
    final now = DateTime.utc(2026, 7, 4);
    final sessionKey = List<int>.generate(32, (final i) => i);
    final db = AppDatabase(NativeDatabase.memory());
    final auth = RecordingAuthorization(
      RecordingConsentRepository(SettingsStore(db)),
    );
    await auth.acceptTerms(termsVersion: 'v1', now: now);
    await auth.recordPartnerConsent(
      'link-1',
      const RecordingConsent(accepted: true, termsVersion: 'v1'),
    );

    final store = InMemoryRecordingStore();
    final ledger = AuditLedger(store: InMemoryLedgerStore());
    final groundRules = GroundRulesCubit();
    final bond = BondCubit();
    final session = SessionCubit(
      clock: FixedClock(now),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
    );

    // Wire the link's transport to a peer "partner phone" transport.
    final linkTransport = _FakeTransport();
    final partnerTransport = _FakeTransport();
    linkTransport.peer = partnerTransport;
    partnerTransport.peer = linkTransport;

    final link = CoupleLink(
      openTransport: () async => linkTransport,
      sessionKey: () async => sessionKey,
      groundRules: groundRules,
      bond: bond,
      session: session,
      buildBuffer: _FakeBuffer.new,
      recordingStore: store,
      authorization: auth,
      clipKey: List<int>.generate(32, (final i) => i + 1),
      linkId: 'link-1',
      deviceId: 'device-A',
      newId: () => 'unused',
      clock: FixedClock(now),
      ledger: ledger,
    );

    // The partner phone's replicator, over the peer transport + same key.
    final partnerService = CoupleSyncService(
      transport: partnerTransport,
      cipher: SessionCipher(sessionKey),
    );
    final partnerReplicator = CoupleSyncRecordingReplicator(partnerService);

    addTearDown(() async {
      await link.disconnect();
      await partnerReplicator.dispose();
      await partnerService.dispose();
      await partnerTransport.dispose();
      await groundRules.close();
      await bond.close();
      await session.close();
      await db.close();
    });

    await link.connect();
    expect(link.isConnected, isTrue);

    // The partner seals a clip on THEIR phone and mirrors it over the link.
    final partnerClip = SealedRecording(
      id: 'partner-clip-1',
      linkId: 'link-1',
      sessionId: 'partner-session',
      trigger: RecordingTrigger.yellow,
      createdAt: now,
      durationMs: 40000,
      leadMs: 10000,
      sha256: 'partner-plaintext-hash',
      cipherRef: 'clip_partner-clip-1',
      authorDeviceId: 'device-B',
    );
    final encryptedBytes = Uint8List.fromList(
      List<int>.generate(120, (final i) => (i * 3) % 256),
    );
    await partnerReplicator.replicate(partnerClip, encryptedBytes);
    await pump();

    // This phone now equally owns the clip: metadata + blob persisted...
    final stored = await store.getMetadata('partner-clip-1');
    expect(stored, isNotNull);
    expect(stored!.linkId, 'link-1');
    expect(stored.authorDeviceId, 'device-B');
    expect(stored.replication, ReplicationState.mirrored);
    expect(await store.getBlob('clip_partner-clip-1'), encryptedBytes);

    // ...and this phone recorded its OWN `clipSealed` (received) ledger entry.
    final String ledgerJson = await ledger.export();
    expect(ledgerJson, contains('clipSealed'));
    expect(ledgerJson, contains('"id":"partner-clip-1"'));
    expect(ledgerJson, contains('"received":true'));
    expect((await ledger.verify()).ok, isTrue);
  });
}
