// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the birth-control (Five Nines) topic.
/// Sources: docs/design_specs/03_rules_bc_journal.md §3 and
/// docs/design_specs/07_state_and_behavior.md §4.4.
library;

// ── Header (spec 03 §3.1) ───────────────────────────────────────────────────

const String birthControlBackLabel = 'Partner';
const String birthControlTitle = 'Birth control';
const String birthControlSubtitle =
    'Layers multiply. Two good layers beat one perfect one — aim for five '
    'nines of care.';

// ── Mode segments (spec 03 §3.2) ────────────────────────────────────────────

const String birthControlModePreventing = 'Preventing';
const String birthControlModeTrying = 'Trying';
const String birthControlModeDoesntApply = "Doesn't apply";

// ── Auto-complete banner (spec 03 §3.3) ─────────────────────────────────────

const String birthControlAutoBanner =
    "Based on the sexes on your two profiles, pregnancy isn't a risk for "
    "this pairing — this topic completed itself. If that's not right, fix "
    'it in Profile → Account.';

// ── Stats card (spec 03 §3.4) ───────────────────────────────────────────────

const String birthControlStatsLabel = 'Together, over 12 years';
const String birthControlFiveNinesLabel = 'Five nines ★';

/// The nine-count labels (verbatim).
const List<String> birthControlNineNames = [
  'No nines yet',
  'One nine',
  'Two nines',
  'Three nines',
  'Four nines',
];

/// Verdict branches (verbatim).
const String birthControlVerdictNoLayers =
    'No layers yet. With no method, typical couples see ~8,500 pregnancies '
    'per 10,000 in a year.';
const String birthControlVerdictFiveNines =
    'Five nines of care — fewer than 1 surprise per 10,000 couples over 12 '
    'years.';
const String birthControlVerdictLayers =
    'Layers multiply. Add another independent layer to climb toward five nines.';

const String birthControlRatesFootnote =
    'Rates are typical-use failures per 10,000 couples per year. Independent '
    'layers multiply: condoms alone are 87% reliable over a year — condoms + '
    'hormonal IUD are 99.997%.';

// ── Trying / doesn't-apply views (spec 03 §3.5–3.6) ─────────────────────────

const String birthControlTryingToConceiveTitle = 'Trying to conceive';
const String birthControlTryingToConceiveBody =
    'Wonderful. Safer Yes swaps prevention check-ins for cycle care — '
    'fertile-window awareness, and gentle reminders that consent matters '
    "just as much when you're trying.";
const String birthControlNotApplicableTitle = "Doesn't apply to us";
const String birthControlNotApplicableBody =
    "Pregnancy isn't a concern for your pairing. This topic completes "
    'automatically — you can change it anytime if things change.';

// ── Save (spec 03 §3.7 / 07 §4.4, verbatim summaries) ───────────────────────

const String birthControlSaveButtonLabel = 'Save our plan';
const String birthControlSummaryTryingToConceive =
    'Trying to conceive — cycle care instead of prevention';
const String birthControlSummaryNotApplicable = "Doesn't apply to us";
const String birthControlSummaryFiveNinesSuffix = 'five nines ★';
