// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Safe-place on-site GPS capture status and accuracy schedule
/// (spec 07 §4.23). Pure Dart.
library;

import 'dart:math' as math;

/// Capture status for a safe place.
class CapStatus {
  const CapStatus({
    required this.done,
    required this.confirmed,
    required this.label,
    required this.chip,
    required this.chipBg,
    required this.chipColor,
  });

  final bool done;
  final bool confirmed;
  final String label;
  final String chip;
  final int chipBg;
  final int chipColor;
}

/// `capStatus(p)` (spec 07 §4.23): with 0 samples the place still needs a
/// capture; otherwise `confirmed = samples >= 3 && acc <= 8` picks the
/// `'Precise'` chip over `'Captured'`.
CapStatus capStatus({required final int samples, final num? acc}) {
  if (samples <= 0) {
    return const CapStatus(
      done: false,
      confirmed: false,
      label: 'Location not captured yet',
      chip: 'Capture needed',
      chipBg: 0xFFF6E9C9,
      chipColor: 0xFF8A6D1F,
    );
  }
  final confirmed = samples >= 3 && acc != null && acc <= 8;
  return CapStatus(
    done: true,
    confirmed: confirmed,
    label:
        'Pinned to ±${acc ?? '?'} m · '
        '$samples capture${samples == 1 ? '' : 's'}',
    chip: confirmed ? 'Precise' : 'Captured',
    chipBg: confirmed ? 0xFFDCEBD9 : 0xFFEAF0E5,
    chipColor: 0xFF3E6B45,
  );
}

/// Accuracy (meters) after the capture that makes the count [samples]:
/// `1 → 11, 2 → 7, 3 → 5, ≥4 → max(3, prev − 1)` (spec 07 §4.23).
int captureAccuracy({required final int samples, final int? prevAcc}) {
  if (samples <= 1) {
    return 11;
  }
  if (samples == 2) {
    return 7;
  }
  if (samples == 3) {
    return 5;
  }
  return math.max(3, (prevAcc ?? 4) - 1);
}
