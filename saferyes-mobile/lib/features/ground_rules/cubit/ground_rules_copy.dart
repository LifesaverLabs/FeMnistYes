// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the ground-rules editor.
/// Sources: docs/design_specs/03_rules_bc_journal.md §1 and
/// docs/design_specs/07_state_and_behavior.md §4.19.
library;

/// The default agreed rules.
const List<String> groundRulesDefaultRules = [
  'Condoms, every time',
  'Check in before anything new',
  '“Yellow” means pause, no questions',
];

/// Default confirmation stamp.
const String groundRulesDefaultStamp = 'May 12';

/// Stamp written when the partner confirms a change.
const String groundRulesStampToday = 'today';

/// Row sub while a change is awaiting the partner.
const String groundRulesAwaitingRowSub =
    'Change sent — waiting for your partner';

// ── Suggestions (sex-pair aware, spec 07 §4.19) ─────────────────────────────

const String groundRulesSuggestChoking = 'No choking';
const String groundRulesSuggestAnal = 'No anal sex';
const String groundRulesSuggestPhones = 'Phones stay out of reach';
const String groundRulesSuggestPhotos = 'No photos, ever';
const String groundRulesSuggestSober = 'Nothing new without a sober yes';
