// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/relationship_milestone.dart';

void main() {
  group('RelationshipMilestone', () {
    final now = DateTime.now();
    final futureDate = now.add(const Duration(days: 30));
    final pastDate = now.subtract(const Duration(days: 30));

    group('Construction', () {
      test('creates with required fields only', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.firstWeek,
          milestoneDate: now,
        );

        expect(milestone.partnerId, 1);
        expect(milestone.milestoneType, MilestoneType.firstWeek);
        expect(milestone.milestoneDate, now);
        expect(milestone.milestoneId, isNull);
        expect(milestone.description, isNull);
        expect(milestone.achievedAt, isNull);
        expect(milestone.celebrated, false);
        expect(milestone.celebrationData, isNull);
        expect(milestone.userId, isNull);
        expect(milestone.isCelebrated, false);
      });

      test('creates with all fields', () {
        final celebrationData = {'confetti': true, 'message': 'Congrats!'};
        final milestone = RelationshipMilestone(
          milestoneId: 42,
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now,
          description: 'One month together',
          achievedAt: now,
          celebrated: true,
          celebrationData: celebrationData,
          userId: 'user-123',
          isCelebrated: true,
        );

        expect(milestone.milestoneId, 42);
        expect(milestone.description, 'One month together');
        expect(milestone.achievedAt, now);
        expect(milestone.celebrated, true);
        expect(milestone.celebrationData, celebrationData);
        expect(milestone.userId, 'user-123');
        expect(milestone.isCelebrated, true);
      });
    });

    group('isUpcoming', () {
      test('returns true for future date without achievedAt', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: futureDate,
        );

        expect(milestone.isUpcoming, true);
      });

      test('returns false for past date without achievedAt', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: pastDate,
        );

        expect(milestone.isUpcoming, false);
      });

      test('returns false when achievedAt is set', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: futureDate,
          achievedAt: now,
        );

        expect(milestone.isUpcoming, false);
      });
    });

    group('isDue', () {
      test('returns true for past date without achievedAt', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: pastDate,
        );

        expect(milestone.isDue, true);
      });

      test('returns false for future date without achievedAt', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: futureDate,
        );

        expect(milestone.isDue, false);
      });

      test('returns false when achievedAt is set', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: pastDate,
          achievedAt: now,
        );

        expect(milestone.isDue, false);
      });
    });

    group('daysUntil', () {
      test('returns positive days for future milestone', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now.add(const Duration(days: 10)),
        );

        expect(milestone.daysUntil, greaterThanOrEqualTo(9));
        expect(milestone.daysUntil, lessThanOrEqualTo(10));
      });

      test('returns negative days for past milestone', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now.subtract(const Duration(days: 10)),
        );

        expect(milestone.daysUntil, lessThanOrEqualTo(-9));
        expect(milestone.daysUntil, greaterThanOrEqualTo(-11));
      });

      test('returns 0 or near 0 for today milestone', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now,
        );

        expect(milestone.daysUntil, inInclusiveRange(-1, 0));
      });
    });

    group('fromDatabase', () {
      test('parses minimal database data', () {
        final data = {
          'partner_id': 1,
          'milestone_type': 'firstWeek',
          'milestone_date': now.toIso8601String(),
          'celebrated': 0,
          'is_celebrated': 0,
        };

        final milestone = RelationshipMilestone.fromDatabase(data);

        expect(milestone.partnerId, 1);
        expect(milestone.milestoneType, 'firstWeek');
        expect(milestone.celebrated, false);
        expect(milestone.isCelebrated, false);
      });

      test('parses full database data', () {
        final celebrationData = {'effect': 'fireworks'};
        final data = {
          'milestone_id': 99,
          'partner_id': 42,
          'milestone_type': 'oneYear',
          'milestone_date': now.toIso8601String(),
          'description': 'First anniversary',
          'achieved_at': now.toIso8601String(),
          'celebrated': 1,
          'celebration_data': jsonEncode(celebrationData),
          'user_id': 'user-abc',
          'is_celebrated': 1,
        };

        final milestone = RelationshipMilestone.fromDatabase(data);

        expect(milestone.milestoneId, 99);
        expect(milestone.partnerId, 42);
        expect(milestone.milestoneType, 'oneYear');
        expect(milestone.description, 'First anniversary');
        expect(milestone.achievedAt, isNotNull);
        expect(milestone.celebrated, true);
        expect(milestone.celebrationData, celebrationData);
        expect(milestone.userId, 'user-abc');
        expect(milestone.isCelebrated, true);
      });

      test('handles null optional fields', () {
        final data = {
          'partner_id': 1,
          'milestone_type': 'firstSession',
          'milestone_date': now.toIso8601String(),
          'celebrated': 0,
          'is_celebrated': 0,
          'milestone_id': null,
          'description': null,
          'achieved_at': null,
          'celebration_data': null,
          'user_id': null,
        };

        final milestone = RelationshipMilestone.fromDatabase(data);

        expect(milestone.milestoneId, isNull);
        expect(milestone.description, isNull);
        expect(milestone.achievedAt, isNull);
        expect(milestone.celebrationData, isNull);
        expect(milestone.userId, isNull);
      });
    });

    group('toDatabase', () {
      test('converts to database map correctly', () {
        final milestone = RelationshipMilestone(
          milestoneId: 5,
          partnerId: 10,
          milestoneType: MilestoneType.threeMonth,
          milestoneDate: now,
          description: 'Three months',
          userId: 'user-xyz',
        );

        final dbMap = milestone.toDatabase();

        expect(dbMap['milestone_id'], 5);
        expect(dbMap['partner_id'], 10);
        expect(dbMap['milestone_type'], MilestoneType.threeMonth);
        expect(dbMap['description'], 'Three months');
        expect(dbMap['user_id'], 'user-xyz');
        expect(dbMap['celebrated'], 0);
        expect(dbMap['is_celebrated'], 0);
      });

      test('serializes celebration data as JSON', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.perfectScore,
          milestoneDate: now,
          celebrated: true,
          celebrationData: {'stars': 5, 'badge': 'gold'},
        );

        final dbMap = milestone.toDatabase();

        expect(dbMap['celebrated'], 1);
        expect(dbMap['celebration_data'], isA<String>());
        expect(
          jsonDecode(dbMap['celebration_data'] as String),
          {'stars': 5, 'badge': 'gold'},
        );
      });

      test('handles null dates correctly', () {
        final milestone = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.firstWeek,
          milestoneDate: now,
        );

        final dbMap = milestone.toDatabase();

        expect(dbMap['achieved_at'], isNull);
      });
    });

    group('copyWith', () {
      test('creates copy with updated milestoneType', () {
        final original = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now,
        );

        final copy = original.copyWith(milestoneType: MilestoneType.twoMonth);

        expect(original.milestoneType, MilestoneType.oneMonth);
        expect(copy.milestoneType, MilestoneType.twoMonth);
        expect(copy.partnerId, original.partnerId);
      });

      test('creates copy with updated achievedAt', () {
        final original = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now,
        );

        final copy = original.copyWith(achievedAt: now);

        expect(original.achievedAt, isNull);
        expect(copy.achievedAt, now);
      });

      test('creates copy with updated celebrated status', () {
        final original = RelationshipMilestone(
          partnerId: 1,
          milestoneType: MilestoneType.oneMonth,
          milestoneDate: now,
        );

        final copy = original.copyWith(celebrated: true, isCelebrated: true);

        expect(original.celebrated, false);
        expect(original.isCelebrated, false);
        expect(copy.celebrated, true);
        expect(copy.isCelebrated, true);
      });

      test('preserves unchanged fields', () {
        final original = RelationshipMilestone(
          milestoneId: 42,
          partnerId: 10,
          milestoneType: MilestoneType.oneYear,
          milestoneDate: now,
          description: 'Original description',
          userId: 'user-123',
        );

        final copy = original.copyWith(description: 'New description');

        expect(copy.milestoneId, 42);
        expect(copy.partnerId, 10);
        expect(copy.milestoneType, MilestoneType.oneYear);
        expect(copy.userId, 'user-123');
        expect(copy.description, 'New description');
      });
    });

    group('Round-trip Database Conversion', () {
      test('toDatabase then fromDatabase preserves data', () {
        final original = RelationshipMilestone(
          milestoneId: 100,
          partnerId: 50,
          milestoneType: MilestoneType.sixMonth,
          milestoneDate: DateTime.utc(2025, 6, 15),
          description: 'Six month anniversary',
          achievedAt: DateTime.utc(2025, 6, 15, 12, 0),
          celebrated: true,
          celebrationData: {'type': 'special'},
          userId: 'roundtrip-user',
          isCelebrated: true,
        );

        final dbMap = original.toDatabase();
        final restored = RelationshipMilestone.fromDatabase(dbMap);

        expect(restored.milestoneId, original.milestoneId);
        expect(restored.partnerId, original.partnerId);
        expect(restored.milestoneType, original.milestoneType);
        expect(restored.description, original.description);
        expect(restored.celebrated, original.celebrated);
        expect(restored.isCelebrated, original.isCelebrated);
        expect(restored.userId, original.userId);
      });
    });
  });

  group('MilestoneType', () {
    group('Time-based milestones', () {
      test('firstWeek constant is correct', () {
        expect(MilestoneType.firstWeek, 'firstWeek');
      });

      test('oneMonth constant is correct', () {
        expect(MilestoneType.oneMonth, 'oneMonth');
      });

      test('twoMonth constant is correct', () {
        expect(MilestoneType.twoMonth, 'twoMonth');
      });

      test('threeMonth constant is correct', () {
        expect(MilestoneType.threeMonth, 'threeMonth');
      });

      test('fourMonth constant is correct', () {
        expect(MilestoneType.fourMonth, 'fourMonth');
      });

      test('fiveMonth constant is correct', () {
        expect(MilestoneType.fiveMonth, 'fiveMonth');
      });

      test('sixMonth constant is correct', () {
        expect(MilestoneType.sixMonth, 'sixMonth');
      });

      test('oneYear constant is correct', () {
        expect(MilestoneType.oneYear, 'oneYear');
      });

      test('twoYear constant is correct', () {
        expect(MilestoneType.twoYear, 'twoYear');
      });

      test('threeYear constant is correct', () {
        expect(MilestoneType.threeYear, 'threeYear');
      });

      test('fiveYear constant is correct', () {
        expect(MilestoneType.fiveYear, 'fiveYear');
      });

      test('tenYear constant is correct', () {
        expect(MilestoneType.tenYear, 'tenYear');
      });
    });

    group('Session-based milestones', () {
      test('firstSession constant is correct', () {
        expect(MilestoneType.firstSession, 'firstSession');
      });

      test('tenthSession constant is correct', () {
        expect(MilestoneType.tenthSession, 'tenthSession');
      });

      test('fiftiethSession constant is correct', () {
        expect(MilestoneType.fiftiethSession, 'fiftiethSession');
      });

      test('hundredthSession constant is correct', () {
        expect(MilestoneType.hundredthSession, 'hundredthSession');
      });
    });

    group('Achievement milestones', () {
      test('perfectScore constant is correct', () {
        expect(MilestoneType.perfectScore, 'perfectScore');
      });

      test('consistentHigh constant is correct', () {
        expect(MilestoneType.consistentHigh, 'consistentHigh');
      });
    });
  });
}
