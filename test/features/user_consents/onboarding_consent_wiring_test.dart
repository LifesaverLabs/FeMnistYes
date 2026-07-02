// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ConsentDocument, ConsentType, UserConsent;
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_gate_service.dart';
import 'package:safeword/features/user_consents/domain/consent_rekey.dart';
import 'package:safeword/features/user_consents/domain/provisional_consent_subject.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProvisionalConsentSubject (APP-310 FR-2)', () {
    test('obtain mints once and stays stable across calls', () async {
      SharedPreferences.setMockInitialValues({});
      final subject = ProvisionalConsentSubject();

      final first = await subject.obtain();
      final second = await subject.obtain();

      expect(first, isNotEmpty);
      expect(second, first);
      expect(await subject.peek(), first);
    });

    test('clear forgets the provisional id', () async {
      SharedPreferences.setMockInitialValues({});
      final subject = ProvisionalConsentSubject();
      await subject.obtain();

      await subject.clear();

      expect(await subject.peek(), isNull);
    });
  });

  group('ConsentRekey.afterProfileCreated (APP-310 FR-2)', () {
    late SafewordDatabase database;
    late ConsentRepositoryImpl repository;
    late ConsentGateService gate;

    setUp(() {
      database = SafewordDatabase(NativeDatabase.memory());
      DriftDatabaseHelper.setTestDatabase(database);
      repository = ConsentRepositoryImpl();
      gate = ConsentGateService(repository: repository);
    });

    tearDown(() async {
      await database.close();
    });

    Future<void> acceptMandatoryAs(final String subjectId) async {
      await gate.mandatoryConsentsCurrent(subjectId); // seed documents
      for (final typeId in ConsentGateService.gatedTypes) {
        final document = await repository.getCurrentDocument(typeId);
        await repository.recordConsent(
          UserConsent(
            consentId: 'c-${typeId.value}',
            userId: subjectId,
            documentId: document!.documentId,
            action: ConsentAction.accepted,
            timestamp: DateTime(2026, 7, 2, 9),
            method: ConsentMethod.button,
          ),
        );
      }
    }

    // Drift stores dateTime columns as epoch seconds — insert integers so
    // getCurrentUserId's drift-parsed read succeeds.
    Future<void> createRealUser() => database.customStatement(
      'INSERT INTO users (user_id, user_state, first_name, last_name, '
      'display_name, age, date_of_birth, gender, email, created_at, '
      "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
      "946684800, 'OTHER', 'a@b.com', 1782000000, 1782000000)",
    );

    test(
      'moves provisional consents to the real user and clears the id',
      () async {
        SharedPreferences.setMockInitialValues({
          ProvisionalConsentSubject.storageKey: 'prov-xyz',
        });
        await acceptMandatoryAs('prov-xyz');
        await createRealUser();

        await rekeyConsentsAfterProfileCreated();

        expect(await gate.mandatoryConsentsCurrent('user-0001'), isTrue);
        expect(await repository.getUserConsents('prov-xyz'), isEmpty);
        expect(await ProvisionalConsentSubject().peek(), isNull);
      },
    );

    test('no provisional id: a quiet no-op', () async {
      SharedPreferences.setMockInitialValues({});
      await createRealUser();

      await rekeyConsentsAfterProfileCreated(); // must not throw

      expect(await gate.mandatoryConsentsCurrent('user-0001'), isFalse);
    });
  });
}
