// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/domain/common.dart';

/// Full-screen flash overlay color (spec 07 §4.9).
enum SyFlash { green, yellow, red }

/// Couple-link connectivity state (spec 07 §4.10; demo cycler in prototype).
enum ConnState { ok, recon, offline }

/// Battery resilience state (spec 07 §4.10; demo cycler in prototype).
enum BattState { ok, low, critical }

/// Pre-session safety-timer phase (spec 07 §1.1, §2.1–2.3, §4.22).
/// `null` phase (kept as a nullable field on [SessionState]) means "not armed".
enum SafetyTimerPhase { run, grace, alerted, safe }

/// What ending a session means for the Bedroom Bond (spec 07 §4.2 `end3`).
///
/// This is the coordination contract between `SessionCubit` and `BondCubit`:
/// the session cubit computes it *before* resetting, the UI hands it to
/// `BondCubit.applySessionEnd`.
class SessionEndOutcome extends Equatable {
  const SessionEndOutcome({
    required this.wasRed,
    required this.yellowOpen,
    required this.practice,
  });

  /// A red/stop was called during the session (`ls7Stopped`).
  final bool wasRed;

  /// A yellow was still unresolved at end and no red was called.
  final bool yellowOpen;

  /// Practice mode — a practice session never counts toward the bond streak.
  final bool practice;

  @override
  List<Object?> get props => <Object?>[wasRed, yellowOpen, practice];
}

/// Sentinel so `copyWith` can distinguish "not passed" from "set to null".
const Object _unset = Object();

/// Live-session state (spec 07 §1.1 session/consent-pulse/safety-timer fields
/// and §1.2 live-scoring fields).
class SessionState extends Equatable {
  const SessionState({
    required this.active,
    required this.sessionKind,
    required this.practice,
    required this.gradeIndex,
    required this.cautionActive,
    required this.cautionBy,
    required this.stopped,
    required this.stopBy,
    required this.blockedBy,
    required this.blockedCount,
    required this.flash,
    required this.flashCount,
    required this.speaker,
    required this.silent,
    required this.connState,
    required this.battState,
    required this.cpStage,
    required this.stEnabled,
    required this.stDurationMin,
    required this.stPhase,
    required this.stEndAt,
    required this.stGraceAt,
    required this.now,
  });

  /// Prototype-initial state (spec 07 §1.1/§1.2 defaults).
  factory SessionState.initial(final DateTime now) => SessionState(
    active: false,
    sessionKind: '',
    practice: false,
    gradeIndex: 2,
    cautionActive: false,
    cautionBy: null,
    stopped: false,
    stopBy: null,
    blockedBy: null,
    blockedCount: 0,
    flash: null,
    flashCount: 0,
    speaker: Speaker.you,
    silent: false,
    connState: ConnState.ok,
    battState: BattState.ok,
    cpStage: 0,
    stEnabled: false,
    stDurationMin: 120,
    stPhase: null,
    stEndAt: null,
    stGraceAt: null,
    now: now,
  );

  /// Grade letters indexed by [gradeIndex] (spec 07 §4.9).
  static const List<String> grades = <String>['B', 'A−', 'A', 'A+', 'A++'];

  /// Live listening session active (`session`).
  final bool active;

  /// How the session started — one of the `SessionCopy.kind*` strings.
  final String sessionKind;

  /// Practice mode toggle.
  final bool practice;

  /// Grade index 0–4 into [grades] (`ls7`, default 2).
  final int gradeIndex;

  /// An unresolved yellow is active (`ls7Caution`).
  final bool cautionActive;

  /// Who called the active yellow (`ls7By`).
  final Speaker? cautionBy;

  /// A red/stop was called — session halted screen (`ls7Stopped`).
  final bool stopped;

  /// Who called the red (`ls7StopBy`; display fallback is partner).
  final Speaker? stopBy;

  /// Who just tried (and failed) to lift someone else's yellow (`ls7Blocked`).
  final Speaker? blockedBy;

  /// Blocked-attempt counter — keys re-animation (`ls7BlockedN`).
  final int blockedCount;

  /// Full-screen flash color key (`flash`).
  final SyFlash? flash;

  /// Flash counter — keys re-animation; every event increments (`flashN`).
  final int flashCount;

  /// Demo speaker selector (`spk`).
  final Speaker speaker;

  /// Silent/non-verbal steering mode on (`silent`).
  final bool silent;

  /// Link state (`connState`).
  final ConnState connState;

  /// Battery state (`battState`).
  final BattState battState;

  /// Consent-pulse in-session stage: 0 calm, 1 nudge pending (`cpStage`).
  /// Reset to 0 when a green ("Yes, yes") is heard.
  final int cpStage;

  /// Safety timer armed for the next session (`stEnabled`).
  final bool stEnabled;

  /// Safety-timer duration in minutes: 60 / 120 / 180 (`stDurMin`).
  final int stDurationMin;

  /// Safety-timer phase; `null` when not armed (`stPhase`).
  final SafetyTimerPhase? stPhase;

  /// When the run phase ends (`stEndAt`).
  final DateTime? stEndAt;

  /// When the 2-minute grace window ends (`stGraceAt`).
  final DateTime? stGraceAt;

  /// Tick clock for countdown displays (`nowMs`).
  final DateTime now;

  /// The listening screen is live (not the red-stop screen) — `ls7Live`.
  bool get live => !stopped;

  /// Current grade letter (`ls7Grade`).
  String get gradeLabel => grades[gradeIndex];

  /// Red-stop attribution with the prototype's display fallback (`stopBy || 'partner'`).
  Speaker get stopByDisplay => stopBy ?? Speaker.partner;

  SessionState copyWith({
    final bool? active,
    final String? sessionKind,
    final bool? practice,
    final int? gradeIndex,
    final bool? cautionActive,
    final Object? cautionBy = _unset,
    final bool? stopped,
    final Object? stopBy = _unset,
    final Object? blockedBy = _unset,
    final int? blockedCount,
    final Object? flash = _unset,
    final int? flashCount,
    final Speaker? speaker,
    final bool? silent,
    final ConnState? connState,
    final BattState? battState,
    final int? cpStage,
    final bool? stEnabled,
    final int? stDurationMin,
    final Object? stPhase = _unset,
    final Object? stEndAt = _unset,
    final Object? stGraceAt = _unset,
    final DateTime? now,
  }) => SessionState(
    active: active ?? this.active,
    sessionKind: sessionKind ?? this.sessionKind,
    practice: practice ?? this.practice,
    gradeIndex: gradeIndex ?? this.gradeIndex,
    cautionActive: cautionActive ?? this.cautionActive,
    cautionBy: identical(cautionBy, _unset)
        ? this.cautionBy
        : cautionBy as Speaker?,
    stopped: stopped ?? this.stopped,
    stopBy: identical(stopBy, _unset) ? this.stopBy : stopBy as Speaker?,
    blockedBy: identical(blockedBy, _unset)
        ? this.blockedBy
        : blockedBy as Speaker?,
    blockedCount: blockedCount ?? this.blockedCount,
    flash: identical(flash, _unset) ? this.flash : flash as SyFlash?,
    flashCount: flashCount ?? this.flashCount,
    speaker: speaker ?? this.speaker,
    silent: silent ?? this.silent,
    connState: connState ?? this.connState,
    battState: battState ?? this.battState,
    cpStage: cpStage ?? this.cpStage,
    stEnabled: stEnabled ?? this.stEnabled,
    stDurationMin: stDurationMin ?? this.stDurationMin,
    stPhase: identical(stPhase, _unset)
        ? this.stPhase
        : stPhase as SafetyTimerPhase?,
    stEndAt: identical(stEndAt, _unset) ? this.stEndAt : stEndAt as DateTime?,
    stGraceAt: identical(stGraceAt, _unset)
        ? this.stGraceAt
        : stGraceAt as DateTime?,
    now: now ?? this.now,
  );

  @override
  List<Object?> get props => <Object?>[
    active,
    sessionKind,
    practice,
    gradeIndex,
    cautionActive,
    cautionBy,
    stopped,
    stopBy,
    blockedBy,
    blockedCount,
    flash,
    flashCount,
    speaker,
    silent,
    connState,
    battState,
    cpStage,
    stEnabled,
    stDurationMin,
    stPhase,
    stEndAt,
    stGraceAt,
    now,
  ];
}
