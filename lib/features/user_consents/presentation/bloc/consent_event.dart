// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import '../../domain/consent_type.dart';

abstract class ConsentEvent {
  const ConsentEvent();
}

// Age Verification Events
class ConsentStartAgeVerification extends ConsentEvent {}

class ConsentSubmitAge extends ConsentEvent {
  final DateTime birthDate;

  const ConsentSubmitAge({required this.birthDate});
}

// Navigation Events
class ConsentNavigateNext extends ConsentEvent {}

class ConsentNavigatePrevious extends ConsentEvent {}

// Document Events
class ConsentLoadDocument extends ConsentEvent {
  final ConsentTypeId consentTypeId;

  const ConsentLoadDocument({required this.consentTypeId});
}

class ConsentScrolledToBottom extends ConsentEvent {}

class ConsentAcceptDocument extends ConsentEvent {
  final String documentId;

  const ConsentAcceptDocument({required this.documentId});
}

class ConsentDeclineDocument extends ConsentEvent {
  final String documentId;

  const ConsentDeclineDocument({required this.documentId});
}

// Optional Consents Events
class ConsentLoadOptional extends ConsentEvent {}

class ConsentToggleOptional extends ConsentEvent {
  final ConsentTypeId consentTypeId;
  final bool isAccepted;

  const ConsentToggleOptional({
    required this.consentTypeId,
    required this.isAccepted,
  });
}

class ConsentSubmitOptional extends ConsentEvent {}

class ConsentSkipOptional extends ConsentEvent {}

// Completion Events
class ConsentComplete extends ConsentEvent {}

// Error Recovery
class ConsentRetryFromError extends ConsentEvent {}

// Decline Confirmation
class ConsentConfirmDecline extends ConsentEvent {}

class ConsentCancelDecline extends ConsentEvent {}
