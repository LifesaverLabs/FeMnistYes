// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Journal copy — verbatim strings from design specs 01 §6, 03 §§4–11 and
/// 07 §§4.13–4.14 (curly quotes, middots and em-dashes preserved).
library;

// ── Journal tab, locked state (spec 01 §6.1) ────────────────────────────────
const String jLockedTitle = 'Your journal is private';
const String jLockedBody =
    'Sessions, notes and milestones stay on this phone, encrypted. '
    'Only you can open them.';
const String jUnlockButton = 'Unlock — Face ID / fingerprint';

// ── Journal tab, unlocked state (spec 01 §6.2) ──────────────────────────────
const String jTitle = 'Journal';
const String jOnDeviceOnly = 'On-device only';
const String jSyncChipLabel = 'In sync with Sam';
const String jManageEntriesLabel = 'Manage entries';
const String jTrendHeader = 'Score trend · with Sam';
const String jReflectionHeader = 'Reflection';
const String jReflectionBody =
    "Three sessions this month, all ended green. Anything you'd like to "
    'note for yourselves?';
const String jReflectionCta = 'Add a private note →';
const String jEntryFooter =
    'Entry sealed with cryptographic hashes · tamper-evident · '
    'on this phone only';

// ── Manage entries / partner-scoped bulk delete (spec 03 §10) ───────────────
const String jmTitle = 'Manage entries';
const String jmSubtitle =
    'Your journal is grouped by the partner each session was with. You can '
    'permanently remove everything tied to a past partner — the entries stay '
    "only on this phone, so once deleted they're gone.";
const String jmTagCurrent = 'CURRENT';
const String jmTagPast = 'PAST';
const String jmCurrentPartnerInfo =
    'This is your current partner. Unlink them first to remove their history.';
String jmToastFor(final String name) => 'Deleted all entries with $name.';
String jmDeleteAllWith(final String name) => 'Delete all entries with $name';
String jmConfirmTitle(final String name) => 'Delete everything with $name?';
String jmConfirmBody(final String countLabel, final String name) =>
    'This permanently removes all $countLabel from your time with $name, '
    'including:';
const String jmDeletesScores =
    "Every session's final score, check-in and timeline";
const String jmDeletesNotes = 'Any private notes you wrote on those entries';
const String jmDeletesClips =
    'Any clips those sessions sealed, and their trend in your score history';
const String jmWarning =
    "This can't be undone. These entries live only on this phone — there's "
    'no backup to restore from.';
const String jmAckLabel =
    'I understand these entries will be permanently deleted.';
const String jmKeepThem = 'Keep them';

// ── Private note composer & history (spec 03 §§4.3, 5, 6) ───────────────────
const String jnTitle = 'A private note';
const String jnPrivacyBanner =
    'Only you ever see this. It stays on this phone, inside the sealed '
    "entry — Sam can't read it.";
const String jnEvidenceBanner =
    'Each version you save is timestamped and kept — tamper-evident — in '
    "this entry's history until you delete the whole entry. That way it can "
    'stand as evidence if you ever need to report a consent problem.';
const String jnPlaceholder =
    'What do you want to remember about this night — in your own words?';
const String jnDeleteLink = 'Delete this note';
const String jnHistoryTitle = 'Note history';
const String jnHistoryBanner =
    'Every saved version is kept here, timestamped and tamper-evident, until '
    "you delete the whole entry. Nobody else can see it — but it's here for "
    'you if you ever need to report a consent problem.';
const String jNoteHeader = 'Your private note';
const String jNoteRowEdit = 'Edit your private note';
const String jNoteRowAdd = 'Add a private note — only you ever see it';
const String jnTagCurrent = 'Current';
const String jnTagDeleted = 'Deleted';
const String jnTagEarlier = 'Earlier';
String jNoteMetaWritten(final String ts) => 'Written $ts';
String jNoteMetaEdited(final String ts) => ' · last edited $ts';
String jNoteRevLabelActive(final int n) =>
    'Version history · $n earlier ${n == 1 ? 'version' : 'versions'}';
String jNoteRevLabelDeleted(final int n) =>
    'A deleted note’s $n earlier '
    '${n == 1 ? 'version is' : 'versions are'} still sealed here';
String jNoteDeletedCardText(final String ts) =>
    'You deleted this note on $ts. Its earlier versions stay sealed with '
    'the entry.';

// ── Sealed clip (spec 03 §§7–9 / spec 07 §4.14) ─────────────────────────────
const String clipCardTitle = '30-sec clip from the yellow';
const String clipCardSub = 'Sealed & encrypted · auto-deletes Jul 22';
const String clipPlayRowTitle = 'Play the sealed clip';
const String clipStatusIdle = 'Sealed & encrypted · auto-deletes Jul 22';
const String clipStatusKept =
    'Kept — no auto-delete. Either of you can still remove it.';
const String clipStatusDelSent =
    'Delete requested — waiting for Sam to confirm on their phone';
const String clipStatusGone = 'Deleted on both phones · nothing remains';
const String clipKeepButton = 'Keep past Jul 22';
const String clipDeleteNowButton = 'Delete now';
const String clipKeptChip = 'Kept — no auto-delete';
const String clipDelSentRow = 'Delete requested — waiting for Sam to confirm.';
const String clipGoneRow = 'Deleted on both phones — nothing remains.';
const String clipBothFooter =
    'Deleting needs both of you — either can start it, the other confirms '
    'on their phone.';
const String clipDeleteTitle = 'Delete the sealed clip?';
const String clipDeleteBody =
    'This is evidence you both hold. To protect either of you, deleting it '
    'takes both signatures — Sam will get a request to confirm on their '
    "phone. It's gone from both phones only once you both agree.";
const String clipRequestDeletion = 'Request deletion';
const String clipKeepIt = 'Keep it';
const String clipCovTitle = 'Before you play it';
const String clipCovBody =
    'This 30-second clip is sealed evidence you both hold. Replaying it is '
    "your right — it comes with a promise about how you'll use it.";
const String clipCovTrust =
    "I'll only play this for people I trust in confidence — a counselor, "
    'lawyer, doctor, or someone close in my inner circle.';
const String clipCovNoPost =
    "I won't post it, screen-record it, or copy it to embarrass, expose, "
    'or pressure anyone.';
const String clipCovLogged =
    'Each time I open it is logged to the sealed record, and Sam is '
    'notified that I replayed it.';
const String clipCovException =
    'One exception: you may copy or hand over the clip to report a crime or '
    'a code-of-conduct violation — to police, a Title IX or HR office, '
    'a lawyer, or another proper authority. Safety and accountability come '
    'first.';
const String clipCovAgreeLabel = 'I understand and agree';
const String clipUnlockPlay = 'Unlock & play';
const String clipNotNow = 'Not now';
const String clipPlayerEyebrow = 'Sealed clip · the yellow';
const String clipPlayerTitle = '11:12 PM · Jun 22';
const String clipPlayerSub = '“Yellow” — Jess · 30 seconds';
const String clipElapsedPlaying = '0:11';
const String clipElapsedPaused = '0:00';
const String clipTotal = '0:30';
const String clipMemoryNote =
    'Decrypted in memory on this phone only — never re-recorded, streamed, '
    'or exported.';
const String clipPlayLineFresh = 'For your eyes — or a trusted professional’s';
String clipPlayLineOpened(final int n) => 'Opened $n× · Sam notified each time';
String clipLoggedLineFor(final int n) =>
    'Opened $n× · logged Jul 3 · Sam has been notified.';

// ── Shared-record reconciliation (spec 03 §11) ──────────────────────────────
const String jSyncTitlePaired = 'In sync with Sam';
const String jSyncTitleUnpaired = 'Your private records';
const String jSyncSub = 'Last reconciled just now';
