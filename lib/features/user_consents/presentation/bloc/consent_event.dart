// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Project imports:
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';

abstract class ConsentEvent {
  const ConsentEvent();
}

// Age Verification Events
class ConsentStartAgeVerification extends ConsentEvent {}

class ConsentSubmitAge extends ConsentEvent {
  const ConsentSubmitAge({required this.birthDate});
  final DateTime birthDate;
}

// Navigation Events
class ConsentNavigateNext extends ConsentEvent {}

class ConsentNavigatePrevious extends ConsentEvent {}

// Document Events
class ConsentLoadDocument extends ConsentEvent {
  const ConsentLoadDocument({required this.consentTypeId});
  final ConsentTypeId consentTypeId;
}

class ConsentScrolledToBottom extends ConsentEvent {}

class ConsentAcceptDocument extends ConsentEvent {
  const ConsentAcceptDocument({required this.documentId});
  final String documentId;
}

class ConsentDeclineDocument extends ConsentEvent {
  const ConsentDeclineDocument({required this.documentId});
  final String documentId;
}

// Optional Consents Events
class ConsentLoadOptional extends ConsentEvent {}

class ConsentToggleOptional extends ConsentEvent {
  const ConsentToggleOptional({
    required this.consentTypeId,
    required this.isAccepted,
  });
  final ConsentTypeId consentTypeId;
  final bool isAccepted;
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
