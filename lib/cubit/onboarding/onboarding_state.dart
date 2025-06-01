part of 'onboarding_cubit.dart';

@immutable
sealed class OnboardingState {}

/// Initial state when onboarding starts
final class OnboardingInitial extends OnboardingState {}

/// Loading state during profile operations
final class OnboardingLoading extends OnboardingState {}

/// Profile creation step
final class OnboardingProfileCreation extends OnboardingState {}

/// Profile validation state
final class OnboardingProfileValidating extends OnboardingState {}

/// Profile creation completed successfully
final class OnboardingProfileCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingProfileCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// Personal details step
final class OnboardingPersonalDetails extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingPersonalDetails({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// Personal details completed
final class OnboardingPersonalDetailsCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingPersonalDetailsCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// PIN setup step
final class OnboardingPinSetup extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingPinSetup({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// PIN setup completed
final class OnboardingPinCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingPinCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// Biometric enrollment step
final class OnboardingBiometricEnrollment extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingBiometricEnrollment({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// Permissions setup step
final class OnboardingPermissions extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingPermissions({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// Onboarding completed successfully
final class OnboardingCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
  });
}

/// Error state with message
final class OnboardingError extends OnboardingState {
  final String message;
  final OnboardingState? previousState;

  OnboardingError({
    required this.message,
    this.previousState,
  });
}