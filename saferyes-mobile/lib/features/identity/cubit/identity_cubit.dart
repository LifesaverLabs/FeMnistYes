// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/identity/cubit/identity_copy.dart';
import 'package:saferyes/features/identity/cubit/identity_state.dart';
import 'package:saferyes/features/identity/cubit/legality.dart';

/// Identity facts + the age/jurisdiction legality derivations and the
/// solo-session minor gate (spec 07 §4.5, §4.17 identity sub-step).
///
/// When a [SettingsStore] is supplied, the durable identity facts (DOB, home
/// state, sexes, orientation) are hydrated on construction and persisted on
/// change. The transient solo-gate fields (`soloDob`/`soloAttested`/
/// `soloGatePassed`) are never stored. With no store the cubit runs purely
/// in-memory.
class IdentityCubit extends Cubit<IdentityState> {
  IdentityCubit({
    final Clock clock = const SystemClock(),
    final SettingsStore? store,
  }) : _clock = clock,
       _store = store,
       super(const IdentityState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final Clock _clock;
  final SettingsStore? _store;

  static const String _keyDob = 'identity.dob';
  static const String _keyMyState = 'identity.myState';
  static const String _keyMySex = 'identity.mySex';
  static const String _keyPartnerSex = 'identity.partnerSex';
  static const String _keyOrientation = 'identity.orientation';

  Future<void> _hydrate(final SettingsStore store) async {
    final String? dob = await store.getString(_keyDob);
    final String myState = await store.getString(_keyMyState) ?? state.myState;
    final String mySex = await store.getString(_keyMySex) ?? state.mySex;
    final String partnerSex =
        await store.getString(_keyPartnerSex) ?? state.partnerSex;
    final String orientation =
        await store.getString(_keyOrientation) ?? state.orientation;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        dob: dob ?? state.dob,
        myState: myState,
        mySex: mySex,
        partnerSex: partnerSex,
        orientation: orientation,
      ),
    );
  }

  // ── Field setters ──────────────────────────────────────────────────────

  void setDob(final String value) {
    emit(state.copyWith(dob: value));
    _store?.setString(_keyDob, state.dob!);
  }

  void setMyState(final String value) {
    emit(state.copyWith(myState: value));
    _store?.setString(_keyMyState, state.myState);
  }

  void setMySex(final String value) {
    emit(state.copyWith(mySex: value));
    _store?.setString(_keyMySex, state.mySex);
  }

  void setPartnerSex(final String value) {
    emit(state.copyWith(partnerSex: value));
    _store?.setString(_keyPartnerSex, state.partnerSex);
  }

  void setOrientation(final String value) {
    emit(state.copyWith(orientation: value));
    _store?.setString(_keyOrientation, state.orientation);
  }

  // ── Age & jurisdiction derivations ─────────────────────────────────────

  /// Fractional age in years, or `null` when DOB is unknown/unparseable.
  double? get myAge => ageFromDob(state.dob, _clock.now());

  bool get myAgeKnown => myAge != null;

  /// Age to one decimal ("to the day"); empty when unknown.
  String get myAgeText => fmtAge(myAge);

  /// Hard minimum: age < 14 cannot use Safer Yes.
  bool get myTooYoung {
    final double? a = myAge;
    return a != null && a < 14;
  }

  /// 14 ≤ age < 18.
  bool get myIsMinor {
    final double? a = myAge;
    return a != null && a >= 14 && a < 18;
  }

  /// Home-state code; empty when unset.
  String get myStateCode => state.myState;

  bool get myStateSet => state.myState.isNotEmpty;

  /// Full state name; `'your state'` when unset/unknown.
  String get myStateName => stateNameFor(myStateSet ? state.myState : null);

  /// The law that applies (defaults when state unset/unknown).
  Law get law => lawFor(myStateSet ? state.myState : null);

  /// Age & state are both known — legal banner is shown.
  bool get accountLegalShown => myAgeKnown && myStateSet;

  /// My legal peer range under [law], or `null` when age unknown.
  ({int min, int max})? get myLegalRange => legalRange(myAge, law);

  /// `'X–Y'` or `'X and older'`; empty when unknown.
  String get myLegalRangeText => legalRangeText(myLegalRange);

  /// Onboarding identity-step gate: DOB parses, state + sex set, and not
  /// under the hard minimum of 14 (spec 06 §3.2.3).
  bool get identityReady =>
      state.dob != null &&
      myAge != null &&
      state.myState.isNotEmpty &&
      state.mySex.isNotEmpty &&
      !myTooYoung;

  /// Identity-step continue button label.
  String get identityContinueLabel =>
      myTooYoung ? kIdentityTooYoungLabel : kIdentityContinueLabel;

  /// Minor note (14–17) for the identity step.
  String get identityMinorNote =>
      onboardingIdentityMinorNote(state: myStateName, range: myLegalRangeText);

  // ── Solo gate (unlinked minors) ────────────────────────────────────────

  void setSoloDob(final String value) => emit(state.copyWith(soloDob: value));

  void toggleSoloAttested() =>
      emit(state.copyWith(soloAttested: !state.soloAttested));

  /// Attested other-person age, or `null` when unknown.
  double? get soloAge => ageFromDob(state.soloDob, _clock.now());

  /// Legality of the attested solo pairing; `null` if either age unknown.
  bool? get soloLegal => pairLegal(myAge, soloAge, law);

  /// Verdict line under the solo gate; empty until it can be judged.
  String get soloVerdict => switch (soloLegal) {
    true => soloVerdictLegal(age: fmtAge(soloAge), state: myStateName),
    false => soloVerdictIllegal(age: fmtAge(soloAge), range: myLegalRangeText),
    null => '',
  };

  /// Proceed is enabled only when the pairing is legal AND attested.
  bool get soloCanProceed => (soloLegal ?? false) && state.soloAttested;

  /// Passes the gate when allowed; returns whether it passed. Once passed,
  /// [IdentityState.soloGatePassed] stays true so the gate never re-shows this
  /// run.
  bool soloProceed() {
    if (!soloCanProceed) {
      return false;
    }
    emit(state.copyWith(soloGatePassed: true));
    return true;
  }
}
