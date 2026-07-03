// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the check-in flows and prepped consent.
/// Sources: docs/design_specs/02_session_morning_after.md §3–§4,
/// docs/design_specs/03_rules_bc_journal.md §2 and
/// docs/design_specs/07_state_and_behavior.md §4.8.
library;

// ── Session kinds returned by the begin events (spec 07 §4.8) ───────────────

const String sessionKindStandard = 'Standard · check-in done in 1m 40s';
const String sessionKindFull = 'Full check-in · everything green';
const String sessionKindPrepped = 'Prepped earlier · re-signed just now';

// ── Standard flow (spec 02 §3) ──────────────────────────────────────────────

const String stdStep1Title = 'Clear of alcohol & drugs?';
const String stdStep1Body =
    "Consent isn't real if either of you is impaired. Confirm you've had no "
    'alcohol or drugs tonight that could cloud a yes — or a no. Tap your '
    "name when that's true.";
const String stdStep1Note =
    'Had a few? No judgment — Safer Yes will suggest waiting and can set a '
    'check-back reminder.';
const String stdStep1Footnote =
    "Sam's phone nearby? You'd each sign on your own — Safer Yes switches to "
    'duo automatically.';
const String stdSignCta = 'Sign for both — Face ID / fingerprint';
const String stdStep2Title = 'Your ground rules';
const String stdStep2Cta = 'Still good — continue';
const String stdStep3Title = 'Say them out loud';
const String stdStep3Body =
    "Take turns. Your phones learn tonight's voices — and hearing the words "
    'makes them easy to reach for later.';
const String stdStep3Cta = 'We said them';
const String stdStep4Title = "You're both green";
const String stdStep4Body =
    'Check-in done in 1 minute 40 seconds.\nHave a lovely evening.';
const String stdBeginCta = 'Begin listening now';
const String stdSaveForLaterCta = 'Save for later tonight';

// ── Full flow (spec 02 §4) ──────────────────────────────────────────────────

const String fulStep1Body =
    'No alcohol or drugs tonight that could impair a yes — or a no? Each of '
    'you, tap your name to confirm.';
const String fulStep2Title = 'How are you feeling?';
const String fulStep2Body =
    "One word each. Sam answers on their phone — you won't see each other's "
    'answer unless you both share.';
const String fulStep2Note =
    '“Nervous” or “Unsure” gently slows the flow down — more talking, no '
    'rushing.';
const String fulFeelExcited = 'Excited';
const String fulFeelComfortable = 'Comfortable';
const String fulFeelNervous = 'Nervous';
const String fulFeelUnsure = 'Unsure';
const String fulStep3Title = 'Health recap';
const String fulStep3Sub = "What you've set up together — still accurate?";
const String fulStep3Cta = 'Still accurate — continue';
const String fulStep5Body = "Take turns — the phones learn tonight's voices.";
const String fulStep6Body =
    'Full check-in complete — feelings shared, health confirmed, rules '
    'refreshed.';

// ── Fresh re-sign before a prepped start (spec 03 §2) ───────────────────────

const String freshTitle = 'Still clear?';
const String freshBody =
    "It's been a while since you prepped. One fresh signature confirms "
    "nobody's had alcohol or drugs since — then listening begins.";
const String freshSignCta = 'Re-sign — Face ID / fingerprint';
const String freshNotTonightCta = 'Not tonight after all';
