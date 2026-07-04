// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/consent_topic_config.dart';

void main() {
  group('ConsentTopicConfig', () {
    final now = DateTime.now();

    group('Construction', () {
      test('creates with required fields only', () {
        final config = ConsentTopicConfig(
          topicId: 'birth_control',
          partnerId: 1,
          configData: {'method': 'condom'},
          summary: 'Using condoms',
          scoreContribution: 10,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.topicId, 'birth_control');
        expect(config.partnerId, 1);
        expect(config.configData, {'method': 'condom'});
        expect(config.summary, 'Using condoms');
        expect(config.scoreContribution, 10);
        expect(config.version, 1);
        expect(config.completedAt, isNull);
        expect(config.refreshIntervalDays, isNull);
        expect(config.isRequired, false);
        expect(config.displayOrder, 100);
        expect(config.userId, isNull);
      });

      test('creates with all fields', () {
        final completedAt = now.subtract(const Duration(days: 5));
        final config = ConsentTopicConfig(
          topicId: 'std_testing',
          partnerId: 2,
          configData: {'lastTest': '2025-01-01'},
          summary: 'Tested negative',
          completedAt: completedAt,
          scoreContribution: 15,
          version: 2,
          createdAt: now,
          updatedAt: now,
          refreshIntervalDays: 90,
          isRequired: true,
          displayOrder: 5,
          userId: 'user-123',
        );

        expect(config.completedAt, completedAt);
        expect(config.refreshIntervalDays, 90);
        expect(config.isRequired, true);
        expect(config.displayOrder, 5);
        expect(config.userId, 'user-123');
      });
    });

    group('isValid', () {
      test('returns true when configData is not empty', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.isValid(), true);
      });

      test('returns false when configData is empty', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.isValid(), false);
      });
    });

    group('needsRefresh', () {
      test('returns false when refreshIntervalDays is null', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
          completedAt: now.subtract(const Duration(days: 100)),
        );

        expect(config.needsRefresh(), false);
      });

      test('returns false when completedAt is null', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
          refreshIntervalDays: 90,
        );

        expect(config.needsRefresh(), false);
      });

      test('returns true when days since completion exceeds interval', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
          completedAt: now.subtract(const Duration(days: 100)),
          refreshIntervalDays: 90,
        );

        expect(config.needsRefresh(), true);
      });

      test(
        'returns false when days since completion is less than interval',
        () {
          final config = ConsentTopicConfig(
            topicId: 'test',
            partnerId: 1,
            configData: {'key': 'value'},
            summary: 'Test',
            scoreContribution: 5,
            version: 1,
            createdAt: now,
            updatedAt: now,
            completedAt: now.subtract(const Duration(days: 30)),
            refreshIntervalDays: 90,
          );

          expect(config.needsRefresh(), false);
        },
      );

      test('returns true when days equals interval exactly', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
          completedAt: now.subtract(const Duration(days: 90)),
          refreshIntervalDays: 90,
        );

        expect(config.needsRefresh(), true);
      });
    });

    group('fromDatabase', () {
      test('parses minimal database data', () {
        final data = {
          'topic_id': 'ground_rules',
          'partner_id': 1,
          'config_data': jsonEncode({'rule1': true}),
          'config_summary': 'Ground rules set',
          'score_contribution': 8,
          'version': 1,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'is_required': 0,
          'display_order': 100,
        };

        final config = ConsentTopicConfig.fromDatabase(data);

        expect(config.topicId, 'ground_rules');
        expect(config.partnerId, 1);
        expect(config.configData, {'rule1': true});
        expect(config.summary, 'Ground rules set');
        expect(config.scoreContribution, 8);
        expect(config.isRequired, false);
      });

      test('parses full database data', () {
        final completedAt = now.subtract(const Duration(days: 10));
        final data = {
          'topic_id': 'std_talk',
          'partner_id': 42,
          'config_data': jsonEncode({'discussed': true, 'results': 'negative'}),
          'config_summary': 'STD discussion completed',
          'completed_at': completedAt.toIso8601String(),
          'score_contribution': 20,
          'version': 3,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'refresh_interval_days': 180,
          'is_required': 1,
          'display_order': 2,
          'user_id': 'user-abc',
        };

        final config = ConsentTopicConfig.fromDatabase(data);

        expect(config.partnerId, 42);
        expect(config.configData['discussed'], true);
        expect(config.refreshIntervalDays, 180);
        expect(config.isRequired, true);
        expect(config.displayOrder, 2);
        expect(config.userId, 'user-abc');
        expect(config.version, 3);
      });

      test('handles null optional fields', () {
        final data = {
          'topic_id': 'test',
          'partner_id': 1,
          'config_data': jsonEncode({'key': 'value'}),
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'config_summary': null,
          'completed_at': null,
          'score_contribution': null,
          'version': null,
          'refresh_interval_days': null,
          'is_required': 0,
          'display_order': null,
          'user_id': null,
        };

        final config = ConsentTopicConfig.fromDatabase(data);

        expect(config.summary, '');
        expect(config.completedAt, isNull);
        expect(config.scoreContribution, 0);
        expect(config.version, 1);
        expect(config.displayOrder, 100);
      });
    });

    group('toDatabase', () {
      test('converts to database map correctly', () {
        final config = ConsentTopicConfig(
          topicId: 'sobriety',
          partnerId: 5,
          configData: {'level': 'sober'},
          summary: 'Both sober',
          scoreContribution: 12,
          version: 2,
          createdAt: now,
          updatedAt: now,
          isRequired: true,
          displayOrder: 3,
          userId: 'user-xyz',
        );

        final dbMap = config.toDatabase();

        expect(dbMap['topic_id'], 'sobriety');
        expect(dbMap['partner_id'], 5);
        expect(dbMap['config_summary'], 'Both sober');
        expect(dbMap['score_contribution'], 12);
        expect(dbMap['version'], 2);
        expect(dbMap['is_required'], 1);
        expect(dbMap['display_order'], 3);
        expect(dbMap['user_id'], 'user-xyz');
      });

      test('serializes configData as JSON', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {
            'nested': {'key': 'value'},
            'array': [1, 2, 3],
          },
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final dbMap = config.toDatabase();

        expect(dbMap['config_data'], isA<String>());
        final decoded =
            jsonDecode(dbMap['config_data'] as String) as Map<String, dynamic>;
        expect((decoded['nested'] as Map<String, dynamic>)['key'], 'value');
        expect(decoded['array'], [1, 2, 3]);
      });

      test('converts boolean isRequired to integer', () {
        final configTrue = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
          isRequired: true,
        );

        final configFalse = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(configTrue.toDatabase()['is_required'], 1);
        expect(configFalse.toDatabase()['is_required'], 0);
      });
    });

    group('copyWith', () {
      test('creates copy with updated topicId', () {
        final original = ConsentTopicConfig(
          topicId: 'original',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Original',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final copy = original.copyWith(topicId: 'updated');

        expect(original.topicId, 'original');
        expect(copy.topicId, 'updated');
      });

      test('creates copy with updated configData', () {
        final original = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'old': 'data'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final copy = original.copyWith(configData: {'new': 'data'});

        expect(original.configData, {'old': 'data'});
        expect(copy.configData, {'new': 'data'});
      });

      test('creates copy with updated scoreContribution', () {
        final original = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final copy = original.copyWith(scoreContribution: 15);

        expect(original.scoreContribution, 5);
        expect(copy.scoreContribution, 15);
      });

      test('creates copy with updated completedAt', () {
        final original = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final completedAt = now;
        final copy = original.copyWith(completedAt: completedAt);

        expect(original.completedAt, isNull);
        expect(copy.completedAt, completedAt);
      });

      test('preserves unchanged fields', () {
        final original = ConsentTopicConfig(
          topicId: 'preserve',
          partnerId: 42,
          configData: {'original': true},
          summary: 'Original summary',
          scoreContribution: 10,
          version: 5,
          createdAt: now,
          updatedAt: now,
          refreshIntervalDays: 60,
          isRequired: true,
          displayOrder: 1,
          userId: 'user-preserve',
        );

        final copy = original.copyWith(summary: 'New summary');

        expect(copy.topicId, 'preserve');
        expect(copy.partnerId, 42);
        expect(copy.configData, {'original': true});
        expect(copy.scoreContribution, 10);
        expect(copy.version, 5);
        expect(copy.refreshIntervalDays, 60);
        expect(copy.isRequired, true);
        expect(copy.displayOrder, 1);
        expect(copy.userId, 'user-preserve');
        expect(copy.summary, 'New summary');
      });

      test('increments version when updating', () {
        final original = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        final copy = original.copyWith(version: original.version + 1);

        expect(original.version, 1);
        expect(copy.version, 2);
      });
    });

    group('Round-trip Database Conversion', () {
      test('toDatabase then fromDatabase preserves data', () {
        final completedAt = DateTime.utc(2025, 3, 15, 10, 30);
        final original = ConsentTopicConfig(
          topicId: 'roundtrip_topic',
          partnerId: 99,
          configData: {
            'setting1': 'value1',
            'nested': {'inner': true},
            'list': [1, 2, 3],
          },
          summary: 'Round trip summary',
          completedAt: completedAt,
          scoreContribution: 25,
          version: 7,
          createdAt: now,
          updatedAt: now,
          refreshIntervalDays: 120,
          isRequired: true,
          displayOrder: 15,
          userId: 'roundtrip-user',
        );

        final dbMap = original.toDatabase();
        final restored = ConsentTopicConfig.fromDatabase(dbMap);

        expect(restored.topicId, original.topicId);
        expect(restored.partnerId, original.partnerId);
        expect(restored.configData['setting1'], 'value1');
        expect(
          (restored.configData['nested'] as Map<String, dynamic>)['inner'],
          true,
        );
        expect(restored.configData['list'], [1, 2, 3]);
        expect(restored.summary, original.summary);
        expect(restored.scoreContribution, original.scoreContribution);
        expect(restored.version, original.version);
        expect(restored.refreshIntervalDays, original.refreshIntervalDays);
        expect(restored.isRequired, original.isRequired);
        expect(restored.displayOrder, original.displayOrder);
        expect(restored.userId, original.userId);
      });
    });

    group('Edge Cases', () {
      test('handles empty summary', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: '',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.summary, '');
      });

      test('handles zero score contribution', () {
        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: {'key': 'value'},
          summary: 'Test',
          scoreContribution: 0,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.scoreContribution, 0);
      });

      test('handles large configData', () {
        final largeData = <String, dynamic>{};
        for (var i = 0; i < 100; i++) {
          largeData['key_$i'] = 'value_$i';
        }

        final config = ConsentTopicConfig(
          topicId: 'test',
          partnerId: 1,
          configData: largeData,
          summary: 'Test',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.configData.length, 100);
        expect(config.isValid(), true);
      });

      test('handles special characters in strings', () {
        final config = ConsentTopicConfig(
          topicId: 'test_🎉_émoji',
          partnerId: 1,
          configData: {'message': 'Hello, 世界! 🌍'},
          summary: 'Test with émojis 🎊',
          scoreContribution: 5,
          version: 1,
          createdAt: now,
          updatedAt: now,
        );

        expect(config.topicId, contains('🎉'));
        expect(config.configData['message'], contains('世界'));
        expect(config.summary, contains('🎊'));
      });
    });
  });
}
