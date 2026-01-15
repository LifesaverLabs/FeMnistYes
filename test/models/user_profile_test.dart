// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/user_profile.dart';

void main() {
  group('UserProfile', () {
    group('Construction', () {
      test('creates with required fields only', () {
        const profile = UserProfile(displayName: 'Test User');

        expect(profile.displayName, 'Test User');
        expect(profile.photoUrl, isNull);
        expect(profile.birthdate, isNull);
        expect(profile.affiliation, isNull);
        expect(profile.achievementIcons, isEmpty);
      });

      test('creates with all fields', () {
        final birthdate = DateTime.utc(1990, 6, 15);
        final profile = UserProfile(
          displayName: 'Full User',
          photoUrl: 'https://example.com/photo.jpg',
          birthdate: birthdate,
          affiliation: 'Test Organization',
          achievementIcons: ['icon1', 'icon2'],
        );

        expect(profile.displayName, 'Full User');
        expect(profile.photoUrl, 'https://example.com/photo.jpg');
        expect(profile.birthdate, birthdate);
        expect(profile.affiliation, 'Test Organization');
        expect(profile.achievementIcons, ['icon1', 'icon2']);
      });

      test('is const constructible', () {
        const profile = UserProfile(displayName: 'Const User');
        expect(profile, isA<UserProfile>());
      });

      test('handles empty achievement icons list', () {
        const profile = UserProfile(
          displayName: 'User',
          achievementIcons: [],
        );
        expect(profile.achievementIcons, isEmpty);
      });
    });

    group('Age Calculation', () {
      test('returns 0 when birthdate is null', () {
        const profile = UserProfile(displayName: 'No Birthdate');
        expect(profile.age, 0);
      });

      test('calculates age correctly for past birthday this year', () {
        final now = DateTime.now();
        final birthdate = DateTime.utc(now.year - 30, 1, 1);
        final profile = UserProfile(
          displayName: 'User',
          birthdate: birthdate,
        );

        // If we're past January 1st, age should be 30
        if (now.month > 1 || (now.month == 1 && now.day >= 1)) {
          expect(profile.age, 30);
        }
      });

      test('calculates age correctly for future birthday this year', () {
        final now = DateTime.now();
        // Set birthdate to December 31 of 30 years ago
        final birthdate = DateTime.utc(now.year - 30, 12, 31);
        final profile = UserProfile(
          displayName: 'User',
          birthdate: birthdate,
        );

        // If we haven't reached Dec 31 yet, age should be 29
        if (now.month < 12 || (now.month == 12 && now.day < 31)) {
          expect(profile.age, 29);
        } else {
          expect(profile.age, 30);
        }
      });

      test('calculates age correctly for birthday today', () {
        final now = DateTime.now();
        final birthdate = DateTime.utc(now.year - 25, now.month, now.day);
        final profile = UserProfile(
          displayName: 'Birthday User',
          birthdate: birthdate,
        );

        expect(profile.age, 25);
      });

      test('handles leap year birthdays', () {
        // Person born on Feb 29, 2000
        final birthdate = DateTime.utc(2000, 2, 29);
        final profile = UserProfile(
          displayName: 'Leap Year User',
          birthdate: birthdate,
        );

        // Age calculation should still work
        expect(profile.age, greaterThanOrEqualTo(0));
      });

      test('handles very young users', () {
        final now = DateTime.now();
        final birthdate = DateTime.utc(now.year - 1, now.month, now.day);
        final profile = UserProfile(
          displayName: 'Young User',
          birthdate: birthdate,
        );

        expect(profile.age, 1);
      });

      test('handles elderly users', () {
        final birthdate = DateTime.utc(1924, 6, 15);
        final profile = UserProfile(
          displayName: 'Elder User',
          birthdate: birthdate,
        );

        expect(profile.age, greaterThan(90));
      });
    });

    group('Achievement Icons', () {
      test('preserves achievement icons order', () {
        const profile = UserProfile(
          displayName: 'User',
          achievementIcons: ['gold', 'silver', 'bronze'],
        );

        expect(profile.achievementIcons[0], 'gold');
        expect(profile.achievementIcons[1], 'silver');
        expect(profile.achievementIcons[2], 'bronze');
      });

      test('handles duplicate achievement icons', () {
        const profile = UserProfile(
          displayName: 'User',
          achievementIcons: ['star', 'star', 'star'],
        );

        expect(profile.achievementIcons.length, 3);
      });

      test('handles special characters in achievement icons', () {
        const profile = UserProfile(
          displayName: 'User',
          achievementIcons: ['🏆', '🥇', '⭐'],
        );

        expect(profile.achievementIcons, contains('🏆'));
      });
    });

    group('Display Name', () {
      test('handles empty display name', () {
        const profile = UserProfile(displayName: '');
        expect(profile.displayName, '');
      });

      test('handles very long display name', () {
        final longName = 'A' * 1000;
        final profile = UserProfile(displayName: longName);
        expect(profile.displayName.length, 1000);
      });

      test('handles unicode characters in display name', () {
        const profile = UserProfile(displayName: '用户名 🎉');
        expect(profile.displayName, '用户名 🎉');
      });

      test('handles whitespace in display name', () {
        const profile = UserProfile(displayName: '  User  Name  ');
        expect(profile.displayName, '  User  Name  ');
      });
    });

    group('Photo URL', () {
      test('handles null photo URL', () {
        const profile = UserProfile(displayName: 'User');
        expect(profile.photoUrl, isNull);
      });

      test('handles valid HTTPS URL', () {
        const profile = UserProfile(
          displayName: 'User',
          photoUrl: 'https://example.com/photo.jpg',
        );
        expect(profile.photoUrl, startsWith('https://'));
      });

      test('handles data URL', () {
        const dataUrl = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
        const profile = UserProfile(
          displayName: 'User',
          photoUrl: dataUrl,
        );
        expect(profile.photoUrl, startsWith('data:'));
      });
    });

    group('Affiliation', () {
      test('handles null affiliation', () {
        const profile = UserProfile(displayName: 'User');
        expect(profile.affiliation, isNull);
      });

      test('handles organization affiliation', () {
        const profile = UserProfile(
          displayName: 'User',
          affiliation: 'Acme Corporation',
        );
        expect(profile.affiliation, 'Acme Corporation');
      });

      test('handles university affiliation', () {
        const profile = UserProfile(
          displayName: 'Student',
          affiliation: 'MIT',
        );
        expect(profile.affiliation, 'MIT');
      });
    });
  });
}
