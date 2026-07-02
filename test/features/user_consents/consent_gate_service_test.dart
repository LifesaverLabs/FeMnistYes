// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ConsentDocument, ConsentType, UserConsent;
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_document.dart';
import 'package:safeword/features/user_consents/domain/consent_gate_service.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';

/// Repository whose document lookups throw — the gate must fail open.
class _ThrowingRepository extends ConsentRepositoryImpl {
  @override
  Future<ConsentDocument?> getCurrentDocument(
    final ConsentTypeId consentTypeId,
  ) async => throw StateError('database unavailable');
}

void main() {
  late SafewordDatabase database;
  late ConsentRepositoryImpl repository;
  late ConsentGateService gate;
  final now = DateTime(2026, 7, 2, 9);

  setUp(() {
    database = SafewordDatabase(NativeDatabase.memory());
    DriftDatabaseHelper.setTestDatabase(database);
    repository = ConsentRepositoryImpl();
    gate = ConsentGateService(repository: repository);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> record({
    required final String userId,
    required final ConsentTypeId typeId,
    required final ConsentAction action,
    required final DateTime at,
  }) async {
    final document = await repository.getCurrentDocument(typeId);
    await repository.recordConsent(
      UserConsent(
        consentId: 'c-${typeId.value}-${at.millisecondsSinceEpoch}',
        userId: userId,
        documentId: document!.documentId,
        action: action,
        timestamp: at,
        method: ConsentMethod.button,
      ),
    );
  }

  Future<void> acceptMandatory(
    final String userId, {
    final DateTime? at,
  }) async {
    await record(
      userId: userId,
      typeId: ConsentTypeId.termsAndConditions,
      action: ConsentAction.accepted,
      at: at ?? now,
    );
    await record(
      userId: userId,
      typeId: ConsentTypeId.privacyPolicy,
      action: ConsentAction.accepted,
      at: at ?? now,
    );
  }

  group('ConsentGateService (APP-310 FR-1)', () {
    test('a fresh user has no current consents — and default documents '
        'exist afterwards', () async {
      expect(await gate.mandatoryConsentsCurrent('user-1'), isFalse);

      // Evaluating seeded the default documents (pre-existing installs
      // evaluate against real documents, not nulls).
      expect(
        await repository.getCurrentDocument(ConsentTypeId.termsAndConditions),
        isNotNull,
      );
      expect(
        await repository.getCurrentDocument(ConsentTypeId.privacyPolicy),
        isNotNull,
      );
    });

    test('accepting both current documents satisfies the gate', () async {
      await gate.mandatoryConsentsCurrent('user-1'); // seed documents
      await acceptMandatory('user-1');

      expect(await gate.mandatoryConsentsCurrent('user-1'), isTrue);
    });

    test('terms alone are not enough', () async {
      await gate.mandatoryConsentsCurrent('user-1');
      await record(
        userId: 'user-1',
        typeId: ConsentTypeId.termsAndConditions,
        action: ConsentAction.accepted,
        at: now,
      );

      expect(await gate.mandatoryConsentsCurrent('user-1'), isFalse);
    });

    test('a later withdrawal shadows an earlier acceptance', () async {
      await gate.mandatoryConsentsCurrent('user-1');
      await acceptMandatory('user-1');
      await record(
        userId: 'user-1',
        typeId: ConsentTypeId.privacyPolicy,
        action: ConsentAction.withdrawn,
        at: now.add(const Duration(days: 1)),
      );

      expect(await gate.mandatoryConsentsCurrent('user-1'), isFalse);
    });

    test(
      'publishing a newer document version invalidates old consent',
      () async {
        await gate.mandatoryConsentsCurrent('user-1');
        await acceptMandatory('user-1');
        expect(await gate.mandatoryConsentsCurrent('user-1'), isTrue);

        // Legal publishes privacy policy v2.
        await repository.saveDocument(
          ConsentDocument(
            documentId: 'privacy-v2',
            consentTypeId: ConsentTypeId.privacyPolicy,
            version: '2.0',
            title: 'Privacy Policy',
            content: 'v2 content',
            effectiveDate: now.add(const Duration(days: 30)),
            createdAt: now.add(const Duration(days: 30)),
          ),
        );

        // The newest active document is now current…
        final current = await repository.getCurrentDocument(
          ConsentTypeId.privacyPolicy,
        );
        expect(current?.documentId, 'privacy-v2');
        // …so the old acceptance no longer satisfies the gate.
        expect(await gate.mandatoryConsentsCurrent('user-1'), isFalse);
      },
    );

    test('repository failure fails OPEN — never brick app entry', () async {
      final failingGate = ConsentGateService(repository: _ThrowingRepository());
      expect(await failingGate.mandatoryConsentsCurrent('user-1'), isTrue);
    });
  });

  group('ConsentRepository.reassignUser (APP-310 FR-2)', () {
    test('re-keys provisional onboarding consents to the real user', () async {
      await gate.mandatoryConsentsCurrent('prov-abc');
      await acceptMandatory('prov-abc');

      await repository.reassignUser(
        fromUserId: 'prov-abc',
        toUserId: 'user-0001',
      );

      // The real user now satisfies the gate; the provisional id is empty.
      expect(await gate.mandatoryConsentsCurrent('user-0001'), isTrue);
      expect(await repository.getUserConsents('prov-abc'), isEmpty);
    });
  });
}
