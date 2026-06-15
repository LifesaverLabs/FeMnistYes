// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'consent_settings_bloc.dart';

abstract class ConsentSettingsState extends Equatable {
  const ConsentSettingsState();

  @override
  List<Object?> get props => [];
}

class ConsentSettingsInitial extends ConsentSettingsState {}

class ConsentSettingsLoading extends ConsentSettingsState {}

class ConsentSettingsLoaded extends ConsentSettingsState {
  const ConsentSettingsLoaded({
    required this.configurations,
    required this.currentScore,
    required this.maxScore,
    required this.scoreGrade,
    this.currentPartner,
    this.practiceMode = false,
    this.upcomingMilestones = const [],
    this.topicsNeedingRefresh = const [],
    this.consentMode = 'Complete Consent',
    this.birthControlAutoCompleted = false,
  });
  final PartnerProfile? currentPartner;
  final Map<String, ConsentTopicConfig> configurations;
  final int currentScore;
  final int maxScore;
  final String scoreGrade;
  final bool practiceMode;
  final List<RelationshipMilestone> upcomingMilestones;
  final List<String> topicsNeedingRefresh;
  final String consentMode;

  /// True when birth control auto-completed because pregnancy isn't a
  /// concern for this couple (APP-307) — the card shows a celebratory
  /// completed state with an override, not a configure prompt.
  final bool birthControlAutoCompleted;

  ConsentSettingsLoaded copyWith({
    final PartnerProfile? currentPartner,
    final Map<String, ConsentTopicConfig>? configurations,
    final int? currentScore,
    final int? maxScore,
    final String? scoreGrade,
    final bool? practiceMode,
    final List<RelationshipMilestone>? upcomingMilestones,
    final List<String>? topicsNeedingRefresh,
    final String? consentMode,
    final bool? birthControlAutoCompleted,
  }) => ConsentSettingsLoaded(
    currentPartner: currentPartner ?? this.currentPartner,
    configurations: configurations ?? this.configurations,
    currentScore: currentScore ?? this.currentScore,
    maxScore: maxScore ?? this.maxScore,
    scoreGrade: scoreGrade ?? this.scoreGrade,
    practiceMode: practiceMode ?? this.practiceMode,
    upcomingMilestones: upcomingMilestones ?? this.upcomingMilestones,
    topicsNeedingRefresh: topicsNeedingRefresh ?? this.topicsNeedingRefresh,
    consentMode: consentMode ?? this.consentMode,
    birthControlAutoCompleted:
        birthControlAutoCompleted ?? this.birthControlAutoCompleted,
  );

  @override
  List<Object?> get props => [
    currentPartner,
    configurations,
    currentScore,
    maxScore,
    scoreGrade,
    practiceMode,
    upcomingMilestones,
    topicsNeedingRefresh,
    consentMode,
    birthControlAutoCompleted,
  ];
}

class ConsentSettingsError extends ConsentSettingsState {
  const ConsentSettingsError({required this.message});
  final String message;

  @override
  List<Object> get props => [message];
}

class ConsentSettingsPartnerChangeConfirmation extends ConsentSettingsState {
  const ConsentSettingsPartnerChangeConfirmation({
    required this.oldName,
    required this.newName,
    required this.previousState,
  });
  final String oldName;
  final String newName;
  final ConsentSettingsState previousState;

  @override
  List<Object> get props => [oldName, newName, previousState];
}

class ConsentSettingsFirstKissDateCollection extends ConsentSettingsState {
  const ConsentSettingsFirstKissDateCollection({
    required this.partnerName,
    required this.previousState,
  });
  final String partnerName;
  final ConsentSettingsState previousState;

  @override
  List<Object> get props => [partnerName, previousState];
}

class ConsentSettingsMilestoneAchieved extends ConsentSettingsState {
  const ConsentSettingsMilestoneAchieved({
    required this.milestone,
    required this.previousState,
  });
  final RelationshipMilestone milestone;
  final ConsentSettingsState previousState;

  @override
  List<Object> get props => [milestone, previousState];
}

class ConsentSettingsNavigatingToTopic extends ConsentSettingsState {
  const ConsentSettingsNavigatingToTopic({
    required this.topicId,
    required this.previousState,
  });
  final String topicId;
  final ConsentSettingsState previousState;

  @override
  List<Object> get props => [topicId, previousState];
}

class ConsentSettingsSnapshotCreated extends ConsentSettingsState {
  const ConsentSettingsSnapshotCreated({
    required this.snapshot,
    required this.previousState,
  });
  final String snapshot;
  final ConsentSettingsState previousState;

  @override
  List<Object> get props => [snapshot, previousState];
}
