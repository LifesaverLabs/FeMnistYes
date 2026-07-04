// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Residual copy for the birth-control (Five Nines) topic that is not (yet)
/// resolved through `AppLocalizations`. Display strings have moved to
/// `lib/l10n/app_en.arb`; what remains here is a runtime-indexed list and the
/// composed, persisted plan summary the cubit assembles.
/// Sources: docs/design_specs/03_rules_bc_journal.md §3 and
/// docs/design_specs/07_state_and_behavior.md §4.4.
library;

// ── Stats card (spec 03 §3.4) ───────────────────────────────────────────────

/// The nine-count labels (verbatim). Indexed at runtime by the current rung,
/// so it stays a plain list rather than individual localized getters.
const List<String> birthControlNineNames = [
  'No nines yet',
  'One nine',
  'Two nines',
  'Three nines',
  'Four nines',
];

// ── Save (spec 03 §3.7 / 07 §4.4, verbatim summaries) ───────────────────────
//
// The cubit composes these into the persisted `summary` (dynamic, tier-3), so
// they stay here as data values rather than context-resolved display strings.

const String birthControlSummaryTryingToConceive =
    'Trying to conceive — cycle care instead of prevention';
const String birthControlSummaryNotApplicable = "Doesn't apply to us";
const String birthControlSummaryFiveNinesSuffix = 'five nines ★';
