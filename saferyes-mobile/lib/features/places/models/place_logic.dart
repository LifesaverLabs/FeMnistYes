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

/// `formatPlace(place)` — join of `[building, unit, 'Floor '+floor]` present
/// parts with `' · '`.
String formatPlace(final Place place) {
  final parts = <String>[
    if (place.building.isNotEmpty) place.building,
    if (place.unit.isNotEmpty) place.unit,
    if (place.floor.isNotEmpty) 'Floor ${place.floor}',
  ];
  return parts.join(' · ');
}

/// `dispatchLine(place)` — `address` + (` — ` + formatPlace) when non-empty.
String dispatchLine(final Place place) {
  final subtitle = formatPlace(place);
  return subtitle.isEmpty ? place.address : '${place.address} — $subtitle';
}

/// Result of `captureStatus(place)` (spec 04 §2, verbatim).
class CaptureStatus extends Equatable {
  const CaptureStatus({
    required this.done,
    required this.confirmed,
    required this.label,
    required this.chip,
    required this.chipBackground,
    required this.chipColor,
    this.accuracyMeters,
    this.samples = 0,
  });

  final bool done;
  final bool confirmed;
  final String label;
  final String chip;
  final int chipBackground;
  final int chipColor;
  final int? accuracyMeters;
  final int samples;

  @override
  List<Object?> get props => [
    done,
    confirmed,
    label,
    chip,
    chipBackground,
    chipColor,
    accuracyMeters,
    samples,
  ];
}

/// `captureStatus(place)`: 0 samples → capture needed; else confirmed when
/// `samples >= 3 && accuracyMeters <= 8`.
CaptureStatus captureStatus(final Place place) {
  final sampleCount = place.gpsSamples;
  if (sampleCount == 0) {
    return const CaptureStatus(
      done: false,
      confirmed: false,
      label: placesNotCaptured,
      chip: placesChipCaptureNeeded,
      chipBackground: 0xFFF6E9C9,
      chipColor: 0xFF8A6D1F,
    );
  }
  final accuracyMeters = place.gpsAccuracyMeters ?? 0;
  final confirmed = sampleCount >= 3 && accuracyMeters <= 8;
  return CaptureStatus(
    done: true,
    confirmed: confirmed,
    label: placesPinnedLabel(accuracyMeters, sampleCount),
    chip: confirmed ? placesChipPrecise : placesChipCaptured,
    chipBackground: confirmed ? 0xFFDCEBD9 : 0xFFEAF0E5,
    chipColor: 0xFF3E6B45,
    accuracyMeters: accuracyMeters,
    samples: sampleCount,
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
