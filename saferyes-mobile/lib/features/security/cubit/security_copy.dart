// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim security copy (spec 04 §4, §16, §18; spec 07 §4.18).
library;

// ── Change PIN (04 §16) ─────────────────────────────────────────────────

const String kChangePinTitle = 'Choose a new PIN';
const String kChangePinSub = 'Four digits';
const String kChangePinDoneTitle = 'New PIN set';
const String kChangePinDoneBody =
    "Use it whenever Face ID or fingerprint can't read.";

// ── Duress PIN (04 §18, 07 §4.18) ───────────────────────────────────────

const String kDuressRowSubOn =
    'On · a decoy code that silently alerts Neighbor 911';
const String kDuressRowSubOff = 'Off · set a decoy code for forced unlocks';
const String kDuressActionChange = 'Change';
const String kDuressActionSetUp = 'Set up';

const String kDuressIntroTitle = 'A PIN that quietly gets help';
const String kDuressEnterTitle = 'Choose a duress PIN';
const String kDuressEnterSub =
    "Four digits, different from your normal PIN. Pick something you'll "
    'remember under stress.';
const String kDuressDoneTitle = 'Duress PIN set';
const String kDuressDoneBody =
    "Enter it any time you're forced to unlock. Help arrives quietly — the "
    'phone gives nothing away.';
const String kDuressRemove = 'Turn off duress PIN';
