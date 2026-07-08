// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/playback/clip_audio_player.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

/// Captures what would be played instead of touching audio hardware.
class _FakePlayer implements ClipAudioPlayer {
  final List<Uint8List> played = [];
  final StreamController<void> _completed = StreamController<void>.broadcast();
  int pauses = 0;
  int resumes = 0;
  int stops = 0;

  @override
  Stream<void> get completed => _completed.stream;

  @override
  Future<void> play(final Uint8List pcm16) async => played.add(pcm16);

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> resume() async => resumes++;

  @override
  Future<void> stop() async => stops++;

  void finish() => _completed.add(null);

  @override
  Future<void> dispose() async => _completed.close();
}

SealedRecording _meta(final String id, {required final DateTime? at}) =>
    SealedRecording(
  id: id,
  linkId: 'link-1',
  sessionId: 'session-1',
  trigger: RecordingTrigger.red,
  createdAt: at ?? DateTime(2026, 7, 7, 21, 42),
  durationMs: 32000,
  leadMs: 10000,
  sha256: 'unused',
  cipherRef: 'blob-$id',
  authorDeviceId: 'device-a',
  signature: 'sig',
  replication: ReplicationState.mirrored,
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  final key = List<int>.generate(32, (final i) => (i * 3) % 256);
  late InMemoryRecordingStore store;
  late ClipCipher cipher;
  late _FakePlayer player;

  setUp(() {
    store = InMemoryRecordingStore();
    cipher = ClipCipher(key);
    player = _FakePlayer();
  });

  ClipCubit build() => ClipCubit(store: store, cipher: cipher, player: player);

  Future<Uint8List> seed(final String id, {final DateTime? at}) async {
    final pcm = Uint8List.fromList(List<int>.generate(640, (final i) => i % 251));
    await store.putMetadata(_meta(id, at: at));
    await store.putBlob('blob-$id', await cipher.encrypt(pcm));
    return pcm;
  }

  test('loads the NEWEST sealed recording with real metadata', () async {
    await seed('old', at: DateTime(2026, 7, 2));
    await seed('new'); // default createdAt: 2026-07-07 21:42
    final c = build();
    await _settle();
    expect(c.state.hasClip, isTrue);
    expect(c.state.clipId, 'new');
    expect(c.playerTitle, '9:42 PM · Jul 7');
    expect(c.playerSub, '“Red” safeword · 32 seconds');
    await c.close();
  });

  test('covenant-gated playback DECRYPTS the sealed blob and plays the '
      'original PCM', () async {
    final pcm = await seed('clip-1');
    final c = build();
    await _settle();
    c
      ..playOpen()
      ..covenantToggle();
    await c.playStart();
    await _settle();
    expect(player.played, hasLength(1));
    expect(player.played.single, pcm, reason: 'decrypt(encrypt(x)) == x — '
        'the listener hears exactly what was sealed');
    expect(c.state.plays, 1);

    // Pause/resume drive the real player; completion flips playing off.
    c.playToggle();
    expect(player.pauses, 1);
    c.playToggle();
    expect(player.resumes, 1);
    player.finish();
    await _settle();
    expect(c.state.playing, isFalse);
    await c.close();
  });

  test('each open stamps the REAL logged date, persisted across cubits',
      () async {
    await seed('clip-1');
    final db = AppDatabase(NativeDatabase.memory());
    final settings = SettingsStore(db);
    final c = ClipCubit(
      store: store,
      cipher: cipher,
      player: player,
      settings: settings,
      clock: FixedClock(DateTime(2026, 7, 8, 22, 15)),
    );
    await _settle();
    c
      ..playOpen()
      ..covenantToggle();
    await c.playStart();
    expect(
      c.state.loggedLine,
      'Opened 1× · logged Jul 8 · your partner has been notified.',
    );
    await c.close();

    // A fresh cubit (fresh install of the same phone DB) rehydrates both the
    // play count and the real logged date — no 'Jul 3' fixture.
    final c2 = ClipCubit(
      store: store,
      cipher: cipher,
      player: _FakePlayer(),
      settings: settings,
    );
    await c2.load();
    expect(c2.state.plays, 1);
    expect(
      c2.state.loggedLine,
      'Opened 1× · logged Jul 8 · your partner has been notified.',
    );
    await c2.close();
    await db.close();
  });

  test('without covenant agreement nothing decrypts or plays', () async {
    await seed('clip-1');
    final c = build();
    await _settle();
    c.playOpen();
    await c.playStart();
    expect(player.played, isEmpty);
    expect(c.state.plays, 0);
    await c.close();
  });

  test('delSend DURABLY deletes this copy and asks the partner; only their '
      'confirmation reaches gone', () async {
    await seed('clip-1');
    final c = build();
    await _settle();
    final events = <ClipCoupleEvent>[];
    final sub = c.events.listen(events.add);

    c.delStart();
    await c.delSend();
    expect(await store.getMetadata('clip-1'), isNull, reason: 'metadata gone');
    expect(await store.getBlob('blob-clip-1'), isNull, reason: 'blob gone');
    expect(c.state.stage, ClipStage.delSent, reason: 'the partner’s copy is '
        'still theirs — not gone yet');
    expect(events.single.action, ClipCoupleAction.deleteRequested);

    c.applyPartnerDeleteDone('clip-1');
    expect(c.state.stage, ClipStage.gone);
    await sub.cancel();
    await c.close();
  });

  test("a partner's delete request only surfaces the sheet; agreeing "
      'deletes this copy and reports back', () async {
    await seed('clip-1');
    final c = build();
    await _settle();
    final events = <ClipCoupleEvent>[];
    final sub = c.events.listen(events.add);

    c.applyPartnerDeleteRequest('clip-1');
    expect(c.state.partnerDeleteRequested, isTrue);
    expect(c.state.delConfirmOpen, isTrue);
    expect(await store.getMetadata('clip-1'), isNotNull,
        reason: 'their request must never delete this copy by itself');

    await c.agreeToPartnerDelete();
    expect(await store.getMetadata('clip-1'), isNull);
    expect(c.state.stage, ClipStage.gone);
    expect(events.single.action, ClipCoupleAction.deleteDone);
    await sub.cancel();
    await c.close();
  });

  test('a request for a DIFFERENT clip is ignored', () async {
    await seed('clip-1');
    final c = build();
    await _settle();
    c.applyPartnerDeleteRequest('someone-elses-clip');
    expect(c.state.delConfirmOpen, isFalse);
    await c.close();
  });

  test('wavFromPcm16 writes a valid header for 16 kHz mono', () {
    final pcm = Uint8List.fromList(List<int>.filled(3200, 7));
    final wav = wavFromPcm16(pcm, sampleRate: 16000);
    expect(wav.length, 44 + pcm.length);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    final bd = ByteData.sublistView(wav);
    expect(bd.getUint32(24, Endian.little), 16000); // sample rate
    expect(bd.getUint16(22, Endian.little), 1); // mono
    expect(bd.getUint32(40, Endian.little), pcm.length); // data length
  });
}
