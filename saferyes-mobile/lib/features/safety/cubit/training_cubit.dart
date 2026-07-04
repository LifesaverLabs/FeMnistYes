// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/features/safety/cubit/training_copy.dart';

part 'training_state.dart';

/// Cooling-down training — Stop · Separate · Settle · Talk walk-through and
/// drill with a five-breath gate at drill step 3 (spec 07 §4.15).
///
/// Completing the drill is bond verification #4 (`bondDrill: true`); the
/// outcome is surfaced through [onDrillComplete] and [next]'s return value —
/// the UI feeds it to `BondCubit` (deliberately NOT imported here).
class TrainingCubit extends Cubit<TrainingState> {
  TrainingCubit({this.onDrillComplete}) : super(const TrainingState());

  /// Called once when the drill completes (mode reaches `done`).
  final void Function()? onDrillComplete;

  /// Reset to `{mode: intro, step: 1, breaths: 0}`.
  void reset() => emit(const TrainingState());

  /// Start → `{mode: walk, step: 1, breaths: 0}`.
  void start() => emit(const TrainingState(mode: TrainingMode.walk));

  /// Count a breath → `min(5, +1)`.
  void breathTap() =>
      emit(state.copyWith(breaths: state.breaths >= 5 ? 5 : state.breaths + 1));

  /// Advance — blocked in drill step 3 with < 5 breaths; step < 4 →
  /// step+1; end of walk → drill; end of drill → done (+ drill-complete
  /// outcome). Returns true only when the drill just completed.
  bool next() {
    switch (state.mode) {
      case TrainingMode.intro:
      case TrainingMode.done:
        return false;
      case TrainingMode.walk:
        if (state.step < 4) {
          emit(state.copyWith(step: state.step + 1));
        } else {
          emit(const TrainingState(mode: TrainingMode.drill));
        }
        return false;
      case TrainingMode.drill:
        if (state.step == 3 && state.breaths < 5) {
          return false;
        }
        if (state.step < 4) {
          emit(state.copyWith(step: state.step + 1));
          return false;
        }
        emit(state.copyWith(mode: TrainingMode.done));
        onDrillComplete?.call();
        return true;
    }
  }
}
