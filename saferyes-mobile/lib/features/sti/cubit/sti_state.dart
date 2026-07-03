// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';

/// Immutable state for the STI conversation flow (spec 07 §4.6).
class StiState extends Equatable {
  const StiState({
    this.step = StiStep.none,
    this.done = false,
    this.lastTested = LastTested.none,
    this.celibacy = Celibacy.none,
    this.shareLevel = ShareLevel.none,
    this.satYou = SatAnswer.none,
    this.satPartner = SatAnswer.none,
    this.panels = const {},
    this.homeVerifyStage = HomeVerifyStage.idle,
    this.uploadedReportFile = '',
    this.appointment,
    this.appointmentEdit = false,
  });

  static const Object _unset = Object();

  final StiStep step;
  final bool done;
  final LastTested lastTested;
  final Celibacy celibacy;
  final ShareLevel shareLevel;
  final SatAnswer satYou;
  final SatAnswer satPartner;
  final Map<StiPanel, PanelEntry> panels;
  final HomeVerifyStage homeVerifyStage;
  final String uploadedReportFile;
  final Appointment? appointment;
  final bool appointmentEdit;

  // ── Flow flags ─────────────────────────────────────────────────────────

  /// Whether the flow is open (any step is showing).
  bool get isOpen => step != StiStep.none;

  /// Mine step gate: both last-tested and celibacy answered.
  bool get mineReady =>
      lastTested != LastTested.none && celibacy != Celibacy.none;

  /// Share step gate.
  bool get shareReady => shareLevel != ShareLevel.none;

  /// Warning banner on the mine step.
  bool get celibacyWarn => celibacy == Celibacy.no;

  // ── Mutual-satisfaction gate (spec 05 §9.6, verbatim logic) ────────────

  bool get satBothAnswered =>
      satYou != SatAnswer.none && satPartner != SatAnswer.none;

  bool get satBothYes =>
      satYou == SatAnswer.yes && satPartner == SatAnswer.yes;

  bool get satNeedsMore =>
      satYou == SatAnswer.more || satPartner == SatAnswer.more;

  bool get satWaiting => !satBothYes && !satNeedsMore;

  String get satMoreWho {
    if (satYou == SatAnswer.more && satPartner == SatAnswer.more) {
      return stiSatMoreWhoBoth;
    }
    if (satYou == SatAnswer.more) {
      return stiSatMoreWhoYou;
    }
    if (satPartner == SatAnswer.more) {
      return stiSatMoreWhoPartner;
    }
    return '';
  }

  String get satMoreVerb =>
      satYou == SatAnswer.more ? stiSatMoreVerbWant : stiSatMoreVerbWants;

  // ── Verified panels (spec 05 §9.3.5) ───────────────────────────────────

  int get panelVerifiedCount => panels.length;

  int get panelTotalCount => StiPanel.values.length;

  bool get panelAllDone => panelVerifiedCount == panelTotalCount;

  bool get panelHasMissing =>
      panelVerifiedCount > 0 && panelVerifiedCount < panelTotalCount;

  List<String> get missingLabels => StiPanel.values
      .where((final panel) => !panels.containsKey(panel))
      .map((final panel) => panel.label)
      .toList();

  String get panelMissingText => missingLabels.join(', ');

  String get panelMissingAre =>
      missingLabels.length == 1 ? stiMissingIs : stiMissingAre;

  int get _recordsCount => panels.values
      .where((final entry) => entry.kind == PanelSourceKind.records)
      .length;

  int get _documentsCount => panels.values
      .where((final entry) => entry.kind == PanelSourceKind.document)
      .length;

  PanelProvenance get provenance {
    if (panels.isEmpty) {
      return PanelProvenance.none;
    }
    if (_documentsCount == 0) {
      return PanelProvenance.records;
    }
    if (_recordsCount == 0) {
      return PanelProvenance.document;
    }
    return PanelProvenance.mixed;
  }

  String get provenanceBadgeLabel => switch (provenance) {
    PanelProvenance.records => stiProvBadgeRecords,
    PanelProvenance.document => stiProvBadgeDocument,
    PanelProvenance.mixed => stiProvBadgeMixed,
    PanelProvenance.none => '',
  };

  String get provenanceNote => switch (provenance) {
    PanelProvenance.records => stiProvNoteRecords,
    PanelProvenance.document => stiProvNoteDocument,
    PanelProvenance.mixed =>
      '$_recordsCount from records, $_documentsCount from an uploaded report.',
    PanelProvenance.none => '',
  };

  List<PanelRow> get panelRows => StiPanel.values.map((final panel) {
    final entry = panels[panel];
    final isDoc = entry != null && entry.kind == PanelSourceKind.document;
    return PanelRow(
      panel: panel,
      ok: entry != null,
      statusShort: entry != null ? stiPanelNegative : stiPanelNotOnFile,
      status: entry != null
          ? '$stiPanelNegative · ${entry.date}'
          : stiPanelNotOnFile,
      sourceLabel: entry != null
          ? (isDoc
                ? stiPanelFromUpload
                : '$stiPanelFromRecordsPrefix${entry.source}')
          : stiPanelNoResult,
    );
  }).toList();

  /// Whether any panel is verified.
  bool get hasVerified => panelVerifiedCount > 0;

  String get verifiedTitle =>
      panelHasMissing ? stiVerTitleGaps : stiVerTitleClean;

  String get verifiedSummary => panelAllDone
      ? 'All $panelTotalCount panels verified · $stiResultDate'
      : '$panelVerifiedCount of $panelTotalCount verified · $panelMissingText not on file';

  // ── Testing appointment (spec 05 §4.3, verbatim logic) ─────────────────

  bool get appointmentBooked => appointment?.booked ?? false;

  String get appointmentDate => appointment?.date ?? '';

  String get appointmentPlace => appointment?.place ?? '';

  bool get appointmentTold => appointment?.told ?? false;

  bool get appointmentEditing => appointmentEdit && !appointmentBooked;

  bool get appointmentNotBooked => !appointmentBooked && !appointmentEditing;

  bool get appointmentNotTold => appointmentBooked && !appointmentTold;

  String get appointmentStatusLine =>
      appointmentTold ? stiApptNotified : stiApptTapToTell;

  // ── Partner-facing disclosure (spec 07 §4.6) ───────────────────────────

  /// Sharing level for display; falls back to verbal when unset.
  ShareLevel get shareLevelDisplay =>
      shareLevel == ShareLevel.none ? ShareLevel.verbal : shareLevel;

  String get youLevelLabel => switch (shareLevelDisplay) {
    ShareLevel.full => stiHsLevelFull,
    ShareLevel.date => stiHsLevelDate,
    ShareLevel.verbal || ShareLevel.none => stiHsLevelVerbal,
  };

  String get celibacyLine => celibacyWarn ? stiHsCelWarnLine : stiHsCelOkLine;

  StiState copyWith({
    final StiStep? step,
    final bool? done,
    final LastTested? lastTested,
    final Celibacy? celibacy,
    final ShareLevel? shareLevel,
    final SatAnswer? satYou,
    final SatAnswer? satPartner,
    final Map<StiPanel, PanelEntry>? panels,
    final HomeVerifyStage? homeVerifyStage,
    final String? uploadedReportFile,
    final Object? appointment = _unset,
    final bool? appointmentEdit,
  }) => StiState(
    step: step ?? this.step,
    done: done ?? this.done,
    lastTested: lastTested ?? this.lastTested,
    celibacy: celibacy ?? this.celibacy,
    shareLevel: shareLevel ?? this.shareLevel,
    satYou: satYou ?? this.satYou,
    satPartner: satPartner ?? this.satPartner,
    panels: panels ?? this.panels,
    homeVerifyStage: homeVerifyStage ?? this.homeVerifyStage,
    uploadedReportFile: uploadedReportFile ?? this.uploadedReportFile,
    appointment: identical(appointment, _unset)
        ? this.appointment
        : appointment as Appointment?,
    appointmentEdit: appointmentEdit ?? this.appointmentEdit,
  );

  @override
  List<Object?> get props => [
    step,
    done,
    lastTested,
    celibacy,
    shareLevel,
    satYou,
    satPartner,
    panels,
    homeVerifyStage,
    uploadedReportFile,
    appointment,
    appointmentEdit,
  ];
}
