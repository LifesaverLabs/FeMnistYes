// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Date/time formatters (spec 07 §2.6). Pure Dart.
library;

import 'dart:math' as math;

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// `'Ddd, Mon D'` (e.g. `'Sat, Jun 27'`); falls back to the raw string on
/// parse error.
String fmtDate(final String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) {
    return iso;
  }
  return '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
}

/// Safety-timer countdown: clamps at 0; `h:MM:SS` when hours > 0 else `M:SS`
/// (minutes zero-padded only in the hour form; seconds always padded).
String fmtCountdown(final int ms) {
  final total = math.max(0, ms) ~/ 1000;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final ss = (total % 60).toString().padLeft(2, '0');
  if (h > 0) {
    return '$h:${m.toString().padLeft(2, '0')}:$ss';
  }
  return '$m:$ss';
}

/// `'Mon D, H:MM AM/PM'` (12-hour, hour 0 → 12).
String fmtTs(final DateTime dt) {
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  final ap = dt.hour < 12 ? 'AM' : 'PM';
  return '${_months[dt.month - 1]} ${dt.day}, $h:$mm $ap';
}

/// [fmtTs] for a milliseconds-since-epoch timestamp (local time).
String fmtTsMs(final int ms) => fmtTs(DateTime.fromMillisecondsSinceEpoch(ms));
