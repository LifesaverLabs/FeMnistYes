// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_copy.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

/// Cubit for the birth-control (Five Nines) topic (spec 07 §4.4, spec 03 §3).
class BirthControlCubit extends Cubit<BirthControlState> {
  BirthControlCubit() : super(const BirthControlState());

  /// `openBC`.
  void open() => emit(state.copyWith(detailOpen: true));

  /// `closeBC`.
  void dismiss() => emit(state.copyWith(detailOpen: false));

  /// `mode<K>Tap`.
  void modeTap(final BcMode mode) => emit(state.copyWith(mode: mode));

  /// `m<Id>Tap` — the exact selection rules (spec 07 §4.4):
  /// tap-again deselects; supp allows two (third evicts the oldest);
  /// other groups are radio-style; hormonal IUD ⊥ hormonal group.
  void methodTap(final String id) {
    final method = bcMethodById(id);
    var sel = List<String>.of(state.sel);
    if (sel.contains(id)) {
      emit(state.copyWith(sel: sel.where((final x) => x != id).toList()));
      return;
    }
    if (method.group == BcGroup.supp) {
      final supp = sel
          .where((final x) => bcMethodById(x).group == BcGroup.supp)
          .toList();
      if (supp.length >= 2) {
        sel = sel.where((final x) => x != supp.first).toList();
      }
    } else {
      sel = sel
          .where((final x) => bcMethodById(x).group != method.group)
          .toList();
    }
    if (id == 'iudh') {
      sel = sel
          .where((final x) => bcMethodById(x).group != BcGroup.hormonal)
          .toList();
    }
    if (method.group == BcGroup.hormonal) {
      sel = sel.where((final x) => x != 'iudh').toList();
    }
    emit(state.copyWith(sel: [...sel, id]));
  }

  /// `saveBC` (spec 07 §4.4, verbatim branch semantics).
  void save() {
    switch (state.mode) {
      case BcMode.ttc:
        emit(
          state.copyWith(detailOpen: false, done: true, summary: bcSummaryTtc),
        );
      case BcMode.na:
        emit(
          state.copyWith(detailOpen: false, done: true, summary: bcSummaryNa),
        );
      case BcMode.prevent:
        if (state.sel.isEmpty) {
          emit(state.copyWith(detailOpen: false));
          return;
        }
        final nines = state.fiveNines;
        final suffix = nines.nines >= 5
            ? bcSummaryFiveNinesSuffix
            : '${nines.togetherPercent}% together';
        emit(
          state.copyWith(
            detailOpen: false,
            done: true,
            summary: '${state.selectedLabels.join(' + ')} · $suffix',
          ),
        );
    }
  }

  /// `sx<K>Tap` — sets my sex and recomputes the sex-aware auto mode.
  void setMySex(final Sex value) => emit(
    state.copyWith(
      mySex: value,
      mode: pregRisk(value, state.samSex) ? BcMode.prevent : BcMode.na,
    ),
  );

  /// `ps<K>Tap` — sets Sam's sex and recomputes the sex-aware auto mode.
  void setSamSex(final Sex value) => emit(
    state.copyWith(
      samSex: value,
      mode: pregRisk(state.mySex, value) ? BcMode.prevent : BcMode.na,
    ),
  );
}
