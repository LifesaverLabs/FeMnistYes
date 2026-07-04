// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Age + jurisdiction legality engine (spec 07 §4.5).
///
/// NOTE: this is a minimal LOCAL implementation. The canonical engine is
/// planned as `package:saferyes/domain/logic/legality.dart` (owned by the
/// domain-logic team) but was not present when this feature was built.
/// Swap this file for an import of the domain library once it lands —
/// the function contract below mirrors the spec exactly.
///
/// Illustrative model only — guidance built into the app, not legal advice.
library;

import 'dart:math' as math;

/// Per-state law: age of consent, close-in-age gap (years), hard floor.
class Law {
  const Law({required this.aoc, required this.gap, required this.floor});

  final int aoc;
  final int gap;
  final int floor;
}

/// Used when the state is unset or unknown.
const Law kDefaultLaw = Law(aoc: 16, gap: 4, floor: 13);

/// Illustrative per-state law table (spec 07 §4.5).
const Map<String, Law> kLegalByState = <String, Law>{
  'AL': Law(aoc: 16, gap: 2, floor: 12),
  'AK': Law(aoc: 16, gap: 3, floor: 13),
  'AZ': Law(aoc: 18, gap: 2, floor: 15),
  'CA': Law(aoc: 18, gap: 3, floor: 14),
  'CO': Law(aoc: 17, gap: 4, floor: 15),
  'CT': Law(aoc: 16, gap: 3, floor: 13),
  'DC': Law(aoc: 16, gap: 4, floor: 13),
  'FL': Law(aoc: 18, gap: 2, floor: 16),
  'GA': Law(aoc: 16, gap: 3, floor: 14),
  'HI': Law(aoc: 16, gap: 5, floor: 14),
  'IL': Law(aoc: 17, gap: 5, floor: 13),
  'MA': Law(aoc: 16, gap: 3, floor: 13),
  'MI': Law(aoc: 16, gap: 3, floor: 13),
  'NV': Law(aoc: 16, gap: 2, floor: 14),
  'NJ': Law(aoc: 16, gap: 4, floor: 13),
  'NM': Law(aoc: 17, gap: 4, floor: 13),
  'NY': Law(aoc: 17, gap: 4, floor: 13),
  'NC': Law(aoc: 16, gap: 4, floor: 13),
  'OH': Law(aoc: 16, gap: 3, floor: 13),
  'OR': Law(aoc: 18, gap: 3, floor: 15),
  'PA': Law(aoc: 16, gap: 4, floor: 13),
  'TX': Law(aoc: 17, gap: 3, floor: 14),
  'VA': Law(aoc: 18, gap: 3, floor: 15),
  'WA': Law(aoc: 16, gap: 2, floor: 14),
};

/// State code → full display name.
const Map<String, String> kStateNames = <String, String>{
  'AL': 'Alabama',
  'AK': 'Alaska',
  'AZ': 'Arizona',
  'CA': 'California',
  'CO': 'Colorado',
  'CT': 'Connecticut',
  'DC': 'Washington, D.C.',
  'FL': 'Florida',
  'GA': 'Georgia',
  'HI': 'Hawaii',
  'IL': 'Illinois',
  'MA': 'Massachusetts',
  'MI': 'Michigan',
  'NV': 'Nevada',
  'NJ': 'New Jersey',
  'NM': 'New Mexico',
  'NY': 'New York',
  'NC': 'North Carolina',
  'OH': 'Ohio',
  'OR': 'Oregon',
  'PA': 'Pennsylvania',
  'TX': 'Texas',
  'VA': 'Virginia',
  'WA': 'Washington',
};

/// Law for a state code, falling back to [kDefaultLaw].
Law lawFor(final String? code) => kLegalByState[code] ?? kDefaultLaw;

/// Display name for a state code, falling back to `'your state'`.
String stateNameFor(final String? code) => kStateNames[code] ?? 'your state';

/// Fractional age in years relative to [now]: whole years since birth
/// (birthday-adjusted) + days-since-last-birthday / 365. `null` on bad input.
double? ageFromDob(final String? iso, final DateTime now) {
  if (iso == null || iso.isEmpty) {
    return null;
  }
  final DateTime? dob = DateTime.tryParse(iso);
  if (dob == null) {
    return null;
  }
  var years = now.year - dob.year;
  var lastBirthday = DateTime(now.year, dob.month, dob.day);
  if (lastBirthday.isAfter(now)) {
    years -= 1;
    lastBirthday = DateTime(now.year - 1, dob.month, dob.day);
  }
  final int days = now.difference(lastBirthday).inDays;
  return years + days / 365;
}

/// Age shown to one decimal ("to the day"); empty string for `null`.
String fmtAge(final double? x) => x == null ? '' : x.toStringAsFixed(1);

/// Legality of a pairing of ages [a] and [b] under [law].
///
/// `null` if either age is unknown; `true` if both are at/above the age of
/// consent; otherwise legal only when the younger is at/above the state floor
/// and the age gap is within the close-in-age allowance.
bool? pairLegal(final double? a, final double? b, final Law law) {
  if (a == null || b == null) {
    return null;
  }
  if (a >= law.aoc && b >= law.aoc) {
    return true;
  }
  return math.min(a, b) >= law.floor && (a - b).abs() <= law.gap;
}

/// Scans integer partner ages 12..99 and returns the min/max legal ones,
/// or `null` when [a] is unknown or no partner age is legal.
({int min, int max})? legalRange(final double? a, final Law law) {
  if (a == null) {
    return null;
  }
  int? lo;
  int? hi;
  for (var age = 12; age <= 99; age++) {
    if (pairLegal(a, age.toDouble(), law) ?? false) {
      lo ??= age;
      hi = age;
    }
  }
  if (lo == null || hi == null) {
    return null;
  }
  return (min: lo, max: hi);
}

/// `'X–Y'`, or `'X and older'` when the max reaches 99; empty when unknown.
String legalRangeText(final ({int min, int max})? range) {
  if (range == null) {
    return '';
  }
  return range.max >= 99
      ? '${range.min} and older'
      : '${range.min}–${range.max}';
}
