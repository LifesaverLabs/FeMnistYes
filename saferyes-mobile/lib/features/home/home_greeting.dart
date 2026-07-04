// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Pure derivations for the Home greeting header (spec 01 §3.1). No Flutter
/// imports so the copy logic is exhaustively unit-testable.
library;

import 'package:intl/intl.dart';

/// Full date line, e.g. `'Wednesday, July 2'` (spec 01 §3.1).
String homeDateLine(final DateTime now) =>
    DateFormat('EEEE, MMMM d').format(now);

/// Time-of-day greeting, e.g. `'Good evening'` (spec 01 §3.1).
///
/// Morning < 12:00, afternoon < 17:00, evening otherwise.
String homeGreeting(final DateTime now) {
  final int hour = now.hour;
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
