// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Pure safe-place derivations (spec 07 §4.23 / spec 04 §2, verbatim).
///
/// NOTE: `package:saferyes/domain/logic/gps_capture.dart` did not exist when
/// this was written (it is owned by the domain-logic work stream). This file
/// is a minimal local equivalent; fold it into `domain/logic` once that
/// module lands.
library;

import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:saferyes/features/places/cubit/places_copy.dart';
import 'package:saferyes/features/places/models/place.dart';

/// `fmtPlace(p)` — join of `[building, unit, 'Floor '+floor]` present parts
/// with `' · '`.
String fmtPlace(final Place p) {
  final parts = <String>[
    if (p.building.isNotEmpty) p.building,
    if (p.unit.isNotEmpty) p.unit,
    if (p.floor.isNotEmpty) 'Floor ${p.floor}',
  ];
  return parts.join(' · ');
}

/// `dispatchLine(p)` — `address` + (` — ` + fmtPlace) when non-empty.
String dispatchLine(final Place p) {
  final sub = fmtPlace(p);
  return sub.isEmpty ? p.address : '${p.address} — $sub';
}

/// Result of `capStatus(p)` (spec 04 §2, verbatim).
class CapStatus extends Equatable {
  const CapStatus({
    required this.done,
    required this.confirmed,
    required this.label,
    required this.chip,
    required this.chipBg,
    required this.chipColor,
    this.acc,
    this.samples = 0,
  });

  final bool done;
  final bool confirmed;
  final String label;
  final String chip;
  final int chipBg;
  final int chipColor;
  final int? acc;
  final int samples;

  @override
  List<Object?> get props => [
    done,
    confirmed,
    label,
    chip,
    chipBg,
    chipColor,
    acc,
    samples,
  ];
}

/// `capStatus(p)`: 0 samples → capture needed; else confirmed when
/// `samples >= 3 && acc <= 8`.
CapStatus capStatus(final Place p) {
  final n = p.gpsSamples;
  if (n == 0) {
    return const CapStatus(
      done: false,
      confirmed: false,
      label: plNotCaptured,
      chip: plChipCaptureNeeded,
      chipBg: 0xFFF6E9C9,
      chipColor: 0xFF8A6D1F,
    );
  }
  final acc = p.gpsAcc ?? 0;
  final confirmed = n >= 3 && acc <= 8;
  return CapStatus(
    done: true,
    confirmed: confirmed,
    label: plPinnedLabel(acc, n),
    chip: confirmed ? plChipPrecise : plChipCaptured,
    chipBg: confirmed ? 0xFFDCEBD9 : 0xFFEAF0E5,
    chipColor: 0xFF3E6B45,
    acc: acc,
    samples: n,
  );
}

/// On-site capture accuracy schedule (spec 07 §4.23 / spec 04 §2):
/// `n=1→11 m, n=2→7, n=3→5, n≥4→max(3, prev−1)` (prev defaults to 5).
int nextGpsAccuracy({required final int sampleCount, final int? previous}) =>
    switch (sampleCount) {
      1 => 11,
      2 => 7,
      3 => 5,
      _ => math.max(3, (previous ?? 5) - 1),
    };
