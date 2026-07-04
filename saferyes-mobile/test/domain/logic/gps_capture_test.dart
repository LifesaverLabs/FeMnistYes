// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/logic/gps_capture.dart';

void main() {
  group('captureStatus', () {
    test('zero samples still needs a capture, verbatim copy', () {
      final s = captureStatus(sampleCount: 0);
      expect(s.done, isFalse);
      expect(s.confirmed, isFalse);
      expect(s.label, 'Location not captured yet');
      expect(s.chip, 'Capture needed');
      expect(s.chipBackground, 0xFFF6E9C9);
      expect(s.chipColor, 0xFF8A6D1F);
    });

    test('one capture is done but not yet confirmed', () {
      final s = captureStatus(sampleCount: 1, accuracyMeters: 11);
      expect(s.done, isTrue);
      expect(s.confirmed, isFalse);
      expect(s.label, 'Pinned to ±11 m · 1 capture');
      expect(s.chip, 'Captured');
      expect(s.chipBackground, 0xFFEAF0E5);
      expect(s.chipColor, 0xFF3E6B45);
    });

    test('plural captures in the label', () {
      expect(
        captureStatus(sampleCount: 2, accuracyMeters: 7).label,
        'Pinned to ±7 m · 2 captures',
      );
    });

    test('confirmed needs ≥3 samples AND ≤8 m accuracy', () {
      expect(
        captureStatus(sampleCount: 3, accuracyMeters: 5).confirmed,
        isTrue,
      );
      expect(
        captureStatus(sampleCount: 3, accuracyMeters: 8).confirmed,
        isTrue,
      ); // boundary
      expect(
        captureStatus(sampleCount: 3, accuracyMeters: 9).confirmed,
        isFalse,
      );
      expect(
        captureStatus(sampleCount: 2, accuracyMeters: 5).confirmed,
        isFalse,
      );
      expect(
        captureStatus(sampleCount: 4, accuracyMeters: 4).confirmed,
        isTrue,
      );
    });

    test('confirmed places get the Precise chip', () {
      final s = captureStatus(sampleCount: 3, accuracyMeters: 5);
      expect(s.chip, 'Precise');
      expect(s.chipBackground, 0xFFDCEBD9);
      expect(s.chipColor, 0xFF3E6B45);
      expect(s.label, 'Pinned to ±5 m · 3 captures');
    });
  });

  group('captureAccuracy schedule', () {
    test('fixed steps for the first three captures', () {
      expect(captureAccuracy(sampleCount: 1), 11);
      expect(captureAccuracy(sampleCount: 2, previousAccuracy: 11), 7);
      expect(captureAccuracy(sampleCount: 3, previousAccuracy: 7), 5);
    });

    test('fourth capture onward sharpens by 1 m, floored at 3', () {
      expect(captureAccuracy(sampleCount: 4, previousAccuracy: 5), 4);
      expect(captureAccuracy(sampleCount: 5, previousAccuracy: 4), 3);
      expect(captureAccuracy(sampleCount: 6, previousAccuracy: 3), 3);
      expect(captureAccuracy(sampleCount: 10, previousAccuracy: 3), 3);
    });

    test('repeated captures converge 11 → 7 → 5 → 4 → 3 → 3', () {
      final seen = <int>[];
      int? prev;
      for (var n = 1; n <= 6; n++) {
        prev = captureAccuracy(sampleCount: n, previousAccuracy: prev);
        seen.add(prev);
      }
      expect(seen, [11, 7, 5, 4, 3, 3]);
    });
  });
}
