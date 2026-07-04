// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'onboarding_cubit.dart';

@immutable
sealed class OnboardingState {}

/// Base class for states that contain user data
abstract class OnboardingDataState extends OnboardingState {
  OnboardingDataState({
    required this.email,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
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
  OnboardingProfileCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
}

/// Personal details step
final class OnboardingPersonalDetails extends OnboardingState {
  OnboardingPersonalDetails({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
}

/// Personal details completed
final class OnboardingPersonalDetailsCompleted extends OnboardingState {
  OnboardingPersonalDetailsCompleted({
    required this.email,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
}

/// PIN setup step
final class OnboardingPinSetup extends OnboardingDataState {
  OnboardingPinSetup({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// PIN setup completed
final class OnboardingPinCompleted extends OnboardingDataState {
  OnboardingPinCompleted({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Safeword refresher step
final class OnboardingSafewordRefresher extends OnboardingDataState {
  OnboardingSafewordRefresher({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// STD talk step
final class OnboardingSTDTalk extends OnboardingDataState {
  OnboardingSTDTalk({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Severity step
final class OnboardingSeverity extends OnboardingDataState {
  OnboardingSeverity({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Biometric enrollment step
final class OnboardingBiometricEnrollment extends OnboardingDataState {
  OnboardingBiometricEnrollment({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Speaker registration step
final class OnboardingSpeakerRegistration extends OnboardingDataState {
  OnboardingSpeakerRegistration({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Permissions setup step
final class OnboardingPermissions extends OnboardingDataState {
  OnboardingPermissions({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Onboarding completed successfully
final class OnboardingCompleted extends OnboardingDataState {
  OnboardingCompleted({
    required super.email,
    required super.displayName,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.gender,
    super.pronouns,
    super.emergencyContact,
  });
}

/// Error state with message
final class OnboardingError extends OnboardingState {
  OnboardingError({required this.message, this.previousState});
  final String message;
  final OnboardingState? previousState;
}
