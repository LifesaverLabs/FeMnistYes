// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/relationship_milestone.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart';

void main() {
  final now = DateTime.now();

  PartnerProfile createTestPartner({
    final String displayName = 'Test Partner',
  }) => PartnerProfile(
    partnerId: 1,
    userId: 'test-user',
    displayName: displayName,
    createdAt: now,
    updatedAt: now,
  );

  ConsentTopicConfig createTestConfig({final String topicId = 'test-topic'}) =>
      ConsentTopicConfig(
        topicId: topicId,
        partnerId: 1,
        configData: {'key': 'value'},
        summary: 'Test summary',
        scoreContribution: 10,
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

  RelationshipMilestone createTestMilestone({
    final String milestoneType = MilestoneType.oneMonth,
  }) => RelationshipMilestone(
    milestoneId: 1,
    partnerId: 1,
    milestoneType: milestoneType,
    milestoneDate: now.add(const Duration(days: 30)),
  );

  group('ConsentSettingsInitial', () {
    test('can be instantiated', () {
      final state = ConsentSettingsInitial();
      expect(state, isA<ConsentSettingsState>());
    });

    test('props is empty list', () {
      final state = ConsentSettingsInitial();
      expect(state.props, isEmpty);
    });
  });

  group('ConsentSettingsLoading', () {
    test('can be instantiated', () {
      final state = ConsentSettingsLoading();
      expect(state, isA<ConsentSettingsState>());
    });

    test('props is empty list', () {
      final state = ConsentSettingsLoading();
      expect(state.props, isEmpty);
    });
  });

  group('ConsentSettingsLoaded', () {
    test('creates with required fields', () {
      const state = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      expect(state.configurations, isEmpty);
      expect(state.currentScore, 50);
      expect(state.maxScore, 100);
      expect(state.scoreGrade, 'B');
    });

    test('has correct default values', () {
      const state = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 0,
        maxScore: 100,
        scoreGrade: 'F',
      );

      expect(state.currentPartner, null);
      expect(state.practiceMode, false);
      expect(state.upcomingMilestones, isEmpty);
      expect(state.topicsNeedingRefresh, isEmpty);
      expect(state.consentMode, 'Complete Consent');
    });

    test('creates with all optional fields', () {
      final partner = createTestPartner();
      final milestone = createTestMilestone();

      final state = ConsentSettingsLoaded(
        configurations: {'topic1': createTestConfig()},
        currentScore: 75,
        maxScore: 100,
        scoreGrade: 'A',
        currentPartner: partner,
        practiceMode: true,
        upcomingMilestones: [milestone],
        topicsNeedingRefresh: const ['std_talk', 'birth_control'],
        consentMode: 'Healthy Consent',
      );

      expect(state.currentPartner, partner);
      expect(state.practiceMode, true);
      expect(state.upcomingMilestones.length, 1);
      expect(state.topicsNeedingRefresh.length, 2);
      expect(state.consentMode, 'Healthy Consent');
    });

    group('copyWith', () {
      test('copies with new configurations', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final newConfig = createTestConfig(topicId: 'new-topic');
        final copy = original.copyWith(
          configurations: {'new-topic': newConfig},
        );

        expect(copy.configurations.containsKey('new-topic'), true);
        expect(original.configurations, isEmpty);
      });

      test('copies with new currentScore', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final copy = original.copyWith(currentScore: 75);

        expect(copy.currentScore, 75);
        expect(original.currentScore, 50);
      });

      test('copies with new scoreGrade', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final copy = original.copyWith(scoreGrade: 'A+');

        expect(copy.scoreGrade, 'A+');
        expect(original.scoreGrade, 'B');
      });

      test('copies with new practiceMode', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final copy = original.copyWith(practiceMode: true);

        expect(copy.practiceMode, true);
        expect(original.practiceMode, false);
      });

      test('copies with new currentPartner', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final newPartner = createTestPartner(displayName: 'New Partner');
        final copy = original.copyWith(currentPartner: newPartner);

        expect(copy.currentPartner?.displayName, 'New Partner');
        expect(original.currentPartner, null);
      });

      test('copies with new consentMode', () {
        const original = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        final copy = original.copyWith(consentMode: 'Fast Bystander');

        expect(copy.consentMode, 'Fast Bystander');
        expect(original.consentMode, 'Complete Consent');
      });

      test('preserves other fields when copying single field', () {
        final partner = createTestPartner();
        final milestone = createTestMilestone();

        final original = ConsentSettingsLoaded(
          configurations: {'topic1': createTestConfig()},
          currentScore: 75,
          maxScore: 100,
          scoreGrade: 'A',
          currentPartner: partner,
          practiceMode: true,
          upcomingMilestones: [milestone],
          topicsNeedingRefresh: const ['std_talk'],
          consentMode: 'Healthy Consent',
        );

        final copy = original.copyWith(scoreGrade: 'A+');

        expect(copy.configurations.length, 1);
        expect(copy.currentScore, 75);
        expect(copy.maxScore, 100);
        expect(copy.currentPartner, partner);
        expect(copy.practiceMode, true);
        expect(copy.upcomingMilestones.length, 1);
        expect(copy.topicsNeedingRefresh.length, 1);
        expect(copy.consentMode, 'Healthy Consent');
      });
    });

    group('props', () {
      test('returns all fields for equality comparison', () {
        const state = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        expect(state.props.length, 10);
      });

      test('two states with same values are equal', () {
        const state1 = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        const state2 = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        expect(state1.props, state2.props);
      });

      test('two states with different scores are not equal', () {
        const state1 = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
        );

        const state2 = ConsentSettingsLoaded(
          configurations: {},
          currentScore: 75,
          maxScore: 100,
          scoreGrade: 'B',
        );

        expect(state1.props, isNot(state2.props));
      });
    });
  });

  group('ConsentSettingsError', () {
    test('creates with message', () {
      const state = ConsentSettingsError(message: 'Test error');
      expect(state.message, 'Test error');
    });

    test('props contains message', () {
      const state = ConsentSettingsError(message: 'Test error');
      expect(state.props, ['Test error']);
    });

    test('two errors with same message are equal', () {
      const error1 = ConsentSettingsError(message: 'Same error');
      const error2 = ConsentSettingsError(message: 'Same error');
      expect(error1.props, error2.props);
    });

    test('two errors with different messages are not equal', () {
      const error1 = ConsentSettingsError(message: 'Error 1');
      const error2 = ConsentSettingsError(message: 'Error 2');
      expect(error1.props, isNot(error2.props));
    });
  });

  group('ConsentSettingsPartnerChangeConfirmation', () {
    test('creates with required fields', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsPartnerChangeConfirmation(
        oldName: 'Old Partner',
        newName: 'New Partner',
        previousState: previousState,
      );

      expect(state.oldName, 'Old Partner');
      expect(state.newName, 'New Partner');
      expect(state.previousState, previousState);
    });

    test('props contains all fields', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsPartnerChangeConfirmation(
        oldName: 'Old',
        newName: 'New',
        previousState: previousState,
      );

      expect(state.props.length, 3);
    });
  });

  group('ConsentSettingsFirstKissDateCollection', () {
    test('creates with required fields', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsFirstKissDateCollection(
        partnerName: 'Partner',
        previousState: previousState,
      );

      expect(state.partnerName, 'Partner');
      expect(state.previousState, previousState);
    });

    test('props contains partnerName and previousState', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsFirstKissDateCollection(
        partnerName: 'Partner',
        previousState: previousState,
      );

      expect(state.props.length, 2);
    });
  });

  group('ConsentSettingsMilestoneAchieved', () {
    test('creates with required fields', () {
      final milestone = createTestMilestone();
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      final state = ConsentSettingsMilestoneAchieved(
        milestone: milestone,
        previousState: previousState,
      );

      expect(state.milestone, milestone);
      expect(state.previousState, previousState);
    });

    test('props contains milestone and previousState', () {
      final milestone = createTestMilestone();
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      final state = ConsentSettingsMilestoneAchieved(
        milestone: milestone,
        previousState: previousState,
      );

      expect(state.props.length, 2);
    });
  });

  group('ConsentSettingsNavigatingToTopic', () {
    test('creates with required fields', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsNavigatingToTopic(
        topicId: 'std_talk',
        previousState: previousState,
      );

      expect(state.topicId, 'std_talk');
      expect(state.previousState, previousState);
    });

    test('props contains topicId and previousState', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsNavigatingToTopic(
        topicId: 'birth_control',
        previousState: previousState,
      );

      expect(state.props.length, 2);
    });
  });

  group('ConsentSettingsSnapshotCreated', () {
    test('creates with required fields', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsSnapshotCreated(
        snapshot: '{"key": "value"}',
        previousState: previousState,
      );

      expect(state.snapshot, '{"key": "value"}');
      expect(state.previousState, previousState);
    });

    test('props contains snapshot and previousState', () {
      const previousState = ConsentSettingsLoaded(
        configurations: {},
        currentScore: 50,
        maxScore: 100,
        scoreGrade: 'B',
      );

      const state = ConsentSettingsSnapshotCreated(
        snapshot: '{}',
        previousState: previousState,
      );

      expect(state.props.length, 2);
    });
  });

  group('Score Grades', () {
    test('common grade values are valid strings', () {
      const grades = [
        'A+',
        'A',
        'A-',
        'B+',
        'B',
        'B-',
        'C+',
        'C',
        'C-',
        'D',
        'F',
      ];

      for (final grade in grades) {
        final state = ConsentSettingsLoaded(
          configurations: const {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: grade,
        );
        expect(state.scoreGrade, grade);
      }
    });
  });

  group('Consent Modes', () {
    test('all consent modes are valid strings', () {
      const modes = ['Fast Bystander', 'Complete Consent', 'Healthy Consent'];

      for (final mode in modes) {
        final state = ConsentSettingsLoaded(
          configurations: const {},
          currentScore: 50,
          maxScore: 100,
          scoreGrade: 'B',
          consentMode: mode,
        );
        expect(state.consentMode, mode);
      }
    });
  });
}
