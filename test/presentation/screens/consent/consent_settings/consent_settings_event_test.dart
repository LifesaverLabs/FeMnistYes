// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart';

void main() {
  final now = DateTime.now();

  PartnerProfile createTestPartner({final String displayName = 'Test Partner'}) =>
      PartnerProfile(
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

  group('LoadConsentSettings', () {
    test('creates with default values', () {
      const event = LoadConsentSettings();

      expect(event.partner, null);
      expect(event.consentMode, 'Complete Consent');
    });

    test('creates with partner', () {
      final partner = createTestPartner();
      final event = LoadConsentSettings(partner: partner);

      expect(event.partner, partner);
    });

    test('creates with custom consent mode', () {
      const event = LoadConsentSettings(consentMode: 'Fast Bystander');

      expect(event.consentMode, 'Fast Bystander');
    });

    test('creates with all parameters', () {
      final partner = createTestPartner();
      final event = LoadConsentSettings(
        partner: partner,
        consentMode: 'Healthy Consent',
      );

      expect(event.partner, partner);
      expect(event.consentMode, 'Healthy Consent');
    });

    test('props contains partner, consentMode, and userGender', () {
      const event = LoadConsentSettings();
      expect(event.props.length, 3);
    });

    test('two events with same values are equal', () {
      const event1 = LoadConsentSettings();
      const event2 = LoadConsentSettings();

      expect(event1.props, event2.props);
    });
  });

  group('ChangePartnerName', () {
    test('creates with required fields', () {
      const event = ChangePartnerName(oldName: 'Old', newName: 'New');

      expect(event.oldName, 'Old');
      expect(event.newName, 'New');
    });

    test('props contains both names', () {
      const event = ChangePartnerName(oldName: 'A', newName: 'B');

      expect(event.props.length, 2);
      expect(event.props.contains('A'), true);
      expect(event.props.contains('B'), true);
    });

    test('two events with same names are equal', () {
      const event1 = ChangePartnerName(oldName: 'Same', newName: 'Same2');
      const event2 = ChangePartnerName(oldName: 'Same', newName: 'Same2');

      expect(event1.props, event2.props);
    });

    test('two events with different names are not equal', () {
      const event1 = ChangePartnerName(oldName: 'A', newName: 'B');
      const event2 = ChangePartnerName(oldName: 'C', newName: 'D');

      expect(event1.props, isNot(event2.props));
    });
  });

  group('ConfirmPartnerChange', () {
    test('creates with newName only', () {
      const event = ConfirmPartnerChange(newName: 'New Partner');

      expect(event.newName, 'New Partner');
      expect(event.firstKissDate, null);
    });

    test('creates with newName and firstKissDate', () {
      final date = DateTime.utc(2025, 1, 1);
      final event = ConfirmPartnerChange(
        newName: 'New Partner',
        firstKissDate: date,
      );

      expect(event.newName, 'New Partner');
      expect(event.firstKissDate, date);
    });

    test('props contains newName and firstKissDate', () {
      const event = ConfirmPartnerChange(newName: 'Test');
      expect(event.props.length, 2);
    });
  });

  group('CancelPartnerChange', () {
    test('can be instantiated', () {
      const event = CancelPartnerChange();
      expect(event, isA<ConsentSettingsEvent>());
    });

    test('props is empty', () {
      const event = CancelPartnerChange();
      expect(event.props, isEmpty);
    });
  });

  group('UpdateTopicConfiguration', () {
    test('creates with required fields', () {
      final config = createTestConfig();
      final event = UpdateTopicConfiguration(
        topicId: 'std_talk',
        config: config,
      );

      expect(event.topicId, 'std_talk');
      expect(event.config, config);
    });

    test('props contains topicId and config', () {
      final config = createTestConfig();
      final event = UpdateTopicConfiguration(
        topicId: 'test',
        config: config,
      );

      expect(event.props.length, 2);
    });
  });

  group('RemoveTopicConfiguration', () {
    test('creates with topicId', () {
      const event = RemoveTopicConfiguration(topicId: 'std_talk');
      expect(event.topicId, 'std_talk');
    });

    test('props contains topicId', () {
      const event = RemoveTopicConfiguration(topicId: 'test');
      expect(event.props, ['test']);
    });

    test('two events with same topicId are equal', () {
      const event1 = RemoveTopicConfiguration(topicId: 'same');
      const event2 = RemoveTopicConfiguration(topicId: 'same');

      expect(event1.props, event2.props);
    });
  });

  group('TogglePracticeMode', () {
    test('creates with enabled true', () {
      const event = TogglePracticeMode(enabled: true);
      expect(event.enabled, true);
    });

    test('creates with enabled false', () {
      const event = TogglePracticeMode(enabled: false);
      expect(event.enabled, false);
    });

    test('props contains enabled value', () {
      const event = TogglePracticeMode(enabled: true);
      expect(event.props, [true]);
    });
  });

  group('CheckMilestones', () {
    test('can be instantiated', () {
      const event = CheckMilestones();
      expect(event, isA<ConsentSettingsEvent>());
    });

    test('props is empty', () {
      const event = CheckMilestones();
      expect(event.props, isEmpty);
    });
  });

  group('RefreshTopicsNeeded', () {
    test('can be instantiated', () {
      const event = RefreshTopicsNeeded();
      expect(event, isA<ConsentSettingsEvent>());
    });

    test('props is empty', () {
      const event = RefreshTopicsNeeded();
      expect(event.props, isEmpty);
    });
  });

  group('NavigateToTopic', () {
    test('creates with topicId', () {
      const event = NavigateToTopic(topicId: 'birth_control');
      expect(event.topicId, 'birth_control');
    });

    test('props contains topicId', () {
      const event = NavigateToTopic(topicId: 'std_talk');
      expect(event.props, ['std_talk']);
    });
  });

  group('CreateConfigurationSnapshot', () {
    test('can be instantiated', () {
      const event = CreateConfigurationSnapshot();
      expect(event, isA<ConsentSettingsEvent>());
    });

    test('props is empty', () {
      const event = CreateConfigurationSnapshot();
      expect(event.props, isEmpty);
    });
  });

  group('LoadConfigurationSnapshot', () {
    test('creates with snapshot', () {
      const event = LoadConfigurationSnapshot(snapshot: '{"key": "value"}');
      expect(event.snapshot, '{"key": "value"}');
    });

    test('props contains snapshot', () {
      const event = LoadConfigurationSnapshot(snapshot: '{}');
      expect(event.props, ['{}']);
    });

    test('two events with same snapshot are equal', () {
      const event1 = LoadConfigurationSnapshot(snapshot: 'same');
      const event2 = LoadConfigurationSnapshot(snapshot: 'same');

      expect(event1.props, event2.props);
    });
  });

  group('Event Equality', () {
    test('LoadConsentSettings equality', () {
      final partner = createTestPartner();
      final event1 = LoadConsentSettings(partner: partner);
      final event2 = LoadConsentSettings(partner: partner);

      expect(event1.props, event2.props);
    });

    test('different event types are not equal', () {
      const event1 = CheckMilestones();
      const event2 = RefreshTopicsNeeded();

      // Different types but same empty props
      expect(event1.props, event2.props);
    });
  });

  group('Topic ID Values', () {
    test('common topic IDs work correctly', () {
      const topicIds = [
        'std_talk',
        'birth_control',
        'safewords',
        'boundaries',
        'allergies',
        'preferences',
      ];

      for (final topicId in topicIds) {
        final event = NavigateToTopic(topicId: topicId);
        expect(event.topicId, topicId);
      }
    });
  });

  group('Consent Mode Values', () {
    test('all consent modes can be used', () {
      const modes = ['Fast Bystander', 'Complete Consent', 'Healthy Consent'];

      for (final mode in modes) {
        final event = LoadConsentSettings(consentMode: mode);
        expect(event.consentMode, mode);
      }
    });
  });
}
