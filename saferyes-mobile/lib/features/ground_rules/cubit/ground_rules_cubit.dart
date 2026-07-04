// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

/// Cubit for the two-signature ground-rules document
/// (spec 07 §4.19, spec 03 §1).
class GroundRulesCubit extends Cubit<GroundRulesState> {
  GroundRulesCubit() : super(const GroundRulesState());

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
  void send() {
    if (!state.hasUnsentChanges) {
      return;
    }
    emit(state.copyWith(view: GroundRulesView.sent));
  }

  /// Demo: the partner confirms the change on their phone.
  void partnerConfirm() => emit(
    state.copyWith(
      isOpen: false,
      view: GroundRulesView.edit,
      hasUnsentChanges: false,
      awaitingPartner: false,
      confirmStamp: groundRulesStampToday,
      newRuleInput: '',
    ),
  );

  /// Sexes come from the two account profiles (spec 07 §4.19).
  void setSexes({required final Sex mySex, required final Sex partnerSex}) =>
      emit(state.copyWith(mySex: mySex, partnerSex: partnerSex));

  /// Applies the partner's synced rule set over the pairing channel (couple
  /// sync). Replaces the local rules (and confirm stamp when supplied)
  /// without re-opening the editor or flagging unsent local changes.
  void applyRemoteRules(
    final List<String> rules, {
    final String? stamp,
  }) => emit(
    state.copyWith(
      rules: List<String>.unmodifiable(rules),
      confirmStamp: stamp ?? state.confirmStamp,
      hasUnsentChanges: false,
      awaitingPartner: false,
    ),
  );
}
