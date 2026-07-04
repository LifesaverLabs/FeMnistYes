// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/cupertino.dart' show BuildContext;
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Home-card title + subtitle for the closeness signal (spec 07 §4.16).
///
/// Moved out of `ClosenessState` (which has no [BuildContext]) so the copy is
/// localizable — the home card resolves these via [AppLocalizations]. The
/// subtitle's cue count is an ICU plural and the green-evening list is a
/// placeholder (see `app_en.arb`).
String closenessCardTitle(
  final ClosenessState state,
  final AppLocalizations l10n,
) {
  if (!state.done) {
    return l10n.closenessCardTitleIdle;
  }
  return switch (state.want) {
    ClosenessWant.more => l10n.closenessCardTitleMore,
    ClosenessWant.less => l10n.closenessCardTitleLess,
    ClosenessWant.same => l10n.closenessCardTitleSame,
    ClosenessWant.none => l10n.closenessCardTitleIdle,
  };
}

String closenessCardSub(
  final ClosenessState state,
  final AppLocalizations l10n,
) {
  if (!state.done) {
    return l10n.closenessCardSubIdle;
  }
  switch (state.want) {
    case ClosenessWant.more:
      final String base = state.cues.isEmpty
          ? l10n.closenessCardSubNoCues
          : l10n.closenessCardSubCuesShared(state.cues.length);
      if (state.zones.isEmpty) {
        return base;
      }
      return l10n.closenessCardSubGreen(base, state.orderedZones.join(', '));
    case ClosenessWant.less:
      return state.talk
          ? l10n.closenessCardSubLessTalk
          : l10n.closenessCardSubLessQuiet;
    case ClosenessWant.same:
      return l10n.closenessCardSubSame;
    case ClosenessWant.none:
      return l10n.closenessCardSubIdle;
  }
}
