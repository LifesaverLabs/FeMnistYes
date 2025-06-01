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

/// PIN setup step
final class OnboardingPinSetup extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingPinSetup({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// PIN setup completed
final class OnboardingPinCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingPinCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// Biometric enrollment step
final class OnboardingBiometricEnrollment extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingBiometricEnrollment({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// Permissions setup step
final class OnboardingPermissions extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingPermissions({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
  });
}

/// Onboarding completed successfully
final class OnboardingCompleted extends OnboardingState {
  final String email;
  final String displayName;
  final String? gender;
  final String? pronouns;
  final String? emergencyContact;

  OnboardingCompleted({
    required this.email,
    required this.displayName,
    this.gender,
    this.pronouns,
    this.emergencyContact,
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