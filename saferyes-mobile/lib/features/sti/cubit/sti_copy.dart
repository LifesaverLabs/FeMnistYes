// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Non-localized data constants for the STI conversation flow, plus the
/// handful of display strings still resolved inside [StiState] getters that
/// have no screen render-site yet (partner-facing disclosure spec 05 §10,
/// the testing-appointment status line spec 05 §4.3, and the panel
/// provenance note / missing-verb helpers). All copy rendered by
/// `sti_screen.dart` now lives in `app_en.arb` (AppLocalizations); resolve it
/// via `AppLocalizations.of(context).<name>`.
///
/// Sources: docs/design_specs/05_bond_sti_safety.md §4, §9, §10 and
/// docs/design_specs/07_state_and_behavior.md §4.6.
library;

import 'package:saferyes/features/sti/cubit/sti_state.dart' show StiState;

// ── Demo data / simulation constants ────────────────────────────────────────

/// Fixed date used by all imported results in the demo.
const String stiResultDate = 'Apr 18';

/// Platform health app names (spec 05 §9.2). These flow into `PanelEntry.source`
/// as data, not as translatable copy. Android reads Google Health Connect
/// (Medical Records / FHIR lab results); iOS reads Apple Health clinical records.
const String stiHealthAppAndroid = 'Health Connect';
const String stiHealthAppIos = 'Apple Health';

/// Connect-step provider text (spec 07 §4.6). Rendered per-platform via
/// `AppLocalizations.stiConnectProviderIos` / `stiConnectProviderAndroid`; both
/// are retained here as guard constants.
const String stiConnectProviderAndroid =
    'Health Connect reads lab results the health apps and providers on your '
    'Android phone share with it.';
const String stiConnectProviderIos =
    'Health Records works with most US hospitals, labs, and patient portals.';

/// Upload picker file names (spec 07 §4.6, verbatim) — stored as data.
const String stiUploadFileFiles = 'LabCorp_STI_Panel_Apr18.pdf';
const String stiUploadFilePhotos = 'IMG_4821_lab.jpg';
const String stiUploadFilePortal = 'MyChart_Results_Apr18.pdf';
const String stiUploadFileFallback = 'lab_report.pdf';

/// Simulated document parse duration (spec 07 §4.6).
const Duration stiParseDelay = Duration(milliseconds: 1600);

// ── Panel provenance note / missing-verb helpers (spec 05 §9.3.5) ───────────
// Consumed by StiState getters that are not yet rendered by any screen.

const String stiProvNoteRecords =
    'Pulled directly from your health records — signed by the lab, not typed in.';
const String stiProvNoteDocument =
    'Read from a report you uploaded. Your partner sees it came from a '
    'document, not a verified feed.';
const String stiMissingIs = "isn't";
const String stiMissingAre = "aren't";

// ── Partner-facing disclosure (spec 05 §10 / 07 §4.6) ───────────────────────
// Consumed by StiState.youLevelLabel / celibacyLine (no render-site yet).

const String stiHsLevelFull = 'Full results';
const String stiHsLevelDate = 'Tested-date only';
const String stiHsLevelVerbal = 'Conversation only';
const String stiHsCelWarnLine =
    'You reported partners since your last test — retest pending';
const String stiHsCelOkLine = 'No new partners reported since your last test';

// ── Testing appointment (spec 05 §4.3) ──────────────────────────────────────
// Consumed by StiState.appointmentStatusLine (no render-site yet).

const String stiApptNotified = 'Your partner has been notified';
const String stiApptTapToTell = 'Tap to let your partner know';
