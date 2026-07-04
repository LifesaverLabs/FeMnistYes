// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Age + jurisdiction legality engine (spec 07 §4.5). Pure Dart.
library;

import 'dart:math' as math;

/// Age-of-consent parameters for one jurisdiction.
class JurisdictionLaw {
  const JurisdictionLaw({
    required this.aoc,
    required this.gap,
    required this.floor,
  });

  /// Age of consent.
  final int aoc;

  /// Close-in-age exemption span, in years.
  final int gap;

  /// Absolute minimum age for the close-in-age exemption.
  final int floor;
}

/// Illustrative per-state law table (spec 07 §4.5).
// ignore: constant_identifier_names
const Map<String, JurisdictionLaw> LEGAL = {
  'AL': JurisdictionLaw(aoc: 16, gap: 2, floor: 12),
  'AK': JurisdictionLaw(aoc: 16, gap: 3, floor: 13),
  'AZ': JurisdictionLaw(aoc: 18, gap: 2, floor: 15),
  'CA': JurisdictionLaw(aoc: 18, gap: 3, floor: 14),
  'CO': JurisdictionLaw(aoc: 17, gap: 4, floor: 15),
  'CT': JurisdictionLaw(aoc: 16, gap: 3, floor: 13),
  'DC': JurisdictionLaw(aoc: 16, gap: 4, floor: 13),
  'FL': JurisdictionLaw(aoc: 18, gap: 2, floor: 16),
  'GA': JurisdictionLaw(aoc: 16, gap: 3, floor: 14),
  'HI': JurisdictionLaw(aoc: 16, gap: 5, floor: 14),
  'IL': JurisdictionLaw(aoc: 17, gap: 5, floor: 13),
  'MA': JurisdictionLaw(aoc: 16, gap: 3, floor: 13),
  'MI': JurisdictionLaw(aoc: 16, gap: 3, floor: 13),
  'NV': JurisdictionLaw(aoc: 16, gap: 2, floor: 14),
  'NJ': JurisdictionLaw(aoc: 16, gap: 4, floor: 13),
  'NM': JurisdictionLaw(aoc: 17, gap: 4, floor: 13),
  'NY': JurisdictionLaw(aoc: 17, gap: 4, floor: 13),
  'NC': JurisdictionLaw(aoc: 16, gap: 4, floor: 13),
  'OH': JurisdictionLaw(aoc: 16, gap: 3, floor: 13),
  'OR': JurisdictionLaw(aoc: 18, gap: 3, floor: 15),
  'PA': JurisdictionLaw(aoc: 16, gap: 4, floor: 13),
  'TX': JurisdictionLaw(aoc: 17, gap: 3, floor: 14),
  'VA': JurisdictionLaw(aoc: 18, gap: 3, floor: 15),
  'WA': JurisdictionLaw(aoc: 16, gap: 2, floor: 14),
};

/// Used when the state is unset or unknown (spec 07 §4.5).
// ignore: constant_identifier_names
const JurisdictionLaw DEFAULT_LAW = JurisdictionLaw(aoc: 16, gap: 4, floor: 13);

/// State codes → full display names (`DC` → `'Washington, D.C.'`).
// ignore: constant_identifier_names
const Map<String, String> STATE_NAMES = {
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

/// Law for [code]; falls back to [DEFAULT_LAW] when unset or unknown.
JurisdictionLaw lawFor(final String? code) => LEGAL[code] ?? DEFAULT_LAW;

/// Fractional age from an ISO-8601 date-of-birth string relative to [now]:
/// whole years since birth (birthday-adjusted) plus
/// days-since-last-birthday / 365. Returns `null` on bad input.
double? ageFromDob(final String? iso, {required final DateTime now}) {
  if (iso == null || iso.isEmpty) {
    return null;
  }
  final dob = DateTime.tryParse(iso);
  if (dob == null) {
    return null;
  }
  final today = DateTime.utc(now.year, now.month, now.day);
  var years = now.year - dob.year;
  var lastBirthday = DateTime.utc(dob.year + years, dob.month, dob.day);
  if (lastBirthday.isAfter(today)) {
    years--;
    lastBirthday = DateTime.utc(dob.year + years, dob.month, dob.day);
  }
  final days = today.difference(lastBirthday).inDays;
  return years + days / 365;
}

/// `'{age to 1 decimal}'` (spec: `fmtAge(x) = x.toFixed(1)`).
String fmtAge(final double x) => x.toStringAsFixed(1);

/// Whether the pair of ages is legal under [law] (spec 07 §4.5).
///
/// `null` if either age is unknown; `true` when both are at or above the age
/// of consent; otherwise the close-in-age exemption:
/// `min(a,b) >= floor && |a − b| <= gap`.
bool? pairLegal(
  final double? a,
  final double? b, {
  final JurisdictionLaw law = DEFAULT_LAW,
}) {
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
({int min, int max})? legalRange(
  final double? a, {
  final JurisdictionLaw law = DEFAULT_LAW,
}) {
  if (a == null) {
    return null;
  }
  int? lo;
  int? hi;
  for (var b = 12; b <= 99; b++) {
    if (pairLegal(a, b.toDouble(), law: law) ?? false) {
      lo ??= b;
      hi = b;
    }
  }
  if (lo == null || hi == null) {
    return null;
  }
  return (min: lo, max: hi);
}

/// `'X–Y'`, or `'X and older'` when the max reaches 99 (spec 07 §4.5).
String legalRangeText(final ({int min, int max})? range) {
  if (range == null) {
    return '';
  }
  if (range.max >= 99) {
    return '${range.min} and older';
  }
  return '${range.min}–${range.max}';
}

/// Hard minimum: under 14 cannot use Safer Yes (spec 07 §4.5).
bool myTooYoung(final double? age) => age != null && age < 14;

/// 14 ≤ age < 18 (spec 07 §4.5).
bool myIsMinor(final double? age) => age != null && age >= 14 && age < 18;
