// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/playback/clip_audio_player.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';

part 'clip_state.dart';

/// Sealed clip (spec 07 §4.14 / spec 03 §§7–9), now over the REAL sealed
/// recordings: playback decrypts the newest clip and plays it under the
/// access covenant (every open counted, ledgered, and delivered to the
/// partner), and deletion follows the settled threat model
/// (docs/sealed_recording_sync.md): each partner deletes their OWN copy at
/// will — "delete" durably removes THIS phone's copy and asks the partner
/// to do the same; only their own confirmation removes theirs.
///
/// Every seam is nullable: with none injected the prototype's state machine
/// runs unchanged (demo / widget tests — its state effects are the
/// contract).
class ClipCubit extends Cubit<ClipState> {
  ClipCubit({
    final RecordingStore? store,
    final ClipCipher? cipher,
    final ClipAudioPlayer? player,
    final SettingsStore? settings,
    final AuditLedger? ledger,
    final Clock clock = const SystemClock(),
  }) : _store = store,
       _cipher = cipher,
       _player = player,
       _settings = settings,
       _ledger = ledger,
       _clock = clock,
       super(const ClipState()) {
    _completedSub = player?.completed.listen((final _) {
      if (!isClosed && state.playerOn) {
        emit(state.copyWith(playing: false));
      }
    });
    if (store != null) {
      unawaited(load());
    }
  }

  final RecordingStore? _store;
  final ClipCipher? _cipher;
  final ClipAudioPlayer? _player;
  final SettingsStore? _settings;
  final AuditLedger? _ledger;
  final Clock _clock;
  StreamSubscription<void>? _completedSub;

  /// Outbound couple-sync events (replays + delete requests/dones), consumed
  /// by the clip sync handler while the link is up. The partner's phone
  /// surfaces a generic wake for any delivered frame, which is what makes
  /// "your partner has been notified" true.
  final StreamController<ClipCoupleEvent> _events =
      StreamController<ClipCoupleEvent>.broadcast();

  Stream<ClipCoupleEvent> get events => _events.stream;

  @override
  Future<void> close() async {
    await _completedSub?.cancel();
    await _events.close();
    await _player?.dispose();
    return super.close();
  }

  // ── Real clip loading ──────────────────────────────────────────────────

  /// Loads the NEWEST sealed recording on this phone into state (the clip
  /// card shows one clip at a time, per the prototype).
  Future<void> load() async {
    final RecordingStore? store = _store;
    if (store == null) {
      return;
    }
    final List<SealedRecording> all = await store.list();
    if (isClosed) {
      return;
    }
    if (all.isEmpty) {
      emit(state.copyWith(hasClip: false));
      return;
    }
    all.sort((final a, final b) => b.createdAt.compareTo(a.createdAt));
    final SealedRecording newest = all.first;
    final int plays =
        await _settings?.getInt('clip.plays.${newest.id}') ?? state.plays;
    final String? playedIso = await _settings?.getString(
      'clip.lastPlayedAt.${newest.id}',
    );
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        hasClip: true,
        clipId: newest.id,
        recordedAt: newest.createdAt,
        durationMs: newest.durationMs,
        trigger: newest.trigger.name,
        plays: plays,
        lastPlayedAt: playedIso == null ? null : DateTime.tryParse(playedIso),
        stage: state.stage == ClipStage.gone ? ClipStage.idle : state.stage,
      ),
    );
  }

  // ── Keep / delete: own copy at will (docs/sealed_recording_sync.md) ─────

  /// `clipKeep` — unilateral; either partner can keep the clip.
  void keep() => emit(state.copyWith(stage: ClipStage.kept));

  /// `clipDelStart` — opens the delete confirmation.
  void delStart() => emit(state.copyWith(delConfirmOpen: true));

  /// `clipDelCancel`.
  void delCancel() => emit(
    state.copyWith(delConfirmOpen: false, partnerDeleteRequested: false),
  );

  /// `clipDelSend` — REALLY deletes THIS phone's copy (metadata + sealed
  /// blob, ledgered) and asks the partner to delete theirs. Their copy is
  /// theirs alone: only their own confirmation arriving over the link
  /// ([applyPartnerDeleteDone]) moves the state to `gone`.
  Future<void> delSend() async {
    final String? id = state.clipId;
    final RecordingStore? store = _store;
    if (store != null && id != null) {
      final SealedRecording? meta = await store.getMetadata(id);
      if (meta != null) {
        await store.delete(id: id, cipherRef: meta.cipherRef);
        await _ledger?.record(AuditEventType.clipDeleted, <String, Object?>{
          'id': id,
          'linkId': meta.linkId,
          'scope': 'ownCopy',
        });
        await _ledger?.record(
          AuditEventType.clipDeleteRequested,
          <String, Object?>{'id': id, 'linkId': meta.linkId},
        );
      }
      _events.add(ClipCoupleEvent(ClipCoupleAction.deleteRequested, id));
    }
    if (isClosed) {
      return;
    }
    emit(state.copyWith(delConfirmOpen: false, stage: ClipStage.delSent));
  }

  /// The partner asked this phone to delete ITS copy of [clipId] — surface
  /// the request (the delete sheet opens with the partner-request framing).
  void applyPartnerDeleteRequest(final String clipId) {
    if (state.clipId != null && state.clipId != clipId) {
      return; // Not the clip this card is showing.
    }
    emit(state.copyWith(partnerDeleteRequested: true, delConfirmOpen: true));
  }

  /// This user agrees to the partner's request: durably deletes THIS
  /// phone's copy and reports back, which flips the requester to `gone`.
  Future<void> agreeToPartnerDelete() async {
    final String? id = state.clipId;
    final RecordingStore? store = _store;
    if (store != null && id != null) {
      final SealedRecording? meta = await store.getMetadata(id);
      if (meta != null) {
        await store.delete(id: id, cipherRef: meta.cipherRef);
        await _ledger?.record(AuditEventType.clipDeleted, <String, Object?>{
          'id': id,
          'linkId': meta.linkId,
          'scope': 'ownCopy',
          'onPartnerRequest': true,
        });
      }
      _events.add(ClipCoupleEvent(ClipCoupleAction.deleteDone, id));
    }
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        delConfirmOpen: false,
        partnerDeleteRequested: false,
        stage: ClipStage.gone,
      ),
    );
  }

  /// The partner deleted THEIR copy after this phone's request — both
  /// copies are now gone.
  void applyPartnerDeleteDone(final String clipId) {
    if (state.clipId != null && state.clipId != clipId) {
      return;
    }
    emit(state.copyWith(stage: ClipStage.gone, delConfirmOpen: false));
  }

  /// Demo affordance (no couple link in the prototype/widget tests): stands
  /// in for the partner's [agreeToPartnerDelete] arriving over the link.
  /// The state effect is the contract.
  void partnerConfirm() =>
      emit(state.copyWith(stage: ClipStage.gone, delConfirmOpen: false));

  // ── Replay covenant (spec 07 §4.14) ────────────────────────────────────

  /// `clipPlayOpen` → the agree checkbox resets every time the sheet opens.
  void playOpen() =>
      emit(state.copyWith(covenantOpen: true, covenantAgree: false));

  /// `clipPlayCancel`.
  void playCancel() => emit(state.copyWith(covenantOpen: false));

  /// `clipCovToggle` flips the agreement.
  void covenantToggle() =>
      emit(state.copyWith(covenantAgree: !state.covenantAgree));

  /// `clipPlayStart` — guarded by the covenant agreement. The real path
  /// decrypts the sealed blob and plays it; every unlock is counted,
  /// persisted, ledgered, and delivered to the partner.
  Future<void> playStart() async {
    if (!state.covenantAgree) {
      return;
    }
    final int plays = state.plays + 1;
    emit(
      state.copyWith(
        covenantOpen: false,
        playerOn: true,
        playing: true,
        plays: plays,
      ),
    );

    final String? id = state.clipId;
    final RecordingStore? store = _store;
    final ClipCipher? cipher = _cipher;
    final ClipAudioPlayer? player = _player;
    if (store == null || cipher == null || player == null || id == null) {
      return; // Demo: the fake waveform "plays".
    }
    final DateTime playedAt = _clock.now();
    unawaited(_settings?.setInt('clip.plays.$id', plays));
    unawaited(
      _settings?.setString(
        'clip.lastPlayedAt.$id',
        playedAt.toIso8601String(),
      ),
    );
    emit(state.copyWith(lastPlayedAt: playedAt));
    await _ledger?.record(
      AuditEventType.clipAccessCovenantAgreed,
      <String, Object?>{'id': id},
    );
    try {
      final SealedRecording? meta = await store.getMetadata(id);
      final sealed = meta == null ? null : await store.getBlob(meta.cipherRef);
      if (sealed == null) {
        throw StateError('sealed blob missing for $id');
      }
      final pcm = await cipher.decrypt(sealed);
      await _ledger?.record(AuditEventType.clipAccessed, <String, Object?>{
        'id': id,
        'plays': plays,
        'at': _clock.now().toIso8601String(),
      });
      _events.add(ClipCoupleEvent(ClipCoupleAction.replayed, id));
      await player.play(pcm);
    } on Object {
      // Decrypt/playback failed (corrupt blob, missing key) — stop honestly
      // rather than pantomiming playback.
      if (!isClosed) {
        emit(state.copyWith(playerOn: false, playing: false));
      }
    }
  }

  /// Player header title — the REAL capture time when a sealed recording is
  /// loaded ('9:42 PM · Jul 7'); the prototype's fixture on the demo path.
  String get playerTitle {
    final DateTime? at = state.recordedAt;
    if (at == null) {
      return clipPlayerTitle;
    }
    final int hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final String minute = at.minute.toString().padLeft(2, '0');
    final String ampm = at.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $ampm · ${clipMonthDay(at)}';
  }

  /// Player header sub — the REAL trigger + length ('“Red” safeword · 32
  /// seconds'); the prototype's fixture on the demo path.
  String get playerSub {
    if (!state.hasClip) {
      return clipPlayerSub;
    }
    final int seconds = (state.durationMs / 1000).round();
    final String trigger = state.trigger == 'red' ? 'Red' : 'Yellow';
    return '“$trigger” safeword · $seconds seconds';
  }

  /// `clipPlayToggle` flips playing/paused (real pause/resume when playing
  /// a real clip).
  void playToggle() {
    final bool nowPlaying = !state.playing;
    final ClipAudioPlayer? player = _player;
    if (player != null && state.clipId != null) {
      unawaited(nowPlaying ? player.resume() : player.pause());
    }
    emit(state.copyWith(playing: nowPlaying));
  }

  /// `clipPlayDone` → closes the player (and stops real playback).
  void playDone() {
    unawaited(_player?.stop() ?? Future<void>.value());
    emit(state.copyWith(playerOn: false, playing: false));
  }
}

/// 'Jul 7'-style month·day for the clip card's real timestamps.
String clipMonthDay(final DateTime at) {
  const months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[at.month - 1]} ${at.day}';
}

/// What a clip event means for the partner's phone.
enum ClipCoupleAction { replayed, deleteRequested, deleteDone }

/// A clip event for the couple link (replay notification, delete
/// request/confirmation).
class ClipCoupleEvent {
  const ClipCoupleEvent(this.action, this.clipId);

  final ClipCoupleAction action;
  final String clipId;
}
