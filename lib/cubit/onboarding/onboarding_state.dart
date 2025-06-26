// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'onboarding_cubit.dart';

@immutable
sealed class OnboardingState {}

/// Base class for states that contain user data
abstract class OnboardingDataState extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;

  OnboardingDataState({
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
final class OnboardingPinSetup extends OnboardingDataState {
  OnboardingPinSetup({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// PIN setup completed
final class OnboardingPinCompleted extends OnboardingDataState {
  OnboardingPinCompleted({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Safeword refresher step
final class OnboardingSafewordRefresher extends OnboardingDataState {
  OnboardingSafewordRefresher({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// STD talk step
final class OnboardingSTDTalk extends OnboardingDataState {
  OnboardingSTDTalk({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Severity step
final class OnboardingSeverity extends OnboardingDataState {
  OnboardingSeverity({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Biometric enrollment step
final class OnboardingBiometricEnrollment extends OnboardingDataState {
  OnboardingBiometricEnrollment({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Speaker registration step
final class OnboardingSpeakerRegistration extends OnboardingDataState {
  OnboardingSpeakerRegistration({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Permissions setup step
final class OnboardingPermissions extends OnboardingDataState {
  OnboardingPermissions({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Onboarding completed successfully
final class OnboardingCompleted extends OnboardingDataState {
  OnboardingCompleted({
    required super.email,
    required super.displayName,
    super.gender,
    super.pronouns,
    super.emergencyContact,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
  });
}

/// Error state with message
final class OnboardingError extends OnboardingState {
  final String message;
  final OnboardingState? previousState;

  OnboardingError({required this.message, this.previousState});
}
