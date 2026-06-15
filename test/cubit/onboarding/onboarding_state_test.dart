// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';

void main() {
  final dateOfBirth = DateTime(1990, 5, 20);

  group('OnboardingInitial', () {
    test('can be instantiated', () {
      final state = OnboardingInitial();
      expect(state, isA<OnboardingState>());
    });

    test('is an OnboardingState', () {
      final state = OnboardingInitial();
      expect(state, isA<OnboardingInitial>());
    });
  });

  group('OnboardingLoading', () {
    test('can be instantiated', () {
      final state = OnboardingLoading();
      expect(state, isA<OnboardingState>());
    });

    test('is an OnboardingState', () {
      final state = OnboardingLoading();
      expect(state, isA<OnboardingLoading>());
    });
  });

  group('OnboardingProfileCreation', () {
    test('can be instantiated', () {
      final state = OnboardingProfileCreation();
      expect(state, isA<OnboardingState>());
    });

    test('is an OnboardingState', () {
      final state = OnboardingProfileCreation();
      expect(state, isA<OnboardingProfileCreation>());
    });
  });

  group('OnboardingProfileValidating', () {
    test('can be instantiated', () {
      final state = OnboardingProfileValidating();
      expect(state, isA<OnboardingState>());
    });

    test('is an OnboardingState', () {
      final state = OnboardingProfileValidating();
      expect(state, isA<OnboardingProfileValidating>());
    });
  });

  group('OnboardingProfileCompleted', () {
    test('creates with required fields', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
      );

      expect(state.email, 'test@example.com');
      expect(state.displayName, 'Test User');
    });

    test('is an OnboardingState', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
      );
      expect(state, isA<OnboardingState>());
    });

    test('stores optional gender', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        gender: 'Female',
      );

      expect(state.gender, 'Female');
    });

    test('stores optional pronouns', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        pronouns: 'she/her',
      );

      expect(state.pronouns, 'she/her');
    });

    test('stores optional emergency contact', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        emergencyContact: '555-123-4567',
      );

      expect(state.emergencyContact, '555-123-4567');
    });

    test('handles null optional fields', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
      );

      expect(state.gender, isNull);
      expect(state.pronouns, isNull);
      expect(state.emergencyContact, isNull);
    });

    test('stores all optional fields together', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        gender: 'Non-binary',
        pronouns: 'they/them',
        emergencyContact: '555-987-6543',
      );

      expect(state.email, 'test@example.com');
      expect(state.displayName, 'Test User');
      expect(state.gender, 'Non-binary');
      expect(state.pronouns, 'they/them');
      expect(state.emergencyContact, '555-987-6543');
    });
  });

  group('OnboardingPersonalDetails', () {
    test('creates with required fields', () {
      final state = OnboardingPersonalDetails(
        email: 'test@example.com',
        displayName: 'Test User',
      );

      expect(state.email, 'test@example.com');
      expect(state.displayName, 'Test User');
    });

    test('is an OnboardingState', () {
      final state = OnboardingPersonalDetails(
        email: 'test@example.com',
        displayName: 'Test User',
      );
      expect(state, isA<OnboardingState>());
    });

    test('stores optional fields', () {
      final state = OnboardingPersonalDetails(
        email: 'test@example.com',
        displayName: 'Test User',
        gender: 'Male',
        pronouns: 'he/him',
        emergencyContact: '555-111-2222',
      );

      expect(state.gender, 'Male');
      expect(state.pronouns, 'he/him');
      expect(state.emergencyContact, '555-111-2222');
    });
  });

  group('OnboardingPersonalDetailsCompleted', () {
    test('creates with all required fields', () {
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
      );

      expect(state.email, 'test@example.com');
      expect(state.displayName, 'Test User');
      expect(state.firstName, 'Test');
      expect(state.lastName, 'User');
      expect(state.dateOfBirth, dateOfBirth);
    });

    test('is an OnboardingState', () {
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
      );
      expect(state, isA<OnboardingState>());
    });

    test('stores optional fields', () {
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
        gender: 'Female',
        pronouns: 'she/her',
        emergencyContact: '555-333-4444',
      );

      expect(state.gender, 'Female');
      expect(state.pronouns, 'she/her');
      expect(state.emergencyContact, '555-333-4444');
    });
  });

  group('OnboardingDataState subclasses', () {
    group('OnboardingPinSetup', () {
      test('creates with required fields', () {
        final state = OnboardingPinSetup(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
        expect(state.email, 'test@example.com');
        expect(state.firstName, 'Test');
      });

      test('stores optional fields', () {
        final state = OnboardingPinSetup(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
          gender: 'Male',
          pronouns: 'he/him',
        );

        expect(state.gender, 'Male');
        expect(state.pronouns, 'he/him');
      });
    });

    group('OnboardingPinCompleted', () {
      test('creates with required fields', () {
        final state = OnboardingPinCompleted(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingSafewordRefresher', () {
      test('creates with required fields', () {
        final state = OnboardingSafewordRefresher(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingSTDTalk', () {
      test('creates with required fields', () {
        final state = OnboardingSTDTalk(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingSeverity', () {
      test('creates with required fields', () {
        final state = OnboardingSeverity(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingBiometricEnrollment', () {
      test('creates with required fields', () {
        final state = OnboardingBiometricEnrollment(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingSpeakerRegistration', () {
      test('creates with required fields', () {
        final state = OnboardingSpeakerRegistration(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingPermissions', () {
      test('creates with required fields', () {
        final state = OnboardingPermissions(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });
    });

    group('OnboardingCompleted', () {
      test('creates with required fields', () {
        final state = OnboardingCompleted(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );

        expect(state, isA<OnboardingDataState>());
        expect(state, isA<OnboardingState>());
      });

      test('stores all optional fields', () {
        final state = OnboardingCompleted(
          email: 'test@example.com',
          displayName: 'Test User',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
          gender: 'Non-binary',
          pronouns: 'they/them',
          emergencyContact: '555-999-8888',
        );

        expect(state.gender, 'Non-binary');
        expect(state.pronouns, 'they/them');
        expect(state.emergencyContact, '555-999-8888');
      });
    });
  });

  group('OnboardingError', () {
    test('creates with required message', () {
      final state = OnboardingError(message: 'Something went wrong');

      expect(state.message, 'Something went wrong');
    });

    test('is an OnboardingState', () {
      final state = OnboardingError(message: 'Error');
      expect(state, isA<OnboardingState>());
    });

    test('handles empty message', () {
      final state = OnboardingError(message: '');
      expect(state.message, isEmpty);
    });

    test('stores previous state', () {
      final previousState = OnboardingProfileCreation();
      final state = OnboardingError(
        message: 'Error occurred',
        previousState: previousState,
      );

      expect(state.previousState, previousState);
      expect(state.previousState, isA<OnboardingProfileCreation>());
    });

    test('handles null previous state', () {
      final state = OnboardingError(message: 'Error');
      expect(state.previousState, isNull);
    });

    test('can store OnboardingPersonalDetails as previous state', () {
      final previousState = OnboardingPersonalDetails(
        email: 'test@example.com',
        displayName: 'Test User',
      );
      final state = OnboardingError(
        message: 'Validation failed',
        previousState: previousState,
      );

      expect(state.previousState, isA<OnboardingPersonalDetails>());
    });

    test('common error messages', () {
      final emailError = OnboardingError(
        message: 'Please enter a valid email address',
      );
      final nameError = OnboardingError(
        message: 'Display name must be between 2 and 50 characters',
      );
      final ageError = OnboardingError(
        message: 'You must be 18 or older to use this app',
      );
      final existsError = OnboardingError(
        message: 'An account with this email already exists',
      );
      final profileError = OnboardingError(
        message: 'Failed to create profile. Please try again.',
      );

      expect(emailError.message, contains('email'));
      expect(nameError.message, contains('Display name'));
      expect(ageError.message, contains('18'));
      expect(existsError.message, contains('exists'));
      expect(profileError.message, contains('profile'));
    });
  });

  group('OnboardingDataState Base Class', () {
    test('all required fields are accessible', () {
      final state = OnboardingPinSetup(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
      );

      expect(state.email, 'test@example.com');
      expect(state.displayName, 'Test User');
      expect(state.firstName, 'Test');
      expect(state.lastName, 'User');
      expect(state.dateOfBirth, dateOfBirth);
    });

    test('all optional fields are accessible', () {
      final state = OnboardingPinSetup(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
        gender: 'Female',
        pronouns: 'she/her',
        emergencyContact: '555-777-6666',
      );

      expect(state.gender, 'Female');
      expect(state.pronouns, 'she/her');
      expect(state.emergencyContact, '555-777-6666');
    });
  });

  group('State Type Checking', () {
    test('OnboardingInitial is sealed under OnboardingState', () {
      final state = OnboardingInitial();
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingLoading is sealed under OnboardingState', () {
      final state = OnboardingLoading();
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingProfileCreation is sealed under OnboardingState', () {
      final state = OnboardingProfileCreation();
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingProfileValidating is sealed under OnboardingState', () {
      final state = OnboardingProfileValidating();
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingProfileCompleted is sealed under OnboardingState', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
      );
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingPersonalDetails is sealed under OnboardingState', () {
      final state = OnboardingPersonalDetails(
        email: 'test@example.com',
        displayName: 'Test',
      );
      expect(state, isA<OnboardingState>());
    });

    test(
      'OnboardingPersonalDetailsCompleted is sealed under OnboardingState',
      () {
        final state = OnboardingPersonalDetailsCompleted(
          email: 'test@example.com',
          displayName: 'Test',
          firstName: 'Test',
          lastName: 'User',
          dateOfBirth: dateOfBirth,
        );
        expect(state, isA<OnboardingState>());
      },
    );

    test('OnboardingPinSetup is sealed under OnboardingState', () {
      final state = OnboardingPinSetup(
        email: 'test@example.com',
        displayName: 'Test',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
      );
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingCompleted is sealed under OnboardingState', () {
      final state = OnboardingCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: dateOfBirth,
      );
      expect(state, isA<OnboardingState>());
    });

    test('OnboardingError is sealed under OnboardingState', () {
      final state = OnboardingError(message: 'Error');
      expect(state, isA<OnboardingState>());
    });
  });

  group('Date of Birth Scenarios', () {
    test('adult user date of birth', () {
      final adultDob = DateTime(1990);
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: adultDob,
      );

      expect(state.dateOfBirth.year, 1990);
    });

    test('young adult date of birth', () {
      final youngAdultDob = DateTime(2006, 6, 15);
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: youngAdultDob,
      );

      expect(state.dateOfBirth.year, 2006);
    });

    test('senior user date of birth', () {
      final seniorDob = DateTime(1950, 12, 25);
      final state = OnboardingPersonalDetailsCompleted(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: seniorDob,
      );

      expect(state.dateOfBirth.year, 1950);
    });
  });

  group('Email Format Scenarios', () {
    test('standard email format', () {
      final state = OnboardingProfileCompleted(
        email: 'user@example.com',
        displayName: 'Test User',
      );

      expect(state.email, 'user@example.com');
    });

    test('email with subdomain', () {
      final state = OnboardingProfileCompleted(
        email: 'user@mail.example.com',
        displayName: 'Test User',
      );

      expect(state.email, 'user@mail.example.com');
    });

    test('email with plus sign', () {
      final state = OnboardingProfileCompleted(
        email: 'user+tag@example.com',
        displayName: 'Test User',
      );

      expect(state.email, 'user+tag@example.com');
    });
  });

  group('Display Name Scenarios', () {
    test('single word display name', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Sam',
      );

      expect(state.displayName, 'Sam');
    });

    test('full name as display name', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Sam Johnson',
      );

      expect(state.displayName, 'Sam Johnson');
    });

    test('username style display name', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'cool_user_123',
      );

      expect(state.displayName, 'cool_user_123');
    });
  });

  group('Gender Options', () {
    test('male gender', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        gender: 'Male',
      );

      expect(state.gender, 'Male');
    });

    test('female gender', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        gender: 'Female',
      );

      expect(state.gender, 'Female');
    });

    test('non-binary gender', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        gender: 'Non-binary',
      );

      expect(state.gender, 'Non-binary');
    });

    test('prefer not to say', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        gender: 'Prefer not to say',
      );

      expect(state.gender, 'Prefer not to say');
    });
  });

  group('Pronouns Options', () {
    test('he/him pronouns', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        pronouns: 'he/him',
      );

      expect(state.pronouns, 'he/him');
    });

    test('she/her pronouns', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        pronouns: 'she/her',
      );

      expect(state.pronouns, 'she/her');
    });

    test('they/them pronouns', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        pronouns: 'they/them',
      );

      expect(state.pronouns, 'they/them');
    });

    test('custom pronouns', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        pronouns: 'ze/zir',
      );

      expect(state.pronouns, 'ze/zir');
    });
  });

  group('Emergency Contact Formats', () {
    test('US phone number format', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        emergencyContact: '555-123-4567',
      );

      expect(state.emergencyContact, '555-123-4567');
    });

    test('international phone number format', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        emergencyContact: '+1-555-123-4567',
      );

      expect(state.emergencyContact, '+1-555-123-4567');
    });

    test('phone number with parentheses', () {
      final state = OnboardingProfileCompleted(
        email: 'test@example.com',
        displayName: 'Test',
        emergencyContact: '(555) 123-4567',
      );

      expect(state.emergencyContact, '(555) 123-4567');
    });
  });
}
