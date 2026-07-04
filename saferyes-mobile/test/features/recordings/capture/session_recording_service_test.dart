// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/capture/session_recording_service.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

class _FakeBuffer implements RollingAudioBuffer {
  _FakeBuffer(this._capture);
  final PreRolledCapture _capture;
  bool started = false;
  bool discarded = false;

  @override
  bool get isRunning => started && !discarded;
  @override
  Duration get window => const Duration(seconds: 10);
  @override
  void start() {
    started = true;
    discarded = false;
  }

  @override
  Future<void> discard() async => discarded = true;
  @override
  Future<PreRolledCapture> sealFrom({required final Duration tail}) async =>
      _capture;
}

class _FakeReplicator implements RecordingReplicator {
  final List<(SealedRecording, Uint8List)> calls = [];
  @override
  Stream<ReceivedRecording> get incoming => const Stream.empty();
  @override
  Future<void> replicate(
    final SealedRecording recording,
    final Uint8List encryptedBytes,
  ) async => calls.add((recording, encryptedBytes));
  @override
  Future<void> dispose() async {}
}

Future<void> pump() async => Future<void>.delayed(Duration.zero);

void main() {
  final now = DateTime.utc(2026, 7, 3, 21, 30);
  final pcm = Uint8List.fromList(
    List<int>.generate(64, (final i) => (i * 3) % 256),
  );

  late AppDatabase db;
  late RecordingAuthorization auth;
  late InMemoryRecordingStore recStore;
  late InMemoryLedgerStore ledgerStore;
  late _FakeReplicator replicator;
  late _FakeBuffer buffer;
  late SessionRecordingService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    auth = RecordingAuthorization(
      RecordingConsentRepository(SettingsStore(db)),
    );
    recStore = InMemoryRecordingStore();
    ledgerStore = InMemoryLedgerStore();
    replicator = _FakeReplicator();
    buffer = _FakeBuffer(
      PreRolledCapture(
        pcm: pcm,
        lead: const Duration(milliseconds: 10),
        total: const Duration(milliseconds: 40),
      ),
    );
    var counter = 0;
    service = SessionRecordingService(
      buffer: buffer,
      cipher: ClipCipher(List<int>.generate(32, (final i) => i)),
      store: recStore,
      authorization: auth,
      linkId: () => 'link-1',
      deviceId: 'device-A',
      newId: () => 'id${counter++}',
      clock: FixedClock(now),
      replicator: replicator,
      ledger: AuditLedger(store: ledgerStore, clock: FixedClock(now)),
    );
    addTearDown(db.close);
  });

  Future<void> grantConsent() async {
    await auth.acceptTerms(termsVersion: 'v1', now: now);
    await auth.recordPartnerConsent(
      'link-1',
      const RecordingConsent(accepted: true, termsVersion: 'v1'),
    );
  }

  test(
    'authorized: a safeword seals, encrypts, stores, ledgers, replicates',
    () async {
      await grantConsent();
      expect(await service.onSessionStart(), isTrue);
      expect(buffer.started, isTrue);

      final rec = await service.onSafeword(
        RecordingTrigger.red,
        sessionId: 'sess-1',
      );
      expect(rec, isNotNull);
      expect(rec!.linkId, 'link-1');
      expect(rec.sessionId, 'sess-1');
      expect(rec.trigger, RecordingTrigger.red);
      expect(rec.leadMs, 10);
      expect(rec.durationMs, 40);
      expect(rec.sha256, sha256.convert(pcm).toString());
      expect(rec.authorDeviceId, 'device-A');

      // Stored metadata + an encrypted blob that decrypts back to the PCM.
      expect(await recStore.getMetadata(rec.id), rec);
      final blob = await recStore.getBlob(rec.cipherRef);
      expect(blob, isNotNull);
      expect(blob, isNot(equals(pcm))); // stored as ciphertext, not plaintext
      expect(
        await ClipCipher(List<int>.generate(32, (final i) => i)).decrypt(blob!),
        pcm,
      );

      // Ledgered as clipSealed.
      final records = await ledgerStore.all();
      expect(
        records.map((final r) => r.type),
        contains(AuditEventType.clipSealed),
      );

      // Replicated with the same recording + ciphertext.
      await pump();
      expect(replicator.calls, hasLength(1));
      expect(replicator.calls.single.$1, rec);
      expect(replicator.calls.single.$2, blob);
    },
  );

  test('unauthorized: no buffering starts and no clip is sealed', () async {
    // No consent granted → gate blocks.
    expect(await service.onSessionStart(), isFalse);
    expect(buffer.started, isFalse);

    final rec = await service.onSafeword(
      RecordingTrigger.yellow,
      sessionId: 's',
    );
    expect(rec, isNull);
    expect(await recStore.list(), isEmpty);
    expect(await ledgerStore.all(), isEmpty);
  });

  test('a clean session end discards the buffer', () async {
    await grantConsent();
    await service.onSessionStart();
    await service.onSessionEnd();
    expect(buffer.discarded, isTrue);
  });
}
