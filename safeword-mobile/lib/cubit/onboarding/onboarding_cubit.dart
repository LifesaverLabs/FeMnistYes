// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// Project imports:
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/domain/consent_rekey.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/sherpa_model_initializer.dart';

part 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(OnboardingInitial());

  // Secure storage instance
  static const secureStorage = FlutterSecureStorage();

  // Data storage for the onboarding process
  String? _email;
  String? _displayName;
  String? _gender;
  String? _pronouns;
  String? _emergencyContact;
  String? _firstName;
  String? _lastName;
  DateTime? _dateOfBirth;
  String? _orientation;
  String? _experienceDivision;

  // Email validation regex
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Validate email format
  bool isValidEmail(final String email) => _emailRegex.hasMatch(email.trim());

  /// Validate display name (non-empty, reasonable length)
  bool isValidDisplayName(final String name) {
    final trimmed = name.trim();
    return trimmed.isNotEmpty && trimmed.length >= 2 && trimmed.length <= 50;
  }

  /// Start the profile creation process
  void startProfileCreation() {
    emit(OnboardingProfileCreation());

    // Start background model initialization if feature is enabled
    if (SecureConfig.sherpaExperimentEnabled) {
      debugPrint('[ONBOARDING] Starting background model initialization...');
      SherpaModelInitializer()
          .startInitialization()
          .then((final result) {
            if (result.success) {
              debugPrint(
                '[ONBOARDING] Models initialized successfully in background',
              );
            } else {
              debugPrint(
                '[ONBOARDING] Model initialization failed: ${result.error}',
              );
            }
          })
          .catchError((final Object e) {
            debugPrint('[ONBOARDING] Model initialization error: $e');
          });
    }
  }

  /// Create user profile with validation
  Future<void> createProfile({
    required final String email,
    required final String displayName,
    final String? gender,
    final String? pronouns,
    final String? emergencyContact,
  }) async {
    try {
      emit(OnboardingProfileValidating());

      // Validate required fields
      final trimmedEmail = email.trim().toLowerCase();
      final trimmedName = displayName.trim();

      if (!isValidEmail(trimmedEmail)) {
        emit(
          OnboardingError(
            message: 'Please enter a valid email address',
            previousState: OnboardingProfileCreation(),
          ),
        );
        return;
      }

      if (!isValidDisplayName(trimmedName)) {
        emit(
          OnboardingError(
            message: 'Display name must be between 2 and 50 characters',
            previousState: OnboardingProfileCreation(),
          ),
        );
        return;
      }

      // Store the data temporarily
      _email = trimmedEmail;
      _displayName = trimmedName;
      _gender = gender?.trim();
      _pronouns = pronouns?.trim();
      _emergencyContact = emergencyContact?.trim();

      // Check if user already exists
      final existingUser = await DriftDatabaseHelper.getUserByEmail(
        trimmedEmail,
      );

      if (existingUser != null) {
        emit(
          OnboardingError(
            message: 'An account with this email already exists',
            previousState: OnboardingProfileCreation(),
          ),
        );
        return;
      }

      emit(
        OnboardingProfileCompleted(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
        ),
      );
    } catch (e) {
      debugPrint('Error creating profile: $e');
      emit(
        OnboardingError(
          message: 'Failed to create profile. Please try again.',
          previousState: OnboardingProfileCreation(),
        ),
      );
    }
  }

  /// Move to personal details
  void proceedToPersonalDetails() {
    if (_email != null && _displayName != null) {
      emit(
        OnboardingPersonalDetails(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
        ),
      );
    }
  }

  /// Save personal details
  Future<void> savePersonalDetails({
    required final String firstName,
    required final String lastName,
    required final DateTime dateOfBirth,
  }) async {
    try {
      // Validate age (must be 18+)
      final age = DateTime.now().year - dateOfBirth.year;
      final hasHadBirthdayThisYear =
          DateTime.now().month > dateOfBirth.month ||
          (DateTime.now().month == dateOfBirth.month &&
              DateTime.now().day >= dateOfBirth.day);
      final actualAge = hasHadBirthdayThisYear ? age : age - 1;

      if (actualAge < 18) {
        emit(
          OnboardingError(
            message: 'You must be 18 or older to use this app',
            previousState: OnboardingPersonalDetails(
              email: _email!,
              displayName: _displayName!,
              gender: _gender,
              pronouns: _pronouns,
              emergencyContact: _emergencyContact,
            ),
          ),
        );
        return;
      }

      _firstName = firstName.trim();
      _lastName = lastName.trim();
      _dateOfBirth = dateOfBirth;

      emit(
        OnboardingPersonalDetailsCompleted(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    } catch (e) {
      debugPrint('Error saving personal details: $e');
      emit(
        OnboardingError(
          message: 'Failed to save personal details. Please try again.',
          previousState: OnboardingPersonalDetails(
            email: _email!,
            displayName: _displayName!,
            gender: _gender,
            pronouns: _pronouns,
            emergencyContact: _emergencyContact,
          ),
        ),
      );
    }
  }

  /// Move to PIN setup
  void proceedToPinSetup() {
    if (_email != null &&
        _displayName != null &&
        _firstName != null &&
        _lastName != null &&
        _dateOfBirth != null) {
      emit(
        OnboardingPinSetup(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    }
  }

  /// Complete PIN setup
  void completePinSetup() {
    if (_email != null &&
        _displayName != null &&
        _firstName != null &&
        _lastName != null &&
        _dateOfBirth != null) {
      emit(
        OnboardingPinCompleted(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    }
  }

  /// Move to biometric enrollment
  void proceedToBiometricEnrollment() {
    if (_email != null &&
        _displayName != null &&
        _firstName != null &&
        _lastName != null &&
        _dateOfBirth != null) {
      emit(
        OnboardingBiometricEnrollment(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    }
  }

  /// Move to speaker registration
  void proceedToSpeakerRegistration() {
    if (_email != null &&
        _displayName != null &&
        _firstName != null &&
        _lastName != null &&
        _dateOfBirth != null) {
      emit(
        OnboardingSpeakerRegistration(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    }
  }

  /// Continue from speaker registration (after completion or skip)
  void continueFromSpeakerRegistration() {
    proceedToPermissions();
  }

  /// Get current display name for speaker registration
  String getCurrentDisplayName() => _displayName ?? 'User';

  /// Stores the "Your experience" step's choices (APP-307). Both stay on
  /// this phone; the division is shared only with a paired partner over
  /// the encrypted channel.
  void setExperiencePreferences({
    required final String division,
    final String? orientation,
  }) {
    _experienceDivision = division;
    _orientation = orientation;
  }

  /// Move to permissions setup
  void proceedToPermissions() {
    if (_email != null &&
        _displayName != null &&
        _firstName != null &&
        _lastName != null &&
        _dateOfBirth != null) {
      emit(
        OnboardingPermissions(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );
    }
  }

  /// Complete the entire onboarding process
  Future<void> completeOnboarding() async {
    try {
      if (_email == null ||
          _displayName == null ||
          _firstName == null ||
          _lastName == null ||
          _dateOfBirth == null) {
        emit(OnboardingError(message: 'Missing required profile information'));
        return;
      }

      emit(OnboardingLoading());

      // Create user in database
      await DriftDatabaseHelper.createUser(
        email: _email!,
        displayName: _displayName!,
        firstName: _firstName!,
        lastName: _lastName!,
        dateOfBirth: _dateOfBirth!,
        gender: _gender,
        pronouns: _pronouns,
        emergencyContact: _emergencyContact,
        orientation: _orientation,
        experienceDivision: _experienceDivision,
      );

      // Consents recorded before the profile existed now belong to the
      // real user (APP-310 FR-2); guarded — never blocks completion.
      await rekeyConsentsAfterProfileCreated();

      // Mark onboarding as complete in secure storage
      await secureStorage.write(
        key: 'safeword_onboarding_complete',
        value: 'true',
      );

      emit(
        OnboardingCompleted(
          email: _email!,
          displayName: _displayName!,
          gender: _gender,
          pronouns: _pronouns,
          emergencyContact: _emergencyContact,
          firstName: _firstName!,
          lastName: _lastName!,
          dateOfBirth: _dateOfBirth!,
        ),
      );

      // Clear temporary data
      _clearData();
    } catch (e) {
      debugPrint('Error completing onboarding: $e');
      emit(
        OnboardingError(
          message: 'Failed to complete onboarding. Please try again.',
        ),
      );
    }
  }

  /// Handle errors and return to previous state
  void retryFromError() {
    final currentState = state;
    if (currentState is OnboardingError && currentState.previousState != null) {
      emit(currentState.previousState!);
    } else {
      emit(OnboardingProfileCreation());
    }
  }

  /// Clear stored data
  void _clearData() {
    _email = null;
    _displayName = null;
    _gender = null;
    _pronouns = null;
    _emergencyContact = null;
    _firstName = null;
    _lastName = null;
    _dateOfBirth = null;
  }

  /// Reset onboarding to start
  void reset() {
    _clearData();
    emit(OnboardingInitial());
  }

  @override
  void onChange(final Change<OnboardingState> change) {
    super.onChange(change);
    debugPrint('OnboardingCubit: ${change.currentState.runtimeType}');
  }
}
