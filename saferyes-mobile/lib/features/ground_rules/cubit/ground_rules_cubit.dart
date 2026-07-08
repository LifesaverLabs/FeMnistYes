// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

/// Cubit for the two-signature ground-rules document
/// (spec 07 §4.19, spec 03 §1).
///
/// When a [SettingsStore] is supplied, the durable agreed rule set — the
/// [GroundRulesState.rules] list and the [GroundRulesState.confirmStamp] — is
/// hydrated on construction and persisted whenever those fields change. The
/// transient editor fields (isOpen, view, newRuleInput, hasUnsentChanges,
/// awaitingPartner) are never stored. With no store the cubit runs purely
/// in-memory.
class GroundRulesCubit extends Cubit<GroundRulesState> {
  GroundRulesCubit({final SettingsStore? store, final Clock? clock})
    : _store = store,
      _clock = clock,
      super(const GroundRulesState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final SettingsStore? _store;

  /// Real confirm-date stamps ("Jul 7") when supplied; the demo keeps the
  /// prototype's literal 'today'.
  final Clock? _clock;

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get _stampNow {
    final Clock? clock = _clock;
    if (clock == null) {
      return groundRulesStampToday;
    }
    final DateTime now = clock.now();
    return '${_months[now.month - 1]} ${now.day}';
  }

  static const String _keyRules = 'groundRules.rules';
  static const String _keyConfirmStamp = 'groundRules.confirmStamp';

  Future<void> _hydrate(final SettingsStore store) async {
    final String? rulesJson = await store.getString(_keyRules);
    // Never-saved (null) keeps the seed defaults; an explicitly-saved empty
    // list (the user cleared every rule) is honored as empty.
    final List<String> rules = rulesJson == null
        ? state.rules
        : (jsonDecode(rulesJson) as List<dynamic>).cast<String>();
    final String stamp =
        await store.getString(_keyConfirmStamp) ?? state.confirmStamp;
    if (isClosed) {
      return;
    }
    emit(state.copyWith(rules: rules, confirmStamp: stamp));
  }

  void _persistRules() => _store?.setString(_keyRules, jsonEncode(state.rules));

  void _persistStamp() =>
      _store?.setString(_keyConfirmStamp, state.confirmStamp);

  /// Opens the editor on the edit view.
  void open() => emit(state.copyWith(isOpen: true, view: GroundRulesView.edit));

  /// Closing after sending keeps the awaiting flag.
  void dismiss() => emit(
    state.copyWith(
      isOpen: false,
      newRuleInput: '',
      awaitingPartner:
          state.view == GroundRulesView.sent || state.awaitingPartner,
      view: GroundRulesView.edit,
    ),
  );

  /// Delete rule at index `index`; marks the document as having unsent changes.
  void deleteRule(final int index) {
    if (index < 0 || index >= state.rules.length) {
      return;
    }
    final next = List<String>.of(state.rules)..removeAt(index);
    emit(state.copyWith(rules: next, hasUnsentChanges: true));
    _persistRules();
  }

  void newRuleChanged(final String value) =>
      emit(state.copyWith(newRuleInput: value));

  /// Guarded on a non-blank trimmed input.
  void addRule() {
    final trimmed = state.newRuleInput.trim();
    if (trimmed.isEmpty) {
      return;
    }
    emit(
      state.copyWith(
        rules: [...state.rules, trimmed],
        newRuleInput: '',
        hasUnsentChanges: true,
      ),
    );
    _persistRules();
  }

  /// Adds the suggestion if absent (marking unsent changes) and returns to edit.
  void tapSuggestion(final String suggestion) {
    if (state.rules.contains(suggestion)) {
      emit(state.copyWith(view: GroundRulesView.edit));
      return;
    }
    emit(
      state.copyWith(
        rules: [...state.rules, suggestion],
        hasUnsentChanges: true,
        view: GroundRulesView.edit,
      ),
    );
    _persistRules();
  }

  void openChokingInfo() =>
      emit(state.copyWith(view: GroundRulesView.infoChoking));

  void openAnalInfo() => emit(state.copyWith(view: GroundRulesView.infoAnal));

  /// Returns from an info view to the edit view.
  void infoBack() => emit(state.copyWith(view: GroundRulesView.edit));

  /// Adds the "No choking" suggestion.
  void addChoking() => tapSuggestion(groundRulesSuggestChoking);

  /// Adds the "No anal sex" suggestion.
  void addAnal() => tapSuggestion(groundRulesSuggestAnal);

  /// Guarded on unsent changes existing.
  ///
  /// Marks the change as awaiting the partner: the sync handler broadcasts
  /// the edited rules with `awaiting: true`, which the partner's phone
  /// surfaces as an [GroundRulesState.incomingProposal] — the current rules
  /// stay in force on both phones until they confirm (spec 07 §4.19).
  void send() {
    if (!state.hasUnsentChanges) {
      return;
    }
    emit(state.copyWith(view: GroundRulesView.sent, awaitingPartner: true));
  }

  /// Demo affordance ONLY: plays the counterparty locally, as the prototype
  /// did. The REAL ceremony is the partner calling [confirmIncomingProposal]
  /// on THEIR phone, whose confirmed snapshot then clears this side's
  /// awaiting flag over couple-sync. Kept because its state effect (land the
  /// change, stamp, clear awaiting) is the contract existing widget tests
  /// exercise.
  void partnerConfirm() {
    emit(
      state.copyWith(
        isOpen: false,
        view: GroundRulesView.edit,
        hasUnsentChanges: false,
        awaitingPartner: false,
        confirmStamp: _stampNow,
        newRuleInput: '',
      ),
    );
    _persistStamp();
  }

  /// Sexes come from the two account profiles (spec 07 §4.19).
  void setSexes({required final Sex mySex, required final Sex partnerSex}) =>
      emit(state.copyWith(mySex: mySex, partnerSex: partnerSex));

  /// Applies the partner's CONFIRMED rule set over the pairing channel
  /// (couple sync). Replaces the local rules (and confirm stamp when
  /// supplied) without re-opening the editor or flagging unsent local
  /// changes. When this side was itself awaiting the partner, this is the
  /// moment the requester learns the partner confirmed: the awaiting flag
  /// clears and the partner's confirm stamp is adopted. A confirmed steady
  /// state also supersedes any pending incoming proposal.
  void applyRemoteRules(final List<String> rules, {final String? stamp}) {
    emit(
      state.copyWith(
        rules: List<String>.unmodifiable(rules),
        confirmStamp: stamp ?? state.confirmStamp,
        hasUnsentChanges: false,
        awaitingPartner: false,
        clearIncomingProposal: true,
      ),
    );
    _persistRules();
    _persistStamp();
  }

  /// Inbound half of the confirm ceremony: the partner edited the rules and
  /// tapped send on THEIR phone. The proposal is only SURFACED — the local
  /// rules stay untouched until this user chooses [confirmIncomingProposal]
  /// (or dismisses it via [declineIncomingProposal]).
  void applyRemoteProposal(final List<String> rules) {
    if (_sameRules(rules, state.rules)) {
      // Nothing actually changes — don't bother the user with a confirm.
      return;
    }
    emit(state.copyWith(incomingProposal: List<String>.unmodifiable(rules)));
  }

  /// This user confirms the partner's proposed rules: they become the agreed
  /// document, stamped with the real confirm date. The resulting state
  /// change broadcasts `awaiting: false` over couple-sync, which clears the
  /// original sender's [GroundRulesState.awaitingPartner].
  void confirmIncomingProposal() {
    final List<String>? proposal = state.incomingProposal;
    if (proposal == null) {
      return;
    }
    emit(
      state.copyWith(
        rules: proposal,
        confirmStamp: _stampNow,
        hasUnsentChanges: false,
        awaitingPartner: false,
        clearIncomingProposal: true,
      ),
    );
    _persistRules();
    _persistStamp();
  }

  /// "Not now": clears the pending proposal locally without adopting it and
  /// without broadcasting anything — the partner simply keeps waiting, and
  /// their next send (or a reconnect snapshot) can surface it again.
  void declineIncomingProposal() {
    if (state.incomingProposal == null) {
      return;
    }
    emit(state.copyWith(clearIncomingProposal: true));
  }

  static bool _sameRules(final List<String> a, final List<String> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}
