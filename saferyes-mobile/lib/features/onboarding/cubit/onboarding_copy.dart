// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.


/// Verbatim onboarding copy (spec 06 §3, spec 07 §4.17).
library;

import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_script.dart';

// ── Welcome carousel (06 §3.1) ──────────────────────────────────────────

const String kWelcomeBtnNext = 'Next';
const String kWelcomeBtnGetStarted = 'Get started';
const String kWelcomeHaveAccount = 'I already have an account';

// ── Account step (06 §3.2) ──────────────────────────────────────────────

const String kAcctPickTitle = 'Create your account';
const String kAcctApple = 'Continue with Apple';
const String kAcctGoogle = 'Continue with Google';
const String kAcctEmail = 'Sign up with email';

/// Demo provider sign-in identities.
const String kDemoName = 'Jess Chen';
const String kDemoAppleEmail = 'jess@icloud.com';
const String kDemoGoogleEmail = 'jess@gmail.com';

const String kAcctEmailTitle = 'Your details';
const String kAcctEmailSubmit = 'Create account';
const String kAcctIdentityTitle = 'A few things about you';

// ── How step (06 §3.3) ──────────────────────────────────────────────────

const String kHowTitle = 'How Safer Yes works';

// ── Perms step (06 §3.4) ────────────────────────────────────────────────

const String kPermsTitle = 'A few permissions';

// ── Lock step (06 §3.5) ─────────────────────────────────────────────────

const String kLockTitle = 'Set a PIN';
const String kLockBioTitle = 'Also unlock with Face ID / fingerprint';
const String kLockBioSubOn = 'Enabled';
const String kLockBioSubOff = 'Faster than typing your PIN';
// Shown in the OS biometric prompt when enrolling unlock during onboarding.
const String kLockBioEnrollReason =
    'Confirm it’s you to turn on Face ID / fingerprint unlock';

// ── Words step (06 §3.6, 07 §4.17) ──────────────────────────────────────

const String kWordsTitle = 'Choose your safewords';
const List<String> kYellowWordOptions = <String>[
  'Yellow',
  'Pause',
  'Slow down',
];
const List<String> kRedWordOptions = <String>[
  'Red light',
  'Mayday',
  'Stop now',
];
const String kDefaultYellowWord = kDefaultYellowSafeword;
const String kDefaultRedWord = kDefaultRedSafeword;

// ── Voice step (06 §3.7, 07 §4.17) ──────────────────────────────────────

const String kVoiceTitle = 'Teach it your voice';
const String kVoicePhraseFirst = VoiceEnrollmentScript.passage;
const String kVoicePhraseDone = 'All three captured';
const String kVoiceBtnHold = 'Tap to record';
const String kVoiceBtnNext = 'Record next phrase';
const String kVoiceBtnReady = 'Voiceprint ready';
const String kVoiceBtnRecording = 'Listening…';
const String kVoiceBtnSaving = 'Saving your voiceprint…';
const String kVoiceBtnRetry = 'Didn’t catch that — try again';
const String kVoiceContinue = 'Voiceprint ready — continue';

// ── Check step: prove the safewords land (mandatory speak-check) ────────

const String kCheckTitle = 'Prove they land';
const String kCheckBody =
    'Now say each safeword like you mean it. Your phone has to catch the '
    "word and know it's you — then they're locked in.";
const String kCheckPhraseDone = 'Both safewords land';
const String kCheckBtnSpeak = 'Tap, then say it';
const String kCheckBtnListening = 'Listening…';
const String kCheckBtnRetry = 'Try it again';
const String kCheckBtnConfirmed = 'Safewords confirmed';
const String kCheckContinue = 'Safewords confirmed — continue';
const String kCheckFailNotHeard =
    "We didn't catch it. Give it one more go — a touch louder — or pick "
    'words that are easier to hear.';
const String kCheckFailNotYou =
    "We heard the word, but it didn't sound like you. Try again, or "
    're-record your voice.';
const String kCheckFailUnavailable =
    "The microphone isn't available right now. Check the mic permission, "
    'then try again.';
const String kCheckLinkNewWords = 'Pick different words';
const String kCheckLinkReRecord = 'Re-record my voice';

// ── Pair step (06 §3.8, 07 §4.17) ───────────────────────────────────────

const String kPairTitle = 'Connect your partner';
const String kPairSkip = "Skip for now — I'll pair later";
const String kInviteLink = 'get.safeword.app/j/JESS-7K2P';
const String kInviteUrl = 'https://get.safeword.app/j/JESS-7K2P';
const String kInviteShareTitle = 'Join me on Safer Yes';
const String kInviteShareText =
    'I’m setting up Safer Yes so we can look out for each other. Install it and '
    'run setup to the pairing step, then we’ll link up: $kInviteUrl';
const String kInviteCopiedToast = 'Invite link copied to clipboard';
const String kPairWaiting = 'Waiting for your partner to reach this step…';
const String kPairTheyReady = "They're ready — pair now";

// ── Trial step (06 §3.9, 07 §4.17) ──────────────────────────────────────

const String kTrialTitle = '7 days free';
const String kTrialSecondaryCard =
    'Your partner is starting the plan. You’re covered free while you’re linked — '
    'nothing to pay.';
const String kTrialHaveCard =
    'Safer Yes Plus is already active for the two of you — nothing to set up here.';
const String kTrialSubscribe = 'Start 7-day free trial';
const String kTrialPartnerLink = 'Your partner is subscribing instead';

String trialFinePrint(final String storeName) =>
    'Billed through $storeName when your 7 days end. Cancel anytime before '
    'Jul 9 and you won’t be charged.';

// ── Done step (06 §3.10, 07 §4.17) ──────────────────────────────────────

const String kDoneTitle = "You're all set";
const String kDoneTrialLineSecondary =
    'You’re covered free under your partner’s plan — no charge while you’re linked.';
const String kDoneTrialLineTrial =
    'Your 7-day free trial has started — we’ll remind you before it renews on Jul 9.';
const String kDoneTrialLineActive =
    'Safer Yes Plus is active for the two of you.';
const String kDoneEnter = 'Enter Safer Yes';

// ── Legal viewer titles (07 §4.17) ──────────────────────────────────────

const String kLegalTitleTos = 'Terms of Service';
const String kLegalTitlePrivacy = 'Privacy Policy';
