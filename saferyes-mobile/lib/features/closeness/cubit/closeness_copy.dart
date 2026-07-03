// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the closeness dial.
/// Sources: docs/design_specs/02_session_morning_after.md §5 and
/// docs/design_specs/07_state_and_behavior.md §4.16.
library;

// ── Sheet (spec 02 §5) ──────────────────────────────────────────────────────

const String iwSheetTitle = "Lately, I'd like…";
const String iwChipMore = 'More';
const String iwChipSame = 'The same';
const String iwChipLess = 'Less, for now';
const String iwCuesLabel = 'Cues to share — optional';
const String iwCue1 = 'A hand on your shoulder = “try me”';
const String iwCue2 = 'Candle lit on the nightstand';
const String iwCue3 = 'Our playlist on = green light';
const String iwZonesLabel = 'Green evenings — optional';
const String iwZonesFootnote =
    'Computed from calendar free/busy blocks on this phone — no AI involved.';
const String iwNoteLabel = 'Say more — optional';
const String iwNotePlaceholder = 'A sentence, or nothing at all';
const String iwTalkToggle = "I'm open to talking it through";
const String iwFooterNote =
    'A signal, never a demand — a “less” needs no reason, though one may '
    'ride along if you want.';
const String iwSendCta = 'Send to Sam';
const String iwCancel = 'Cancel';

/// Day-chip keys, in week order (spec 07 §4.16 `iwZones`, Mon…Sun).
const List<String> iwDayKeys = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

// ── Home-card feedback (spec 07 §4.16, verbatim) ────────────────────────────

const String iwCardTitleIdle = 'How close, lately?';
const String iwCardTitleMore = 'Signal sent — more closeness';
const String iwCardTitleLess = 'Signal sent — less for now';
const String iwCardTitleSame = 'Signal sent — happily in sync';

const String iwCardSubIdle =
    'Tell Sam you’d welcome more — or need less — without making it a whole '
    'conversation';
const String iwCardSubNoCues = 'No cues yet';
const String iwCardSubLessTalk = 'Sam knows — and that you’re open to talking';
const String iwCardSubLessQuiet = 'Sam simply knows — no reasons needed';
const String iwCardSubSame = 'Sam knows you’re content as-is';
