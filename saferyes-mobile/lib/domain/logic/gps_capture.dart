// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Safe-place on-site GPS capture status and accuracy schedule
/// (spec 07 §4.23). Pure Dart.
library;

import 'dart:math' as math;

/// Capture status for a safe place.
class CaptureStatus {
  const CaptureStatus({
    required this.done,
    required this.confirmed,
    required this.label,
    required this.chip,
    required this.chipBackground,
    required this.chipColor,
  });

  final bool done;
  final bool confirmed;
  final String label;
  final String chip;
  final int chipBackground;
  final int chipColor;
}

/// `captureStatus(place)` (spec 07 §4.23): with 0 samples the place still
/// needs a capture; otherwise `confirmed = sampleCount >= 3 &&
/// accuracyMeters <= 8` picks the `'Precise'` chip over `'Captured'`.
CaptureStatus captureStatus({
  required final int sampleCount,
  final num? accuracyMeters,
}) {
  if (sampleCount <= 0) {
    return const CaptureStatus(
      done: false,
      confirmed: false,
      label: 'Location not captured yet',
      chip: 'Capture needed',
      chipBackground: 0xFFF6E9C9,
      chipColor: 0xFF8A6D1F,
    );
  }
  final confirmed =
      sampleCount >= 3 && accuracyMeters != null && accuracyMeters <= 8;
  return CaptureStatus(
    done: true,
    confirmed: confirmed,
    label:
        'Pinned to ±${accuracyMeters ?? '?'} m · '
        '$sampleCount capture${sampleCount == 1 ? '' : 's'}',
    chip: confirmed ? 'Precise' : 'Captured',
    chipBackground: confirmed ? 0xFFDCEBD9 : 0xFFEAF0E5,
    chipColor: 0xFF3E6B45,
  );
}

/// Accuracy (meters) after the capture that makes the count [sampleCount]:
/// `1 → 11, 2 → 7, 3 → 5, ≥4 → max(3, previous − 1)` (spec 07 §4.23).
int captureAccuracy({
  required final int sampleCount,
  final int? previousAccuracy,
}) {
  if (sampleCount <= 1) {
    return 11;
  }
  if (sampleCount == 2) {
    return 7;
  }
  if (sampleCount == 3) {
    return 5;
  }
  return math.max(3, (previousAccuracy ?? 4) - 1);
}
