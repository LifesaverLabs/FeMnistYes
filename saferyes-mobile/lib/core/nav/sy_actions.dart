// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/widgets.dart';

/// Cross-feature navigation intents.
///
/// Feature screens are built in parallel and must not import each other.
/// Anything that opens a screen owned by another feature goes through this
/// registry; the composition root (main.dart) supplies the implementations.
/// Callbacks default to no-ops so widget tests don't need wiring.
class SyActions {
  const SyActions({
    this.openStartSheet = _noop,
    this.openSoloGate = _noop,
    this.openPairing = _noop,
    this.openStandardCheckIn = _noop,
    this.openFullCheckIn = _noop,
    this.openFreshReSign = _noop,
    this.openListening = _noop,
    this.openClosenessDial = _noop,
    this.openMorningAfter = _noop,
    this.openStiFlow = _noop,
    this.openSharedHealthStatus = _noop,
    this.openPanelFinder = _noop,
    this.openBirthControl = _noop,
    this.openGroundRules = _noop,
    this.openBondArc = _noop,
    this.openBondCertificate = _noop,
    this.openBondRules = _noop,
    this.openJournalDetailClear = _noop,
    this.openJournalDetailYellow = _noop,
    this.openManageEntries = _noop,
    this.openReconciliation = _noop,
    this.openTraining = _noop,
    this.openEmergencyStyle = _noop,
    this.openSafewordPractice = _noop,
    this.openChangeSafewords = _noop,
    this.openBystanderButton = _noop,
    this.openVoiceCheck = _noop,
    this.openConsentPulseSettings = _noop,
    this.openTrustedContact = _noop,
    this.openSos = _noop,
    this.openProfileSection = _noopProfile,
    this.openPlacesManager = _noop,
    this.openSignOutSheet = _noop,
    this.openOnboarding = _noop,
    this.openLegalDoc = _noopString,
    this.goToTab = _noopInt,
  });

  factory SyActions.of(final BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SyActionsScope>()
          ?.actions ??
      const SyActions();

  static void _noop(final BuildContext context) {}
  static void _noopProfile(final BuildContext context, final String section) {}
  static void _noopString(final BuildContext context, final String doc) {}
  static void _noopInt(final BuildContext context, final int tabIndex) {}

  final void Function(BuildContext) openStartSheet;
  final void Function(BuildContext) openSoloGate;
  final void Function(BuildContext) openPairing;
  final void Function(BuildContext) openStandardCheckIn;
  final void Function(BuildContext) openFullCheckIn;
  final void Function(BuildContext) openFreshReSign;
  final void Function(BuildContext) openListening;
  final void Function(BuildContext) openClosenessDial;
  final void Function(BuildContext) openMorningAfter;
  final void Function(BuildContext) openStiFlow;
  final void Function(BuildContext) openSharedHealthStatus;
  final void Function(BuildContext) openPanelFinder;
  final void Function(BuildContext) openBirthControl;
  final void Function(BuildContext) openGroundRules;
  final void Function(BuildContext) openBondArc;
  final void Function(BuildContext) openBondCertificate;
  final void Function(BuildContext) openBondRules;
  final void Function(BuildContext) openJournalDetailClear;
  final void Function(BuildContext) openJournalDetailYellow;
  final void Function(BuildContext) openManageEntries;
  final void Function(BuildContext) openReconciliation;
  final void Function(BuildContext) openTraining;
  final void Function(BuildContext) openEmergencyStyle;
  final void Function(BuildContext) openSafewordPractice;
  final void Function(BuildContext) openChangeSafewords;
  final void Function(BuildContext) openBystanderButton;
  final void Function(BuildContext) openVoiceCheck;
  final void Function(BuildContext) openConsentPulseSettings;
  final void Function(BuildContext) openTrustedContact;
  final void Function(BuildContext) openSos;

  /// section ∈ account, security, privacy, prefs, feedback, about, plan, places
  final void Function(BuildContext, String) openProfileSection;
  final void Function(BuildContext) openPlacesManager;
  final void Function(BuildContext) openSignOutSheet;
  final void Function(BuildContext) openOnboarding;

  /// doc ∈ 'tos' | 'privacy'
  final void Function(BuildContext, String) openLegalDoc;

  /// tabIndex = SyTab.index (avoids importing shell here).
  final void Function(BuildContext, int) goToTab;
}

/// Provides [SyActions] to the tree.
class SyActionsScope extends InheritedWidget {
  const SyActionsScope({
    required this.actions, required super.child, super.key,
  });

  final SyActions actions;

  @override
  bool updateShouldNotify(covariant final SyActionsScope oldWidget) =>
      actions != oldWidget.actions;
}
