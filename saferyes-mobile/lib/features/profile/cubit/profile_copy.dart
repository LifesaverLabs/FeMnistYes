// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim profile / preferences / account copy (specs 04, 07 §4.18).
library;

// ── Preference cycling lists (04 §6, 07 §1.2) ───────────────────────────

const List<String> kPrefLang = <String>[
  'English',
  'Español',
  'Français',
  'Deutsch',
  '日本語',
];

const List<String> kPrefCoach = <String>[
  'Calm · quiet',
  'Warm · clear',
  'Direct · firm',
];

const List<String> kPrefMaTime = <String>[
  '10 AM',
  '9 AM',
  'Noon',
  '8 PM',
  'Off',
];

const List<String> kPrefDrill = <String>[
  'Every 3 months',
  'Monthly',
  'Every 6 months',
  'Off',
];

const List<String> kPrefNotif = <String>[
  'Discreet — no content on lock screen',
  'Standard — show a neutral title',
  'Silent — no alerts',
];

// ── Account (04 §3, 07 §4.18) ───────────────────────────────────────────

const String kDefaultAcctName = 'Jess Chen';
const String kDefaultAcctPro = 'she / her';
const String kAcctInitialFallback = 'J';

/// Avatar cycling colors (`AV_COLORS`).
const List<int> kAvatarColors = <int>[
  0xFF5E7B60,
  0xFFC79A4B,
  0xFF7C6BAF,
  0xFF4C7A93,
  0xFFB0654E,
];

/// Pronoun chips in the field editor (04 §14).
const List<String> kPronounChips = <String>[
  'she / her',
  'he / him',
  'they / them',
  'she / they',
  'he / they',
];

// ── Feedback (04 §7) ────────────────────────────────────────────────────

const List<String> kFeedbackCats = <String>['Bug', 'Idea', 'Other'];
const String kFeedbackSentTitle = 'Sent — thank you';
const String kFeedbackSentBody =
    'Every note gets read — your ideas often ship.';

// ── Change safewords (07 §4.18) ─────────────────────────────────────────

const String kDefaultRedWord = 'Red light';
const String kDefaultYellowWord = 'Yellow';

// ── Voice re-record (04 §13) ────────────────────────────────────────────

const String kRrPhraseFirst = '“Safeword, safeword”';
const String kRrPhraseDone = 'All three re-captured';
const String kRrBtnHold = 'Hold to record';
const String kRrBtnNext = 'Record next phrase';
const String kRrDoneButton = 'Voiceprint replaced — done';

// ── Bystander button (07 §4.18) ─────────────────────────────────────────

const String kBbRowOn = 'Safer Yes #A4F2 · under the pillow · 92% battery';
const String kBbRowOrdered = 'On the way — arrives Mon, Jul 8 · pair it then';
const String kBbRowOff = r'Flic — press anytime for silent help · $30 in-app';

// ── Voice check (07 §4.18) ──────────────────────────────────────────────

const String kVcStatusFresh = 'Verified just now · strong match';
const String kVcStatusStale = 'Verified 3 days ago · strong match';
const String kVcRowFresh = 'Your voice, verified just now';
const String kVcRowStale = 'Your voice, verified 3 days ago';

// ── Delete account (04 §15) ─────────────────────────────────────────────

const String kDelTitle = 'Delete your account?';
const String kDelArmButton = 'I understand — continue';
const String kDelConfirmButton = 'Yes, permanently delete everything';
const String kDelKeepButton = 'Keep my account';
const String kDelDoneTitle = 'Your account is deleted';
const String kDelDoneBody =
    "Everything on this phone is gone. Take care of yourself — you're always "
    'welcome back.';

// ── Open-source packages list (04 §8, 07 §4.18) ─────────────────────────

typedef PackageRow = ({String name, String license});

const List<PackageRow> kPackagesList = <PackageRow>[
  (name: 'Flutter', license: 'BSD-3'),
  (name: 'sherpa-onnx', license: 'Apache-2.0'),
  (name: 'SQLCipher', license: 'BSD'),
  (name: 'onnxruntime', license: 'MIT'),
  (name: 'flutter_bloc', license: 'MIT'),
  (name: 'provider', license: 'MIT'),
  (name: 'flutter_secure_storage', license: 'BSD-3'),
  (name: 'geolocator', license: 'MIT'),
  (name: 'flutter_local_notifications', license: 'BSD-3'),
  (name: 'cryptography', license: 'Apache-2.0'),
  (name: 'flutter_blue_plus', license: 'BSD-3'),
  (name: 'lottie', license: 'Apache-2.0'),
];
