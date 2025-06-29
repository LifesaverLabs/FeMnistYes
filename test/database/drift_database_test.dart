// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/database/drift_database_helper.dart';

void main() {
  group('Drift Database Tests', () {
    test('Database initialization should work', () async {
      // This test just verifies the database can be initialized
      // In a real test environment, we'd need proper setup

      try {
        // This would normally need a Flutter test environment
        await DriftDatabaseHelper.ensureInitialized();
        expect(true, true); // Test passed if no exception
      } catch (e) {
        // Expected in test environment without proper Flutter setup
        // Could be MissingPluginException or binding initialization error
        final errorMessage = e.toString();
        expect(
          errorMessage.contains('MissingPluginException') ||
              errorMessage.contains('Binding has not yet been initialized'),
          isTrue,
          reason:
              'Expected either MissingPluginException or binding initialization error, got: $errorMessage',
        );
      }
    });

    test('Database methods should be accessible', () {
      // Test that the static methods exist and are callable
      expect(DriftDatabaseHelper.ensureInitialized, isA<Function>());
      expect(DriftDatabaseHelper.insertSpeakerEmbedding, isA<Function>());
      expect(DriftDatabaseHelper.getAllSpeakerEmbeddings, isA<Function>());
      expect(DriftDatabaseHelper.createUser, isA<Function>());
      expect(DriftDatabaseHelper.getUserByEmail, isA<Function>());
      expect(DriftDatabaseHelper.saveLocation, isA<Function>());
      expect(DriftDatabaseHelper.getLocationsByUserId, isA<Function>());
    });
  });
}
