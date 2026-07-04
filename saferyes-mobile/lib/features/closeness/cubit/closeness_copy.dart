// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Copy for the closeness dial. The **sheet** strings have been migrated to
/// `lib/l10n/app_en.arb` (AppLocalizations) — see `closeness_sheet.dart`. What
/// remains here is (a) the day-chip keys and (b) the home-card feedback copy,
/// which is still derived in the bloc layer (`closeness_state.dart`) and is a
/// candidate for the next i18n slice (it needs bloc→screen resolution + ICU
/// plurals for the cue counts).
/// Sources: docs/design_specs/02_session_morning_after.md §5 and
/// docs/design_specs/07_state_and_behavior.md §4.16.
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
