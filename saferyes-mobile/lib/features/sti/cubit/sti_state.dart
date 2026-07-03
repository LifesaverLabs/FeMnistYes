// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';

/// Immutable state for the STI conversation flow (spec 07 §4.6).
class StiState extends Equatable {
  const StiState({
    this.step = StiStep.none,
    this.done = false,
    this.lt = LastTested.none,
    this.cel = Celibacy.none,
    this.sh = ShareLevel.none,
    this.satYou = SatAnswer.none,
    this.satSam = SatAnswer.none,
    this.panels = const {},
    this.hv = HvStage.idle,
    this.hvFile = '',
    this.appt,
    this.apptEdit = false,
  });

  static const Object _unset = Object();

  final StiStep step;
  final bool done;
  final LastTested lt;
  final Celibacy cel;
  final ShareLevel sh;
  final SatAnswer satYou;
  final SatAnswer satSam;
  final Map<StiPanel, PanelEntry> panels;
  final HvStage hv;
  final String hvFile;
  final Appointment? appt;
  final bool apptEdit;

  // ── Flow flags ─────────────────────────────────────────────────────────

  /// `stiOpen2 = !!sti`.
  bool get isOpen => step != StiStep.none;

  /// Mine step gate: both last-tested and celibacy answered.
  bool get mineReady => lt != LastTested.none && cel != Celibacy.none;

  /// Share step gate.
  bool get shareReady => sh != ShareLevel.none;

  /// Warning banner on the mine step (`cel === 'no'`).
  bool get celWarn => cel == Celibacy.no;

  // ── Mutual-satisfaction gate (spec 05 §9.6, verbatim logic) ────────────

  bool get satBothAnswered =>
      satYou != SatAnswer.none && satSam != SatAnswer.none;

  bool get satBothYes => satYou == SatAnswer.yes && satSam == SatAnswer.yes;

  bool get satNeedsMore => satYou == SatAnswer.more || satSam == SatAnswer.more;

  bool get satWaiting => !satBothYes && !satNeedsMore;

  String get satMoreWho {
    if (satYou == SatAnswer.more && satSam == SatAnswer.more) {
      return stiSatMoreWhoBoth;
    }
    if (satYou == SatAnswer.more) {
      return stiSatMoreWhoYou;
    }
    if (satSam == SatAnswer.more) {
      return stiSatMoreWhoSam;
    }
    return '';
  }

  String get satMoreVerb =>
      satYou == SatAnswer.more ? stiSatMoreVerbWant : stiSatMoreVerbWants;

  // ── Verified panels (spec 05 §9.3.5) ───────────────────────────────────

  int get panelVerifiedN => panels.length;

  int get panelTotalN => StiPanel.values.length;

  bool get panelAllDone => panelVerifiedN == panelTotalN;

  bool get panelHasMissing =>
      panelVerifiedN > 0 && panelVerifiedN < panelTotalN;

  List<String> get missingLabels => StiPanel.values
      .where((final p) => !panels.containsKey(p))
      .map((final p) => p.label)
      .toList();

  String get panelMissingText => missingLabels.join(', ');

  String get panelMissingAre =>
      missingLabels.length == 1 ? stiMissingIs : stiMissingAre;

  int get _nRecords => panels.values
      .where((final e) => e.kind == PanelSourceKind.records)
      .length;

  int get _nDocs => panels.values
      .where((final e) => e.kind == PanelSourceKind.document)
      .length;

  PanelProvenance get provenance {
    if (panels.isEmpty) {
      return PanelProvenance.none;
    }
    if (_nDocs == 0) {
      return PanelProvenance.records;
    }
    if (_nRecords == 0) {
      return PanelProvenance.document;
    }
    return PanelProvenance.mixed;
  }

  String get provBadgeLabel => switch (provenance) {
    PanelProvenance.records => stiProvBadgeRecords,
    PanelProvenance.document => stiProvBadgeDocument,
    PanelProvenance.mixed => stiProvBadgeMixed,
    PanelProvenance.none => '',
  };

  String get provNote => switch (provenance) {
    PanelProvenance.records => stiProvNoteRecords,
    PanelProvenance.document => stiProvNoteDocument,
    PanelProvenance.mixed =>
      '$_nRecords from records, $_nDocs from an uploaded report.',
    PanelProvenance.none => '',
  };

  List<PanelRow> get panelRows => StiPanel.values.map((final p) {
    final e = panels[p];
    final isDoc = e != null && e.kind == PanelSourceKind.document;
    return PanelRow(
      panel: p,
      ok: e != null,
      statusShort: e != null ? stiPanelNegative : stiPanelNotOnFile,
      status: e != null ? '$stiPanelNegative · ${e.date}' : stiPanelNotOnFile,
      sourceLabel: e != null
          ? (isDoc ? stiPanelFromUpload : '$stiPanelFromRecordsPrefix${e.src}')
          : stiPanelNoResult,
    );
  }).toList();

  /// `stiVer = vcount > 0`.
  bool get hasVerified => panelVerifiedN > 0;

  String get verTitle => panelHasMissing ? stiVerTitleGaps : stiVerTitleClean;

  String get verSummary => panelAllDone
      ? 'All $panelTotalN panels verified · $stiResultDate'
      : '$panelVerifiedN of $panelTotalN verified · $panelMissingText not on file';

  // ── Testing appointment (spec 05 §4.3, verbatim logic) ─────────────────

  bool get apptBooked => appt?.booked ?? false;

  String get apptDate => appt?.date ?? '';

  String get apptPlace => appt?.place ?? '';

  bool get apptTold => appt?.told ?? false;

  bool get apptEditing => apptEdit && !apptBooked;

  bool get apptNotBooked => !apptBooked && !apptEditing;

  bool get apptNotTold => apptBooked && !apptTold;

  String get apptStatusLine => apptTold ? stiApptNotified : stiApptTapToTell;

  // ── Partner-facing disclosure (spec 07 §4.6) ───────────────────────────

  /// `shYou = s.sh || 'Verbal'`.
  ShareLevel get shDisplay => sh == ShareLevel.none ? ShareLevel.verbal : sh;

  String get youLevelLabel => switch (shDisplay) {
    ShareLevel.full => stiHsLevelFull,
    ShareLevel.date => stiHsLevelDate,
    ShareLevel.verbal || ShareLevel.none => stiHsLevelVerbal,
  };

  String get celLine => celWarn ? stiHsCelWarnLine : stiHsCelOkLine;

  StiState copyWith({
    final StiStep? step,
    final bool? done,
    final LastTested? lt,
    final Celibacy? cel,
    final ShareLevel? sh,
    final SatAnswer? satYou,
    final SatAnswer? satSam,
    final Map<StiPanel, PanelEntry>? panels,
    final HvStage? hv,
    final String? hvFile,
    final Object? appt = _unset,
    final bool? apptEdit,
  }) => StiState(
    step: step ?? this.step,
    done: done ?? this.done,
    lt: lt ?? this.lt,
    cel: cel ?? this.cel,
    sh: sh ?? this.sh,
    satYou: satYou ?? this.satYou,
    satSam: satSam ?? this.satSam,
    panels: panels ?? this.panels,
    hv: hv ?? this.hv,
    hvFile: hvFile ?? this.hvFile,
    appt: identical(appt, _unset) ? this.appt : appt as Appointment?,
    apptEdit: apptEdit ?? this.apptEdit,
  );

  @override
  List<Object?> get props => [
    step,
    done,
    lt,
    cel,
    sh,
    satYou,
    satSam,
    panels,
    hv,
    hvFile,
    appt,
    apptEdit,
  ];
}
