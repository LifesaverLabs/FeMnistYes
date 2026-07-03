// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
// Hide isNull from drift to avoid conflict with flutter_test's isNull matcher
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/database_config.dart';
import 'package:safeword/database/drift_database.dart';

void main() {
  late SafewordDatabase database;

  setUp(() {
    // Create an in-memory database for testing
    database = SafewordDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('STD Documents Table Schema Tests', () {
    test('std_test_documents table should exist', () async {
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='std_test_documents'",
          )
          .get();

      expect(result.length, equals(1));
      expect(result.first.data['name'], equals('std_test_documents'));
    });

    test('std_test_documents table should have all required columns', () async {
      final result = await database
          .customSelect('PRAGMA table_info(std_test_documents)')
          .get();

      final columns = result
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Verify all expected columns exist
      expect(
        columns.contains('document_id'),
        isTrue,
        reason: 'Missing document_id column',
      );
      expect(
        columns.contains('user_id'),
        isTrue,
        reason: 'Missing user_id column',
      );
      expect(
        columns.contains('file_name'),
        isTrue,
        reason: 'Missing file_name column',
      );
      expect(
        columns.contains('file_path'),
        isTrue,
        reason: 'Missing file_path column',
      );
      expect(
        columns.contains('file_size_bytes'),
        isTrue,
        reason: 'Missing file_size_bytes column',
      );
      expect(
        columns.contains('test_date'),
        isTrue,
        reason: 'Missing test_date column',
      );
      expect(
        columns.contains('healthcare_visit_date'),
        isTrue,
        reason: 'Missing healthcare_visit_date column',
      );
      expect(
        columns.contains('test_results_json'),
        isTrue,
        reason: 'Missing test_results_json column',
      );
      expect(
        columns.contains('attestation_saw_healthcare_worker'),
        isTrue,
        reason: 'Missing attestation_saw_healthcare_worker column',
      );
      expect(
        columns.contains('attestation_took_recommended_tests'),
        isTrue,
        reason: 'Missing attestation_took_recommended_tests column',
      );
      expect(
        columns.contains('attestation_accurate_summary'),
        isTrue,
        reason: 'Missing attestation_accurate_summary column',
      );
      expect(
        columns.contains('attestation_accepted_at'),
        isTrue,
        reason: 'Missing attestation_accepted_at column',
      );
      expect(
        columns.contains('created_at'),
        isTrue,
        reason: 'Missing created_at column',
      );
      expect(
        columns.contains('updated_at'),
        isTrue,
        reason: 'Missing updated_at column',
      );
    });

    // Note: Indexes are created during migration, not during fresh install via createAll()
    // These tests verify the index creation SQL is valid when explicitly run
    test('std_test_documents user_id index can be created', () async {
      // Create the index explicitly (simulating what migration does)
      await database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
        ON std_test_documents(user_id)
      ''');

      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_std_test_documents_user'",
          )
          .get();

      expect(
        result.length,
        equals(1),
        reason: 'Index idx_std_test_documents_user should be creatable',
      );
    });

    test('std_test_documents test_date index can be created', () async {
      // Create the index explicitly (simulating what migration does)
      await database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_std_test_documents_test_date
        ON std_test_documents(test_date)
      ''');

      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_std_test_documents_test_date'",
          )
          .get();

      expect(
        result.length,
        equals(1),
        reason: 'Index idx_std_test_documents_test_date should be creatable',
      );
    });
  });

  group('STD Test Reminder Settings Table Schema Tests', () {
    test('std_test_reminder_settings table should exist', () async {
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='std_test_reminder_settings'",
          )
          .get();

      expect(result.length, equals(1));
      expect(result.first.data['name'], equals('std_test_reminder_settings'));
    });

    test(
      'std_test_reminder_settings table should have all required columns',
      () async {
        final result = await database
            .customSelect('PRAGMA table_info(std_test_reminder_settings)')
            .get();

        final columns = result
            .map((final row) => row.data['name'] as String)
            .toSet();

        // Verify all expected columns exist
        expect(
          columns.contains('setting_id'),
          isTrue,
          reason: 'Missing setting_id column',
        );
        expect(
          columns.contains('user_id'),
          isTrue,
          reason: 'Missing user_id column',
        );
        expect(
          columns.contains('reminder_enabled'),
          isTrue,
          reason: 'Missing reminder_enabled column',
        );
        expect(
          columns.contains('reminder_frequency_days'),
          isTrue,
          reason: 'Missing reminder_frequency_days column',
        );
        expect(
          columns.contains('last_reminder_sent'),
          isTrue,
          reason: 'Missing last_reminder_sent column',
        );
        expect(
          columns.contains('next_reminder_date'),
          isTrue,
          reason: 'Missing next_reminder_date column',
        );
        expect(
          columns.contains('created_at'),
          isTrue,
          reason: 'Missing created_at column',
        );
        expect(
          columns.contains('updated_at'),
          isTrue,
          reason: 'Missing updated_at column',
        );
      },
    );

    // Note: Indexes are created during migration, not during fresh install via createAll()
    test('std_test_reminder_settings user_id index can be created', () async {
      // Create the index explicitly (simulating what migration does)
      await database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_user
        ON std_test_reminder_settings(user_id)
      ''');

      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_std_test_reminder_settings_user'",
          )
          .get();

      expect(
        result.length,
        equals(1),
        reason: 'Index idx_std_test_reminder_settings_user should be creatable',
      );
    });

    test(
      'std_test_reminder_settings next_reminder_date index can be created',
      () async {
        // Create the index explicitly (simulating what migration does)
        await database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_next_reminder
        ON std_test_reminder_settings(next_reminder_date)
      ''');

        final result = await database
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_std_test_reminder_settings_next_reminder'",
            )
            .get();

        expect(
          result.length,
          equals(1),
          reason:
              'Index idx_std_test_reminder_settings_next_reminder should be creatable',
        );
      },
    );
  });

  group('STD Documents CRUD Operations Tests', () {
    test('should be able to insert a new STD test document', () async {
      // First create a user
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'test_user_123',
              userState: 'ACTIVE',
              firstName: 'Test',
              lastName: 'User',
              displayName: 'Test User',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'test@example.com',
            ),
          );

      // Insert a document
      final documentId = await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'test_user_123',
              fileName: 'test_results.pdf',
              filePath: '/path/to/test_results.pdf',
              fileSizeBytes: 1024,
              testDate: DateTime(2025, 1, 15),
              healthcareVisitDate: DateTime(2025, 1, 14),
              testResultsJson: '{"HIV": "negative", "Chlamydia": "negative"}',
            ),
          );

      expect(documentId, isPositive);

      // Verify document was inserted
      final documents = await database.select(database.stdTestDocuments).get();
      expect(documents.length, equals(1));
      expect(documents.first.userId, equals('test_user_123'));
      expect(documents.first.fileName, equals('test_results.pdf'));
    });

    test('should be able to update an existing STD test document', () async {
      // First create a user and document
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'test_user_456',
              userState: 'ACTIVE',
              firstName: 'Test',
              lastName: 'User',
              displayName: 'Test User',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'test2@example.com',
            ),
          );

      await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'test_user_456',
              fileName: 'original.pdf',
              filePath: '/path/to/original.pdf',
              fileSizeBytes: 512,
              testDate: DateTime(2025, 1, 10),
              healthcareVisitDate: DateTime(2025, 1, 9),
              testResultsJson: '{"HIV": "pending"}',
            ),
          );

      // Update the document
      await (database.update(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('test_user_456'))).write(
        const StdTestDocumentsCompanion(
          testResultsJson: Value('{"HIV": "negative"}'),
        ),
      );

      // Verify update
      final documents = await (database.select(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('test_user_456'))).get();
      expect(documents.first.testResultsJson, equals('{"HIV": "negative"}'));
    });

    test('should be able to delete an STD test document', () async {
      // First create a user and document
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'test_user_789',
              userState: 'ACTIVE',
              firstName: 'Test',
              lastName: 'User',
              displayName: 'Test User',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'test3@example.com',
            ),
          );

      await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'test_user_789',
              fileName: 'to_delete.pdf',
              filePath: '/path/to/to_delete.pdf',
              fileSizeBytes: 256,
              testDate: DateTime(2025, 1, 5),
              healthcareVisitDate: DateTime(2025, 1, 4),
              testResultsJson: '{}',
            ),
          );

      // Delete the document
      await (database.delete(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('test_user_789'))).go();

      // Verify deletion
      final documents = await (database.select(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('test_user_789'))).get();
      expect(documents, isEmpty);
    });
  });

  group('STD Reminder Settings CRUD Operations Tests', () {
    test('should be able to insert reminder settings', () async {
      // First create a user
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'reminder_user_1',
              userState: 'ACTIVE',
              firstName: 'Reminder',
              lastName: 'User',
              displayName: 'Reminder User',
              age: 30,
              dateOfBirth: DateTime(1994),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'reminder@example.com',
            ),
          );

      // Insert reminder settings
      final settingId = await database
          .into(database.stdTestReminderSettings)
          .insert(
            StdTestReminderSettingsCompanion.insert(userId: 'reminder_user_1'),
          );

      expect(settingId, isPositive);

      // Verify settings
      final settings = await database
          .select(database.stdTestReminderSettings)
          .get();
      expect(settings.length, equals(1));
      expect(settings.first.userId, equals('reminder_user_1'));
      expect(settings.first.reminderEnabled, isTrue);
      expect(settings.first.reminderFrequencyDays, equals(90));
    });

    test(
      'should enforce unique user_id constraint for reminder settings',
      () async {
        // First create a user
        await database
            .into(database.users)
            .insert(
              UsersCompanion.insert(
                userId: 'unique_user_1',
                userState: 'ACTIVE',
                firstName: 'Unique',
                lastName: 'User',
                displayName: 'Unique User',
                age: 25,
                dateOfBirth: DateTime(1999),
                gender: 'PREFER_NOT_TO_SAY',
                email: 'unique@example.com',
              ),
            );

        // Insert first setting
        await database
            .into(database.stdTestReminderSettings)
            .insert(
              StdTestReminderSettingsCompanion.insert(userId: 'unique_user_1'),
            );

        // Try to insert duplicate - should fail
        expect(
          () async => database
              .into(database.stdTestReminderSettings)
              .insert(
                StdTestReminderSettingsCompanion.insert(
                  userId: 'unique_user_1',
                ),
              ),
          throwsA(isA<Exception>()),
        );
      },
    );
  });

  group('Database Version Tests', () {
    test(
      'Database version should be at least 16 (STD documents migration)',
      () {
        expect(
          database.schemaVersion,
          greaterThanOrEqualTo(16),
          reason: 'STD documents feature requires schema version 16 or higher',
        );
      },
    );

    test('Database version should match DatabaseConfig', () {
      expect(
        database.schemaVersion,
        equals(DatabaseConfig.currentSchemaVersion),
      );
    });
  });

  group('Migration Idempotency Tests', () {
    test('Creating tables multiple times should not cause errors', () async {
      // The tables are created by Drift during setup
      // Running CREATE TABLE IF NOT EXISTS should be safe
      await database.customStatement('''
        CREATE TABLE IF NOT EXISTS std_test_documents (
          document_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          file_name TEXT NOT NULL,
          file_path TEXT NOT NULL,
          file_size_bytes INTEGER NOT NULL,
          test_date TEXT NOT NULL,
          healthcare_visit_date TEXT NOT NULL,
          test_results_json TEXT NOT NULL,
          attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
          attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
          attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
          attestation_accepted_at TEXT,
          created_at TEXT NOT NULL DEFAULT (datetime('now')),
          updated_at TEXT NOT NULL DEFAULT (datetime('now'))
        )
      ''');

      // Table should still exist and work
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='std_test_documents'",
          )
          .get();
      expect(result.length, equals(1));
    });

    test('Creating indexes multiple times should not cause errors', () async {
      // Running CREATE INDEX IF NOT EXISTS should be safe
      await database.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
        ON std_test_documents(user_id)
      ''');

      // Index should still exist
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_std_test_documents_user'",
          )
          .get();
      expect(result.length, equals(1));
    });
  });

  group('Data Integrity Tests', () {
    test('user_id should be validated for minimum length', () async {
      // This test verifies the CHECK constraint is enforced
      // User ID must be at least 8 characters
      expect(
        () async => database
            .into(database.stdTestDocuments)
            .insert(
              StdTestDocumentsCompanion.insert(
                userId: 'short', // Too short - less than 8 chars
                fileName: 'test.pdf',
                filePath: '/path/test.pdf',
                fileSizeBytes: 100,
                testDate: DateTime.now(),
                healthcareVisitDate: DateTime.now(),
                testResultsJson: '{}',
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test('file_size_bytes should not accept negative values', () async {
      // The CHECK constraint should prevent negative file sizes
      expect(
        () async => database
            .into(database.stdTestDocuments)
            .insert(
              StdTestDocumentsCompanion.insert(
                userId: 'valid_user_id_12345',
                fileName: 'test.pdf',
                filePath: '/path/test.pdf',
                fileSizeBytes: -100, // Negative - should fail
                testDate: DateTime.now(),
                healthcareVisitDate: DateTime.now(),
                testResultsJson: '{}',
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'reminder_frequency_days should not accept zero or negative values',
      () async {
        // First create a user
        await database
            .into(database.users)
            .insert(
              UsersCompanion.insert(
                userId: 'freq_test_user1',
                userState: 'ACTIVE',
                firstName: 'Freq',
                lastName: 'Test',
                displayName: 'Freq Test',
                age: 25,
                dateOfBirth: DateTime(1999),
                gender: 'PREFER_NOT_TO_SAY',
                email: 'freq@example.com',
              ),
            );

        // The CHECK constraint should prevent zero frequency
        expect(
          () async => database
              .into(database.stdTestReminderSettings)
              .insert(
                StdTestReminderSettingsCompanion.insert(
                  userId: 'freq_test_user1',
                  reminderFrequencyDays: const Value(0), // Should fail
                ),
              ),
          throwsA(isA<Exception>()),
        );
      },
    );
  });

  group('Test Results JSON Structure Tests', () {
    test('should store valid JSON test results', () async {
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'json_test_user',
              userState: 'ACTIVE',
              firstName: 'JSON',
              lastName: 'Test',
              displayName: 'JSON Test',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'json@example.com',
            ),
          );

      const testResultsJson = '''
{
  "HIV": "negative",
  "Hepatitis B": "negative",
  "Hepatitis C": "negative",
  "Syphilis": "negative",
  "Gonorrhea": "negative",
  "Chlamydia": "negative",
  "Herpes (HSV-1)": "pending",
  "Herpes (HSV-2)": "pending",
  "HPV": "positive",
  "Trichomoniasis": "negative"
}
''';

      await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'json_test_user',
              fileName: 'full_panel.pdf',
              filePath: '/path/full_panel.pdf',
              fileSizeBytes: 2048,
              testDate: DateTime(2025, 1, 15),
              healthcareVisitDate: DateTime(2025, 1, 14),
              testResultsJson: testResultsJson,
            ),
          );

      // Retrieve and verify
      final documents = await (database.select(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('json_test_user'))).get();

      expect(documents.length, equals(1));
      expect(documents.first.testResultsJson, contains('"HIV": "negative"'));
      expect(documents.first.testResultsJson, contains('"HPV": "positive"'));
    });
  });

  group('Attestation Fields Tests', () {
    test('attestation fields should default to false', () async {
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'attest_user_1',
              userState: 'ACTIVE',
              firstName: 'Attest',
              lastName: 'User',
              displayName: 'Attest User',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'attest@example.com',
            ),
          );

      await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'attest_user_1',
              fileName: 'attest_test.pdf',
              filePath: '/path/attest_test.pdf',
              fileSizeBytes: 512,
              testDate: DateTime(2025, 1, 15),
              healthcareVisitDate: DateTime(2025, 1, 14),
              testResultsJson: '{}',
              // Not providing attestation values - should default to false
            ),
          );

      final documents = await (database.select(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('attest_user_1'))).get();

      expect(documents.first.attestationSawHealthcareWorker, isFalse);
      expect(documents.first.attestationTookRecommendedTests, isFalse);
      expect(documents.first.attestationAccurateSummary, isFalse);
      expect(documents.first.attestationAcceptedAt, isNull);
    });

    test('attestation fields should store true values', () async {
      await database
          .into(database.users)
          .insert(
            UsersCompanion.insert(
              userId: 'attest_user_2',
              userState: 'ACTIVE',
              firstName: 'Attest',
              lastName: 'User2',
              displayName: 'Attest User 2',
              age: 25,
              dateOfBirth: DateTime(1999),
              gender: 'PREFER_NOT_TO_SAY',
              email: 'attest2@example.com',
            ),
          );

      final acceptedAt = DateTime(2025, 1, 15, 10, 30);

      await database
          .into(database.stdTestDocuments)
          .insert(
            StdTestDocumentsCompanion.insert(
              userId: 'attest_user_2',
              fileName: 'attested.pdf',
              filePath: '/path/attested.pdf',
              fileSizeBytes: 1024,
              testDate: DateTime(2025, 1, 15),
              healthcareVisitDate: DateTime(2025, 1, 14),
              testResultsJson: '{"HIV": "negative"}',
              attestationSawHealthcareWorker: const Value(true),
              attestationTookRecommendedTests: const Value(true),
              attestationAccurateSummary: const Value(true),
              attestationAcceptedAt: Value(acceptedAt),
            ),
          );

      final documents = await (database.select(
        database.stdTestDocuments,
      )..where((final t) => t.userId.equals('attest_user_2'))).get();

      expect(documents.first.attestationSawHealthcareWorker, isTrue);
      expect(documents.first.attestationTookRecommendedTests, isTrue);
      expect(documents.first.attestationAccurateSummary, isTrue);
      expect(documents.first.attestationAcceptedAt, equals(acceptedAt));
    });
  });
}
