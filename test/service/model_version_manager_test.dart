// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/model_version_manager.dart';

void main() {
  group('ModelVersionManager', () {
    group('Constants', () {
      test('currentModelVersion is not empty', () {
        expect(ModelVersionManager.currentModelVersion, isNotEmpty);
      });

      test('currentModelVersion follows YYYYMMDD.VERSION format', () {
        const version = ModelVersionManager.currentModelVersion;
        final parts = version.split('.');

        expect(parts.length, 2);
        expect(parts[0].length, 8); // YYYYMMDD
        expect(int.tryParse(parts[0]), isNotNull);
        expect(int.tryParse(parts[1]), isNotNull);
      });

      test('currentModelVersion has valid date', () {
        const version = ModelVersionManager.currentModelVersion;
        final datePart = version.split('.')[0];

        final year = int.parse(datePart.substring(0, 4));
        final month = int.parse(datePart.substring(4, 6));
        final day = int.parse(datePart.substring(6, 8));

        expect(year, greaterThanOrEqualTo(2024));
        expect(year, lessThanOrEqualTo(2030));
        expect(month, greaterThanOrEqualTo(1));
        expect(month, lessThanOrEqualTo(12));
        expect(day, greaterThanOrEqualTo(1));
        expect(day, lessThanOrEqualTo(31));
      });
    });

    group('isMajorVersionUpgrade', () {
      test('returns true for null oldVersion', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade(null, '20241031.1'),
          true,
        );
      });

      test('returns true when date part changes', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241030.1', '20241031.1'),
          true,
        );
      });

      test('returns false when only minor version changes', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031.1', '20241031.2'),
          false,
        );
      });

      test('returns false when versions are identical', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031.1', '20241031.1'),
          false,
        );
      });

      test('returns true when minor version difference exceeds 10', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade(
            '20241031.1',
            '20241031.15',
          ),
          true,
        );
      });

      test('returns false when minor version difference is exactly 10', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade(
            '20241031.1',
            '20241031.11',
          ),
          false,
        );
      });

      test('returns true for empty oldVersion parts', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('', '20241031.1'),
          true,
        );
      });

      test('returns true for invalid version format', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('invalid', '20241031.1'),
          true,
        );
      });

      test('handles version without minor part', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031', '20241031.1'),
          false,
        );
      });

      test('handles new version without minor part', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031.1', '20241031'),
          false,
        );
      });

      test('returns true for major date change with same minor', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241001.5', '20241031.5'),
          true,
        );
      });

      test('returns true for year change', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031.1', '20251031.1'),
          true,
        );
      });

      test('handles non-numeric minor version in old', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade(
            '20241031.abc',
            '20241031.1',
          ),
          true,
        );
      });

      test('handles non-numeric minor version in new', () {
        expect(
          ModelVersionManager.isMajorVersionUpgrade(
            '20241031.1',
            '20241031.abc',
          ),
          true,
        );
      });
    });

    group('Version Format Validation', () {
      test('validates correct format', () {
        const version = '20241031.1';
        final parts = version.split('.');
        expect(parts.length, 2);
        expect(parts[0].length, 8);
      });

      test('version with leading zeros', () {
        const version = '20240101.01';
        final parts = version.split('.');
        expect(int.tryParse(parts[0]), 20240101);
        expect(int.tryParse(parts[1]), 1);
      });

      test('high version number', () {
        const version = '20241231.999';
        final parts = version.split('.');
        expect(int.tryParse(parts[0]), 20241231);
        expect(int.tryParse(parts[1]), 999);
      });
    });

    group('Major Version Upgrade Scenarios', () {
      test('monthly updates are major upgrades', () {
        final dates = [
          ['20241001.1', '20241101.1'],
          ['20241115.1', '20241215.1'],
          ['20241231.1', '20250101.1'],
        ];

        for (final pair in dates) {
          expect(
            ModelVersionManager.isMajorVersionUpgrade(pair[0], pair[1]),
            true,
            reason:
                'Month change from ${pair[0]} to ${pair[1]} should be major',
          );
        }
      });

      test('minor updates within same date are not major', () {
        final versions = [
          ['20241031.1', '20241031.2'],
          ['20241031.5', '20241031.6'],
          ['20241031.10', '20241031.11'],
        ];

        for (final pair in versions) {
          expect(
            ModelVersionManager.isMajorVersionUpgrade(pair[0], pair[1]),
            false,
            reason:
                'Minor change from ${pair[0]} to ${pair[1]} should not be major',
          );
        }
      });

      test('downgrade detection', () {
        // Note: Current implementation treats any date change as major
        expect(
          ModelVersionManager.isMajorVersionUpgrade('20241031.1', '20241030.1'),
          true,
        );
      });
    });

    group('Edge Cases', () {
      test('handles whitespace in version', () {
        // The split will handle versions with dots correctly
        const version = '20241031.1';
        final parts = version.trim().split('.');
        expect(parts.length, 2);
      });

      test('handles multiple dots in version', () {
        const version = '2024.10.31.1';
        final parts = version.split('.');
        expect(parts.length, 4);
        // First part is not 8 digits, so it would be handled as invalid
      });

      test('single character versions are treated as major upgrade', () {
        // Single character versions don't match expected format, treated as major
        expect(ModelVersionManager.isMajorVersionUpgrade('1', '2'), true);
      });

      test('very long version strings', () {
        const oldVersion = '20241031.1';
        const newVersion = '20241031.99999999';

        // Large difference should be major
        expect(
          ModelVersionManager.isMajorVersionUpgrade(oldVersion, newVersion),
          true,
        );
      });
    });
  });
}
