// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:steadyyes/features/user_consents/domain/consent_document.dart';
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';

abstract class ConsentState {
  const ConsentState();
}

class ConsentInitial extends ConsentState {}

class ConsentLoading extends ConsentState {}

// Age Verification States
class ConsentAgeVerification extends ConsentState {}

class ConsentAgeVerified extends ConsentState {

  const ConsentAgeVerified({required this.birthDate});
  final DateTime birthDate;
}

class ConsentAgeVerificationFailed extends ConsentState {

  const ConsentAgeVerificationFailed({required this.message});
  final String message;
}

// Document Display States
class ConsentDocumentDisplay extends ConsentState {

  const ConsentDocumentDisplay({
    required this.document,
    required this.consentType,
    this.hasScrolledToBottom = false,
    this.canAccept = false,
  });
  final ConsentDocument document;
  final ConsentType consentType;
  final bool hasScrolledToBottom;
  final bool canAccept;

  ConsentDocumentDisplay copyWith({
    final ConsentDocument? document,
    final ConsentType? consentType,
    final bool? hasScrolledToBottom,
    final bool? canAccept,
  }) => ConsentDocumentDisplay(
      document: document ?? this.document,
      consentType: consentType ?? this.consentType,
      hasScrolledToBottom: hasScrolledToBottom ?? this.hasScrolledToBottom,
      canAccept: canAccept ?? this.canAccept,
    );
}

// Optional Consents State
class ConsentOptionalDisplay extends ConsentState {

  const ConsentOptionalDisplay({
    required this.optionalConsents,
    required this.selections,
  });
  final List<ConsentType> optionalConsents;
  final Map<ConsentTypeId, bool> selections;

  ConsentOptionalDisplay copyWith({
    final List<ConsentType>? optionalConsents,
    final Map<ConsentTypeId, bool>? selections,
  }) => ConsentOptionalDisplay(
      optionalConsents: optionalConsents ?? this.optionalConsents,
      selections: selections ?? this.selections,
    );
}

// Progress State
class ConsentProgress extends ConsentState {

  const ConsentProgress({
    required this.currentStep,
    required this.totalSteps,
    required this.completedConsents,
  });
  final int currentStep;
  final int totalSteps;
  final List<UserConsent> completedConsents;
}

// Completion State
class ConsentCompleted extends ConsentState {

  const ConsentCompleted({required this.acceptedConsents});
  final List<UserConsent> acceptedConsents;
}

// Error State
class ConsentError extends ConsentState {

  const ConsentError({required this.message, this.previousState});
  final String message;
  final ConsentState? previousState;
}

// Decline Warning State
class ConsentDeclineWarning extends ConsentState {

  const ConsentDeclineWarning({
    required this.consentType,
    required this.previousState,
  });
  final ConsentType consentType;
  final ConsentState previousState;
}
