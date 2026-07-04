// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/cupertino.dart' show BuildContext;
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:saferyes/data/demo/demo_partner.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Profile plan-card title + role line (spec 07 §4.21). Moved out of
/// `PartnershipCubit` (no [BuildContext]) so the copy is localizable; the
/// secondary role interpolates the partner name via an ICU placeholder.
String planCardTitle(
  final PartnershipState state,
  final AppLocalizations l10n,
) => switch (state.plan) {
  PlanRole.primary || PlanRole.secondary => l10n.kPlanTitleCouples,
  PlanRole.lapsed => l10n.kPlanTitleLapsed,
  PlanRole.none => l10n.kPlanTitleNone,
};

String planCardRole(
  final PartnershipState state,
  final AppLocalizations l10n,
) => switch (state.plan) {
  PlanRole.primary =>
    state.trialActive ? l10n.kPlanRolePrimaryTrial : l10n.kPlanRolePrimary,
  PlanRole.secondary => l10n.kPlanRoleSecondary(
    state.paired ? kDemoPartnerName : 'your partner',
  ),
  PlanRole.lapsed => l10n.kPlanRoleLapsed,
  PlanRole.none => l10n.kPlanRoleNone,
};
