// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/domain/common.dart';

/// Full-screen flash overlay color (spec 07 §4.9).
enum SyFlash { green, yellow, red }

/// Couple-link connectivity state (spec 07 §4.10; demo cycler in prototype).
enum ConnectivityState { ok, reconnecting, offline }

/// Battery resilience state (spec 07 §4.10; demo cycler in prototype).
enum BatteryState { ok, low, critical }

/// Pre-session safety-timer phase (spec 07 §1.1, §2.1–2.3, §4.22).
/// `null` phase (kept as a nullable field on [SessionState]) means "not armed".
enum SafetyTimerPhase { run, grace, alerted, safe }

/// What ending a session means for the Bedroom Bond (spec 07 §4.2).
///
/// This is the coordination contract between `SessionCubit` and `BondCubit`:
/// the session cubit computes it *before* resetting, the UI hands it to
/// `BondCubit.applySessionEnd`.
class SessionEndOutcome extends Equatable {
  const SessionEndOutcome({
    required this.wasRed,
    required this.yellowOpen,
    required this.practice,
    this.pauseHonored = false,
    this.gradeIndex = 2,
  });

  /// A red/stop was called during the session.
  final bool wasRed;

  /// A yellow was still unresolved at end and no red was called.
  final bool yellowOpen;

  /// At least one yellow was raised AND lifted with the caller's green
  /// during this session — a pause that was honored (bond verification).
  final bool pauseHonored;

  /// Practice mode — a practice session never counts toward the bond streak.
  final bool practice;

  /// The live grade index (0–4 into [SessionState.grades]) at the moment the
  /// session ended, before the reset — feeds the journal's real score trend.
  final int gradeIndex;

  /// The grade letter for [gradeIndex] (e.g. `'A−'`).
  String get gradeLabel => SessionState.grades[gradeIndex];

  @override
  List<Object?> get props => <Object?>[
    wasRed,
    yellowOpen,
    practice,
    pauseHonored,
    gradeIndex,
  ];
}

/// Sentinel so `copyWith` can distinguish "not passed" from "set to null".
const Object _unset = Object();

/// Live-session state (spec 07 §1.1 session/consent-pulse/safety-timer fields
/// and §1.2 live-scoring fields).
class SessionState extends Equatable {
  const SessionState({
    required this.active,
    required this.sessionKind,
    required this.yellowWord,
    required this.redWord,
    required this.practice,
    required this.gradeIndex,
    required this.cautionActive,
    required this.pauseHonored,
    required this.cautionBy,
    required this.stopped,
    required this.stopBy,
    required this.blockedBy,
    required this.blockedCount,
    required this.flash,
    required this.flashCount,
    required this.speaker,
    required this.silent,
    required this.connectivityState,
    required this.batteryState,
    required this.consentPulseStage,
    required this.safetyTimerEnabled,
    required this.safetyTimerDurationMinutes,
    required this.safetyTimerPhase,
    required this.safetyTimerEndAt,
    required this.safetyTimerGraceAt,
    required this.now,
  });

  /// Prototype-initial state (spec 07 §1.1/§1.2 defaults).
  factory SessionState.initial(final DateTime now) => SessionState(
    active: false,
    sessionKind: '',
    yellowWord: kDefaultYellowSafeword,
    redWord: kDefaultRedSafeword,
    practice: false,
    gradeIndex: 2,
    cautionActive: false,
    pauseHonored: false,
    cautionBy: null,
    stopped: false,
    stopBy: null,
    blockedBy: null,
    blockedCount: 0,
    flash: null,
    flashCount: 0,
    speaker: Speaker.you,
    silent: false,
    connectivityState: ConnectivityState.ok,
    batteryState: BatteryState.ok,
    consentPulseStage: 0,
    safetyTimerEnabled: false,
    safetyTimerDurationMinutes: 120,
    safetyTimerPhase: null,
    safetyTimerEndAt: null,
    safetyTimerGraceAt: null,
    now: now,
  );

  /// Grade letters indexed by [gradeIndex] (spec 07 §4.9).
  static const List<String> grades = <String>['B', 'A−', 'A', 'A+', 'A++'];

  /// Live listening session active.
  final bool active;

  /// How the session started — one of the `SessionCopy.kind*` strings.
  final String sessionKind;

  /// The couple's CONFIRMED safeword phrases, loaded at session start so
  /// the listening screen can remind the user of them IN FULL (e.g.
  /// 'Red light', not 'Red'). Default to the prototype words until the
  /// speak-check confirms custom ones.
  final String yellowWord;
  final String redWord;

  /// Practice mode toggle.
  final bool practice;

  /// Grade index 0–4 into [grades] (default 2).
  final int gradeIndex;

  /// An unresolved yellow is active.
  final bool cautionActive;

  /// A yellow was raised and then lifted this session (transient; feeds
  /// [SessionEndOutcome.pauseHonored] — the bond's honored-a-pause
  /// verification evidence).
  final bool pauseHonored;

  /// Who called the active yellow.
  final Speaker? cautionBy;

  /// A red/stop was called — session halted screen.
  final bool stopped;

  /// Who called the red (display fallback is partner).
  final Speaker? stopBy;

  /// Who just tried (and failed) to lift someone else's yellow.
  final Speaker? blockedBy;

  /// Blocked-attempt counter — keys re-animation.
  final int blockedCount;

  /// Full-screen flash color key.
  final SyFlash? flash;

  /// Flash counter — keys re-animation; every event increments.
  final int flashCount;

  /// Demo speaker selector.
  final Speaker speaker;

  /// Silent/non-verbal steering mode on.
  final bool silent;

  /// Couple-link connectivity state.
  final ConnectivityState connectivityState;

  /// Battery state.
  final BatteryState batteryState;

  /// Consent-pulse in-session stage: 0 calm, 1 nudge pending.
  /// Reset to 0 when a green ("Yes, yes") is heard.
  final int consentPulseStage;

  /// Safety timer armed for the next session.
  final bool safetyTimerEnabled;

  /// Safety-timer duration in minutes: 60 / 120 / 180.
  final int safetyTimerDurationMinutes;

  /// Safety-timer phase; `null` when not armed.
  final SafetyTimerPhase? safetyTimerPhase;

  /// When the run phase ends.
  final DateTime? safetyTimerEndAt;

  /// When the 2-minute grace window ends.
  final DateTime? safetyTimerGraceAt;

  /// Tick clock for countdown displays.
  final DateTime now;

  /// The listening screen is live (not the red-stop screen).
  bool get live => !stopped;

  /// Current grade letter.
  String get gradeLabel => grades[gradeIndex];

  /// Red-stop attribution with the prototype's display fallback to partner.
  Speaker get stopByDisplay => stopBy ?? Speaker.partner;

  SessionState copyWith({
    final String? yellowWord,
    final String? redWord,
    final bool? pauseHonored,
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
    final ConnectivityState? connectivityState,
    final BatteryState? batteryState,
    final int? consentPulseStage,
    final bool? safetyTimerEnabled,
    final int? safetyTimerDurationMinutes,
    final Object? safetyTimerPhase = _unset,
    final Object? safetyTimerEndAt = _unset,
    final Object? safetyTimerGraceAt = _unset,
    final DateTime? now,
  }) => SessionState(
    active: active ?? this.active,
    sessionKind: sessionKind ?? this.sessionKind,
    yellowWord: yellowWord ?? this.yellowWord,
    redWord: redWord ?? this.redWord,
    practice: practice ?? this.practice,
    gradeIndex: gradeIndex ?? this.gradeIndex,
    cautionActive: cautionActive ?? this.cautionActive,
    pauseHonored: pauseHonored ?? this.pauseHonored,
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
    connectivityState: connectivityState ?? this.connectivityState,
    batteryState: batteryState ?? this.batteryState,
    consentPulseStage: consentPulseStage ?? this.consentPulseStage,
    safetyTimerEnabled: safetyTimerEnabled ?? this.safetyTimerEnabled,
    safetyTimerDurationMinutes:
        safetyTimerDurationMinutes ?? this.safetyTimerDurationMinutes,
    safetyTimerPhase: identical(safetyTimerPhase, _unset)
        ? this.safetyTimerPhase
        : safetyTimerPhase as SafetyTimerPhase?,
    safetyTimerEndAt: identical(safetyTimerEndAt, _unset)
        ? this.safetyTimerEndAt
        : safetyTimerEndAt as DateTime?,
    safetyTimerGraceAt: identical(safetyTimerGraceAt, _unset)
        ? this.safetyTimerGraceAt
        : safetyTimerGraceAt as DateTime?,
    now: now ?? this.now,
  );

  @override
  List<Object?> get props => <Object?>[
    active,
    sessionKind,
    yellowWord,
    redWord,
    practice,
    gradeIndex,
    cautionActive,
    pauseHonored,
    cautionBy,
    stopped,
    stopBy,
    blockedBy,
    blockedCount,
    flash,
    flashCount,
    speaker,
    silent,
    connectivityState,
    batteryState,
    consentPulseStage,
    safetyTimerEnabled,
    safetyTimerDurationMinutes,
    safetyTimerPhase,
    safetyTimerEndAt,
    safetyTimerGraceAt,
    now,
  ];
}
