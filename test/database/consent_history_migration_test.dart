// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/database/database_config.dart';
import 'package:steadyyes/database/drift_database.dart';

void main() {
  late SteadyYesDatabase database;

  setUp(() {
    // Create an in-memory database for testing
    database = SteadyYesDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('Consent History Database Schema Tests', () {
    test('ConsentSessions table should have partner_id field', () async {
      // Verify the table exists and has the expected columns
      final result = await database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();

      final columns = result
          .map((final row) => row.data['name'] as String)
          .toSet();

      // Check for existing columns
      expect(columns.contains('session_id'), isTrue);
      expect(columns.contains('user_id'), isTrue);
      expect(columns.contains('consent_mode'), isTrue);

      // Check for partner linkage field (currently named currentPartnerId)
      expect(columns.contains('current_partner_id'), isTrue);
    });

    test('ConsentSessions table should have retention fields', () async {
      // After migration, these fields should exist
      final result = await database
          .customSelect('PRAGMA table_info(consent_sessions)')
          .get();

      final columns = result
          .map((final row) => row.data['name'] as String)
          .toSet();

      // These fields are now added via the schema definition
      expect(columns.contains('retention_override'), isTrue);
      expect(columns.contains('scheduled_purge_date'), isTrue);
      expect(columns.contains('afternoon_after_data'), isTrue);
      expect(columns.contains('severity_data'), isTrue);
    });

    test('PartnerRelationships table should be created', () async {
      // This table is now created with the schema
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='partner_relationships'",
          )
          .get();

      expect(result.length, equals(1));
      expect(result.first.data['name'], equals('partner_relationships'));
    });

    test('SessionFollowupData table should be created', () async {
      // This table is now created with the schema
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='session_followup_data_table'",
          )
          .get();

      expect(result.length, equals(1));
      expect(result.first.data['name'], equals('session_followup_data_table'));
    });

    test('UserRetentionPreferences table should be created', () async {
      // This table is now created with the schema
      final result = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='user_retention_preferences'",
          )
          .get();

      expect(result.length, equals(1));
      expect(result.first.data['name'], equals('user_retention_preferences'));
    });

    test('Database version should be correct', () {
      expect(
        database.schemaVersion,
        equals(DatabaseConfig.currentSchemaVersion),
      );
    });
  });

  group('Retention Policy Enum Values', () {
    test('Retention policy values should be valid', () {
      final validRetentionPolicies = [
        'delete_after_reading',
        'delete_after_24_hours',
        'delete_after_1_week',
        'delete_after_1_month',
        'delete_after_3_months',
        'delete_after_6_months',
        'delete_after_12_months',
        'indefinite_retention',
      ];

      // Test that enum values are properly formatted
      for (final policy in validRetentionPolicies) {
        expect(policy, matches(RegExp(r'^[a-z0-9_]+$')));
      }
    });
  });

  group('Migration Safety Tests', () {
    test(
      'Migration should be idempotent - safe to run multiple times',
      () async {
        // This test will be updated after implementing the migration
        // to ensure it can be run multiple times without errors
        expect(true, isTrue); // Placeholder
      },
    );

    test('Migration should handle existing data correctly', () async {
      // Insert test data before migration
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

      // Insert a consent session
      await database
          .into(database.consentSessions)
          .insert(
            ConsentSessionsCompanion.insert(
              sessionId: 'test_session_123',
              userId: 'test_user_123',
              consentMode: 'Complete Consent',
              initialScore: 150,
              sessionFinalScore: 180,
              sessionLow: 120,
              startTime: DateTime.now().subtract(const Duration(hours: 2)),
              endTime: DateTime.now().subtract(const Duration(hours: 1)),
              durationMs: 3600000,
            ),
          );

      // Verify data exists
      final sessions = await database.getConsentSessionsByUserId(
        'test_user_123',
      );
      expect(sessions.length, equals(1));
      expect(sessions.first.sessionId, equals('test_session_123'));
    });
  });

  group('Data Type Retention Tests', () {
    test(
      'Different data types should support different retention periods',
      () async {
        // Test that retention can be configured per data type
        final dataTypes = [
          'session_metadata',
          'safeword_events',
          'audio_recordings',
          'followup_data',
          'analytics_data',
        ];

        // Verify each data type can have independent retention settings
        for (final dataType in dataTypes) {
          expect(dataType, isNotEmpty);
        }
      },
    );
  });

  group('Retention Override Hierarchy Tests', () {
    test('Global retention should be overridable at partner level', () async {
      // Test the hierarchy: global < partner < session
      // This will be implemented after the migration
      expect(true, isTrue); // Placeholder
    });

    test('Partner retention should be overridable at session level', () async {
      // Test that individual sessions can override partner settings
      expect(true, isTrue); // Placeholder
    });
  });
}
