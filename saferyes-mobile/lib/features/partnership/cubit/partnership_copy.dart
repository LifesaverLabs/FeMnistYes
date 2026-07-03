// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim pairing / plan / billing copy (specs 04 §9–§12, 06 §1, 07 §4.20–§4.21).
library;

// ── Pairing menu & device card (06 §1.1, 07 §4.20) ──────────────────────

const String kPvDevNamePaired = "Sam's phone";
const String kPvDevNameUnpaired = 'Your next partner’s phone';
const String kPvDevLetterPaired = 'S';
const String kPvDevLetterUnpaired = '+';
const String kPlSubLinked = 'Linked · phone paired';
const String kPlSubUnlinked = 'Not linked — tap to pair';
const String kPlMenuStatusConnected = 'Connected · keys exchanged May 3';
const String kPlMenuStatusWaiting = 'Waiting to pair';

// ── Confirm partner (06 §1.4) ───────────────────────────────────────────

/// Sam Rivera's exchanged profile card attests this DOB.
const String kSamAttestedDob = '1998-09-14';

String samAttestLine(final String attestedAge) =>
    'Born Sep 14, 1998 · attested age $attestedAge';

String matchLegalNoteLegal(final String state) =>
    'This pairing is within the legal range for $state.';

String matchLegalNoteIllegal({
  required final String state,
  required final String age,
}) =>
    'This pairing isn’t legal under $state law (their attested age of $age is '
    'outside your legal peer range). Safer Yes can’t link you.';

const String kMatchLegalNoteUnknown =
    'Add your date of birth in Preferences so Safer Yes can confirm this link '
    'is legal where you live.';

const String kMatchBlockedButton = 'Can’t link — outside legal range';
const String kMatchConfirmButton = 'Yes — this is Sam';

// ── Unlink & done (06 §1.7–§1.8, 07 §4.20) ──────────────────────────────

const String kPvUnlinkLicenseSecondary =
    'Your free coverage continues 30 days — then you can start your own plan';
const String kPvUnlinkLicensePrimary =
    'Sam keeps Safer Yes free for 30 days, then can start their own plan';

const String kPvDoneCoverageSecondary =
    'Sam’s Couples plan now covers you both — you won’t be charged while you’re linked.';
const String kPvDoneCoveragePrimary =
    'Your Couples plan now covers you both — Sam is protected free for as long '
    'as you’re linked.';

// ── Plan & billing (04 §9, 07 §4.21) ────────────────────────────────────

const String kPlanCycleAnnual = 'Annual Plan';
const String kPlanCycleMonthly = 'Monthly Subscription';

const String kPlanTitleCouples = 'Safer Yes Plus · Couples';
const String kPlanTitleLapsed = 'Free coverage ended';
const String kPlanTitleNone = 'No active plan';

const String kPlanRolePrimaryTrial = 'Free trial — 6 days left';
const String kPlanRolePrimary = 'You’re the primary subscriber';
const String kPlanRoleLapsed = 'Your relationship coverage has ended';
const String kPlanRoleNone = 'Start a plan to use Safer Yes';

String planRoleSecondary(final String partnerName) =>
    'Covered under $partnerName’s plan — free';

const String kPriceLinePrimaryAnnual = r'$18 / year · renews Jul 2027';
const String kPriceLinePrimaryMonthly = r'$3 / month · renews Aug 2';
const String kPriceLineTrialAnnual = r'Free until Jul 9, then $18 / year';
const String kPriceLineTrialMonthly = r'Free until Jul 9, then $3 / month';
const String kPriceLineSecondary = r'$0 — your partner covers the couple';
const String kPriceLineNoneOrLapsed = r'$18 / year, or $3 / month';

const String kBillSwitchNoteAnnual =
    r'You’re on the Annual Plan — $18 charged once a year. You can switch to '
    'monthly; it takes effect at your next renewal.';
const String kBillSwitchNoteMonthly =
    r'You’re on the Monthly Subscription — $3 charged each month. Switch to '
    r'annual to save 50% ($18/yr vs $36).';

// ── Partner coverage card (04 §9.3) ─────────────────────────────────────

const String kPlanCoverNameLinked = 'Sam Rivera';
const String kPlanCoverNameUnlinked = 'No partner linked';
const String kPlanCoverSubLinked =
    'Covered under your plan — free while you’re linked';
const String kPlanCoverSubUnlinked =
    'Your next partner joins free the moment you link';
const String kPlanCoverLetterLinked = 'S';
const String kPlanCoverLetterUnlinked = '+';

// ── Billing history (04 §10, 07 §4.21) ──────────────────────────────────

typedef BillingRow = ({String date, String desc, String amount, String badge});

const List<BillingRow> kBillingHistory = <BillingRow>[
  (
    date: 'Jul 28, 2026',
    desc: 'Safer Yes Plus · Couples — annual',
    amount: r'$18.00',
    badge: 'Paid',
  ),
  (
    date: 'Jul 28, 2025',
    desc: 'Safer Yes Plus · Couples — annual',
    amount: r'$18.00',
    badge: 'Paid',
  ),
  (
    date: 'Jul 28, 2024',
    desc: 'Safer Yes Plus · first year',
    amount: r'$18.00',
    badge: 'Paid',
  ),
];

// ── Bundle-code redemption (04 §12) ─────────────────────────────────────

const String kBundleNoMatch =
    "No partnered apps yet. Safer Yes hasn't teamed up with any dating apps so "
    "far — but we hope to. When a partner comes on board, their members' codes "
    'will unlock Safer Yes Plus free right here.';
