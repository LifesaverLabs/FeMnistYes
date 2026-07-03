// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the birth-control (Five Nines) topic.
/// Sources: docs/design_specs/03_rules_bc_journal.md §3 and
/// docs/design_specs/07_state_and_behavior.md §4.4.
library;

// ── Header (spec 03 §3.1) ───────────────────────────────────────────────────

const String bcBackLabel = 'Partner';
const String bcTitle = 'Birth control';
const String bcSubtitle =
    'Layers multiply. Two good layers beat one perfect one — aim for five '
    'nines of care.';

// ── Mode segments (spec 03 §3.2) ────────────────────────────────────────────

const String bcModePreventing = 'Preventing';
const String bcModeTrying = 'Trying';
const String bcModeDoesntApply = "Doesn't apply";

// ── Auto-complete banner (spec 03 §3.3) ─────────────────────────────────────

const String bcAutoBanner =
    "Based on the sexes on your two profiles, pregnancy isn't a risk for "
    "this pairing — this topic completed itself. If that's not right, fix "
    'it in Profile → Account.';

// ── Stats card (spec 03 §3.4) ───────────────────────────────────────────────

const String bcStatsLabel = 'Together, over 12 years';
const String bcFiveNinesLabel = 'Five nines ★';

/// `nineNames` (verbatim).
const List<String> bcNineNames = [
  'No nines yet',
  'One nine',
  'Two nines',
  'Three nines',
  'Four nines',
];

/// `bcVerdict` branches (verbatim).
const String bcVerdictNoLayers =
    'No layers yet. With no method, typical couples see ~8,500 pregnancies '
    'per 10,000 in a year.';
const String bcVerdictFiveNines =
    'Five nines of care — fewer than 1 surprise per 10,000 couples over 12 '
    'years.';
const String bcVerdictLayers =
    'Layers multiply. Add another independent layer to climb toward five nines.';

const String bcRatesFootnote =
    'Rates are typical-use failures per 10,000 couples per year. Independent '
    'layers multiply: condoms alone are 87% reliable over a year — condoms + '
    'hormonal IUD are 99.997%.';

// ── Trying / doesn't-apply views (spec 03 §3.5–3.6) ─────────────────────────

const String bcTtcTitle = 'Trying to conceive';
const String bcTtcBody =
    'Wonderful. Safer Yes swaps prevention check-ins for cycle care — '
    'fertile-window awareness, and gentle reminders that consent matters '
    "just as much when you're trying.";
const String bcNaTitle = "Doesn't apply to us";
const String bcNaBody =
    "Pregnancy isn't a concern for your pairing. This topic completes "
    'automatically — you can change it anytime if things change.';

// ── Save (spec 03 §3.7 / 07 §4.4, verbatim summaries) ───────────────────────

const String bcSaveCta = 'Save our plan';
const String bcSummaryTtc =
    'Trying to conceive — cycle care instead of prevention';
const String bcSummaryNa = "Doesn't apply to us";
const String bcSummaryFiveNinesSuffix = 'five nines ★';
