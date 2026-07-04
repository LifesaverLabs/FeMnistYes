// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Closeness data keys. All user-facing closeness copy — the dial sheet and the
/// home-card title/subtitle (incl. the ICU cue-count plural) — is in
/// `lib/l10n/app_en.arb`, resolved in `closeness_sheet.dart` / `closeness_card.dart`.
/// Only the week-order day keys remain here (data, not display copy).
/// Source: docs/design_specs/07_state_and_behavior.md §4.16.
library;

/// Day-chip keys, in week order (spec 07 §4.16, Mon…Sun).
const List<String> closenessDayKeys = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
