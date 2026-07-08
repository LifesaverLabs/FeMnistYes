// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';

/// Ground-rules screen view (spec 07 §4.19).
enum GroundRulesView { edit, sent, infoChoking, infoAnal }

/// Profile sex used for the sex-pair-aware suggestion list.
///
/// NOTE: this belongs in `domain/logic/legality.dart`; defined locally until
/// that file exists (spec 07 §4.4/§4.19 only distinguish female/male).
enum Sex { female, male }

/// One suggestion chip (spec 03 §1.5).
class RuleSuggestion extends Equatable {
  const RuleSuggestion(this.text, {this.hasInfo = false});

  final String text;
  final bool hasInfo;

  @override
  List<Object?> get props => [text, hasInfo];
}

/// Immutable state for the two-signature ground-rules document.
class GroundRulesState extends Equatable {
  const GroundRulesState({
    this.isOpen = false,
    this.view = GroundRulesView.edit,
    this.rules = groundRulesDefaultRules,
    this.confirmStamp = groundRulesDefaultStamp,
    this.newRuleInput = '',
    this.hasUnsentChanges = false,
    this.awaitingPartner = false,
    this.incomingProposal,
    this.mySex = Sex.female,
    this.partnerSex = Sex.male,
  });

  final bool isOpen;
  final GroundRulesView view;
  final List<String> rules;
  final String confirmStamp;
  final String newRuleInput;
  final bool hasUnsentChanges;
  final bool awaitingPartner;

  /// A rule set the partner sent from their phone that is waiting for THIS
  /// user to confirm (spec 07 §4.19 — a change only takes effect once the
  /// partner confirms). Null when nothing is pending. Transient: never
  /// persisted and never re-broadcast (excluded from the sync snapshot).
  final List<String>? incomingProposal;

  final Sex mySex;
  final Sex partnerSex;

  /// True for a (female, male) or (male, female) pairing.
  bool get differentSex =>
      (mySex == Sex.female && partnerSex == Sex.male) ||
      (mySex == Sex.male && partnerSex == Sex.female);

  /// "No choking" always; "No anal sex" only for different-sex
  /// pairings; then the universal suggestions — including the messy
  /// modern-dating realities (testing, exes, endings) couples rarely
  /// raise unprompted.
  List<RuleSuggestion> get suggestions => [
    const RuleSuggestion(groundRulesSuggestChoking, hasInfo: true),
    if (differentSex)
      const RuleSuggestion(groundRulesSuggestAnal, hasInfo: true),
    const RuleSuggestion(groundRulesSuggestPhones),
    const RuleSuggestion(groundRulesSuggestPhotos),
    const RuleSuggestion(groundRulesSuggestSober),
    const RuleSuggestion(groundRulesSuggestTested),
    const RuleSuggestion(groundRulesSuggestMorningText),
    const RuleSuggestion(groundRulesSuggestNoGhosting),
    const RuleSuggestion(groundRulesSuggestExes),
  ];

  /// Collapsed-row subtitle.
  String get rowSub => awaitingPartner
      ? groundRulesAwaitingRowSub
      : '${rules.length} rules · confirmed $confirmStamp';

  /// Flow-screen subtitle.
  String get flowSub =>
      '${rules.length} of them, as you agreed on $confirmStamp.';

  /// Send-button enabled gate.
  bool get sendEnabled => hasUnsentChanges;

  GroundRulesState copyWith({
    final bool? isOpen,
    final GroundRulesView? view,
    final List<String>? rules,
    final String? confirmStamp,
    final String? newRuleInput,
    final bool? hasUnsentChanges,
    final bool? awaitingPartner,
    final List<String>? incomingProposal,
    final bool clearIncomingProposal = false,
    final Sex? mySex,
    final Sex? partnerSex,
  }) => GroundRulesState(
    isOpen: isOpen ?? this.isOpen,
    view: view ?? this.view,
    rules: rules ?? this.rules,
    confirmStamp: confirmStamp ?? this.confirmStamp,
    newRuleInput: newRuleInput ?? this.newRuleInput,
    hasUnsentChanges: hasUnsentChanges ?? this.hasUnsentChanges,
    awaitingPartner: awaitingPartner ?? this.awaitingPartner,
    incomingProposal: clearIncomingProposal
        ? null
        : (incomingProposal ?? this.incomingProposal),
    mySex: mySex ?? this.mySex,
    partnerSex: partnerSex ?? this.partnerSex,
  );

  @override
  List<Object?> get props => [
    isOpen,
    view,
    rules,
    confirmStamp,
    newRuleInput,
    hasUnsentChanges,
    awaitingPartner,
    incomingProposal,
    mySex,
    partnerSex,
  ];
}
