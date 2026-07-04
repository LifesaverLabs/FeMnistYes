// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_copy.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

/// Cubit for the birth-control (Five Nines) topic (spec 07 §4.4, spec 03 §3).
///
/// When a [SettingsStore] is supplied, the saved plan (done, mode,
/// selected methods, sexes, summary) is hydrated on construction and persisted
/// on change; the transient [BirthControlState.detailOpen] is never stored.
/// With no store the cubit runs purely in-memory.
class BirthControlCubit extends Cubit<BirthControlState> {
  BirthControlCubit({final SettingsStore? store})
    : _store = store,
      super(const BirthControlState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  static const String _keyDone = 'birthControl.done';
  static const String _keyMode = 'birthControl.mode';
  static const String _keySelectedIds = 'birthControl.selectedIds';
  static const String _keyMySex = 'birthControl.mySex';
  static const String _keyPartnerSex = 'birthControl.partnerSex';
  static const String _keySummary = 'birthControl.summary';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool done = await store.getBool(_keyDone, fallback: state.done);
    final String? modeName = await store.getString(_keyMode);
    final String? idsRaw = await store.getString(_keySelectedIds);
    final String? mySexName = await store.getString(_keyMySex);
    final String? partnerSexName = await store.getString(_keyPartnerSex);
    final String summary = await store.getString(_keySummary) ?? state.summary;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        done: done,
        mode: _modeByName(modeName) ?? state.mode,
        selectedIds: idsRaw == null
            ? state.selectedIds
            : idsRaw.split(',').where((final s) => s.isNotEmpty).toList(),
        mySex: _sexByName(mySexName) ?? state.mySex,
        partnerSex: _sexByName(partnerSexName) ?? state.partnerSex,
        summary: summary,
      ),
    );
  }

  static BirthControlMode? _modeByName(final String? name) {
    if (name == null) {
      return null;
    }
    for (final BirthControlMode mode in BirthControlMode.values) {
      if (mode.name == name) {
        return mode;
      }
    }
    return null;
  }

  static Sex? _sexByName(final String? name) {
    if (name == null) {
      return null;
    }
    for (final Sex sex in Sex.values) {
      if (sex.name == name) {
        return sex;
      }
    }
    return null;
  }

  void _persistMode() => _store?.setString(_keyMode, state.mode.name);

  void _persistSelectedIds() =>
      _store?.setString(_keySelectedIds, state.selectedIds.join(','));

  /// Opens the birth-control detail sheet.
  void open() => emit(state.copyWith(detailOpen: true));

  /// Closes the birth-control detail sheet.
  void dismiss() => emit(state.copyWith(detailOpen: false));

  /// Selects a birth-control mode.
  void modeTap(final BirthControlMode mode) {
    emit(state.copyWith(mode: mode));
    _persistMode();
  }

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
      _persistSelectedIds();
      return;
    }
    if (method.group == BirthControlGroup.supplemental) {
      final supplementalIds = selectedIds
          .where(
            (final x) => methodById(x).group == BirthControlGroup.supplemental,
          )
          .toList();
      if (supplementalIds.length >= 2) {
        selectedIds = selectedIds
            .where((final x) => x != supplementalIds.first)
            .toList();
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
    _persistSelectedIds();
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
    // Persist the saved plan after emit (done/summary/selectedIds/mode).
    _store?.setBool(_keyDone, value: state.done);
    _store?.setString(_keySummary, state.summary);
    _persistSelectedIds();
    _persistMode();
  }

  /// Sets my sex and recomputes the sex-aware auto mode.
  void setMySex(final Sex value) {
    emit(
      state.copyWith(
        mySex: value,
        mode: pregnancyRisk(value, state.partnerSex)
            ? BirthControlMode.prevent
            : BirthControlMode.notApplicable,
      ),
    );
    // Recomputes mode, so persist both the sex and the derived mode.
    _store?.setString(_keyMySex, state.mySex.name);
    _persistMode();
  }

  /// Sets the partner's sex and recomputes the sex-aware auto mode.
  void setPartnerSex(final Sex value) {
    emit(
      state.copyWith(
        partnerSex: value,
        mode: pregnancyRisk(state.mySex, value)
            ? BirthControlMode.prevent
            : BirthControlMode.notApplicable,
      ),
    );
    // Recomputes mode, so persist both the sex and the derived mode.
    _store?.setString(_keyPartnerSex, state.partnerSex.name);
    _persistMode();
  }
}
