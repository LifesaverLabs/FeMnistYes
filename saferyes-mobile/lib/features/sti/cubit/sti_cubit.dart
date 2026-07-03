// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:intl/intl.dart';

import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';

/// Testable seam for the simulated document-parse timer.
typedef StiTimerStart =
    Timer Function(Duration duration, void Function() callback);

/// Cubit for the STI conversation flow (spec 07 §4.6, spec 05 §4/§9/§10).
class StiCubit extends Cubit<StiState> {
  StiCubit({
    this.healthAppName = stiHealthAppIos,
    final StiTimerStart? startTimer,
  }) : _startTimer = startTimer ?? Timer.new,
       super(const StiState());

  /// Platform health source: [stiHealthAppAndroid] or [stiHealthAppIos].
  final String healthAppName;

  final StiTimerStart _startTimer;
  Timer? _parseTimer;

  @override
  Future<void> close() {
    _parseTimer?.cancel();
    return super.close();
  }

  // ── Navigation (spec 05 §9, verbatim handlers) ─────────────────────────

  void open() => emit(state.copyWith(step: StiStep.intro));

  /// Leaves all answers in place; the topic stays incomplete.
  void dismiss() => emit(state.copyWith(step: StiStep.none));

  void toMine() => emit(state.copyWith(step: StiStep.mine));

  void toShare() => emit(state.copyWith(step: StiStep.share));

  void toTalk() => emit(state.copyWith(step: StiStep.talk));

  void toSatisfy() => emit(state.copyWith(step: StiStep.satisfy));

  void toFinish() => emit(state.copyWith(step: StiStep.finish));

  /// Seals the topic.
  void complete() => emit(state.copyWith(step: StiStep.none, done: true));

  // ── Mine step ──────────────────────────────────────────────────────────

  void lastTestedTap(final LastTested value) =>
      emit(state.copyWith(lastTested: value));

  void celibacyTap(final Celibacy value) =>
      emit(state.copyWith(celibacy: value));

  /// Guarded on both questions being answered.
  void mineNext() {
    if (!state.mineReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.share));
  }

  // ── Share step ─────────────────────────────────────────────────────────

  void shareLevelTap(final ShareLevel value) =>
      emit(state.copyWith(shareLevel: value));

  /// Guarded on a level being chosen.
  void shareNext() {
    if (!state.shareReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.talk));
  }

  // ── Mutual-satisfaction gate ───────────────────────────────────────────

  void satYouTap(final SatAnswer value) => emit(state.copyWith(satYou: value));

  void satPartnerTap(final SatAnswer value) =>
      emit(state.copyWith(satPartner: value));

  /// Only surfaced when both say yes.
  void satSeal() {
    if (!state.satBothYes) {
      return;
    }
    emit(state.copyWith(step: StiStep.finish));
  }

  // ── Verify sub-flow (spec 07 §4.6) ─────────────────────────────────────

  /// Jumps straight to the summary if anything is imported.
  void openVerify() => emit(
    state.copyWith(
      step: StiStep.verify,
      homeVerifyStage: state.panels.isNotEmpty
          ? HomeVerifyStage.panel
          : HomeVerifyStage.idle,
    ),
  );

  /// Imports hiv/ct/gc/syph as verified records (merged over existing
  /// entries).
  void healthImport() {
    final entry = PanelEntry(
      source: healthAppName,
      date: stiResultDate,
      kind: PanelSourceKind.records,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final panel in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
    ]) {
      next[panel] = entry;
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
  }

  void uploadOpen() =>
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.upload));

  void connectOpen() =>
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.connect));

  /// Back to the mine step.
  void backToMine() => emit(state.copyWith(step: StiStep.mine));

  /// Starts the simulated 1600 ms parse.
  void chooseUpload(final UploadSource source) {
    final name = switch (source) {
      UploadSource.files => stiUploadFileFiles,
      UploadSource.photos => stiUploadFilePhotos,
      UploadSource.portal => stiUploadFilePortal,
    };
    _parseTimer?.cancel();
    emit(
      state.copyWith(
        homeVerifyStage: HomeVerifyStage.parsing,
        uploadedReportFile: name,
      ),
    );
    _parseTimer = _startTimer(stiParseDelay, _finishParse);
  }

  /// After 1600 ms (only if still parsing) merges the document into every
  /// EMPTY slot of hiv/ct/gc/syph/hepb/hepc/trich — never hsv: a standard
  /// panel doesn't cover herpes.
  void _finishParse() {
    if (state.homeVerifyStage != HomeVerifyStage.parsing) {
      return;
    }
    final entry = PanelEntry(
      source: state.uploadedReportFile,
      date: stiResultDate,
      kind: PanelSourceKind.document,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final panel in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
      StiPanel.hepb,
      StiPanel.hepc,
      StiPanel.trich,
    ]) {
      next.putIfAbsent(panel, () => entry);
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
  }

  // ── Testing appointment (spec 05 §4.3) ─────────────────────────────────

  void appointmentStartEdit() =>
      emit(state.copyWith(appointmentEdit: true));

  void appointmentCancelEdit() =>
      emit(state.copyWith(appointmentEdit: false));

  /// Requires both fields; formats the date as e.g. "Mon, Jul 8".
  void appointmentSave({required final String place, final DateTime? date}) {
    if (place.trim().isEmpty || date == null) {
      return;
    }
    emit(
      state.copyWith(
        appointmentEdit: false,
        appointment: Appointment(
          booked: true,
          place: place,
          date: formatAppointmentDate(date),
          told: false,
        ),
      ),
    );
  }

  void appointmentTellPartner() {
    final appointment = state.appointment;
    if (appointment == null) {
      return;
    }
    emit(state.copyWith(appointment: appointment.copyWith(told: true)));
  }

  void appointmentClearBook() =>
      emit(state.copyWith(appointment: null, appointmentEdit: false));

  /// Renders `Day, Mon D` (e.g. "Mon, Jul 8").
  static String formatAppointmentDate(final DateTime date) =>
      DateFormat('EEE, MMM d').format(date);
}
