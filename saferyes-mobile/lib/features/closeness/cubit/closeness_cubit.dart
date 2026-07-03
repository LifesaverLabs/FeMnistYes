// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/closeness/cubit/closeness_state.dart';

/// Cubit for the closeness dial (spec 07 §4.16, spec 02 §5).
class ClosenessCubit extends Cubit<ClosenessState> {
  ClosenessCubit() : super(const ClosenessState());

  /// Opens the dial sheet.
  void open() => emit(state.copyWith(isOpen: true));

  /// Closes the dial sheet.
  void dismiss() => emit(state.copyWith(isOpen: false));

  /// Selects a closeness want.
  void wantTap(final ClosenessWant value) =>
      emit(state.copyWith(want: value));

  /// Updates the free-text note.
  void noteChanged(final String value) => emit(state.copyWith(note: value));

  /// Toggles the "open to talking" flag.
  void talkToggle() => emit(state.copyWith(talk: !state.talk));

  /// Multi-select toggle for a cue index.
  void toggleCue(final int index) {
    final next = state.cues.contains(index)
        ? state.cues.where((final c) => c != index).toList()
        : [...state.cues, index];
    emit(state.copyWith(cues: next));
  }

  /// Multi-select toggle over `Mon`…`Sun`.
  void toggleDay(final String day) {
    final next = state.zones.contains(day)
        ? state.zones.where((final z) => z != day).toList()
        : [...state.zones, day];
    emit(state.copyWith(zones: next));
  }

  /// Sends the signal — guarded on a want being chosen.
  void send() {
    if (!state.sendEnabled) {
      return;
    }
    emit(state.copyWith(isOpen: false, done: true));
  }
}
