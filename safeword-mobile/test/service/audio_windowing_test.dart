// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/audio_windowing.dart';

void main() {
  const rate = 16000;

  /// A chunk of [seconds] filled with [value] — value-tagging lets the
  /// tests verify WHICH audio ended up in a window.
  Float32List chunk(final double seconds, final double value) =>
      Float32List.fromList(List.filled((seconds * rate).round(), value));

  group('AudioWindowing.takeRecent (APP-311)', () {
    test('returns exactly the trailing window', () {
      final chunks = [chunk(2, 1), chunk(2, 2), chunk(2, 3)];

      final recent = AudioWindowing.takeRecent(
        chunks,
        sampleRate: rate,
        seconds: 3,
      );

      expect(recent.length, 3 * rate);
      // The window is the LAST 3s: all of chunk 3 (2s) + tail of chunk 2.
      expect(recent.last, 3);
      expect(recent.first, 2);
      expect(recent.where((final s) => s == 1), isEmpty);
    });

    test('shorter input than the window returns everything', () {
      final chunks = [chunk(1, 1)];

      final recent = AudioWindowing.takeRecent(
        chunks,
        sampleRate: rate,
        seconds: 3,
      );

      expect(recent.length, 1 * rate);
    });

    test('empty input returns empty', () {
      final recent = AudioWindowing.takeRecent(
        <Float32List>[],
        sampleRate: rate,
        seconds: 3,
      );
      expect(recent, isEmpty);
    });
  });

  group('AudioWindowing.slidingWindows (APP-311)', () {
    test('slices enrollment audio into overlapping windows', () {
      // 9s of audio, 3s windows, 1.5s hop → windows starting at
      // 0, 1.5, 3, 4.5, 6 → 5 full windows.
      final chunks = [chunk(9, 1)];

      final windows = AudioWindowing.slidingWindows(
        chunks,
        sampleRate: rate,
        windowSeconds: 3,
        hopSeconds: 1.5,
      );

      expect(windows, hasLength(5));
      for (final w in windows) {
        expect(w.length, 3 * rate);
      }
    });

    test('audio shorter than one window yields a single best-effort '
        'window when above the minimum', () {
      final windows = AudioWindowing.slidingWindows(
        [chunk(2, 1)],
        sampleRate: rate,
        windowSeconds: 3,
        hopSeconds: 1.5,
      );

      expect(windows, hasLength(1));
      expect(windows.single.length, 2 * rate);
    });

    test('audio below the minimum window yields nothing', () {
      final windows = AudioWindowing.slidingWindows(
        [chunk(1, 1)],
        sampleRate: rate,
        windowSeconds: 3,
        hopSeconds: 1.5,
      );

      expect(windows, isEmpty);
    });
  });

  group('AudioWindowing.trimToSeconds (APP-311)', () {
    test('drops whole chunks from the front until under the cap', () {
      final chunks = [chunk(2, 1), chunk(2, 2), chunk(2, 3)];

      AudioWindowing.trimToSeconds(chunks, sampleRate: rate, seconds: 4.5);

      // Oldest chunk dropped; 4s remain (under the 4.5s cap).
      expect(chunks, hasLength(2));
      expect(chunks.first.first, 2);
    });
  });
}
