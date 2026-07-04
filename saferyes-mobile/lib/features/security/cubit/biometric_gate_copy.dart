// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim biometric-gate copy (spec 07 §4.24, spec 04 §17).
library;

import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

/// Action banner labels.
const Map<BiometricAction, String> kBiometricLabels = <BiometricAction, String>{
  BiometricAction.imSafe: 'Clear the safety check-in',
  BiometricAction.end: 'End this session',
  BiometricAction.standDown: 'Call off the alarm',
  BiometricAction.unlink: 'Unlink this partner',
  BiometricAction.signout: 'Sign out of Safer Yes',
  BiometricAction.deleteAccount: 'Delete your account',
  BiometricAction.journalDeleteAll: 'Delete all shared records',
  BiometricAction.freshSign: 'Begin from your prepped consent',
};

/// Per-action explanations.
const Map<BiometricAction, String> kBiometricSubs = <BiometricAction, String>{
  BiometricAction.imSafe:
      'Clearing a safety check-in stops the alert to your trusted contact — '
      'so only you can silence it, not someone holding your phone.',
  BiometricAction.end:
      'Ending a session turns off your protection. Only the phone owner can do that.',
  BiometricAction.standDown:
      "Calling off an alarm needs to be you — so it can't be cancelled under "
      'pressure by someone else.',
  BiometricAction.unlink:
      "Unlinking is permanent and clears your shared coverage. Confirm it's you.",
  BiometricAction.signout: "Confirm it's you before signing out.",
  BiometricAction.deleteAccount:
      'This erases everything on this phone. Confirm it really is you.',
  BiometricAction.journalDeleteAll:
      "Confirm it's you before permanently deleting these records.",
  BiometricAction.freshSign:
      "One fresh signature confirms nobody's had alcohol or drugs since you "
      'prepped — then listening begins.',
};

/// Fallback sub copy.
const String kBiometricSubFallback = "Confirm it's you before this happens.";

// ── Sheet copy (04 §17.1–§17.4) ─────────────────────────────────────────
//
// The overlay's scanning title, success title, PIN title, and cancel link are
// now sourced from AppLocalizations (kBiometricScanningTitle,
// kBiometricSuccessTitle, kBiometricPinTitle, kBiometricCancelLink). The
// remaining sheet strings await the spec-04 §17 sheet UI.

const String kBiometricPromptTitle = "Verify it's you";
const String kBiometricVerifyButton = 'Verify with Face ID';
const String kBiometricUsePinLink = 'Use backup PIN instead';
const String kBiometricScanningSub = 'Hold still';

String biometricPinSub(final String label) => 'To confirm: $label';
