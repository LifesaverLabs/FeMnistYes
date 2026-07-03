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

  /// `stiClose` — leaves all answers in place, topic stays incomplete.
  void dismiss() => emit(state.copyWith(step: StiStep.none));

  void toMine() => emit(state.copyWith(step: StiStep.mine));

  void toShare() => emit(state.copyWith(step: StiStep.share));

  void toTalk() => emit(state.copyWith(step: StiStep.talk));

  void toSatisfy() => emit(state.copyWith(step: StiStep.satisfy));

  void toFinish() => emit(state.copyWith(step: StiStep.finish));

  /// `stiComplete` — seals the topic.
  void complete() => emit(state.copyWith(step: StiStep.none, done: true));

  // ── Mine step ──────────────────────────────────────────────────────────

  void ltTap(final LastTested value) => emit(state.copyWith(lt: value));

  void celTap(final Celibacy value) => emit(state.copyWith(cel: value));

  /// `stiMineNext` — guarded on both questions being answered.
  void mineNext() {
    if (!state.mineReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.share));
  }

  // ── Share step ─────────────────────────────────────────────────────────

  void shTap(final ShareLevel value) => emit(state.copyWith(sh: value));

  /// `stiShareNext` — guarded on a level being chosen.
  void shareNext() {
    if (!state.shareReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.talk));
  }

  // ── Mutual-satisfaction gate ───────────────────────────────────────────

  void satYouTap(final SatAnswer value) => emit(state.copyWith(satYou: value));

  void satSamTap(final SatAnswer value) => emit(state.copyWith(satSam: value));

  /// `satSealTap` — only surfaced when both say yes.
  void satSeal() {
    if (!state.satBothYes) {
      return;
    }
    emit(state.copyWith(step: StiStep.finish));
  }

  // ── Verify sub-flow (spec 07 §4.6) ─────────────────────────────────────

  /// `stiVerify` — jumps straight to the summary if anything is imported.
  void openVerify() => emit(
    state.copyWith(
      step: StiStep.verify,
      hv: state.panels.isNotEmpty ? HvStage.panel : HvStage.idle,
    ),
  );

  /// `hvSearch` → `hvHealthImport()`: imports hiv/ct/gc/syph as verified
  /// records (merged over existing entries).
  void healthImport() {
    final entry = PanelEntry(
      src: healthAppName,
      date: stiResultDate,
      kind: PanelSourceKind.records,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final p in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
    ]) {
      next[p] = entry;
    }
    emit(state.copyWith(panels: next, hv: HvStage.panel));
  }

  void uploadOpen() => emit(state.copyWith(hv: HvStage.upload));

  void connectOpen() => emit(state.copyWith(hv: HvStage.connect));

  /// `hvSelfReport` / `hvUsePanel` — back to the mine step.
  void backToMine() => emit(state.copyWith(step: StiStep.mine));

  /// `hvChoose(kind)` — starts the simulated 1600 ms parse.
  void chooseUpload(final UploadSource source) {
    final name = switch (source) {
      UploadSource.files => stiUploadFileFiles,
      UploadSource.photos => stiUploadFilePhotos,
      UploadSource.portal => stiUploadFilePortal,
    };
    _parseTimer?.cancel();
    emit(state.copyWith(hv: HvStage.parsing, hvFile: name));
    _parseTimer = _startTimer(stiParseDelay, _finishParse);
  }

  /// After 1600 ms (only if still parsing) merges the document into every
  /// EMPTY slot of hiv/ct/gc/syph/hepb/hepc/trich — never hsv: a standard
  /// panel doesn't cover herpes.
  void _finishParse() {
    if (state.hv != HvStage.parsing) {
      return;
    }
    final entry = PanelEntry(
      src: state.hvFile,
      date: stiResultDate,
      kind: PanelSourceKind.document,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final p in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
      StiPanel.hepb,
      StiPanel.hepc,
      StiPanel.trich,
    ]) {
      next.putIfAbsent(p, () => entry);
    }
    emit(state.copyWith(panels: next, hv: HvStage.panel));
  }

  // ── Testing appointment (spec 05 §4.3) ─────────────────────────────────

  void apptStartEdit() => emit(state.copyWith(apptEdit: true));

  void apptCancelEdit() => emit(state.copyWith(apptEdit: false));

  /// `apptSave` — requires both fields; formats the date as e.g. "Mon, Jul 8".
  void apptSave({required final String place, final DateTime? date}) {
    if (place.trim().isEmpty || date == null) {
      return;
    }
    emit(
      state.copyWith(
        apptEdit: false,
        appt: Appointment(
          booked: true,
          place: place,
          date: formatApptDate(date),
          told: false,
        ),
      ),
    );
  }

  void apptTellPartner() {
    final appt = state.appt;
    if (appt == null) {
      return;
    }
    emit(state.copyWith(appt: appt.copyWith(told: true)));
  }

  void apptClearBook() => emit(state.copyWith(appt: null, apptEdit: false));

  /// `fmtDate` — renders `Day, Mon D` (e.g. "Mon, Jul 8").
  static String formatApptDate(final DateTime date) =>
      DateFormat('EEE, MMM d').format(date);
}
