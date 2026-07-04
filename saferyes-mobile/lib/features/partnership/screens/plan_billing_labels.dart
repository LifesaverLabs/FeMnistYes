// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Localized plan / billing / coverage copy (specs 04 §9–§12, 06 §1.7–§1.8).
///
/// These mirror the raw-`const` getters on `PartnershipCubit` but resolve the
/// staged copy through `AppLocalizations` so the strings come from the ARB —
/// the same pattern as `plan_card_labels.dart` and `match_card_labels.dart`.
library;

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Billing cadence pill on the plan status card (spec 04 §9.1).
String planCycleLabel(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.billCycle == BillCycle.annual
    ? l10n.kPlanCycleAnnual
    : l10n.kPlanCycleMonthly;

/// The price line under the plan status card (spec 04 §9.1).
String planPriceLine(
  final PartnershipState state,
  final AppLocalizations l10n,
) => switch (state.plan) {
  PlanRole.primary when state.trialActive =>
    state.billCycle == BillCycle.annual
        ? l10n.kPriceLineTrialAnnual
        : l10n.kPriceLineTrialMonthly,
  PlanRole.primary =>
    state.billCycle == BillCycle.annual
        ? l10n.kPriceLinePrimaryAnnual
        : l10n.kPriceLinePrimaryMonthly,
  PlanRole.secondary => l10n.kPriceLineSecondary,
  PlanRole.none || PlanRole.lapsed => l10n.kPriceLineNoneOrLapsed,
};

/// The note under the billing cadence switch (spec 04 §9.2).
String billSwitchNote(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.billCycle == BillCycle.annual
    ? l10n.kBillSwitchNoteAnnual
    : l10n.kBillSwitchNoteMonthly;

/// Partner coverage card name / sub / avatar letter (spec 04 §9.3).
String planCoverName(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.paired ? l10n.kPlanCoverNameLinked : l10n.kPlanCoverNameUnlinked;

String planCoverSub(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.paired ? l10n.kPlanCoverSubLinked : l10n.kPlanCoverSubUnlinked;

String planCoverLetter(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.paired ? l10n.kPlanCoverLetterLinked : l10n.kPlanCoverLetterUnlinked;

/// The license-continuation line on the unlink confirmation (spec 06 §1.8).
String unlinkLicenseLine(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.plan == PlanRole.secondary
    ? l10n.kUnlinkLicenseSecondary
    : l10n.kUnlinkLicensePrimary;

/// The coverage line on the paired-and-ready screen (spec 06 §1.7).
String doneCoverageLine(
  final PartnershipState state,
  final AppLocalizations l10n,
) => state.plan == PlanRole.secondary
    ? l10n.kDoneCoverageSecondary
    : l10n.kDoneCoveragePrimary;
