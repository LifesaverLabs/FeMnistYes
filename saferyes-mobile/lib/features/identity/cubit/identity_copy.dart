// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim identity / legality copy (specs 06 §3.2.3, 07 §4.5).
library;

/// Solo-gate verdict when the attested peer is within the legal range.
String soloVerdictLegal({
  required final String age,
  required final String state,
}) => 'Attested age $age — within your legal peer range for $state.';

/// Solo-gate verdict when the attested peer is outside the legal range.
String soloVerdictIllegal({
  required final String age,
  required final String range,
}) =>
    'Attested age $age is outside your legal peer range ($range). '
    'Safer Yes won’t start a solo session with them.';

/// Minor note on the onboarding identity step (14–17).
String onboardingIdentityMinorNote({
  required final String state,
  required final String range,
}) =>
    'You’re under 18. Safer Yes will keep you protected but limit linking to '
    'a legal peer range for $state — $range.';

/// Guardian note on the onboarding identity step (14–17).
const String kOnboardingIdentityGuardianNote =
    'Because you’re under 18, we strongly encourage you to only be intimate '
    'when a parent or legal guardian knows about and supports your choices — '
    'and to use Safer Yes with their permission.';

/// Hard-block card heading when under 14.
const String kTooYoungTitle = 'You’re too young for Safer Yes';

/// Hard-block card body when under 14.
const String kTooYoungBody =
    'Safer Yes is only for people 14 and older. Please come back when you’re old enough.';

/// Identity-step continue button labels.
const String kIdentityContinueLabel = 'Continue';
const String kIdentityTooYoungLabel = 'Too young for Safer Yes';
