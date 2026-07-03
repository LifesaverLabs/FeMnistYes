// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';

part 'clip_state.dart';

/// Sealed clip — keep is unilateral, deleting needs both partners, replay
/// happens under an access covenant with every open logged and the partner
/// notified (spec 07 §4.14 / spec 03 §§7–9).
class ClipCubit extends Cubit<ClipState> {
  ClipCubit() : super(const ClipState());

  // ── Keep / delete state machine: idle → kept / delSent → gone ──────────

  /// `clipKeep` — unilateral; either partner can keep the clip.
  void keep() => emit(state.copyWith(stage: ClipStage.kept));

  /// `clipDelStart` — opens the both-partner delete confirmation.
  void delStart() => emit(state.copyWith(delConfirmOpen: true));

  /// `clipDelCancel`.
  void delCancel() => emit(state.copyWith(delConfirmOpen: false));

  /// `clipDelSend` → `{clipDel: false, clipState: 'delSent'}`.
  void delSend() =>
      emit(state.copyWith(delConfirmOpen: false, stage: ClipStage.delSent));

  /// The partner confirms on their phone →
  /// `{clipState: 'gone', clipDel: false}`. (Demo affordance in the
  /// prototype; the state effect is the contract.)
  void partnerConfirm() =>
      emit(state.copyWith(stage: ClipStage.gone, delConfirmOpen: false));

  // ── Replay covenant (spec 07 §4.14) ────────────────────────────────────

  /// `clipPlayOpen` → `{clipCov: true, clipCovAgree: false}` — the agree
  /// checkbox resets every time the sheet opens.
  void playOpen() =>
      emit(state.copyWith(covenantOpen: true, covenantAgree: false));

  /// `clipPlayCancel`.
  void playCancel() => emit(state.copyWith(covenantOpen: false));

  /// `clipCovToggle` flips the agreement.
  void covenantToggle() =>
      emit(state.copyWith(covenantAgree: !state.covenantAgree));

  /// `clipPlayStart` — guarded by the covenant agreement; every unlock is
  /// counted and logged, and playback starts immediately.
  void playStart() {
    if (!state.covenantAgree) {
      return;
    }
    emit(
      state.copyWith(
        covenantOpen: false,
        playerOn: true,
        playing: true,
        plays: state.plays + 1,
      ),
    );
  }

  /// `clipPlayToggle` flips playing/paused.
  void playToggle() => emit(state.copyWith(playing: !state.playing));

  /// `clipPlayDone` → `{clipPlayerOn: false, clipPlaying: false}`.
  void playDone() => emit(state.copyWith(playerOn: false, playing: false));
}
