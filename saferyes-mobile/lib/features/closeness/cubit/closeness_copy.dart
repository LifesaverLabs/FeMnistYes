// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the closeness dial.
/// Sources: docs/design_specs/02_session_morning_after.md §5 and
/// docs/design_specs/07_state_and_behavior.md §4.16.
library;

// ── Sheet (spec 02 §5) ──────────────────────────────────────────────────────

const String closenessSheetTitle = "Lately, I'd like…";
const String closenessChipMore = 'More';
const String closenessChipSame = 'The same';
const String closenessChipLess = 'Less, for now';
const String closenessCuesLabel = 'Cues to share — optional';
const String closenessCue1 = 'A hand on your shoulder = “try me”';
const String closenessCue2 = 'Candle lit on the nightstand';
const String closenessCue3 = 'Our playlist on = green light';
const String closenessZonesLabel = 'Green evenings — optional';
const String closenessZonesFootnote =
    'Computed from calendar free/busy blocks on this phone — no AI involved.';
const String closenessNoteLabel = 'Say more — optional';
const String closenessNotePlaceholder = 'A sentence, or nothing at all';
const String closenessTalkToggle = "I'm open to talking it through";
const String closenessFooterNote =
    'A signal, never a demand — a “less” needs no reason, though one may '
    'ride along if you want.';
const String closenessSendCta = 'Send to your partner';
const String closenessCancel = 'Cancel';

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

// ── Home-card feedback (spec 07 §4.16, verbatim) ────────────────────────────

const String closenessCardTitleIdle = 'How close, lately?';
const String closenessCardTitleMore = 'Signal sent — more closeness';
const String closenessCardTitleLess = 'Signal sent — less for now';
const String closenessCardTitleSame = 'Signal sent — happily in sync';

const String closenessCardSubIdle =
    'Tell your partner you’d welcome more — or need less — without making it a '
    'whole conversation';
const String closenessCardSubNoCues = 'No cues yet';
const String closenessCardSubLessTalk =
    'Your partner knows — and that you’re open to talking';
const String closenessCardSubLessQuiet =
    'Your partner simply knows — no reasons needed';
const String closenessCardSubSame = 'Your partner knows you’re content as-is';
