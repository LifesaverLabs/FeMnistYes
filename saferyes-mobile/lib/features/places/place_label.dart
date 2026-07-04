// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/cupertino.dart' show BuildContext;
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// The active safe place's label, or the localized "no place set" fallback.
/// Moved out of `PlacesState` (no [BuildContext]) so the fallback is
/// localizable; rendered by the safety screens (places has no screen of its
/// own). The place's own label is user data.
String activePlaceLabel(final PlacesState state, final AppLocalizations l10n) =>
    state.activePlace?.label ?? l10n.placesNoPlaceSet;
