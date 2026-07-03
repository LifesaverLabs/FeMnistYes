// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_state.dart';

export 'package:saferyes/features/consent_pulse/cubit/consent_pulse_state.dart';

/// Consent pulse settings + simulated nudge (spec 07 §4.9). Deliberately a
/// separate cubit from Change-PIN to resolve the prototype's `cp*` name
/// collision (spec 07 §5.2).
class ConsentPulseCubit extends Cubit<ConsentPulseState> {
  ConsentPulseCubit() : super(const ConsentPulseState.initial());

  /// `cpToggle` — the prototype's `cpOn === false ? true : false` semantics:
  /// anything not strictly false counts as on, so toggling always lands on
  /// the opposite of the current effective value. With a non-nullable bool
  /// that is exactly a negation.
  void toggle() => emit(state.copyWith(on: !state.on));

  /// `cpCycleInt` — 3 → 5 → 10 → 3.
  void cycleInterval() {
    const List<int> order = ConsentPulseState.intervals;
    final int next =
        order[(order.indexOf(state.intervalMin) + 1) % order.length];
    emit(state.copyWith(intervalMin: next));
  }

  /// `cpNudge` — a gentle nudge is now pending.
  void nudge() => emit(state.copyWith(stage: 1));

  /// A green ("Yes, yes") was heard — back to calm listening. The UI calls
  /// this alongside `SessionCubit.speakGo`/`silentYes` successes.
  void resetOnGreen() => emit(state.copyWith(stage: 0));
}
