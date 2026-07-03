// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Safety copy — verbatim strings from design specs 01 §5, 06 §2 and
/// 07 §§4.15/4.22/4.23.
library;

// VPN & location (spec 07 §4.23 / spec 01 §5.3).
const String vpnOnStatus = 'VPN on — 911 location may be wrong';
const String vpnOffStatus = 'No VPN detected — location is accurate';

// SOS choice sheet (spec 06 §2.1).
const String sosGetHelpTitle = 'Get help now';
const String sosVpnWarnTitle = 'VPN is on — fix your location';
const String sosVpnWarnBody =
    'Turn off your VPN so 911 gets your real position.';
const String sosVpnWarnButton = "I've turned it off";
const String sosDispatchEyebrow = 'Dispatch will get';
const String sosNoPlaceFallback =
    'Sharing your GPS location. Add a safe place for exact indoor directions.';
const String sosAlertQuietly = 'Alert Neighbor 911 quietly';
const String sosCall911 = 'Call 911';
const String sosCancel = 'Cancel';

// Trusted contact — Maya Chen · sister · rides on Neighbor 911
// (spec 07 §4.22, verbatim).
const String trustedContactName = 'Maya Chen';
const String trustedContactRelation = 'sister';
const String trustedContactPhoneMasked = '(•••) •••-4471';
const String trustedContactRowLinked =
    'Maya Chen · sister · linked on Neighbor 911';
const String trustedContactRowInvited =
    'Maya Chen · waiting to link on Neighbor 911';
const String trustedContactRowOff =
    'Off — add someone alerted if you raise an alarm';
const String trustedContactActionEdit = 'Edit';
const String trustedContactActionLinking = 'Linking';
const String trustedContactActionAdd = 'Add';
const String trustedContactSosAlertLine =
    'Maya (sister) also gets a critical alert with your location.';

// Emergency style rows (spec 01 §5.3).
const String emergencyStyleRowSub = 'Silent alarm · coached separation · both';
const String trainingRowSub =
    'Stop · Separate · Settle · Talk — drilled every few months';
