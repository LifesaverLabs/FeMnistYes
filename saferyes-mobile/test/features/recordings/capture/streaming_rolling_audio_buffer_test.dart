// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/recordings/capture/streaming_rolling_audio_buffer.dart';

Uint8List bytes(final int from, final int count) => Uint8List.fromList(
  List<int>.generate(count, (final i) => (from + i) % 256),
);

Future<void> pump([final int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  // 1000 bytes/sec ⇒ 1 byte per ms. window 10ms = 10 bytes.
  late StreamController<Uint8List> source;
  StreamingRollingAudioBuffer make() => StreamingRollingAudioBuffer(
    openSource: () => source.stream,
    bytesPerSecond: 1000,
    window: const Duration(milliseconds: 10),
  );

  setUp(() => source = StreamController<Uint8List>());
  tearDown(() async {
    if (!source.isClosed) {
      await source.close();
    }
  });

  test(
    'lead is the pre-seal ring, tail is post-seal — contiguous, no overlap/gap',
    () async {
      final buf = make();
      buf.start();
      // 20 bytes stream (0..19); ring keeps only the last 10 (10..19).
      source.add(bytes(0, 20));
      await pump();

      final future = buf.sealFrom(tail: const Duration(milliseconds: 8));
      source.add(bytes(20, 8)); // the 8 tail bytes: 20..27
      final cap = await future;

      // The clip is exactly 10..27 — the safeword's lead-up (pre-seal) joined to
      // the post-seal tail with no repeated or dropped byte.
      expect(cap.pcm, equals(List<int>.generate(18, (final i) => 10 + i)));
      expect(cap.lead, const Duration(milliseconds: 10)); // 10 lead bytes
      expect(cap.total, const Duration(milliseconds: 18)); // 18 total bytes
    },
  );

  test('tail reassembles across multiple stream chunks', () async {
    final buf = make();
    buf.start();
    source.add(bytes(0, 12)); // ring → last 10 = 2..11
    await pump();

    final future = buf.sealFrom(tail: const Duration(milliseconds: 6));
    source.add(bytes(12, 3)); // 12,13,14
    await pump();
    source.add(bytes(15, 3)); // 15,16,17 → tail complete at 6 bytes
    final cap = await future;

    expect(
      cap.pcm,
      equals(List<int>.generate(16, (final i) => 2 + i)),
    ); // 2..17
  });

  test('ring never exceeds the window before a seal', () async {
    final buf = make();
    buf.start();
    for (var i = 0; i < 5; i++) {
      source.add(bytes(i * 8, 8)); // 40 bytes total, in 8-byte chunks
    }
    await pump();

    // tail 0 ⇒ lead only = the last 10 bytes (30..39).
    final cap = await buf.sealFrom(tail: Duration.zero);
    expect(cap.pcm, equals(List<int>.generate(10, (final i) => 30 + i)));
  });

  test(
    'sealFrom before start throws; a second concurrent seal throws',
    () async {
      final buf = make();
      expect(() => buf.sealFrom(tail: Duration.zero), throwsStateError);

      buf.start();
      source.add(bytes(0, 10));
      await pump();
      unawaited(
        buf.sealFrom(tail: const Duration(milliseconds: 50)),
      ); // in progress
      expect(
        () => buf.sealFrom(tail: const Duration(milliseconds: 10)),
        throwsStateError,
      );
    },
  );

  test('discard stops capture and clears the ring', () async {
    final buf = make();
    buf.start();
    source.add(bytes(0, 10));
    await pump();
    await buf.discard();
    expect(buf.isRunning, isFalse);

    // A fresh seal is not possible after discard (no source running).
    expect(() => buf.sealFrom(tail: Duration.zero), throwsStateError);
  });
}
