// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Non-display constants for the morning-after check-in. User-facing copy now
/// lives in `lib/l10n/app_en.arb` (AppLocalizations); see the screen.
/// Sources: docs/design_specs/02_session_morning_after.md §6 and
/// docs/design_specs/07_state_and_behavior.md §4.12.
library;

/// The survivor-support path refers users to Project Callisto; the UI opens
/// this URL from the "You may not be alone" screen.
const String callistoUrl = 'https://www.projectcallisto.org';

/// Override picker options, in display order (spec 07 §4.12). Grade letters are
/// locale-independent, so they stay a plain const list.
const List<String> overrideGradeOptions = ['A+', 'A', 'B+', 'B', 'B−', 'C'];
