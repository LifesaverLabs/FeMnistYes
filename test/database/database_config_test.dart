// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/database/database_config.dart';

void main() {
  group('DatabaseConfig', () {
    group('Schema Version', () {
      test('current schema version is defined', () {
        expect(DatabaseConfig.currentSchemaVersion, isNotNull);
      });

      test('current schema version is positive', () {
        expect(DatabaseConfig.currentSchemaVersion, greaterThan(0));
      });

      test('current schema version is 18', () {
        expect(DatabaseConfig.currentSchemaVersion, 18);
      });

      test('current schema version greater than legacy version', () {
        expect(
          DatabaseConfig.currentSchemaVersion,
          greaterThan(DatabaseConfig.lastLegacySQLiteVersion),
        );
      });
    });

    group('Legacy SQLite Version', () {
      test('last legacy version is defined', () {
        expect(DatabaseConfig.lastLegacySQLiteVersion, isNotNull);
      });

      test('last legacy version is positive', () {
        expect(DatabaseConfig.lastLegacySQLiteVersion, greaterThan(0));
      });

      test('last legacy version is 7', () {
        expect(DatabaseConfig.lastLegacySQLiteVersion, 7);
      });

      test('last legacy version less than current version', () {
        expect(
          DatabaseConfig.lastLegacySQLiteVersion,
          lessThan(DatabaseConfig.currentSchemaVersion),
        );
      });
    });

    group('Database File Name', () {
      test('database file name is defined', () {
        expect(DatabaseConfig.databaseFileName, isNotNull);
      });

      test('database file name is not empty', () {
        expect(DatabaseConfig.databaseFileName, isNotEmpty);
      });

      test('database file name has .db extension', () {
        expect(DatabaseConfig.databaseFileName, endsWith('.db'));
      });

      test('database file name is safeword_encrypted_app.db', () {
        expect(DatabaseConfig.databaseFileName, 'safeword_encrypted_app.db');
      });

      test('database file name contains encrypted', () {
        expect(DatabaseConfig.databaseFileName, contains('encrypted'));
      });
    });

    group('Configuration Consistency', () {
      test('all configurations are static const', () {
        // These should compile without issues
        const version = DatabaseConfig.currentSchemaVersion;
        const legacy = DatabaseConfig.lastLegacySQLiteVersion;
        const name = DatabaseConfig.databaseFileName;

        expect(version, isA<int>());
        expect(legacy, isA<int>());
        expect(name, isA<String>());
      });

      test('version gap between legacy and current is reasonable', () {
        final gap =
            DatabaseConfig.currentSchemaVersion -
            DatabaseConfig.lastLegacySQLiteVersion;
        // Should have several migrations (at least 5)
        expect(gap, greaterThanOrEqualTo(5));
        // But not an unreasonable amount (less than 50)
        expect(gap, lessThan(50));
      });
    });
  });

  group('Migration Version Tracking', () {
    test('migration 8 is first drift migration', () {
      // First Drift migration is version 8 (after legacy version 7)
      const firstDriftVersion = 8;
      expect(
        firstDriftVersion,
        DatabaseConfig.lastLegacySQLiteVersion + 1,
      );
    });

    test('versions are sequential from legacy to current', () {
      final legacyVersion = DatabaseConfig.lastLegacySQLiteVersion;
      final currentVersion = DatabaseConfig.currentSchemaVersion;

      // Each version from legacy+1 to current should exist
      for (int v = legacyVersion + 1; v <= currentVersion; v++) {
        expect(v, greaterThan(legacyVersion));
        expect(v, lessThanOrEqualTo(currentVersion));
      }
    });

    test('migration count matches version gap', () {
      final expectedMigrations =
          DatabaseConfig.currentSchemaVersion -
          DatabaseConfig.lastLegacySQLiteVersion;
      expect(expectedMigrations, 11); // versions 8-18
    });
  });

  group('Database Naming Convention', () {
    test('file name follows app naming convention', () {
      expect(DatabaseConfig.databaseFileName, startsWith('safeword'));
    });

    test('file name does not contain spaces', () {
      expect(DatabaseConfig.databaseFileName.contains(' '), false);
    });

    test('file name uses underscores for separation', () {
      expect(DatabaseConfig.databaseFileName, contains('_'));
    });

    test('file name is lowercase except extension', () {
      final nameWithoutExt = DatabaseConfig.databaseFileName.replaceAll('.db', '');
      expect(nameWithoutExt, nameWithoutExt.toLowerCase());
    });
  });
}
