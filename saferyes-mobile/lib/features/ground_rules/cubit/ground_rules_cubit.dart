// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

/// Cubit for the two-signature ground-rules document
/// (spec 07 §4.19, spec 03 §1).
class GroundRulesCubit extends Cubit<GroundRulesState> {
  GroundRulesCubit() : super(const GroundRulesState());

  /// `grOpen2`.
  void open() => emit(state.copyWith(isOpen: true, view: GrView.edit));

  /// `grClose` — closing after sending keeps the awaiting flag.
  void dismiss() => emit(
    state.copyWith(
      isOpen: false,
      newRule: '',
      awaiting: state.view == GrView.sent || state.awaiting,
      view: GrView.edit,
    ),
  );

  /// Delete rule at index `i`; marks the document dirty.
  void deleteRule(final int index) {
    if (index < 0 || index >= state.rules.length) {
      return;
    }
    final next = List<String>.of(state.rules)..removeAt(index);
    emit(state.copyWith(rules: next, dirty: true));
  }

  void newRuleChanged(final String value) =>
      emit(state.copyWith(newRule: value));

  /// `grAdd` — guarded on a non-blank trimmed input.
  void addRule() {
    final t = state.newRule.trim();
    if (t.isEmpty) {
      return;
    }
    emit(state.copyWith(rules: [...state.rules, t], newRule: '', dirty: true));
  }

  /// `grAddRule(sg)` — adds if absent (marking dirty) and returns to edit.
  void tapSuggestion(final String suggestion) {
    if (state.rules.contains(suggestion)) {
      emit(state.copyWith(view: GrView.edit));
      return;
    }
    emit(
      state.copyWith(
        rules: [...state.rules, suggestion],
        dirty: true,
        view: GrView.edit,
      ),
    );
  }

  void openChokingInfo() => emit(state.copyWith(view: GrView.infoChoking));

  void openAnalInfo() => emit(state.copyWith(view: GrView.infoAnal));

  /// `grInfoBack`.
  void infoBack() => emit(state.copyWith(view: GrView.edit));

  /// `grAddChoking`.
  void addChoking() => tapSuggestion(grSuggestChoking);

  /// `grAddAnal`.
  void addAnal() => tapSuggestion(grSuggestAnal);

  /// `grSend` — guarded on unsent changes existing.
  void send() {
    if (!state.dirty) {
      return;
    }
    emit(state.copyWith(view: GrView.sent));
  }

  /// `grSamConfirm` (demo: Sam confirms on their phone).
  void samConfirm() => emit(
    state.copyWith(
      isOpen: false,
      view: GrView.edit,
      dirty: false,
      awaiting: false,
      stamp: grStampToday,
      newRule: '',
    ),
  );

  /// Sexes come from the two account profiles (spec 07 §4.19).
  void setSexes({required final GrSex mySex, required final GrSex samSex}) =>
      emit(state.copyWith(mySex: mySex, samSex: samSex));
}
