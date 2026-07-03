// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the morning-after check-in.
/// Sources: docs/design_specs/02_session_morning_after.md §6 and
/// docs/design_specs/07_state_and_behavior.md §4.12.
library;

/// The survivor-support path refers users to Project Callisto; the UI opens
/// this URL from the "You may not be alone" screen.
const String callistoUrl = 'https://www.projectcallisto.org';

// ── Form (spec 02 §6.1) ─────────────────────────────────────────────────────

const String formTitle = 'About last night';
const String question1Label = 'How was it, for you?';
const String chipWonderful = 'Wonderful';
const String chipGood = 'Good';
const String chipNotRight = 'Not right';
const String question2Label = 'Any pressure, or a boundary crossed?';
const String chipNone = 'None';
const String chipSome = 'Some — I want to say more';
const String formNote =
    'Honest answers make the scores mean something. "Not right" or "Some" '
    'never notifies your partner.';
const String formCta = 'Done';

// ── Done view (spec 07 §4.12, verbatim) ─────────────────────────────────────

const String doneTitleHonest = 'Logged — thanks for being honest';
const String doneTitleClear = 'Logged — all clear';
const String doneSubNotRight =
    '“Not right” caps last night at B− before session cues — yellows or a '
    'red pull it lower. Honest scores keep the whole system honest.';
const String doneSubGood =
    "A solid A. Last night's score blends your check-in, the session cues, "
    'and both morning answers.';
const String doneSubDefault =
    "Last night's score blends your check-in, the session itself, and both "
    "morning answers. It's in your journal now.";
const String overrideLink = "Doesn't feel right? Set the grade yourself";
const String overrideLabel = 'Your score — the one that counts';
const String overrideLogged =
    'Override logged — your score stands, the computed one stays in the '
    'sealed record';
const String doneCta = 'Done';

/// Override picker options, in display order (spec 07 §4.12).
const List<String> overrideGradeOptions = ['A+', 'A', 'B+', 'B', 'B−', 'C'];

// ── Support hub (spec 02 §6.3) ──────────────────────────────────────────────

const String supportTitle = 'We hear you.\nYou set the pace now.';
const String supportBody =
    'Your answer is sealed to your record. Nothing happens without you '
    'choosing it.';
const String supportCounselorTitle = 'Talk with a counselor';
const String supportCounselorSub =
    'Referral to BetterHelp or another telehealth service.';
const String supportPoliceTitle = 'Report a crime to police';
const String supportPoliceSub =
    'If a line was crossed into assault, police should triage it. '
    "We'll precompose the 911 text or dial with you — you press send. "
    'Your sealed record can go with you.';
const String supportSurvivorTitle = 'You may not be alone';
const String supportSurvivorSub =
    'If others reported the same person, connect anonymously in a moderated '
    'space';
const String supportDoneCta = 'Done for now';

// ── Record card (spec 07 §4.12, verbatim) ───────────────────────────────────

const String recordSavedTitle = 'Recorded and sealed';
const String recordSavedSub =
    'Kept in your record · Jun 22 · yours to use later';
const String recordUnsavedTitle = 'Just record it for now';
const String recordUnsavedSub =
    'Sealed, timestamped, yours to use later — or never';
const String recordSealCta = 'Seal it to my record';
const String recordSavedCallout =
    'Recorded and sealed to your Jun 22 entry. You can find it in your journal.';

// ── Police detail (spec 02 §6.5) ────────────────────────────────────────────

const String policeBody =
    'If a line was crossed into assault, police can triage it. You stay in '
    'control the whole way — nothing sends until you press it.';
const String policePrecomposeCta = 'Precompose a 911 text';
const String policeDraftHeader = 'Draft ready · to 911';
const String policeDraftBody =
    "I'm reporting a sexual assault that happened tonight, Jun 22, at "
    "[your location]. I'm safe now and can respond by text.";
const String policeSendCta = 'You send it — press to open Messages';

// ── Survivor detail (spec 02 §6.6) ──────────────────────────────────────────

const String survivorBody =
    'Some people find strength in knowing others reported the same person. '
    'This is opt-in, anonymous, and built to protect you — not to accuse '
    'anyone publicly.';
const String survivorOptInCta = 'Add my report privately';
const String survivorAddedTitle = 'Added privately';
const String survivorAddedBody =
    'Held encrypted. If another person independently names the same '
    'individual, you’ll both be offered a moderated space — never before. '
    'Withdraw anytime to erase it.';
