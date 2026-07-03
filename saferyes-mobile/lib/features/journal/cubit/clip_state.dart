// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'clip_cubit.dart';

/// `clipState` — `idle | kept | delSent | gone` (spec 07 §4.14).
enum ClipStage { idle, kept, delSent, gone }

class ClipState extends Equatable {
  const ClipState({
    this.stage = ClipStage.idle,
    this.delConfirmOpen = false,
    this.plays = 0,
    this.covOpen = false,
    this.covAgree = false,
    this.playerOn = false,
    this.playing = false,
  });

  final ClipStage stage;

  /// `clipDel` — delete-request confirmation sheet open.
  final bool delConfirmOpen;

  /// `clipPlays` — replay count (each logged + partner notified).
  final int plays;

  /// `clipCov` — access-covenant sheet open.
  final bool covOpen;

  /// `clipCovAgree` — covenant agreement toggle.
  final bool covAgree;

  /// `clipPlayerOn` — player open.
  final bool playerOn;

  /// `clipPlaying` — playing vs paused.
  final bool playing;

  ClipState copyWith({
    final ClipStage? stage,
    final bool? delConfirmOpen,
    final int? plays,
    final bool? covOpen,
    final bool? covAgree,
    final bool? playerOn,
    final bool? playing,
  }) => ClipState(
    stage: stage ?? this.stage,
    delConfirmOpen: delConfirmOpen ?? this.delConfirmOpen,
    plays: plays ?? this.plays,
    covOpen: covOpen ?? this.covOpen,
    covAgree: covAgree ?? this.covAgree,
    playerOn: playerOn ?? this.playerOn,
    playing: playing ?? this.playing,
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

  /// `clipLoggedLine` — `'Opened {n}× · logged Jul 3 · Sam has been
  /// notified.'`
  String get loggedLine => clipLoggedLineFor(plays);

  /// `clipElapsed` — `'0:11'` playing / `'0:00'` paused.
  String get elapsed => playing ? clipElapsedPlaying : clipElapsedPaused;

  /// `pause` / `play_arrow`.
  String get playGlyph => playing ? 'pause' : 'play_arrow';

  @override
  List<Object?> get props => [
    stage,
    delConfirmOpen,
    plays,
    covOpen,
    covAgree,
    playerOn,
    playing,
  ];
}

/// Waveform: 42 bars, height `8 + round(|sin(i×1.7 + 0.6)| × 46)` px
/// (spec 07 §4.14, verbatim formula).
List<int> clipWaveHeights() => [
  for (var i = 0; i < 42; i++) 8 + (math.sin(i * 1.7 + 0.6).abs() * 46).round(),
];
