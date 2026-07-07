// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the ground-rules editor.
/// Sources: docs/design_specs/03_rules_bc_journal.md §1 and
/// docs/design_specs/07_state_and_behavior.md §4.19.
library;

/// The default agreed rules — a realistic starter set for how modern
/// dating actually goes, not a sanitized brochure. Couples edit freely;
/// these just make the first conversation easier to start.
const List<String> groundRulesDefaultRules = [
  'Condoms, every time',
  'Protection stays on — taking it off mid-way is never okay',
  'Check in before anything new',
  '“Yellow” means pause, no questions',
  'A no is a whole answer — nobody asks twice in the same night',
  'Drinks or weed on board? Big firsts wait for a sober night',
  'Anyone new since last time gets said out loud — before, not after',
  'No photos or videos, not even “just for us”',
  'What happens between us stays out of the group chat',
  'Nobody bolts after — aftercare counts as part of it',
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
const String groundRulesSuggestTested = 'Fresh STI results before we go further';
const String groundRulesSuggestMorningText = 'Morning-after text, always';
const String groundRulesSuggestNoGhosting =
    'If it’s over, we say so — no ghosting';
const String groundRulesSuggestExes = 'Exes come up before they come around';
