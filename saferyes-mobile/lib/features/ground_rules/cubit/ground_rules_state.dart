// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';

/// Ground-rules screen view (spec 07 §4.19 `grView`).
enum GrView { edit, sent, infoChoking, infoAnal }

/// Profile sex used for the sex-pair-aware suggestion list.
///
/// NOTE: this belongs in `domain/logic/legality.dart`; defined locally until
/// that file exists (spec 07 §4.4/§4.19 only distinguish female/male).
enum GrSex { female, male }

/// One suggestion chip (spec 03 §1.5 `grSuggList`).
class GrSuggestion extends Equatable {
  const GrSuggestion(this.text, {this.hasInfo = false});

  final String text;
  final bool hasInfo;

  @override
  List<Object?> get props => [text, hasInfo];
}

/// Immutable state for the two-signature ground-rules document.
class GroundRulesState extends Equatable {
  const GroundRulesState({
    this.isOpen = false,
    this.view = GrView.edit,
    this.rules = grDefaultRules,
    this.stamp = grDefaultStamp,
    this.newRule = '',
    this.dirty = false,
    this.awaiting = false,
    this.mySex = GrSex.female,
    this.samSex = GrSex.male,
  });

  final bool isOpen;
  final GrView view;
  final List<String> rules;
  final String stamp;
  final String newRule;
  final bool dirty;
  final bool awaiting;
  final GrSex mySex;
  final GrSex samSex;

  /// `grDiffSex` — (female, male) or (male, female).
  bool get differentSex =>
      (mySex == GrSex.female && samSex == GrSex.male) ||
      (mySex == GrSex.male && samSex == GrSex.female);

  /// `GR_SUGG` — "No choking" always; "No anal sex" only for different-sex
  /// pairings; then the three universal suggestions.
  List<GrSuggestion> get suggestions => [
    const GrSuggestion(grSuggestChoking, hasInfo: true),
    if (differentSex) const GrSuggestion(grSuggestAnal, hasInfo: true),
    const GrSuggestion(grSuggestPhones),
    const GrSuggestion(grSuggestPhotos),
    const GrSuggestion(grSuggestSober),
  ];

  /// `grRowSub`.
  String get rowSub =>
      awaiting ? grAwaitingRowSub : '${rules.length} rules · confirmed $stamp';

  /// `grFlowSub`.
  String get flowSub => '${rules.length} of them, as you agreed on $stamp.';

  /// `grSendBg` gate.
  bool get sendEnabled => dirty;

  GroundRulesState copyWith({
    final bool? isOpen,
    final GrView? view,
    final List<String>? rules,
    final String? stamp,
    final String? newRule,
    final bool? dirty,
    final bool? awaiting,
    final GrSex? mySex,
    final GrSex? samSex,
  }) => GroundRulesState(
    isOpen: isOpen ?? this.isOpen,
    view: view ?? this.view,
    rules: rules ?? this.rules,
    stamp: stamp ?? this.stamp,
    newRule: newRule ?? this.newRule,
    dirty: dirty ?? this.dirty,
    awaiting: awaiting ?? this.awaiting,
    mySex: mySex ?? this.mySex,
    samSex: samSex ?? this.samSex,
  );

  @override
  List<Object?> get props => [
    isOpen,
    view,
    rules,
    stamp,
    newRule,
    dirty,
    awaiting,
    mySex,
    samSex,
  ];
}
