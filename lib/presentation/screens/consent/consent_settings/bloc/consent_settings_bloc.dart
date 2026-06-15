// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Package imports:
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:safeword/models/birth_control_relevance.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/relationship_milestone.dart';
import 'package:safeword/service/partner_consent_config_service.dart';
import 'package:safeword/service/partner_service.dart';
import 'package:safeword/service/relationship_milestone_service.dart';

part 'consent_settings_event.dart';
part 'consent_settings_state.dart';

class ConsentSettingsBloc
    extends Bloc<ConsentSettingsEvent, ConsentSettingsState> {
  ConsentSettingsBloc({
    required this.configService,
    required this.milestoneService,
    required this.partnerService,
  }) : super(ConsentSettingsInitial()) {
    on<LoadConsentSettings>(_onLoadConsentSettings);
    on<ChangePartnerName>(_onChangePartnerName);
    on<ConfirmPartnerChange>(_onConfirmPartnerChange);
    on<CancelPartnerChange>(_onCancelPartnerChange);
    on<UpdateTopicConfiguration>(_onUpdateTopicConfiguration);
    on<RemoveTopicConfiguration>(_onRemoveTopicConfiguration);
    on<TogglePracticeMode>(_onTogglePracticeMode);
    on<CheckMilestones>(_onCheckMilestones);
    on<RefreshTopicsNeeded>(_onRefreshTopicsNeeded);
    on<NavigateToTopic>(_onNavigateToTopic);
    on<CreateConfigurationSnapshot>(_onCreateConfigurationSnapshot);
    on<LoadConfigurationSnapshot>(_onLoadConfigurationSnapshot);
  }
  final PartnerConsentConfigService configService;
  final RelationshipMilestoneService milestoneService;
  final PartnerService partnerService;

  /// Points credited when the birth-control topic auto-completes because
  /// pregnancy isn't a concern — the topic's best-case contribution (David,
  /// 2026-06-13: full credit, since there is no pregnancy risk to mitigate).
  static const int birthControlAutoCompleteCredit = 25;

  Future<void> _onLoadConsentSettings(
    final LoadConsentSettings event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    emit(ConsentSettingsLoading());

    try {
      Map<String, ConsentTopicConfig> configs = {};
      List<RelationshipMilestone> upcomingMilestones = [];
      List<String> topicsNeedingRefresh = [];

      if (event.partner != null) {
        // Load configurations for this partner
        configs = await configService.loadConfigsForPartner(
          event.partner!.partnerId,
        );

        // Check for new milestones
        final newMilestones = await milestoneService.checkForNewMilestones(
          event.partner!.partnerId,
        );

        // Get upcoming milestones
        upcomingMilestones = await milestoneService.getUpcomingMilestones(
          event.partner!.partnerId,
        );

        // Check which topics need refresh
        topicsNeedingRefresh = await configService.getTopicsNeedingRefresh(
          event.partner!.partnerId,
        );

        // Emit milestone achievements if any
        for (final milestone in newMilestones) {
          emit(
            ConsentSettingsMilestoneAchieved(
              milestone: milestone,
              previousState: state,
            ),
          );
        }
      }

      // Birth control auto-completes when pregnancy isn't a concern for
      // the couple (APP-307 FR-3.3, "infer but editable"): credit its
      // full points so an inapplicable topic never costs a grade, and
      // surface the celebratory completed state.
      final bcConfig = configs['birth_control'];
      final birthControlAutoCompleted = BirthControlRelevance.notAConcern(
        topicConfigData: bcConfig?.configData ?? const {},
        userGender: event.userGender,
        partnerGender: event.partner?.gender,
      );
      final birthControlConfigured = bcConfig != null;

      final currentScore = BirthControlRelevance.scoreWithAutoComplete(
        configuredScore: calculateScore(configs),
        topicContribution: birthControlAutoCompleteCredit,
        notAConcern: birthControlAutoCompleted,
        alreadyConfigured: birthControlConfigured,
      );
      final maxScore = calculateMaxScore(event.consentMode);
      final scoreGrade = calculateGrade(currentScore, maxScore);

      emit(
        ConsentSettingsLoaded(
          currentPartner: event.partner,
          configurations: configs,
          currentScore: currentScore,
          maxScore: maxScore,
          scoreGrade: scoreGrade,
          practiceMode: event.partner?.practiceMode ?? false,
          upcomingMilestones: upcomingMilestones,
          topicsNeedingRefresh: topicsNeedingRefresh,
          consentMode: event.consentMode,
          birthControlAutoCompleted:
              birthControlAutoCompleted && !birthControlConfigured,
        ),
      );
    } catch (e) {
      emit(ConsentSettingsError(message: 'Failed to load settings: $e'));
    }
  }

  Future<void> _onChangePartnerName(
    final ChangePartnerName event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    emit(
      ConsentSettingsPartnerChangeConfirmation(
        oldName: event.oldName,
        newName: event.newName,
        previousState: state,
      ),
    );
  }

  Future<void> _onConfirmPartnerChange(
    final ConfirmPartnerChange event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    emit(ConsentSettingsLoading());

    try {
      // Clear configurations for old partner if exists
      if (state is ConsentSettingsPartnerChangeConfirmation) {
        final prevState =
            (state as ConsentSettingsPartnerChangeConfirmation).previousState;
        if (prevState is ConsentSettingsLoaded &&
            prevState.currentPartner != null) {
          await configService.clearConfigsForPartner(
            prevState.currentPartner!.partnerId,
          );
        }
      }

      // Create new partner
      final newPartner = await partnerService.createPartner(
        name: event.newName,
        firstKissDate: event.firstKissDate,
      );

      // Load empty configurations for new partner
      final configs = await configService.loadConfigsForPartner(
        newPartner.partnerId,
      );

      // Check for milestones
      final upcomingMilestones = await milestoneService.getUpcomingMilestones(
        newPartner.partnerId,
      );

      final currentScore = calculateScore(configs);
      final maxScore = calculateMaxScore('Complete Consent');
      final scoreGrade = calculateGrade(currentScore, maxScore);

      emit(
        ConsentSettingsLoaded(
          currentPartner: newPartner,
          configurations: configs,
          currentScore: currentScore,
          maxScore: maxScore,
          scoreGrade: scoreGrade,
          upcomingMilestones: upcomingMilestones,
        ),
      );
    } catch (e) {
      emit(ConsentSettingsError(message: 'Failed to change partner: $e'));
    }
  }

  Future<void> _onCancelPartnerChange(
    final CancelPartnerChange event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsPartnerChangeConfirmation) {
      emit((state as ConsentSettingsPartnerChangeConfirmation).previousState);
    }
  }

  Future<void> _onUpdateTopicConfiguration(
    final UpdateTopicConfiguration event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      try {
        // Save configuration
        await configService.saveTopicConfig(event.config);

        // Update local state
        final updatedConfigs = Map<String, ConsentTopicConfig>.from(
          currentState.configurations,
        );
        updatedConfigs[event.topicId] = event.config;

        final currentScore = calculateScore(updatedConfigs);
        final scoreGrade = calculateGrade(currentScore, currentState.maxScore);

        emit(
          currentState.copyWith(
            configurations: updatedConfigs,
            currentScore: currentScore,
            scoreGrade: scoreGrade,
          ),
        );
      } catch (e) {
        emit(
          ConsentSettingsError(message: 'Failed to update configuration: $e'),
        );
      }
    }
  }

  Future<void> _onRemoveTopicConfiguration(
    final RemoveTopicConfiguration event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      try {
        if (currentState.currentPartner != null) {
          await configService.clearTopicConfig(
            currentState.currentPartner!.partnerId,
            event.topicId,
          );
        }

        final updatedConfigs = Map<String, ConsentTopicConfig>.from(
          currentState.configurations,
        );
        updatedConfigs.remove(event.topicId);

        final currentScore = calculateScore(updatedConfigs);
        final scoreGrade = calculateGrade(currentScore, currentState.maxScore);

        emit(
          currentState.copyWith(
            configurations: updatedConfigs,
            currentScore: currentScore,
            scoreGrade: scoreGrade,
          ),
        );
      } catch (e) {
        emit(
          ConsentSettingsError(message: 'Failed to remove configuration: $e'),
        );
      }
    }
  }

  Future<void> _onTogglePracticeMode(
    final TogglePracticeMode event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      try {
        if (currentState.currentPartner != null) {
          await partnerService.updatePartner(
            partnerId: currentState.currentPartner!.partnerId,
            practiceMode: event.enabled,
          );
        }

        emit(currentState.copyWith(practiceMode: event.enabled));
      } catch (e) {
        emit(
          ConsentSettingsError(message: 'Failed to toggle practice mode: $e'),
        );
      }
    }
  }

  Future<void> _onCheckMilestones(
    final CheckMilestones event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      if (currentState.currentPartner != null) {
        try {
          final newMilestones = await milestoneService.checkForNewMilestones(
            currentState.currentPartner!.partnerId,
          );

          for (final milestone in newMilestones) {
            emit(
              ConsentSettingsMilestoneAchieved(
                milestone: milestone,
                previousState: currentState,
              ),
            );

            await milestoneService.achieveMilestone(
              currentState.currentPartner!.partnerId,
              milestone,
            );
          }

          emit(currentState);
        } catch (e) {
          emit(ConsentSettingsError(message: 'Failed to check milestones: $e'));
        }
      }
    }
  }

  Future<void> _onRefreshTopicsNeeded(
    final RefreshTopicsNeeded event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      if (currentState.currentPartner != null) {
        try {
          final topicsNeedingRefresh = await configService
              .getTopicsNeedingRefresh(currentState.currentPartner!.partnerId);

          emit(
            currentState.copyWith(topicsNeedingRefresh: topicsNeedingRefresh),
          );
        } catch (e) {
          emit(
            ConsentSettingsError(
              message: 'Failed to check topics needing refresh: $e',
            ),
          );
        }
      }
    }
  }

  Future<void> _onNavigateToTopic(
    final NavigateToTopic event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      emit(
        ConsentSettingsNavigatingToTopic(
          topicId: event.topicId,
          previousState: state,
        ),
      );
    }
  }

  Future<void> _onCreateConfigurationSnapshot(
    final CreateConfigurationSnapshot event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    if (state is ConsentSettingsLoaded) {
      final currentState = state as ConsentSettingsLoaded;

      if (currentState.currentPartner != null) {
        try {
          final snapshot = await configService.createConfigSnapshot(
            currentState.currentPartner!.partnerId,
          );

          emit(
            ConsentSettingsSnapshotCreated(
              snapshot: snapshot,
              previousState: currentState,
            ),
          );
        } catch (e) {
          emit(ConsentSettingsError(message: 'Failed to create snapshot: $e'));
        }
      }
    }
  }

  Future<void> _onLoadConfigurationSnapshot(
    final LoadConfigurationSnapshot event,
    final Emitter<ConsentSettingsState> emit,
  ) async {
    emit(ConsentSettingsLoading());

    try {
      final configs = await configService.loadConfigsFromSnapshot(
        event.snapshot,
      );

      final currentScore = calculateScore(configs);
      final maxScore = calculateMaxScore('Complete Consent');
      final scoreGrade = calculateGrade(currentScore, maxScore);

      emit(
        ConsentSettingsLoaded(
          configurations: configs,
          currentScore: currentScore,
          maxScore: maxScore,
          scoreGrade: scoreGrade,
        ),
      );
    } catch (e) {
      emit(ConsentSettingsError(message: 'Failed to load snapshot: $e'));
    }
  }

  // Helper methods
  int calculateScore(final Map<String, ConsentTopicConfig> configs) {
    int score = 0;
    for (final config in configs.values) {
      score += config.scoreContribution;
    }
    return score;
  }

  int calculateMaxScore(final String consentMode) {
    // Max scores per mode; Complete/Healthy absorb the partner device
    // pairing topic (+10). Blitz Start excludes that topic (FR-2.5).
    switch (consentMode) {
      case 'Complete Consent':
        return 120; // All topics required
      case 'Healthy Consent':
        return 95; // Some topics optional
      case 'Blitz Start':
        return 50; // Minimal topics
      default:
        return 100;
    }
  }

  String calculateGrade(final int score, final int maxScore) {
    final percentage = (score / maxScore) * 100;
    if (percentage >= 95) {
      return 'A+';
    }
    if (percentage >= 90) {
      return 'A';
    }
    if (percentage >= 80) {
      return 'B';
    }
    if (percentage >= 70) {
      return 'C';
    }
    if (percentage >= 60) {
      return 'D';
    }
    return 'F';
  }

  String generateBirthControlSummary(final Map<String, dynamic> configData) {
    final methods = configData['methods'] as List? ?? [];
    final age = configData['age'] as int?;

    if (methods.isEmpty) {
      return 'No birth control configured';
    }

    final methodNames = methods
        .cast<Map<String, dynamic>>()
        .map((final m) => m['name'] as String)
        .toList();
    String summary = methodNames.join(' + ');

    if (age != null) {
      summary += ' (Age $age)';
    }

    return summary;
  }

  double calculateCombinedEffectiveness(
    final List<Map<String, dynamic>> methods,
  ) {
    if (methods.isEmpty) {
      return 0;
    }
    if (methods.length == 1) {
      return (methods[0]['effectiveness'] as num).toDouble();
    }

    // Calculate combined effectiveness using probability theory
    // Combined failure rate = product of individual failure rates
    double combinedFailureRate = 1;
    for (final method in methods) {
      final effectiveness = (method['effectiveness'] as num) / 100;
      final failureRate = 1 - effectiveness;
      combinedFailureRate *= failureRate;
    }

    final combinedEffectiveness = (1 - combinedFailureRate) * 100;
    return double.parse(combinedEffectiveness.toStringAsFixed(2));
  }
}
