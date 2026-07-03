// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Safe-places copy — verbatim strings from design specs 01 §5.2, 04 §2,
/// 06 §2 and 07 §4.23.
library;

// Capture status (spec 04 §2 `captureStatus`).
const String placesNotCaptured = 'Location not captured yet';
const String placesChipCaptureNeeded = 'Capture needed';
const String placesChipCaptured = 'Captured';
const String placesChipPrecise = 'Precise';
String placesPinnedLabel(final int accuracyMeters, final int sampleCount) =>
    'Pinned to ±$accuracyMeters m · $sampleCount '
    '${sampleCount == 1 ? 'capture' : 'captures'}';

// Active place summary (spec 07 §4.23 / spec 01 §5.2).
const String placesNoPlaceSet = 'No place set';
const String placesPickTonight = 'Pick where tonight is happening';
const String placesYourPlace = 'Your place';
String placesOwnersPlace(final String owner) => '$owner’s place';
String placesOwnerSavedPlace(final String owner) => '$owner’s saved place';
String placesOnSiteFix(final int accuracyMeters) =>
    'On-site GPS fix · ±$accuracyMeters m';
const String placesApproximate = 'Approximate — no on-site capture yet';
const String placesActiveEyebrow = 'Active tonight · auto-detected';

// Editor (spec 04 §2.2).
const String placesAddTitle = 'Add a safe place';
const String placesEditTitle = 'Edit safe place';
const String placesCaptureAgain = 'Capture again to sharpen it';
const String placesCaptureFirst = "I'm here now — capture location";
const String placesSavePlace = 'Save place';
const String placesDeleteThisPlace = 'Delete this place';
const String placesPartnerViewOnly =
    'Shared by your partner — view only. Ask them to update it on their '
    'phone.';
const String placesCaptureInfo =
    "Tap only while you're standing in this exact spot. Each on-site capture "
    "is averaged with the last to tighten the fix — a dropped map pin can't "
    'do that.';
String placesFloorConfirmed(final String floor) =>
    'Floor $floor confirmed from nearby Wi-Fi.';
const String placesFloorNote =
    'Floor number gives responders your vertical location — vital in tall '
    "buildings, where GPS can't tell which floor you're on.";
const String placesPrivacyNote =
    'Addresses and codes are encrypted on your device and only decrypted '
    'for 911 during an active alarm. A linked partner sees your places so '
    'either of you can be found.';
