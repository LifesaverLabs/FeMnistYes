// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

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

  Future<void> _hydrate(final SettingsStore store) async {
    final int greens = await store.getInt(_keyGreens, fallback: state.greens);
    final bool certified = await store.getBool(
      _keyCertified,
      fallback: state.certified,
    );
    final bool drill = await store.getBool(_keyDrill, fallback: state.drill);
    final bool journaled = await store.getBool(
      _keyJournaled,
      fallback: state.journaled,
    );
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        greens: greens.clamp(0, BondState.greensCap),
        certified: certified,
        drill: drill,
        journaled: journaled,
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
      ..setBool(_keyJournaled, value: state.journaled);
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
    if (outcome.wasRed) {
      BondState next = state.copyWith(greens: 0);
      if (state.certified) {
        next = next.copyWith(
          certified: false,
          journaled: false,
          severed: true,
          severCause: BondSeverCause.red,
        );
      }
      emit(next);
    } else if (outcome.yellowOpen) {
      emit(state.copyWith(greens: 0));
    } else {
      emit(
        state.copyWith(greens: math.min(BondState.greensCap, state.greens + 1)),
      );
    }
    _persist();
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
      true, // You learned the words — pre-done in the demo.
      true, // You honored a pause — pre-done in the demo.
      true, // You came back on your terms — pre-done in the demo.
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
