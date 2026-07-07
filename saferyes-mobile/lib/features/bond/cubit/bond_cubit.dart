// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/bond/cubit/bond_state.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

export 'package:saferyes/features/bond/cubit/bond_state.dart';

/// Bedroom Bond: green streak, certification, drill verification and
/// severance (spec 07 §4.11, plus the bond counting rule of §4.2).
///
/// Session → bond coordination is one-directional and explicit: the UI ends a
/// session via `SessionCubit.endSession()` and feeds the returned
/// [SessionEndOutcome] into [applySessionEnd] (or calls [applySosFromStop]
/// for the red-stop SOS path). BondCubit never reads SessionCubit directly.
///
/// When a [SettingsStore] is supplied, the durable bond progress
/// ([BondState.greens], [BondState.certified], [BondState.drill],
/// [BondState.journaled]) is hydrated on construction and persisted whenever a
/// mutator changes it. Transient/derived fields ([BondState.severed],
/// [BondState.severCause]) are never stored. With no store the cubit runs
/// purely in-memory.
class BondCubit extends Cubit<BondState> {
  BondCubit({final int initialGreens = 4, final SettingsStore? store})
    : _store = store,
      super(BondState.initial(greens: initialGreens)) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  static const String _keyGreens = 'bond.greens';
  static const String _keyCertified = 'bond.certified';
  static const String _keyDrill = 'bond.drill';
  static const String _keyJournaled = 'bond.journaled';
  static const String _keyPauseHonored = 'bond.pauseHonored';
  static const String _keyHadRed = 'bond.hadRed';
  static const String _keyCameBack = 'bond.cameBack';

  /// Real verification evidence exists only with durable stores; the demo
  /// (no store) keeps the prototype's pre-done verifications so the flow
  /// stays walkable in widget tests and previews.
  bool get _demo => _store == null;

  Future<void> _hydrate(final SettingsStore store) async {
    // Fresh installs start at ZERO greens on device — the 4-green demo seed
    // is a prototype affordance and must never show a couple a fabricated
    // streak.
    final int greens = await store.getInt(_keyGreens);
    final bool certified = await store.getBool(
      _keyCertified,
      fallback: state.certified,
    );
    final bool drill = await store.getBool(_keyDrill, fallback: state.drill);
    final bool journaled = await store.getBool(
      _keyJournaled,
      fallback: state.journaled,
    );
    final bool pauseHonored = await store.getBool(_keyPauseHonored);
    final bool hadRed = await store.getBool(_keyHadRed);
    final bool cameBack = await store.getBool(_keyCameBack);
    // Words are "learned" once the couple's safewords passed the live
    // speak-check and were confirmed (SafewordWordsStore writes this key).
    final bool wordsLearned = await store.getString('safewords.yellow') != null;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        greens: greens.clamp(0, BondState.greensCap),
        certified: certified,
        drill: drill,
        journaled: journaled,
        pauseHonored: pauseHonored,
        hadRed: hadRed,
        cameBack: cameBack,
        wordsLearned: wordsLearned,
      ),
    );
  }

  /// Persist the durable bond progress from the current [state]. Called after
  /// each emit in a mutator that changes a stored field; no-op without a store.
  void _persist() {
    final SettingsStore? store = _store;
    if (store == null) {
      return;
    }
    store
      ..setInt(_keyGreens, state.greens)
      ..setBool(_keyCertified, value: state.certified)
      ..setBool(_keyDrill, value: state.drill)
      ..setBool(_keyJournaled, value: state.journaled)
      ..setBool(_keyPauseHonored, value: state.pauseHonored)
      ..setBool(_keyHadRed, value: state.hadRed)
      ..setBool(_keyCameBack, value: state.cameBack);
  }

  Future<void> _refreshWordsLearned() async {
    final SettingsStore? store = _store;
    if (store == null || state.wordsLearned) {
      return;
    }
    final bool learned = await store.getString('safewords.yellow') != null;
    if (!isClosed && learned) {
      emit(state.copyWith(wordsLearned: true));
    }
  }

  /// THE BOND COUNTING RULE (spec 07 §4.2 `end3`):
  /// - practice sessions never count (no-op);
  /// - a red resets the streak and severs a certified bond (cause `red`);
  /// - an unresolved yellow resets the streak;
  /// - a clean green end grows the streak, capped at 9.
  void applySessionEnd(final SessionEndOutcome outcome) {
    if (outcome.practice) {
      return;
    }
    // Verification evidence, gathered from REAL sessions: a lifted yellow
    // proves an honored pause; any real session AFTER a red proves the
    // couple came back on their terms. Folded into the counting-rule emit.
    BondState next = state.copyWith(
      pauseHonored: state.pauseHonored || outcome.pauseHonored,
      cameBack: state.cameBack || state.hadRed,
      hadRed: state.hadRed || outcome.wasRed,
    );
    if (outcome.wasRed) {
      next = next.copyWith(greens: 0);
      if (state.certified) {
        next = next.copyWith(
          certified: false,
          journaled: false,
          severed: true,
          severCause: BondSeverCause.red,
        );
      }
    } else if (outcome.yellowOpen) {
      next = next.copyWith(greens: 0);
    } else {
      next = next.copyWith(
        greens: math.min(BondState.greensCap, state.greens + 1),
      );
    }
    emit(next);
    _persist();
    // The speak-check may have confirmed the words since hydration.
    unawaited(_refreshWordsLearned());
  }

  /// `sosFromStop` bond effects (spec 07 §4.2): the streak resets and a
  /// certified bond severs WITHOUT a specific cause, so the generic severed
  /// message shows. Note the prototype does not clear `bondJournaled` here.
  void applySosFromStop() {
    BondState next = state.copyWith(greens: 0);
    if (state.certified) {
      next = next.copyWith(
        certified: false,
        severed: true,
        severCause: BondSeverCause.none,
      );
    }
    emit(next);
    _persist();
  }

  /// `certifyBond` — guarded on `allMet` (computed by [computeRequirements]
  /// and supplied by the caller). Certifying clears any severed banner.
  void certify({required final bool allMet}) {
    if (!allMet) {
      return;
    }
    emit(state.copyWith(certified: true, severed: false));
    _persist();
  }

  /// `saveBondJournal`.
  void saveToJournal() {
    emit(state.copyWith(journaled: true));
    _persist();
  }

  /// `severBond` — revocation resets the streak AND the drill; re-earning
  /// starts from scratch (spec 07 §4.11).
  void sever() {
    emit(
      state.copyWith(
        certified: false,
        journaled: false,
        greens: 0,
        drill: false,
        severed: true,
        severCause: BondSeverCause.revoke,
      ),
    );
    _persist();
  }

  /// Partner-unlink bond effects (spec 07 §4.20): unlinking severs the bond
  /// silently — everything resets but NO severed banner is shown.
  void applyUnlink() {
    emit(
      state.copyWith(
        certified: false,
        journaled: false,
        greens: 0,
        drill: false,
        severed: false,
        severCause: BondSeverCause.none,
      ),
    );
    _persist();
  }

  /// `w8Next` end-of-drill sets `bondDrill: true` (spec 07 §4.15) — bond
  /// verification #4. The training feature calls this via the UI.
  void markDrillComplete() {
    emit(state.copyWith(drill: true));
    _persist();
  }

  /// `openBond` clears the severed banner (spec 07 §4.11).
  void acknowledgeSevered() => emit(state.copyWith(severed: false));

  /// Mirrors the partner's synced consecutive-green count onto this phone.
  ///
  /// For couple sync over the pairing channel: the partner's [greens] is
  /// applied verbatim (clamped to the [BondState.greensCap]) with no other
  /// side effects.
  void applyRemoteGreens(final int greens) {
    emit(state.copyWith(greens: greens.clamp(0, BondState.greensCap)));
    _persist();
  }

  /// The three requirement groups (spec 07 §4.11), computed from bond state
  /// plus the cross-feature [BondInputs] the UI supplies.
  BondRequirements computeRequirements(final BondInputs inputs) {
    final bool topicsMet = inputs.birthControlAutoOrDone && inputs.stiDone;
    final bool greensMet = state.greens >= 5;
    final List<bool> verifications = <bool>[
      // Real evidence on device; the demo (no store) keeps the prototype's
      // pre-done trio so the flow stays walkable.
      _demo || state.wordsLearned, // You learned the words (speak-check).
      _demo || state.pauseHonored, // You honored a pause (lifted yellow).
      _demo || state.cameBack, // You came back on your terms (post-red).
      state.drill, // You rehearsed the exit.
      state.greens >= 1, // You found your rhythm.
    ];
    final bool verificationsMet = verifications.every((final bool v) => v);
    final bool allMet = topicsMet && greensMet && verificationsMet;
    final int groupsMet =
        (topicsMet ? 1 : 0) + (greensMet ? 1 : 0) + (verificationsMet ? 1 : 0);
    return BondRequirements(
      topicsMet: topicsMet,
      greensMet: greensMet,
      verificationsMet: verificationsMet,
      allMet: allMet,
      topicsCount: '${inputs.doneCount} of 6',
      greensCount: '${math.min(state.greens, 5)} of 5',
      verificationsCount:
          '${verifications.where((final bool v) => v).length} of 5',
      groupsCount: '$groupsMet of 3 met',
      verifications: verifications,
    );
  }
}
