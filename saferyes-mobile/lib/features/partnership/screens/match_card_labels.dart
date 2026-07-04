// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/cupertino.dart' show BuildContext;
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:saferyes/features/identity/cubit/legality.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// The pairing match card's attest line + legality note (spec 06 §1.4). Moved
/// out of `PartnershipCubit` (no [BuildContext]) so the copy is localizable;
/// both are dynamic/ICU — the attested age and home-state name interpolate
/// into the localized templates.
String matchAttestLine(
  final PartnershipCubit cubit,
  final AppLocalizations l10n,
) => l10n.partnerAttestLine(fmtAge(cubit.partnerAttestedAge));

String matchLegalNote(
  final PartnershipCubit cubit,
  final AppLocalizations l10n,
) => switch (cubit.matchLegal) {
  true => l10n.matchLegalNoteLegal(cubit.stateName),
  false => l10n.matchLegalNoteIllegal(
    cubit.stateName,
    fmtAge(cubit.partnerAttestedAge),
  ),
  null => l10n.kMatchLegalNoteUnknown,
};
