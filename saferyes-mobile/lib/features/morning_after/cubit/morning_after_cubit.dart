// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_state.dart';

/// Cubit for morning-after feedback (spec 07 §4.12, spec 02 §6).
class MorningAfterCubit extends Cubit<MorningAfterState> {
  MorningAfterCubit() : super(const MorningAfterState());

  /// Opens the check-in on the form view.
  void open() =>
      emit(state.copyWith(isOpen: true, view: MorningAfterView.form));

  /// Closes and resets the form fields (support flags persist).
  void done() => emit(
    state.copyWith(
      isOpen: false,
      view: MorningAfterView.form,
      rate: MorningAfterRating.unanswered,
      pressure: MorningAfterPressure.unanswered,
      overrideGrade: '',
      overrideOpen: false,
    ),
  );

  /// Selects a rating chip.
  void rateTap(final MorningAfterRating value) =>
      emit(state.copyWith(rate: value));

  /// Selects a pressure chip.
  void pressureTap(final MorningAfterPressure value) =>
      emit(state.copyWith(pressure: value));

  /// Submits the form — guarded; "Some" routes to support, otherwise done.
  void submit() {
    if (!state.submitEnabled) {
      return;
    }
    emit(
      state.copyWith(
        view: state.pressure == MorningAfterPressure.some
            ? MorningAfterView.support
            : MorningAfterView.done,
      ),
    );
  }

  /// Expands or collapses the override picker.
  void toggleOverride() =>
      emit(state.copyWith(overrideOpen: !state.overrideOpen));

  /// Picks a manual grade from the override grade options.
  void overrideSelect(final String grade) =>
      emit(state.copyWith(overrideGrade: grade));

  /// Navigates to a support detail screen.
  void supportGo(final MorningAfterSupport screen) =>
      emit(state.copyWith(support: screen));

  /// Returns to the support hub.
  void supportBack() => emit(state.copyWith(support: MorningAfterSupport.none));

  /// Seals the record and returns to the support hub.
  void recordSave() => emit(
    state.copyWith(recordSaved: true, support: MorningAfterSupport.none),
  );

  /// Requests the precomposed 911 police text.
  void policeRequest() => emit(state.copyWith(policeRequested: true));

  /// Opts in to the survivor-support path.
  void survivorOptIn() => emit(state.copyWith(survivorRequested: true));
}
