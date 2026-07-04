// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';

/// Cubit for the closeness dial (spec 07 §4.16, spec 02 §5).
///
/// When a [SettingsStore] is supplied, the durable "saved" fields — the sent
/// [ClosenessState.done] flag and the selections it carries ([ClosenessState.want],
/// [ClosenessState.note], [ClosenessState.talk], [ClosenessState.cues],
/// [ClosenessState.zones]) — are hydrated on construction and persisted on
/// change. The transient sheet flag [ClosenessState.isOpen] is never stored.
/// With no store the cubit runs purely in-memory.
class ClosenessCubit extends Cubit<ClosenessState> {
  ClosenessCubit({final SettingsStore? store})
    : _store = store,
      super(const ClosenessState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  static const String _keyDone = 'closeness.done';
  static const String _keyWant = 'closeness.want';
  static const String _keyNote = 'closeness.note';
  static const String _keyTalk = 'closeness.talk';
  static const String _keyCues = 'closeness.cues';
  static const String _keyZones = 'closeness.zones';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool done = await store.getBool(_keyDone, fallback: state.done);
    final String? wantName = await store.getString(_keyWant);
    final String note = await store.getString(_keyNote) ?? state.note;
    final bool talk = await store.getBool(_keyTalk, fallback: state.talk);
    final String? cuesJson = await store.getString(_keyCues);
    final String? zonesJson = await store.getString(_keyZones);
    if (isClosed) {
      return;
    }

    final ClosenessWant want = ClosenessWant.values.firstWhere(
      (final w) => w.name == wantName,
      orElse: () => state.want,
    );
    final List<int> cues = cuesJson == null
        ? state.cues
        : (jsonDecode(cuesJson) as List<dynamic>).cast<int>();
    final List<String> zones = zonesJson == null
        ? state.zones
        : (jsonDecode(zonesJson) as List<dynamic>).cast<String>();

    emit(
      state.copyWith(
        done: done,
        want: want,
        note: note,
        talk: talk,
        cues: cues,
        zones: zones,
      ),
    );
  }

  /// Opens the dial sheet.
  void open() => emit(state.copyWith(isOpen: true));

  /// Closes the dial sheet.
  void dismiss() => emit(state.copyWith(isOpen: false));

  /// Selects a closeness want.
  void wantTap(final ClosenessWant value) {
    emit(state.copyWith(want: value));
    _store?.setString(_keyWant, state.want.name);
  }

  /// Updates the free-text note.
  void noteChanged(final String value) {
    emit(state.copyWith(note: value));
    _store?.setString(_keyNote, state.note);
  }

  /// Toggles the "open to talking" flag.
  void talkToggle() {
    emit(state.copyWith(talk: !state.talk));
    _store?.setBool(_keyTalk, value: state.talk);
  }

  /// Multi-select toggle for a cue index.
  void toggleCue(final int index) {
    final next = state.cues.contains(index)
        ? state.cues.where((final c) => c != index).toList()
        : [...state.cues, index];
    emit(state.copyWith(cues: next));
    _store?.setString(_keyCues, jsonEncode(state.cues));
  }

  /// Multi-select toggle over `Mon`…`Sun`.
  void toggleDay(final String day) {
    final next = state.zones.contains(day)
        ? state.zones.where((final z) => z != day).toList()
        : [...state.zones, day];
    emit(state.copyWith(zones: next));
    _store?.setString(_keyZones, jsonEncode(state.zones));
  }

  /// Sends the signal — guarded on a want being chosen.
  void send() {
    if (!state.sendEnabled) {
      return;
    }
    emit(state.copyWith(isOpen: false, done: true));
    _store?.setBool(_keyDone, value: state.done);
  }
}
