// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_state.dart';

export 'package:saferyes/features/consent_pulse/cubit/consent_pulse_state.dart';

/// Consent pulse settings + simulated nudge (spec 07 §4.9). Deliberately a
/// separate cubit from Change-PIN to resolve the prototype's name collision
/// (spec 07 §5.2).
///
/// When a [SettingsStore] is supplied, the on/off and interval settings are
/// hydrated on construction and persisted on change (the transient nudge
/// [ConsentPulseState.stage] is never stored). With no store the cubit runs
/// purely in-memory.
class ConsentPulseCubit extends Cubit<ConsentPulseState> {
  ConsentPulseCubit({final SettingsStore? store})
    : _store = store,
      super(const ConsentPulseState.initial()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  /// Persisted settings keys — public so the live SessionCubit reads the
  /// same on/off + interval the user configured here to drive the in-session
  /// nudge schedule.
  static const String keyOn = 'consentPulse.on';
  static const String keyInterval = 'consentPulse.intervalMin';

  static const String _keyOn = keyOn;
  static const String _keyInterval = keyInterval;

  Future<void> _hydrate(final SettingsStore store) async {
    final bool on = await store.getBool(_keyOn, fallback: state.on);
    final int interval = await store.getInt(
      _keyInterval,
      fallback: state.intervalMin,
    );
    if (isClosed) {
      return;
    }
    emit(state.copyWith(on: on, intervalMin: interval));
  }

  /// Toggle the pulse. The prototype used `on === false ? true : false`
  /// semantics: anything not strictly false counts as on, so toggling always
  /// lands on the opposite of the current effective value. With a
  /// non-nullable bool that is exactly a negation.
  void toggle() {
    emit(state.copyWith(on: !state.on));
    _store?.setBool(_keyOn, value: state.on);
  }

  /// Cycle the interval: 3 → 5 → 10 → 3.
  void cycleInterval() {
    const List<int> order = ConsentPulseState.intervals;
    final int next =
        order[(order.indexOf(state.intervalMin) + 1) % order.length];
    emit(state.copyWith(intervalMin: next));
    _store?.setInt(_keyInterval, next);
  }

  /// A gentle nudge is now pending.
  void nudge() => emit(state.copyWith(stage: 1));

  /// A green ("Yes, yes") was heard — back to calm listening. The UI calls
  /// this alongside `SessionCubit.speakGo`/`silentYes` successes.
  void resetOnGreen() => emit(state.copyWith(stage: 0));
}
