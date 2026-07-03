// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/closeness/cubit/closeness_state.dart';

/// Cubit for the closeness dial (spec 07 §4.16, spec 02 §5).
class ClosenessCubit extends Cubit<ClosenessState> {
  ClosenessCubit() : super(const ClosenessState());

  /// `dial3Open`.
  void open() => emit(state.copyWith(isOpen: true));

  /// `dial3Close`.
  void dismiss() => emit(state.copyWith(isOpen: false));

  /// `iwW<K>Tap`.
  void wantTap(final IwWant value) => emit(state.copyWith(want: value));

  /// `iwNoteChange`.
  void noteChanged(final String value) => emit(state.copyWith(note: value));

  /// `iwTalkTap` — toggles.
  void talkToggle() => emit(state.copyWith(talk: !state.talk));

  /// `iwC1..3Tap` — multi-select toggle.
  void toggleCue(final int index) {
    final next = state.cues.contains(index)
        ? state.cues.where((final c) => c != index).toList()
        : [...state.cues, index];
    emit(state.copyWith(cues: next));
  }

  /// `iwD<Day>Tap` — multi-select toggle over `Mon`…`Sun`.
  void toggleDay(final String day) {
    final next = state.zones.contains(day)
        ? state.zones.where((final z) => z != day).toList()
        : [...state.zones, day];
    emit(state.copyWith(zones: next));
  }

  /// `dial3Send` — guarded on a want being chosen.
  void send() {
    if (!state.sendEnabled) {
      return;
    }
    emit(state.copyWith(isOpen: false, done: true));
  }
}
