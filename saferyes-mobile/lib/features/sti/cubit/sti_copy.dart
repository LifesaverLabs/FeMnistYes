// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the STI conversation flow.
/// Sources: docs/design_specs/05_bond_sti_safety.md §4, §9, §10 and
/// docs/design_specs/07_state_and_behavior.md §4.6.
library;

// ── Demo data / simulation constants ────────────────────────────────────────

/// Fixed date used by all imported results in the demo.
const String stiResultDate = 'Apr 18';

/// Platform health app names (spec 05 §9.2).
const String stiHealthAppAndroid = 'CommonHealth';
const String stiHealthAppIos = 'Apple Health';

/// Connect-step provider text (spec 07 §4.6).
const String stiConnectProviderAndroid =
    'CommonHealth connects to thousands of US clinics, labs, and health systems.';
const String stiConnectProviderIos =
    'Health Records works with most US hospitals, labs, and patient portals.';

/// Upload picker file names (spec 07 §4.6, verbatim).
const String stiUploadFileFiles = 'LabCorp_STI_Panel_Apr18.pdf';
const String stiUploadFilePhotos = 'IMG_4821_lab.jpg';
const String stiUploadFilePortal = 'MyChart_Results_Apr18.pdf';
const String stiUploadFileFallback = 'lab_report.pdf';

/// Simulated document parse duration (spec 07 §4.6).
const Duration stiParseDelay = Duration(milliseconds: 1600);

// ── Intro step (spec 05 §9.1) ───────────────────────────────────────────────

const String stiIntroBackLabel = 'Partner';
const String stiIntroTitle = 'The STI conversation';
const String stiIntroBody =
    'The talk everyone dreads, made ten minutes long and once ever. You each '
    'answer privately, share only what you choose, then talk it through with '
    'a little help.';
const String stiIntroStep1 =
    'Your status, answered privately — your partner does the same on their phone';
const String stiIntroStep2 =
    'Choose how much to share — full results, dates only, or just talk';
const String stiIntroStep3 =
    'Talk, with three gentle prompts to carry you through it';
const String stiIntroLegal =
    "Safer Yes can't certify anyone is STI-free. What we can attest is that "
    'dated lab results exist for each major panel. Kept-up, negative testing '
    'lets you place reasonable confidence in the provider, the testing '
    "process, and each other's word — it is not a medical clearance.";
const String stiIntroPrivacy =
    'Answers are encrypted on your phone. Your partner never sees more than '
    'the sharing level you pick — and neither does anyone else, ever.';
const String stiIntroCta = 'Start — about 10 minutes';

// ── Mine step (spec 05 §9.2) ────────────────────────────────────────────────

const String stiMineTitle = 'Your status — private for now';
const String stiMineLastPanelLabel = 'Last full STI panel';
const String stiMineChipRecent = 'Within 3 months';
const String stiMineChipYear = 'Within a year';
const String stiMineChipLonger = 'Longer ago';
const String stiMineChipNever = 'Never tested';
const String stiMineSinceLabel = 'Since that test';
const String stiMineChipCelibate = 'Celibate since';
const String stiMineChipPartners = "I've had partners";
const String stiMineCelNoWarning =
    'Then that panel may not reflect today. Please get tested again and '
    "update this before your first Safer Yes session — it's the honest "
    'thing, and it protects you both.';
const String stiMineVerifyTitle = 'Verify from my medical records';
const String stiMineTestingNote =
    "Never tested? No shame — we'll point you to clinics and at-home "
    'options, and you can finish this after.';
const String stiMineSeeTestingOptions = 'See testing options';
const String stiMineContinue = 'Continue';

// ── Verify step (spec 05 §9.3) ──────────────────────────────────────────────

const String stiVerifyTitle = 'Pull from your health records';
const String stiVerifySearchCta = 'Search ';
const String stiVerifyUploadLink = 'Or upload a lab report instead';
const String stiVerifyConnectCta = "I've connected it — search again";
const String stiVerifyConnectUploadLink = 'Upload a report instead';
const String stiVerifyPickPdfTitle = 'Choose a PDF';
const String stiVerifyPickPdfSub =
    'From Files, MyChart, or your patient portal';
const String stiVerifyPickPhotoTitle = 'Choose a photo';
const String stiVerifyPickPhotoSub =
    'A picture of your printed or on-screen results';
const String stiVerifyPickFilesTitle = 'Browse Files';
const String stiVerifyPickFilesSub = 'iCloud Drive, Google Drive, Downloads';
const String stiVerifyParsingTitle = 'Reading your report';
const String stiVerifyUsePanelCta = 'Use these results';
const String stiVerifyAddMissingCta = 'Add missing from a report';

// ── Panel summary derived strings (spec 05 §9.3.5 / 07 §4.6) ────────────────

const String stiPanelNegative = 'Negative';
const String stiPanelNotOnFile = 'Not on file';
const String stiPanelFromUpload = 'From uploaded report';
const String stiPanelFromRecordsPrefix = 'From records · ';
const String stiPanelNoResult = 'No result on file';
const String stiProvBadgeRecords = 'Verified from records';
const String stiProvBadgeDocument = 'From a document you uploaded';
const String stiProvBadgeMixed = 'Records + uploaded report';
const String stiProvNoteRecords =
    'Pulled directly from your health records — signed by the lab, not typed in.';
const String stiProvNoteDocument =
    'Read from a report you uploaded. Your partner sees it came from a '
    'document, not a verified feed.';
const String stiVerTitleGaps = 'Verified — with gaps';
const String stiVerTitleClean = 'Verified status';
const String stiMissingIs = "isn't";
const String stiMissingAre = "aren't";

// ── Share step (spec 05 §9.4) ───────────────────────────────────────────────

const String stiShareTitle = 'How much to share?';
const String stiShareSub =
    "Your partner picks their own level — you might choose differently, and "
    "that's fine.";
const String stiShareFullTitle = 'Full results';
const String stiShareFullSub =
    'Your partner sees the panel — dates, results, verification';
const String stiShareDateTitle = 'Tested-date only';
const String stiShareDateSub =
    'Your partner sees when and whether it was verified — not the details';
const String stiShareVerbalTitle = "We'll just talk";
const String stiShareVerbalSub =
    'Nothing shared in-app — the conversation is the disclosure';

// ── Talk step (spec 05 §9.5) ────────────────────────────────────────────────

const String stiTalkTitle = 'Now talk — phones down';
const String stiTalkSub =
    'Three prompts, in order. Take turns, no interrupting, and let the '
    'awkward parts be awkward — they pass.';
const String stiTalkPrompt1 =
    '“When were we each last tested — and how did that panel go?”';
const String stiTalkPrompt2 =
    '“What does protection mean for us, given what we just shared?”';
const String stiTalkPrompt3 =
    '“If anything ever changes for either of us, how do we want to tell each other?”';
const String stiTalkCta = 'We talked it through';

// ── Satisfy step (spec 05 §9.6 / 07 §4.6) ───────────────────────────────────

const String stiSatisfyTitle = 'Are you each satisfied?';
const String stiSatisfySub =
    "Now that you've each seen what the other shared, you both say so — in "
    'your own words, on your own phone. Either of you can ask for more '
    "testing first; the topic waits until you're both comfortable.";
const String stiSatisfyYouChipYes = "I'm satisfied";
const String stiSatisfyYouChipMore = 'More testing first';
const String stiSatisfyPartnerChipYes = 'Satisfied';
const String stiSatisfyPartnerChipMore = 'More testing first';
const String stiSatMoreWhoBoth = 'You both';
const String stiSatMoreWhoYou = 'You';
const String stiSatMoreWhoPartner = 'Your partner';
const String stiSatMoreVerbWant = 'want';
const String stiSatMoreVerbWants = 'wants';
const String stiSatisfyCta = "You're both satisfied — continue";
const String stiSatisfySaveCta = 'Save & come back after testing';
const String stiSatisfyWaiting = 'Waiting on both of you to answer';

// ── Finish step (spec 05 §9.7) ──────────────────────────────────────────────

const String stiFinishTitle = 'The talk everyone dreads —\ndone, once, forever';
const String stiFinishBody =
    "You both said you're satisfied with what you saw. Sealed to your "
    'consent record at your chosen sharing levels — it only reopens if '
    'either of you updates your status or asks for fresh testing.';
const String stiFinishDisclaimer =
    'This records that dated lab results were attested — not a guarantee '
    'that either of you is free of every STI. Keep testing on your '
    "provider's schedule.";
const String stiFinishCta = 'Complete the topic';

// ── Testing appointment (spec 05 §4.3) ──────────────────────────────────────

const String stiApptEntryTitle = "I've made an appointment";
const String stiApptEntrySub =
    "Enter the clinic and date so you can tell your partner it's on the way";
const String stiApptFormTitle = 'Log your appointment';
const String stiApptSaveCta = 'Save appointment';
const String stiApptBookedTitle = 'Appointment booked';
const String stiApptTellCta = "Let your partner know I've booked a test";
const String stiApptToldLine = "Your partner's been told a test is on the way";
const String stiApptChangeCancel = 'Change or cancel';
const String stiApptNotified = 'Your partner has been notified';
const String stiApptTapToTell = 'Tap to let your partner know';

// ── Partner-facing disclosure (spec 05 §10 / 07 §4.6) ───────────────────────

const String stiHsLevelFull = 'Full results';
const String stiHsLevelDate = 'Tested-date only';
const String stiHsLevelVerbal = 'Conversation only';
const String stiHsCelWarnLine =
    'You reported partners since your last test — retest pending';
const String stiHsCelOkLine = 'No new partners reported since your last test';
