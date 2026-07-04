// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/service/experience_preferences_repository.dart';

void main() {
  late SafewordDatabase database;
  late ExperiencePreferencesRepository repository;
  late int partnerId;
  final now = DateTime(2026, 6, 10, 21);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ExperiencePreferencesRepository(database, clock: () => now);
    await database.customStatement(
      'INSERT INTO users (user_id, user_state, first_name, last_name, '
      'display_name, age, date_of_birth, gender, email, created_at, '
      "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
      "'2000-01-01', 'OTHER', 'a@b.com', '2026-06-10', '2026-06-10')",
    );
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-0001', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
  });

  tearDown(() async {
    await database.close();
  });

  group('user preferences', () {
    test('defaults: undisclosed orientation, conservative division', () async {
      expect(await repository.userOrientation(), Orientation.undisclosed);
      expect(await repository.userDivision(), ExperienceDivision.conservative);
    });

    test('orientation and division round-trip', () async {
      await repository.setUserOrientation(Orientation.lesbian);
      await repository.setUserDivision(ExperienceDivision.liberal);

      expect(await repository.userOrientation(), Orientation.lesbian);
      expect(await repository.userDivision(), ExperienceDivision.liberal);
    });

    test('prefer-not-to-say is storable and honored', () async {
      await repository.setUserOrientation(Orientation.lesbian);
      await repository.setUserOrientation(Orientation.undisclosed);
      expect(await repository.userOrientation(), Orientation.undisclosed);
    });
  });

  group('partner-stated division', () {
    test('never disclosed reads as null and unverified', () async {
      final stated = await repository.partnerDivision(partnerId: partnerId);
      expect(stated.division, isNull);
      expect(stated.verified, isFalse);
    });

    test('sealed-channel disclosure records verified', () async {
      await repository.recordPartnerDivision(
        partnerId: partnerId,
        division: ExperienceDivision.centripetal,
        verified: true,
      );
      final stated = await repository.partnerDivision(partnerId: partnerId);
      expect(stated.division, ExperienceDivision.centripetal);
      expect(stated.verified, isTrue);
    });

    test('manual "as told to you" records unverified', () async {
      await repository.recordPartnerDivision(
        partnerId: partnerId,
        division: ExperienceDivision.libertine,
        verified: false,
      );
      final stated = await repository.partnerDivision(partnerId: partnerId);
      expect(stated.division, ExperienceDivision.libertine);
      expect(stated.verified, isFalse);
    });

    test('partner gender stores, clears, and never crashes on null', () async {
      await repository.setPartnerGender(partnerId: partnerId, gender: 'FEMALE');
      expect(await repository.partnerGender(partnerId: partnerId), 'FEMALE');

      await repository.setPartnerGender(partnerId: partnerId, gender: null);
      expect(await repository.partnerGender(partnerId: partnerId), isNull);
    });
  });

  group('effective division (conservative mixture)', () {
    test('undisclosed partner narrows to conservative', () async {
      await repository.setUserDivision(ExperienceDivision.libertine);
      expect(
        await repository.effectiveDivision(partnerId: partnerId),
        ExperienceDivision.conservative,
      );
    });

    test('the more conservative side always wins', () async {
      await repository.setUserDivision(ExperienceDivision.liberal);
      await repository.recordPartnerDivision(
        partnerId: partnerId,
        division: ExperienceDivision.centripetal,
        verified: true,
      );
      expect(
        await repository.effectiveDivision(partnerId: partnerId),
        ExperienceDivision.centripetal,
      );

      await repository.setUserDivision(ExperienceDivision.conservative);
      expect(
        await repository.effectiveDivision(partnerId: partnerId),
        ExperienceDivision.conservative,
      );
    });
  });
}
