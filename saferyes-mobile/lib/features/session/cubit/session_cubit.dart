// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/session/session_foreground_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/session/cubit/session_copy.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

export 'package:saferyes/features/session/cubit/session_state.dart';

/// Live session: start-sheet lifecycle, live grade + safeword events, silent
/// steering, connectivity/battery resilience, in-session consent-pulse stage,
/// and the pre-session safety timer (spec 07 §2, §4.2, §4.9, §4.10, §4.22).
class SessionCubit extends Cubit<SessionState> {
  /// [tickerEnabled] lets tests drive [tick] manually instead of relying on
  /// the periodic 1 s [Timer].
  ///
  /// When a [SettingsStore] is supplied, the durable user settings — practice
  /// mode, and whether/how long the pre-session safety timer runs — are
  /// hydrated on construction and persisted on change. In-session/transient
  /// state (active, flash, grade, speaker, timers-in-progress, etc.) is never
  /// stored. With no store the cubit runs purely in-memory.
  SessionCubit({
    required final Clock clock,
    final bool tickerEnabled = true,
    final ListeningService? listening,
    final SessionForegroundService? foreground,
    final SettingsStore? store,
  }) : _clock = clock,
       _listening = listening,
       _foreground = foreground,
       _store = store,
       super(SessionState.initial(clock.now())) {
    if (tickerEnabled) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (final _) => tick());
    }
    if (store != null) {
      _hydrate(store);
    }
  }

  /// The 2-minute grace window between run expiry and alerting (spec 07 §2.1).
  static const Duration graceWindow = Duration(minutes: 2);

  /// `stExtend` adds 30 minutes (spec 07 §4.22).
  static const Duration extension = Duration(minutes: 30);

  /// Allowed safety-timer durations (spec 07 §1.1).
  static const List<int> allowedDurationsMinutes = <int>[60, 120, 180];

  final Clock _clock;
  final ListeningService? _listening;
  final SessionForegroundService? _foreground;
  final SettingsStore? _store;
  Timer? _ticker;

  // Consent-pulse (spec 07 §4.9) schedule, loaded from the user's settings at
  // session start and driven off the same 1 s [tick]. `_pulseAnchor` is the
  // last moment a green ("Yes, yes") was heard (session start until then); a
  // nudge fires once `_pulseIntervalMin` elapses with no green.
  bool _pulseOn = true;
  int _pulseIntervalMin = 5;
  DateTime? _pulseAnchor;

  static const String _keyPractice = 'session.practice';
  static const String _keySafetyTimerEnabled = 'session.safetyTimerEnabled';
  static const String _keySafetyTimerDurationMinutes =
      'session.safetyTimerDurationMinutes';

  /// Loads the durable settings from [store] and folds them into the initial
  /// state (transient/in-session fields are untouched).
  Future<void> _hydrate(final SettingsStore store) async {
    final bool practice = await store.getBool(
      _keyPractice,
      fallback: state.practice,
    );
    final bool safetyTimerEnabled = await store.getBool(
      _keySafetyTimerEnabled,
      fallback: state.safetyTimerEnabled,
    );
    final int safetyTimerDurationMinutes = await store.getInt(
      _keySafetyTimerDurationMinutes,
      fallback: state.safetyTimerDurationMinutes,
    );
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        practice: practice,
        safetyTimerEnabled: safetyTimerEnabled,
        safetyTimerDurationMinutes: safetyTimerDurationMinutes,
      ),
    );
  }

  StreamSubscription<SafewordDetection>? _detectionSub;

  /// Broadcasts locally-originated safewords (spoken on THIS phone) so the
  /// couple-sync handler can relay them to the partner. Remote-applied
  /// safewords are deliberately not re-broadcast (see [applyRemoteSafeword]),
  /// which prevents echo loops.
  final StreamController<SafewordKind> _safewordEvents =
      StreamController<SafewordKind>.broadcast();

  /// Local safeword events for couple sync — one per safeword spoken on this
  /// phone.
  Stream<SafewordKind> get safewordEvents => _safewordEvents.stream;

  @override
  Future<void> close() {
    _ticker?.cancel();
    _detectionSub?.cancel();
    _listening?.stop();
    _safewordEvents.close();
    return super.close();
  }

  /// Inbound couple-sync path: applies a safeword the partner spoke on their
  /// phone, attributed to [Speaker.partner] so it is not re-broadcast.
  void applyRemoteSafeword(final SafewordKind kind) {
    switch (kind) {
      case SafewordKind.green:
        speakGo(Speaker.partner);
      case SafewordKind.yellow:
        speakYellow(Speaker.partner);
      case SafewordKind.red:
        speakRed(Speaker.partner);
    }
  }

  /// Maps an on-device detection to the matching safeword event. An
  /// unattributed detection defaults to [Speaker.you] (a red is always honored;
  /// see [ListeningService]).
  void _onDetection(final SafewordDetection detection) {
    final Speaker by = detection.speaker ?? Speaker.you;
    switch (detection.kind) {
      case SafewordKind.green:
        speakGo(by);
      case SafewordKind.yellow:
        speakYellow(by);
      case SafewordKind.red:
        speakRed(by);
    }
    // Bring a yellow/red to the front when the app is backgrounded (a no-op in
    // the foreground — see SessionForegroundService).
    if (detection.kind != SafewordKind.green) {
      _foreground?.alert(detection.kind);
    }
  }

  /// Starts on-device listening for the session (no-op without a service).
  ///
  /// The matcher is configured with the couple's CONFIRMED safewords — the
  /// ones that passed the live speak-check — re-read from the store at every
  /// session start so a change-words flow completed mid-app takes effect on
  /// the very next session.
  Future<void> _startListening() async {
    final ListeningService? listening = _listening;
    if (listening == null) {
      return;
    }
    final SettingsStore? store = _store;
    final ({String yellow, String red}) words = store == null
        ? (yellow: kDefaultYellowSafeword, red: kDefaultRedSafeword)
        : await SafewordWordsStore(store).load();
    await listening.configure(yellowWord: words.yellow, redWord: words.red);
    await _detectionSub?.cancel();
    _detectionSub = listening.start().listen(_onDetection);
  }

  void _stopListening() {
    _detectionSub?.cancel();
    _detectionSub = null;
    _listening?.stop();
    // Release the mic first (above), then tear down the foreground service /
    // wakelock / audio session.
    _foreground?.stop();
  }

  // ── Session lifecycle (spec 07 §4.2, §4.8) ────────────────────────────────

  /// `startQuick`.
  void startQuick() => _start(SessionCopy.kindQuick);

  /// `stdBegin3` — start after the standard check-in flow.
  void startStandard() => _start(SessionCopy.kindStandard);

  /// `fulBegin3` — start after the full check-in flow.
  void startFull() => _start(SessionCopy.kindFull);

  /// `prep3FreshSign` — start from a prepped consent, re-signed just now.
  void startPrepped() => _start(SessionCopy.kindPrepped);

  /// `togglePractice`.
  void togglePractice() {
    emit(state.copyWith(practice: !state.practice));
    _store?.setBool(_keyPractice, value: state.practice);
  }

  /// `end3` — ends the session, returning the bond-counting outcome computed
  /// from the pre-reset state (THE BOND COUNTING RULE, spec 07 §4.2). The UI
  /// forwards the outcome to `BondCubit.applySessionEnd`.
  SessionEndOutcome endSession() {
    final SessionEndOutcome outcome = _computeOutcome();
    _stopListening();
    emit(_endReset());
    return outcome;
  }

  /// `sosFromStop` — from the red-stop screen straight into SOS. Applies the
  /// same session reset as [endSession] and returns the same pre-reset
  /// outcome (so the journal can record the stopped session); the UI opens
  /// the SOS flow and calls `BondCubit.applySosFromStop` (spec 07 §4.2).
  SessionEndOutcome sosFromStop() {
    final SessionEndOutcome outcome = _computeOutcome();
    _stopListening();
    emit(_endReset());
    return outcome;
  }

  /// The bond-counting/journal outcome from the current pre-reset state.
  SessionEndOutcome _computeOutcome() => SessionEndOutcome(
    wasRed: state.stopped,
    yellowOpen: state.cautionActive && !state.stopped,
    practice: state.practice,
    pauseHonored: state.pauseHonored,
    gradeIndex: state.gradeIndex,
  );

  void _start(final String kind) {
    emit(_armSafetyTimer(state.copyWith(active: true, sessionKind: kind)));
    // Load the couple's CONFIRMED safewords into state so the listening
    // screen can remind the user of them IN FULL (e.g. "Red light"), even
    // on the demo path with no listening service.
    unawaited(_loadWords());
    // Start the consent-pulse clock from the session's start (spec 07 §4.9).
    _pulseAnchor = _clock.now();
    unawaited(_loadPulseSettings());
    // Bring up the foreground service / audio session BEFORE the mic so
    // background capture is authorised from the first frame.
    _foreground?.start();
    _startListening();
  }

  /// Reads the confirmed safewords (or the prototype defaults) and folds them
  /// into state. Re-read at every start so a change-words flow completed
  /// mid-app is reflected on the very next session.
  Future<void> _loadWords() async {
    final SettingsStore? store = _store;
    final ({String yellow, String red}) words = store == null
        ? (yellow: kDefaultYellowSafeword, red: kDefaultRedSafeword)
        : await SafewordWordsStore(store).load();
    if (!isClosed) {
      emit(state.copyWith(yellowWord: words.yellow, redWord: words.red));
    }
  }

  /// Loads the user's consent-pulse settings (on/off + interval) so the
  /// in-session nudge schedule matches what they configured. Defaults to the
  /// prototype's on / 5 min with no store (demo / tests).
  Future<void> _loadPulseSettings() async {
    final SettingsStore? store = _store;
    if (store == null) {
      return;
    }
    _pulseOn = await store.getBool(ConsentPulseCubit.keyOn, fallback: true);
    _pulseIntervalMin = await store.getInt(
      ConsentPulseCubit.keyInterval,
      fallback: _pulseIntervalMin,
    );
  }

  /// `_armAt` (spec 07 §2.3) — arm the safety timer when starting a session
  /// with `safetyTimerEnabled`.
  SessionState _armSafetyTimer(final SessionState sessionState) {
    if (!sessionState.safetyTimerEnabled) {
      return sessionState;
    }
    final DateTime now = _clock.now();
    return sessionState.copyWith(
      safetyTimerPhase: SafetyTimerPhase.run,
      safetyTimerEndAt: now.add(
        Duration(minutes: sessionState.safetyTimerDurationMinutes),
      ),
      safetyTimerGraceAt: null,
      now: now,
    );
  }

  /// The `end3` base patch (spec 07 §4.2) — note it deliberately does NOT
  /// touch `practice`, `sessionKind`, `silent`, `flash`, counters or the
  /// consent-pulse stage, mirroring the prototype.
  SessionState _endReset() => state.copyWith(
    active: false,
    gradeIndex: 2,
    cautionActive: false,
    stopped: false,
    cautionBy: null,
    stopBy: null,
    blockedBy: null,
    speaker: Speaker.you,
    safetyTimerPhase: null,
    safetyTimerEndAt: null,
    safetyTimerGraceAt: null,
  );

  // ── Live grade & safeword events (spec 07 §4.9) ───────────────────────────

  /// `setSpkYou` / `setSpkPartner` — demo speaker selector.
  void setSpeaker(final Speaker speaker) =>
      emit(state.copyWith(speaker: speaker));

  /// `ev7Go` — "Yes, yes" heard from [by]. Only the person who called the
  /// yellow can lift it: anyone else is blocked (flash still fires, caution
  /// stays). A successful green lifts the caution, raises the grade one step
  /// (capped at 4) and resets the consent-pulse stage.
  void speakGo(final Speaker by) {
    if (by == Speaker.you) {
      _safewordEvents.add(SafewordKind.green);
    }
    final Speaker? owner = state.cautionBy;
    if (state.cautionActive && owner != null && owner != by) {
      emit(
        state.copyWith(
          flash: SyFlash.green,
          flashCount: state.flashCount + 1,
          blockedBy: by,
          blockedCount: state.blockedCount + 1,
        ),
      );
      return;
    }
    // A real (non-blocked) green restarts the consent-pulse clock and clears
    // any pending nudge (spec 07 §4.9).
    _pulseAnchor = _clock.now();
    emit(
      state.copyWith(
        gradeIndex: math.min(4, state.gradeIndex + 1),
        cautionActive: false,
        cautionBy: null,
        blockedBy: null,
        // The caller's green just lifted an active yellow: a pause was
        // honored (bond verification evidence).
        pauseHonored: state.pauseHonored || state.cautionActive,
        consentPulseStage: 0,
        flash: SyFlash.green,
        flashCount: state.flashCount + 1,
      ),
    );
  }

  /// `ev7Yellow` — a yellow costs 2 grade steps and opens a caution owned by
  /// [by].
  void speakYellow(final Speaker by) {
    if (by == Speaker.you) {
      _safewordEvents.add(SafewordKind.yellow);
    }
    emit(
      state.copyWith(
        gradeIndex: math.max(0, state.gradeIndex - 2),
        cautionActive: true,
        cautionBy: by,
        blockedBy: null,
        flash: SyFlash.yellow,
        flashCount: state.flashCount + 1,
      ),
    );
  }

  /// `ev7Red` — red stops the session (grade untouched; screen switches).
  void speakRed(final Speaker by) {
    if (by == Speaker.you) {
      _safewordEvents.add(SafewordKind.red);
    }
    emit(
      state.copyWith(
        stopped: true,
        stopBy: by,
        flash: SyFlash.red,
        flashCount: state.flashCount + 1,
      ),
    );
  }

  /// `silToggle`.
  void toggleSilent() => emit(state.copyWith(silent: !state.silent));

  /// `silYes` — silent steering, same rules with the actor fixed to you.
  void silentYes() => speakGo(Speaker.you);

  /// `silYellow`.
  void silentYellow() => speakYellow(Speaker.you);

  /// `silRed`.
  void silentRed() => speakRed(Speaker.you);

  // ── Connectivity & battery (spec 07 §4.10 demo cyclers) ──────────────────

  /// `connCycle` — ok → reconnecting → offline → ok.
  void cycleConnectivity() {
    final int nextIndex =
        (state.connectivityState.index + 1) % ConnectivityState.values.length;
    emit(
      state.copyWith(connectivityState: ConnectivityState.values[nextIndex]),
    );
  }

  /// `battCycle` — ok → low → critical → ok.
  void cycleBattery() {
    final int nextIndex =
        (state.batteryState.index + 1) % BatteryState.values.length;
    emit(state.copyWith(batteryState: BatteryState.values[nextIndex]));
  }

  // ── Consent pulse, in-session (spec 07 §4.9) ──────────────────────────────

  /// `cpNudge` — a gentle nudge is pending; a green resets it (see [speakGo]).
  void consentPulseNudge() => emit(state.copyWith(consentPulseStage: 1));

  // ── Safety timer (spec 07 §2.1–2.3, §4.22) ────────────────────────────────

  /// `stToggle` — arm/disarm the timer for the next session.
  void toggleSafetyTimer() {
    emit(state.copyWith(safetyTimerEnabled: !state.safetyTimerEnabled));
    _store?.setBool(_keySafetyTimerEnabled, value: state.safetyTimerEnabled);
  }

  /// `stPick60` / `stPick120` / `stPick180`.
  void pickDuration(final int minutes) {
    assert(
      allowedDurationsMinutes.contains(minutes),
      'Safety-timer duration must be 60, 120 or 180 minutes',
    );
    emit(state.copyWith(safetyTimerDurationMinutes: minutes));
    _store?.setInt(_keySafetyTimerDurationMinutes, minutes);
  }

  /// The 1 s safety-timer tick (spec 07 §2.1). Public so tests can drive it
  /// directly; the periodic [Timer] calls it in production.
  void tick() {
    if (!state.active) {
      return;
    }
    final DateTime now = _clock.now();
    // Consent pulse runs whether or not the safety timer is armed.
    _maybePulse(now);
    final SafetyTimerPhase? phase = state.safetyTimerPhase;
    if (phase == null ||
        phase == SafetyTimerPhase.safe ||
        phase == SafetyTimerPhase.alerted) {
      return;
    }
    final DateTime? endAt = state.safetyTimerEndAt;
    final DateTime? graceAt = state.safetyTimerGraceAt;
    if (phase == SafetyTimerPhase.run &&
        endAt != null &&
        !now.isBefore(endAt)) {
      emit(
        state.copyWith(
          now: now,
          safetyTimerPhase: SafetyTimerPhase.grace,
          safetyTimerGraceAt: now.add(graceWindow),
        ),
      );
    } else if (phase == SafetyTimerPhase.grace &&
        graceAt != null &&
        !now.isBefore(graceAt)) {
      emit(
        state.copyWith(now: now, safetyTimerPhase: SafetyTimerPhase.alerted),
      );
    } else {
      emit(state.copyWith(now: now));
    }
  }

  /// Fires the consent-pulse nudge once the configured interval has elapsed
  /// since the last green with none heard since (spec 07 §4.9). A no-op when
  /// the pulse is off, already nudging, or the interval hasn't passed. The
  /// nudge persists (stage 1) until a green resets it — see [speakGo].
  void _maybePulse(final DateTime now) {
    final DateTime? anchor = _pulseAnchor;
    if (!_pulseOn || anchor == null || state.consentPulseStage != 0) {
      return;
    }
    if (!now.isBefore(anchor.add(Duration(minutes: _pulseIntervalMin)))) {
      emit(state.copyWith(consentPulseStage: 1));
    }
  }

  /// `stImSafe` — clears the check-in (reached only via the biometric gate).
  void imSafe() =>
      emit(state.copyWith(safetyTimerPhase: SafetyTimerPhase.safe));

  /// `stExtend` — +30 minutes. From grace the run restarts from now; from run
  /// the existing end time is pushed out (spec 07 §4.22).
  void extend30() {
    final DateTime? base = state.safetyTimerPhase == SafetyTimerPhase.grace
        ? _clock.now()
        : state.safetyTimerEndAt;
    if (base == null) {
      return;
    }
    emit(
      state.copyWith(
        safetyTimerPhase: SafetyTimerPhase.run,
        safetyTimerEndAt: base.add(extension),
        safetyTimerGraceAt: null,
      ),
    );
  }

  /// `stDismiss`.
  void dismiss() => emit(state.copyWith(safetyTimerPhase: null));
}
