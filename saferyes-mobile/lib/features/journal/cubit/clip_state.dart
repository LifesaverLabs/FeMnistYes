// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'clip_cubit.dart';

/// `clipState` — `idle | kept | delSent | gone` (spec 07 §4.14).
enum ClipStage { idle, kept, delSent, gone }

const Object _unset = Object();

class ClipState extends Equatable {
  const ClipState({
    this.stage = ClipStage.idle,
    this.delConfirmOpen = false,
    this.plays = 0,
    this.covenantOpen = false,
    this.covenantAgree = false,
    this.playerOn = false,
    this.playing = false,
    this.hasClip = false,
    this.clipId,
    this.recordedAt,
    this.durationMs = 0,
    this.trigger,
    this.lastPlayedAt,
    this.partnerDeleteRequested = false,
  });

  final ClipStage stage;

  /// `clipDel` — delete-request confirmation sheet open.
  final bool delConfirmOpen;

  /// `clipPlays` — replay count (each logged + partner notified).
  final int plays;

  /// `clipCov` — access-covenant sheet open.
  final bool covenantOpen;

  /// `clipCovAgree` — covenant agreement toggle.
  final bool covenantAgree;

  /// `clipPlayerOn` — player open.
  final bool playerOn;

  /// `clipPlaying` — playing vs paused.
  final bool playing;

  /// A REAL sealed recording is loaded (false on the demo path and while no
  /// clip has been captured yet).
  final bool hasClip;

  /// The loaded sealed recording's id / capture time / length / trigger
  /// (`red`/`yellow` safeword). Null/zero on the demo path.
  final String? clipId;
  final DateTime? recordedAt;
  final int durationMs;
  final String? trigger;

  /// When THIS phone last opened the clip (persisted per clip). Null until a
  /// real play — the demo path keeps the prototype's 'Jul 3' fixture.
  final DateTime? lastPlayedAt;

  /// The PARTNER asked this phone to delete its copy — the delete sheet is
  /// showing with that framing.
  final bool partnerDeleteRequested;

  ClipState copyWith({
    final ClipStage? stage,
    final bool? delConfirmOpen,
    final int? plays,
    final bool? covenantOpen,
    final bool? covenantAgree,
    final bool? playerOn,
    final bool? playing,
    final bool? hasClip,
    final Object? clipId = _unset,
    final Object? recordedAt = _unset,
    final int? durationMs,
    final Object? trigger = _unset,
    final Object? lastPlayedAt = _unset,
    final bool? partnerDeleteRequested,
  }) => ClipState(
    stage: stage ?? this.stage,
    delConfirmOpen: delConfirmOpen ?? this.delConfirmOpen,
    plays: plays ?? this.plays,
    covenantOpen: covenantOpen ?? this.covenantOpen,
    covenantAgree: covenantAgree ?? this.covenantAgree,
    playerOn: playerOn ?? this.playerOn,
    playing: playing ?? this.playing,
    hasClip: hasClip ?? this.hasClip,
    clipId: identical(clipId, _unset) ? this.clipId : clipId as String?,
    recordedAt: identical(recordedAt, _unset)
        ? this.recordedAt
        : recordedAt as DateTime?,
    durationMs: durationMs ?? this.durationMs,
    trigger: identical(trigger, _unset) ? this.trigger : trigger as String?,
    lastPlayedAt: identical(lastPlayedAt, _unset)
        ? this.lastPlayedAt
        : lastPlayedAt as DateTime?,
    partnerDeleteRequested:
        partnerDeleteRequested ?? this.partnerDeleteRequested,
  );

  bool get isIdle => stage == ClipStage.idle;
  bool get isKept => stage == ClipStage.kept;
  bool get isDelSent => stage == ClipStage.delSent;
  bool get isGone => stage == ClipStage.gone;

  /// `clipStatusLine` (spec 07 §4.14, verbatim).
  String get statusLine => switch (stage) {
    ClipStage.kept => clipStatusKept,
    ClipStage.delSent => clipStatusDelSent,
    ClipStage.gone => clipStatusGone,
    ClipStage.idle => clipStatusIdle,
  };

  /// `clipReplayable = clipState !== 'gone'`.
  bool get replayable => stage != ClipStage.gone;

  /// `clipPlayLine` (spec 07 §4.14, verbatim).
  String get playLine =>
      plays == 0 ? clipPlayLineFresh : clipPlayLineOpened(plays);

  /// `clipLoggedLine` — `'Opened {n}× · logged {date} · your partner has
  /// been notified.'` The REAL last-opened date once a real clip has been
  /// played; the prototype's 'Jul 3' fixture on the demo path.
  String get loggedLine {
    final DateTime? at = lastPlayedAt;
    return at == null
        ? clipLoggedLineFor(plays)
        : clipLoggedLineFor(plays, clipMonthDay(at));
  }

  /// `clipElapsed` — `'0:11'` playing / `'0:00'` paused.
  String get elapsed => playing ? clipElapsedPlaying : clipElapsedPaused;

  /// `pause` / `play_arrow`.
  String get playGlyph => playing ? 'pause' : 'play_arrow';

  @override
  List<Object?> get props => [
    stage,
    delConfirmOpen,
    plays,
    covenantOpen,
    covenantAgree,
    playerOn,
    playing,
    hasClip,
    clipId,
    recordedAt,
    durationMs,
    trigger,
    lastPlayedAt,
    partnerDeleteRequested,
  ];
}

/// Waveform: 42 bars, height `8 + round(|sin(i×1.7 + 0.6)| × 46)` px
/// (spec 07 §4.14, verbatim formula).
List<int> clipWaveHeights() => [
  for (var i = 0; i < 42; i++) 8 + (math.sin(i * 1.7 + 0.6).abs() * 46).round(),
];
