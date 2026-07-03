// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_copy.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

/// Cubit for the birth-control (Five Nines) topic (spec 07 §4.4, spec 03 §3).
class BirthControlCubit extends Cubit<BirthControlState> {
  BirthControlCubit() : super(const BirthControlState());

  /// Opens the birth-control detail sheet.
  void open() => emit(state.copyWith(detailOpen: true));

  /// Closes the birth-control detail sheet.
  void dismiss() => emit(state.copyWith(detailOpen: false));

  /// Selects a birth-control mode.
  void modeTap(final BirthControlMode mode) =>
      emit(state.copyWith(mode: mode));

  /// Applies the exact selection rules for tapping a method (spec 07 §4.4):
  /// tap-again deselects; supplemental allows two (third evicts the oldest);
  /// other groups are radio-style; hormonal IUD ⊥ hormonal group.
  void methodTap(final String id) {
    final method = methodById(id);
    var selectedIds = List<String>.of(state.selectedIds);
    if (selectedIds.contains(id)) {
      emit(
        state.copyWith(
          selectedIds: selectedIds.where((final x) => x != id).toList(),
        ),
      );
      return;
    }
    if (method.group == BirthControlGroup.supplemental) {
      final supplementalIds = selectedIds
          .where(
            (final x) => methodById(x).group == BirthControlGroup.supplemental,
          )
          .toList();
      if (supplementalIds.length >= 2) {
        selectedIds =
            selectedIds.where((final x) => x != supplementalIds.first).toList();
      }
    } else {
      selectedIds = selectedIds
          .where((final x) => methodById(x).group != method.group)
          .toList();
    }
    if (id == 'iudh') {
      selectedIds = selectedIds
          .where((final x) => methodById(x).group != BirthControlGroup.hormonal)
          .toList();
    }
    if (method.group == BirthControlGroup.hormonal) {
      selectedIds = selectedIds.where((final x) => x != 'iudh').toList();
    }
    emit(state.copyWith(selectedIds: [...selectedIds, id]));
  }

  /// Saves the plan (spec 07 §4.4, verbatim branch semantics).
  void save() {
    switch (state.mode) {
      case BirthControlMode.tryingToConceive:
        emit(
          state.copyWith(
            detailOpen: false,
            done: true,
            summary: birthControlSummaryTryingToConceive,
          ),
        );
      case BirthControlMode.notApplicable:
        emit(
          state.copyWith(
            detailOpen: false,
            done: true,
            summary: birthControlSummaryNotApplicable,
          ),
        );
      case BirthControlMode.prevent:
        if (state.selectedIds.isEmpty) {
          emit(state.copyWith(detailOpen: false));
          return;
        }
        final fiveNines = state.fiveNines;
        final suffix = fiveNines.nines >= 5
            ? birthControlSummaryFiveNinesSuffix
            : '${fiveNines.togetherPercent}% together';
        emit(
          state.copyWith(
            detailOpen: false,
            done: true,
            summary: '${state.selectedLabels.join(' + ')} · $suffix',
          ),
        );
    }
  }

  /// Sets my sex and recomputes the sex-aware auto mode.
  void setMySex(final Sex value) => emit(
    state.copyWith(
      mySex: value,
      mode: pregnancyRisk(value, state.partnerSex)
          ? BirthControlMode.prevent
          : BirthControlMode.notApplicable,
    ),
  );

  /// Sets the partner's sex and recomputes the sex-aware auto mode.
  void setPartnerSex(final Sex value) => emit(
    state.copyWith(
      partnerSex: value,
      mode: pregnancyRisk(state.mySex, value)
          ? BirthControlMode.prevent
          : BirthControlMode.notApplicable,
    ),
  );
}
