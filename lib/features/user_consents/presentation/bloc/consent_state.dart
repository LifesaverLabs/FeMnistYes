// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import '../../domain/consent_document.dart';
import '../../domain/consent_type.dart';
import '../../domain/user_consent.dart';

abstract class ConsentState {
  const ConsentState();
}

class ConsentInitial extends ConsentState {}

class ConsentLoading extends ConsentState {}

// Age Verification States
class ConsentAgeVerification extends ConsentState {}

class ConsentAgeVerified extends ConsentState {
  final DateTime birthDate;

  const ConsentAgeVerified({required this.birthDate});
}

class ConsentAgeVerificationFailed extends ConsentState {
  final String message;

  const ConsentAgeVerificationFailed({required this.message});
}

// Document Display States
class ConsentDocumentDisplay extends ConsentState {
  final ConsentDocument document;
  final ConsentType consentType;
  final bool hasScrolledToBottom;
  final bool canAccept;

  const ConsentDocumentDisplay({
    required this.document,
    required this.consentType,
    this.hasScrolledToBottom = false,
    this.canAccept = false,
  });

  ConsentDocumentDisplay copyWith({
    ConsentDocument? document,
    ConsentType? consentType,
    bool? hasScrolledToBottom,
    bool? canAccept,
  }) {
    return ConsentDocumentDisplay(
      document: document ?? this.document,
      consentType: consentType ?? this.consentType,
      hasScrolledToBottom: hasScrolledToBottom ?? this.hasScrolledToBottom,
      canAccept: canAccept ?? this.canAccept,
    );
  }
}

// Optional Consents State
class ConsentOptionalDisplay extends ConsentState {
  final List<ConsentType> optionalConsents;
  final Map<ConsentTypeId, bool> selections;

  const ConsentOptionalDisplay({
    required this.optionalConsents,
    required this.selections,
  });

  ConsentOptionalDisplay copyWith({
    List<ConsentType>? optionalConsents,
    Map<ConsentTypeId, bool>? selections,
  }) {
    return ConsentOptionalDisplay(
      optionalConsents: optionalConsents ?? this.optionalConsents,
      selections: selections ?? this.selections,
    );
  }
}

// Progress State
class ConsentProgress extends ConsentState {
  final int currentStep;
  final int totalSteps;
  final List<UserConsent> completedConsents;

  const ConsentProgress({
    required this.currentStep,
    required this.totalSteps,
    required this.completedConsents,
  });
}

// Completion State
class ConsentCompleted extends ConsentState {
  final List<UserConsent> acceptedConsents;

  const ConsentCompleted({required this.acceptedConsents});
}

// Error State
class ConsentError extends ConsentState {
  final String message;
  final ConsentState? previousState;

  const ConsentError({
    required this.message,
    this.previousState,
  });
}

// Decline Warning State
class ConsentDeclineWarning extends ConsentState {
  final ConsentType consentType;
  final ConsentState previousState;

  const ConsentDeclineWarning({
    required this.consentType,
    required this.previousState,
  });
}