// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the morning-after check-in.
/// Sources: docs/design_specs/02_session_morning_after.md §6 and
/// docs/design_specs/07_state_and_behavior.md §4.12.
library;

/// The survivor-support path refers users to Project Callisto; the UI opens
/// this URL from the "You may not be alone" screen.
const String callistoUrl = 'https://www.projectcallisto.org';

// ── Form (spec 02 §6.1) ─────────────────────────────────────────────────────

const String maFormTitle = 'About last night';
const String maQ1Label = 'How was it, for you?';
const String maChipWonderful = 'Wonderful';
const String maChipGood = 'Good';
const String maChipNotRight = 'Not right';
const String maQ2Label = 'Any pressure, or a boundary crossed?';
const String maChipNone = 'None';
const String maChipSome = 'Some — I want to say more';
const String maFormNote =
    'Honest answers make the scores mean something. "Not right" or "Some" '
    'never notifies Sam.';
const String maFormCta = 'Done';

// ── Done view (spec 07 §4.12, verbatim) ─────────────────────────────────────

const String maDoneTitleHonest = 'Logged — thanks for being honest';
const String maDoneTitleClear = 'Logged — all clear';
const String maDoneSubNotRight =
    '“Not right” caps last night at B− before session cues — yellows or a '
    'red pull it lower. Honest scores keep the whole system honest.';
const String maDoneSubGood =
    "A solid A. Last night's score blends your check-in, the session cues, "
    'and both morning answers.';
const String maDoneSubDefault =
    "Last night's score blends your check-in, the session itself, and both "
    "morning answers. It's in your journal now.";
const String maOverrideLink = "Doesn't feel right? Set the grade yourself";
const String maOverrideLabel = 'Your score — the one that counts';
const String maOverrideLogged =
    'Override logged — your score stands, the computed one stays in the '
    'sealed record';
const String maDoneCta = 'Done';

/// Override picker options, in display order (spec 07 §4.12).
const List<String> maOverrideGrades = ['A+', 'A', 'B+', 'B', 'B−', 'C'];

// ── Support hub (spec 02 §6.3) ──────────────────────────────────────────────

const String maSupportTitle = 'We hear you.\nYou set the pace now.';
const String maSupportBody =
    'Your answer is sealed to your record. Nothing happens without you '
    'choosing it.';
const String maSupCounselorTitle = 'Talk with a counselor';
const String maSupCounselorSub =
    'Referral to BetterHelp or another telehealth service.';
const String maSupPoliceTitle = 'Report a crime to police';
const String maSupPoliceSub =
    'If a line was crossed into assault, police should triage it. '
    "We'll precompose the 911 text or dial with you — you press send. "
    'Your sealed record can go with you.';
const String maSupSurvivorTitle = 'You may not be alone';
const String maSupSurvivorSub =
    'If others reported the same person, connect anonymously in a moderated '
    'space';
const String maSupDoneCta = 'Done for now';

// ── Record card (spec 07 §4.12, verbatim) ───────────────────────────────────

const String maRecordSavedTitle = 'Recorded and sealed';
const String maRecordSavedSub =
    'Kept in your record · Jun 22 · yours to use later';
const String maRecordUnsavedTitle = 'Just record it for now';
const String maRecordUnsavedSub =
    'Sealed, timestamped, yours to use later — or never';
const String maRecordSealCta = 'Seal it to my record';
const String maRecordSavedCallout =
    'Recorded and sealed to your Jun 22 entry. You can find it in your journal.';

// ── Police detail (spec 02 §6.5) ────────────────────────────────────────────

const String maPoliceBody =
    'If a line was crossed into assault, police can triage it. You stay in '
    'control the whole way — nothing sends until you press it.';
const String maPolicePrecomposeCta = 'Precompose a 911 text';
const String maPoliceDraftHeader = 'Draft ready · to 911';
const String maPoliceDraftBody =
    "I'm reporting a sexual assault that happened tonight, Jun 22, at "
    "[your location]. I'm safe now and can respond by text.";
const String maPoliceSendCta = 'You send it — press to open Messages';

// ── Survivor detail (spec 02 §6.6) ──────────────────────────────────────────

const String maSurvivorBody =
    'Some people find strength in knowing others reported the same person. '
    'This is opt-in, anonymous, and built to protect you — not to accuse '
    'anyone publicly.';
const String maSurvivorOptInCta = 'Add my report privately';
const String maSurvivorAddedTitle = 'Added privately';
const String maSurvivorAddedBody =
    'Held encrypted. If another person independently names the same '
    'individual, you’ll both be offered a moderated space — never before. '
    'Withdraw anytime to erase it.';
