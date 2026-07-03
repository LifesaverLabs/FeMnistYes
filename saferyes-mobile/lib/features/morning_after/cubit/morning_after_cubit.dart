// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_state.dart';

/// Cubit for morning-after feedback (spec 07 §4.12, spec 02 §6).
class MorningAfterCubit extends Cubit<MorningAfterState> {
  MorningAfterCubit() : super(const MorningAfterState());

  /// `ma3Open`.
  void open() => emit(state.copyWith(isOpen: true, view: MaView.form));

  /// `ma3Done` — closes and resets the form fields (support flags persist).
  void done() => emit(
    state.copyWith(
      isOpen: false,
      view: MaView.form,
      rate: MaRate.unanswered,
      pressure: MaPressure.unanswered,
      overrideGrade: '',
      overrideOpen: false,
    ),
  );

  /// `maR<K>Tap`.
  void rateTap(final MaRate value) => emit(state.copyWith(rate: value));

  /// `maP<K>Tap`.
  void pressureTap(final MaPressure value) =>
      emit(state.copyWith(pressure: value));

  /// `ma7Submit` — guarded; "Some" routes to support, otherwise done.
  void submit() {
    if (!state.submitEnabled) {
      return;
    }
    emit(
      state.copyWith(
        view: state.pressure == MaPressure.some ? MaView.support : MaView.done,
      ),
    );
  }

  /// `ma7OvToggle`.
  void overrideToggle() =>
      emit(state.copyWith(overrideOpen: !state.overrideOpen));

  /// `ma<K>Tap` — picks a manual grade from the `maOverrideGrades` options.
  void overrideSelect(final String grade) =>
      emit(state.copyWith(overrideGrade: grade));

  /// `maSupGo{Counselor|Police|Survivor|Record}`.
  void supportGo(final MaSupport screen) =>
      emit(state.copyWith(support: screen));

  /// `maSupBack`.
  void supportBack() => emit(state.copyWith(support: MaSupport.none));

  /// `maRecordSave` — seals the record and returns to the support hub.
  void recordSave() =>
      emit(state.copyWith(recordSaved: true, support: MaSupport.none));

  /// `maSupGoPoliceText`.
  void policeRequest() => emit(state.copyWith(policeRequested: true));

  /// `maSupGoSurvivorOptIn`.
  void survivorOptIn() => emit(state.copyWith(survivorRequested: true));
}
