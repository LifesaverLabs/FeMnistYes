// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim biometric-gate copy (spec 07 §4.24, spec 04 §17).
library;

import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

/// Action banner labels.
const Map<BioAction, String> kBioLabels = <BioAction, String>{
  BioAction.imSafe: 'Clear the safety check-in',
  BioAction.end: 'End this session',
  BioAction.standDown: 'Call off the alarm',
  BioAction.unlink: 'Unlink this partner',
  BioAction.signout: 'Sign out of Safer Yes',
  BioAction.delAcct: 'Delete your account',
  BioAction.jDelAll: 'Delete all shared records',
};

/// Per-action explanations.
const Map<BioAction, String> kBioSubs = <BioAction, String>{
  BioAction.imSafe:
      'Clearing a safety check-in stops the alert to your trusted contact — '
      'so only you can silence it, not someone holding your phone.',
  BioAction.end:
      'Ending a session turns off your protection. Only the phone owner can do that.',
  BioAction.standDown:
      "Calling off an alarm needs to be you — so it can't be cancelled under "
      'pressure by someone else.',
  BioAction.unlink:
      "Unlinking is permanent and clears your shared coverage. Confirm it's you.",
  BioAction.signout: "Confirm it's you before signing out.",
  BioAction.delAcct:
      'This erases everything on this phone. Confirm it really is you.',
  BioAction.jDelAll:
      "Confirm it's you before permanently deleting these records.",
};

/// Fallback sub copy.
const String kBioSubFallback = "Confirm it's you before this happens.";

// ── Sheet copy (04 §17.1–§17.4) ─────────────────────────────────────────

const String kBioPromptTitle = "Verify it's you";
const String kBioVerifyButton = 'Verify with Face ID';
const String kBioUsePinLink = 'Use backup PIN instead';
const String kBioCancelLink = 'Cancel';
const String kBioScanningTitle = 'Verifying…';
const String kBioScanningSub = 'Hold still';
const String kBioSuccessTitle = 'Verified';
const String kBioPinTitle = 'Enter your PIN';

String bioPinSub(final String label) => 'To confirm: $label';
