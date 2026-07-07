// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_state.dart';

/// Cubit for morning-after feedback (spec 07 §4.12, spec 02 §6).
///
/// With a [SettingsStore] the submitted rating/pressure and any sealed
/// record persist (timestamped, append-only under `morningAfter.records`);
/// with a [DispatchService] "request the police text" actually opens the
/// prefilled 911 SMS composer. Null seams keep the prototype's state-only
/// flow (demo / tests).
class MorningAfterCubit extends Cubit<MorningAfterState> {
  MorningAfterCubit({
    final SettingsStore? store,
    final DispatchService? dispatch,
    final Clock clock = const SystemClock(),
  }) : _store = store,
       _dispatch = dispatch,
       _clock = clock,
       super(const MorningAfterState());

  static const String _keyRecords = 'morningAfter.records';

  final SettingsStore? _store;
  final DispatchService? _dispatch;
  final Clock _clock;

  /// Appends a timestamped record to the durable, append-only log.
  Future<void> _appendRecord(final Map<String, Object?> record) async {
    final SettingsStore? store = _store;
    if (store == null) {
      return;
    }
    final String? raw = await store.getString(_keyRecords);
    final List<Object?> records = raw == null
        ? <Object?>[]
        : (jsonDecode(raw) as List<Object?>);
    records.add(<String, Object?>{
      'at': _clock.now().toIso8601String(),
      ...record,
    });
    await store.setString(_keyRecords, jsonEncode(records));
  }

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
  /// The answers persist as a timestamped record instead of vanishing.
  void submit() {
    if (!state.submitEnabled) {
      return;
    }
    unawaited(
      _appendRecord(<String, Object?>{
        'kind': 'feedback',
        'rate': state.rate.name,
        'pressure': state.pressure.name,
        if (state.overrideGrade.isNotEmpty) 'override': state.overrideGrade,
      }),
    );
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

  /// Seals the record — a timestamped, durable entry in the append-only
  /// log — and returns to the support hub.
  void recordSave() {
    unawaited(
      _appendRecord(<String, Object?>{
        'kind': 'sealedRecord',
        'rate': state.rate.name,
        'pressure': state.pressure.name,
      }),
    );
    emit(
      state.copyWith(recordSaved: true, support: MorningAfterSupport.none),
    );
  }

  /// Requests the precomposed 911 police text — with a real dispatch seam
  /// this OPENS the prefilled SMS composer (the same path as SOS text-911);
  /// the user reviews and sends it themself.
  void policeRequest() {
    final DispatchService? dispatch = _dispatch;
    if (dispatch != null) {
      unawaited(
        dispatch.sendText911(
          const DispatchLocation(
            label: 'Reporting a sexual assault — please respond by text',
          ),
        ),
      );
    }
    emit(state.copyWith(policeRequested: true));
  }

  /// Opts in to the survivor-support path.
  void survivorOptIn() => emit(state.copyWith(survivorRequested: true));
}
