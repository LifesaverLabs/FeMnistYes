// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/check_in/cubit/check_in_copy.dart';
import 'package:saferyes/features/check_in/cubit/check_in_state.dart';

/// Cubit for the standard (4-step) and full (6-step) check-in flows plus the
/// prepped-consent path (spec 07 §4.8, spec 02 §3–§4, spec 03 §2).
///
/// The begin events return the `sessionKind` string the caller should start
/// a session with — SessionCubit is deliberately not a dependency here.
class CheckInCubit extends Cubit<CheckInState> {
  CheckInCubit() : super(const CheckInState());

  // ── Standard flow ──────────────────────────────────────────────────────

  /// `startStandard3`.
  void startStandard() => emit(
    state.copyWith(stdOpen: true, stdStep: 1, sobYou: false, sobSam: false),
  );

  /// `stdClose3`.
  void closeStandard() => emit(
    state.copyWith(stdOpen: false, stdStep: 1, sobYou: false, sobSam: false),
  );

  /// `sobYouTap` — toggles.
  void sobYouTap() => emit(state.copyWith(sobYou: !state.sobYou));

  /// `sobSamTap` — toggles.
  void sobSamTap() => emit(state.copyWith(sobSam: !state.sobSam));

  /// `std1Continue` — guarded on both sobriety attestations.
  void std1Continue() {
    if (!state.std1Ready) {
      return;
    }
    emit(state.copyWith(stdStep: 2));
  }

  /// `stdNext2`.
  void stdNext2() => emit(state.copyWith(stdStep: 3));

  /// `stdNext3`.
  void stdNext3() => emit(state.copyWith(stdStep: 4));

  /// `stdBack`.
  void stdBack() =>
      emit(state.copyWith(stdStep: math.max(1, state.stdStep - 1)));

  /// `stdBegin3` — resets the flow and returns the session kind to start.
  String beginStandard() {
    emit(
      state.copyWith(stdOpen: false, stdStep: 1, sobYou: false, sobSam: false),
    );
    return sessionKindStandard;
  }

  // ── Full flow ──────────────────────────────────────────────────────────

  /// `startFull3`.
  void startFull() => emit(
    state.copyWith(
      fulOpen: true,
      fulStep: 1,
      fsobYou: false,
      fsobSam: false,
      feel: Feeling.none,
    ),
  );

  /// `fulClose3`.
  void closeFull() => emit(
    state.copyWith(
      fulOpen: false,
      fulStep: 1,
      fsobYou: false,
      fsobSam: false,
      feel: Feeling.none,
    ),
  );

  /// `fsobYouTap` — toggles.
  void fsobYouTap() => emit(state.copyWith(fsobYou: !state.fsobYou));

  /// `fsobSamTap` — toggles.
  void fsobSamTap() => emit(state.copyWith(fsobSam: !state.fsobSam));

  /// `ful1Continue` — guarded on both sobriety attestations.
  void ful1Continue() {
    if (!state.ful1Ready) {
      return;
    }
    emit(state.copyWith(fulStep: 2));
  }

  /// `feel<F>Tap` — single select.
  void feelTap(final Feeling value) => emit(state.copyWith(feel: value));

  /// `ful2Continue` — guarded on a feeling being chosen.
  void ful2Continue() {
    if (!state.ful2Ready) {
      return;
    }
    emit(state.copyWith(fulStep: 3));
  }

  /// `ful3Next`.
  void ful3Next() => emit(state.copyWith(fulStep: 4));

  /// `ful4Next`.
  void ful4Next() => emit(state.copyWith(fulStep: 5));

  /// `ful5Next`.
  void ful5Next() => emit(state.copyWith(fulStep: 6));

  /// `fulBack`.
  void fulBack() =>
      emit(state.copyWith(fulStep: math.max(1, state.fulStep - 1)));

  /// `fulBegin3` — resets the flow and returns the session kind to start.
  String beginFull() {
    emit(
      state.copyWith(
        fulOpen: false,
        fulStep: 1,
        fsobYou: false,
        fsobSam: false,
        feel: Feeling.none,
      ),
    );
    return sessionKindFull;
  }

  // ── Prepped consent (spec 07 §4.8) ─────────────────────────────────────

  /// `prep3Save` — from either flow; closes both, keeps consent prepped.
  void prepSave() => emit(
    state.copyWith(
      stdOpen: false,
      fulOpen: false,
      stdStep: 1,
      fulStep: 1,
      prepSaved: true,
      sobYou: false,
      sobSam: false,
      fsobYou: false,
      fsobSam: false,
      feel: Feeling.none,
    ),
  );

  /// `prep3Begin` — opens the fresh re-sign confirmation.
  void prepBegin() => emit(state.copyWith(freshSignOpen: true));

  /// `prep3FreshSign` — consumes the prep and returns the session kind.
  String freshSign() {
    emit(state.copyWith(freshSignOpen: false, prepSaved: false));
    return sessionKindPrepped;
  }

  /// `prep3NotTonight` — the prep is discarded.
  void notTonight() =>
      emit(state.copyWith(freshSignOpen: false, prepSaved: false));
}
