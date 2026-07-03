// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Safe-places copy — verbatim strings from design specs 01 §5.2, 04 §2,
/// 06 §2 and 07 §4.23.
library;

// Capture status (spec 04 §2 `capStatus`).
const String plNotCaptured = 'Location not captured yet';
const String plChipCaptureNeeded = 'Capture needed';
const String plChipCaptured = 'Captured';
const String plChipPrecise = 'Precise';
String plPinnedLabel(final int acc, final int n) =>
    'Pinned to ±$acc m · $n ${n == 1 ? 'capture' : 'captures'}';

// Active place summary (spec 07 §4.23 / spec 01 §5.2).
const String plNoPlaceSet = 'No place set';
const String plPickTonight = 'Pick where tonight is happening';
const String plYourPlace = 'Your place';
String plOwnersPlace(final String owner) => '$owner’s place';
String plOwnerSavedPlace(final String owner) => '$owner’s saved place';
String plOnSiteFix(final int acc) => 'On-site GPS fix · ±$acc m';
const String plApproximate = 'Approximate — no on-site capture yet';
const String plActiveEyebrow = 'Active tonight · auto-detected';

// Editor (spec 04 §2.2).
const String plAddTitle = 'Add a safe place';
const String plEditTitle = 'Edit safe place';
const String plCaptureAgain = 'Capture again to sharpen it';
const String plCaptureFirst = "I'm here now — capture location";
const String plSavePlace = 'Save place';
const String plDeleteThisPlace = 'Delete this place';
const String plPartnerViewOnly =
    'Shared by your partner — view only. Ask them to update it on their '
    'phone.';
const String plCaptureInfo =
    "Tap only while you're standing in this exact spot. Each on-site capture "
    "is averaged with the last to tighten the fix — a dropped map pin can't "
    'do that.';
String plFloorConfirmed(final String floor) =>
    'Floor $floor confirmed from nearby Wi-Fi.';
const String plFloorNote =
    'Floor number gives responders your vertical location — vital in tall '
    "buildings, where GPS can't tell which floor you're on.";
const String plPrivacyNote =
    'Addresses and codes are encrypted on your device and only decrypted '
    'for 911 during an active alarm. A linked partner sees your places so '
    'either of you can be found.';
