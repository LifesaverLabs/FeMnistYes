// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Journal copy — verbatim strings from design specs 01 §6, 03 §§4–11 and
/// 07 §§4.13–4.14 (curly quotes, middots and em-dashes preserved).
library;

// ── Journal tab, locked state (spec 01 §6.1) ────────────────────────────────
const String journalLockedTitle = 'Your journal is private';
const String journalLockedBody =
    'Sessions, notes and milestones stay on this phone, encrypted. '
    'Only you can open them.';
const String journalUnlockButton = 'Unlock — Face ID / fingerprint';

// ── Journal tab, unlocked state (spec 01 §6.2) ──────────────────────────────
const String journalTitle = 'Journal';
const String journalOnDeviceOnly = 'On-device only';
const String journalSyncChipLabel = 'In sync with your partner';
const String journalManageEntriesLabel = 'Manage entries';
const String journalTrendHeader = 'Score trend · with your partner';
const String journalReflectionHeader = 'Reflection';
const String journalReflectionBody =
    "Three sessions this month, all ended green. Anything you'd like to "
    'note for yourselves?';
const String journalReflectionCta = 'Add a private note →';
const String journalEntryFooter =
    'Entry sealed with cryptographic hashes · tamper-evident · '
    'on this phone only';

// ── Manage entries / partner-scoped bulk delete (spec 03 §10) ───────────────
const String journalManageTitle = 'Manage entries';
const String journalManageSubtitle =
    'Your journal is grouped by the partner each session was with. You can '
    'permanently remove everything tied to a past partner — the entries stay '
    "only on this phone, so once deleted they're gone.";
const String journalManageTagCurrent = 'CURRENT';
const String journalManageTagPast = 'PAST';
const String journalManageCurrentPartnerInfo =
    'This is your current partner. Unlink them first to remove their history.';
String journalManageToastFor(final String name) =>
    'Deleted all entries with $name.';
String journalManageDeleteAllWith(final String name) =>
    'Delete all entries with $name';
String journalManageConfirmTitle(final String name) =>
    'Delete everything with $name?';
String journalManageConfirmBody(final String countLabel, final String name) =>
    'This permanently removes all $countLabel from your time with $name, '
    'including:';
const String journalManageDeletesScores =
    "Every session's final score, check-in and timeline";
const String journalManageDeletesNotes =
    'Any private notes you wrote on those entries';
const String journalManageDeletesClips =
    'Any clips those sessions sealed, and their trend in your score history';
const String journalManageWarning =
    "This can't be undone. These entries live only on this phone — there's "
    'no backup to restore from.';
const String journalManageAckLabel =
    'I understand these entries will be permanently deleted.';
const String journalManageKeepThem = 'Keep them';

// ── Private note composer & history (spec 03 §§4.3, 5, 6) ───────────────────
const String journalNoteTitle = 'A private note';
const String journalNotePrivacyBanner =
    'Only you ever see this. It stays on this phone, inside the sealed '
    "entry — your partner can't read it.";
const String journalNoteEvidenceBanner =
    'Each version you save is timestamped and kept — tamper-evident — in '
    "this entry's history until you delete the whole entry. That way it can "
    'stand as evidence if you ever need to report a consent problem.';
const String journalNotePlaceholder =
    'What do you want to remember about this night — in your own words?';
const String journalNoteDeleteLink = 'Delete this note';
const String journalNoteHistoryTitle = 'Note history';
const String journalNoteHistoryBanner =
    'Every saved version is kept here, timestamped and tamper-evident, until '
    "you delete the whole entry. Nobody else can see it — but it's here for "
    'you if you ever need to report a consent problem.';
const String journalNoteHeader = 'Your private note';
const String journalNoteRowEdit = 'Edit your private note';
const String journalNoteRowAdd = 'Add a private note — only you ever see it';
const String journalNoteTagCurrent = 'Current';
const String journalNoteTagDeleted = 'Deleted';
const String journalNoteTagEarlier = 'Earlier';
String journalNoteMetaWritten(final String ts) => 'Written $ts';
String journalNoteMetaEdited(final String ts) => ' · last edited $ts';
String journalNoteRevLabelActive(final int n) =>
    'Version history · $n earlier ${n == 1 ? 'version' : 'versions'}';
String journalNoteRevLabelDeleted(final int n) =>
    'A deleted note’s $n earlier '
    '${n == 1 ? 'version is' : 'versions are'} still sealed here';
String journalNoteDeletedCardText(final String ts) =>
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
    'Delete requested — waiting for your partner to confirm on their phone';
const String clipStatusGone = 'Deleted on both phones · nothing remains';
const String clipKeepButton = 'Keep past Jul 22';
const String clipDeleteNowButton = 'Delete now';
const String clipKeptChip = 'Kept — no auto-delete';
const String clipDelSentRow =
    'Delete requested — waiting for your partner to confirm.';
const String clipGoneRow = 'Deleted on both phones — nothing remains.';
const String clipBothFooter =
    'Deleting needs both of you — either can start it, the other confirms '
    'on their phone.';
const String clipDeleteTitle = 'Delete the sealed clip?';
const String clipDeleteBody =
    'This is evidence you both hold. To protect either of you, deleting it '
    'takes both signatures — your partner will get a request to confirm on '
    "their phone. It's gone from both phones only once you both agree.";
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
    'Each time I open it is logged to the sealed record, and your partner is '
    'notified that I replayed it.';
const String clipCovException =
    'One exception: you may copy or hand over the clip to report a crime or '
    'a code-of-conduct violation — to police, a Title IX or HR office, '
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
String clipPlayLineOpened(final int n) =>
    'Opened $n× · your partner notified each time';
String clipLoggedLineFor(final int n) =>
    'Opened $n× · logged Jul 3 · your partner has been notified.';

// ── Shared-record reconciliation (spec 03 §11) ──────────────────────────────
const String journalSyncTitlePaired = 'In sync with your partner';
const String journalSyncTitleUnpaired = 'Your private records';
const String journalSyncSub = 'Last reconciled just now';
