// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/presentation/bloc/consent_event.dart';

void main() {
  group('ConsentStartAgeVerification', () {
    test('can be instantiated', () {
      final event = ConsentStartAgeVerification();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentStartAgeVerification();
      expect(event, isA<ConsentStartAgeVerification>());
    });
  });

  group('ConsentSubmitAge', () {
    test('stores birth date', () {
      final birthDate = DateTime(1990, 5, 15);
      final event = ConsentSubmitAge(birthDate: birthDate);

      expect(event.birthDate, birthDate);
    });

    test('is a ConsentEvent', () {
      final event = ConsentSubmitAge(birthDate: DateTime(2000));
      expect(event, isA<ConsentEvent>());
    });

    test('stores different birth dates', () {
      final birthDate1 = DateTime(1985, 12, 25);
      final birthDate2 = DateTime(2002, 7, 4);
      final birthDate3 = DateTime(1970);

      final event1 = ConsentSubmitAge(birthDate: birthDate1);
      final event2 = ConsentSubmitAge(birthDate: birthDate2);
      final event3 = ConsentSubmitAge(birthDate: birthDate3);

      expect(event1.birthDate, birthDate1);
      expect(event2.birthDate, birthDate2);
      expect(event3.birthDate, birthDate3);
    });

    test('preserves time component of birth date', () {
      final birthDate = DateTime(1990, 5, 15, 10, 30, 45);
      final event = ConsentSubmitAge(birthDate: birthDate);

      expect(event.birthDate.hour, 10);
      expect(event.birthDate.minute, 30);
      expect(event.birthDate.second, 45);
    });
  });

  group('ConsentNavigateNext', () {
    test('can be instantiated', () {
      final event = ConsentNavigateNext();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentNavigateNext();
      expect(event, isA<ConsentNavigateNext>());
    });
  });

  group('ConsentNavigatePrevious', () {
    test('can be instantiated', () {
      final event = ConsentNavigatePrevious();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentNavigatePrevious();
      expect(event, isA<ConsentNavigatePrevious>());
    });
  });

  group('ConsentLoadDocument', () {
    test('stores consent type id', () {
      const event = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.termsAndConditions,
      );

      expect(event.consentTypeId, ConsentTypeId.termsAndConditions);
    });

    test('is a ConsentEvent', () {
      const event = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.privacyPolicy,
      );
      expect(event, isA<ConsentEvent>());
    });

    test('stores different consent type ids', () {
      const termsEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.termsAndConditions,
      );
      const privacyEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.privacyPolicy,
      );
      const ageEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.ageVerification,
      );
      const marketingEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.marketingCommunications,
      );
      const dataSharingEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.dataSharing,
      );
      const researchEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.researchParticipation,
      );
      const safetyEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.safetyCommitment,
      );

      expect(termsEvent.consentTypeId, ConsentTypeId.termsAndConditions);
      expect(privacyEvent.consentTypeId, ConsentTypeId.privacyPolicy);
      expect(ageEvent.consentTypeId, ConsentTypeId.ageVerification);
      expect(
        marketingEvent.consentTypeId,
        ConsentTypeId.marketingCommunications,
      );
      expect(dataSharingEvent.consentTypeId, ConsentTypeId.dataSharing);
      expect(researchEvent.consentTypeId, ConsentTypeId.researchParticipation);
      expect(safetyEvent.consentTypeId, ConsentTypeId.safetyCommitment);
    });
  });

  group('ConsentScrolledToBottom', () {
    test('can be instantiated', () {
      final event = ConsentScrolledToBottom();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentScrolledToBottom();
      expect(event, isA<ConsentScrolledToBottom>());
    });
  });

  group('ConsentAcceptDocument', () {
    test('stores document id', () {
      const event = ConsentAcceptDocument(documentId: 'doc-123');

      expect(event.documentId, 'doc-123');
    });

    test('is a ConsentEvent', () {
      const event = ConsentAcceptDocument(documentId: 'doc-456');
      expect(event, isA<ConsentEvent>());
    });

    test('stores different document ids', () {
      const event1 = ConsentAcceptDocument(documentId: 'terms-v1');
      const event2 = ConsentAcceptDocument(documentId: 'privacy-v2');
      const event3 = ConsentAcceptDocument(
        documentId: '550e8400-e29b-41d4-a716-446655440000',
      );

      expect(event1.documentId, 'terms-v1');
      expect(event2.documentId, 'privacy-v2');
      expect(event3.documentId, '550e8400-e29b-41d4-a716-446655440000');
    });

    test('handles empty document id', () {
      const event = ConsentAcceptDocument(documentId: '');
      expect(event.documentId, isEmpty);
    });
  });

  group('ConsentDeclineDocument', () {
    test('stores document id', () {
      const event = ConsentDeclineDocument(documentId: 'doc-789');

      expect(event.documentId, 'doc-789');
    });

    test('is a ConsentEvent', () {
      const event = ConsentDeclineDocument(documentId: 'doc-abc');
      expect(event, isA<ConsentEvent>());
    });

    test('stores different document ids', () {
      const event1 = ConsentDeclineDocument(documentId: 'terms-decline');
      const event2 = ConsentDeclineDocument(documentId: 'privacy-decline');
      const event3 = ConsentDeclineDocument(documentId: '12345');

      expect(event1.documentId, 'terms-decline');
      expect(event2.documentId, 'privacy-decline');
      expect(event3.documentId, '12345');
    });

    test('handles empty document id', () {
      const event = ConsentDeclineDocument(documentId: '');
      expect(event.documentId, isEmpty);
    });
  });

  group('ConsentLoadOptional', () {
    test('can be instantiated', () {
      final event = ConsentLoadOptional();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentLoadOptional();
      expect(event, isA<ConsentLoadOptional>());
    });
  });

  group('ConsentToggleOptional', () {
    test('stores consent type id', () {
      const event = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.marketingCommunications,
        isAccepted: true,
      );

      expect(event.consentTypeId, ConsentTypeId.marketingCommunications);
    });

    test('stores isAccepted true', () {
      const event = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.dataSharing,
        isAccepted: true,
      );

      expect(event.isAccepted, true);
    });

    test('stores isAccepted false', () {
      const event = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.researchParticipation,
        isAccepted: false,
      );

      expect(event.isAccepted, false);
    });

    test('is a ConsentEvent', () {
      const event = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.marketingCommunications,
        isAccepted: true,
      );
      expect(event, isA<ConsentEvent>());
    });

    test('handles all optional consent types', () {
      const marketingEvent = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.marketingCommunications,
        isAccepted: true,
      );
      const dataSharingEvent = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.dataSharing,
        isAccepted: false,
      );
      const researchEvent = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.researchParticipation,
        isAccepted: true,
      );

      expect(
        marketingEvent.consentTypeId,
        ConsentTypeId.marketingCommunications,
      );
      expect(dataSharingEvent.consentTypeId, ConsentTypeId.dataSharing);
      expect(researchEvent.consentTypeId, ConsentTypeId.researchParticipation);
    });
  });

  group('ConsentSubmitOptional', () {
    test('can be instantiated', () {
      final event = ConsentSubmitOptional();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentSubmitOptional();
      expect(event, isA<ConsentSubmitOptional>());
    });
  });

  group('ConsentSkipOptional', () {
    test('can be instantiated', () {
      final event = ConsentSkipOptional();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentSkipOptional();
      expect(event, isA<ConsentSkipOptional>());
    });
  });

  group('ConsentComplete', () {
    test('can be instantiated', () {
      final event = ConsentComplete();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentComplete();
      expect(event, isA<ConsentComplete>());
    });
  });

  group('ConsentRetryFromError', () {
    test('can be instantiated', () {
      final event = ConsentRetryFromError();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentRetryFromError();
      expect(event, isA<ConsentRetryFromError>());
    });
  });

  group('ConsentConfirmDecline', () {
    test('can be instantiated', () {
      final event = ConsentConfirmDecline();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentConfirmDecline();
      expect(event, isA<ConsentConfirmDecline>());
    });
  });

  group('ConsentCancelDecline', () {
    test('can be instantiated', () {
      final event = ConsentCancelDecline();
      expect(event, isA<ConsentEvent>());
    });

    test('is a ConsentEvent', () {
      final event = ConsentCancelDecline();
      expect(event, isA<ConsentCancelDecline>());
    });
  });

  group('Event type checking', () {
    test('all events extend ConsentEvent', () {
      final events = <ConsentEvent>[
        ConsentStartAgeVerification(),
        ConsentSubmitAge(birthDate: DateTime(1990)),
        ConsentNavigateNext(),
        ConsentNavigatePrevious(),
        const ConsentLoadDocument(
          consentTypeId: ConsentTypeId.termsAndConditions,
        ),
        ConsentScrolledToBottom(),
        const ConsentAcceptDocument(documentId: 'doc-1'),
        const ConsentDeclineDocument(documentId: 'doc-2'),
        ConsentLoadOptional(),
        const ConsentToggleOptional(
          consentTypeId: ConsentTypeId.marketingCommunications,
          isAccepted: true,
        ),
        ConsentSubmitOptional(),
        ConsentSkipOptional(),
        ConsentComplete(),
        ConsentRetryFromError(),
        ConsentConfirmDecline(),
        ConsentCancelDecline(),
      ];

      for (final event in events) {
        expect(event, isA<ConsentEvent>());
      }
    });

    test('navigation events are distinct', () {
      final nextEvent = ConsentNavigateNext();
      final previousEvent = ConsentNavigatePrevious();

      expect(nextEvent, isA<ConsentNavigateNext>());
      expect(previousEvent, isA<ConsentNavigatePrevious>());
      expect(nextEvent, isNot(isA<ConsentNavigatePrevious>()));
      expect(previousEvent, isNot(isA<ConsentNavigateNext>()));
    });

    test('document events are distinct', () {
      const acceptEvent = ConsentAcceptDocument(documentId: 'doc');
      const declineEvent = ConsentDeclineDocument(documentId: 'doc');

      expect(acceptEvent, isA<ConsentAcceptDocument>());
      expect(declineEvent, isA<ConsentDeclineDocument>());
      expect(acceptEvent, isNot(isA<ConsentDeclineDocument>()));
      expect(declineEvent, isNot(isA<ConsentAcceptDocument>()));
    });

    test('optional events are distinct', () {
      final loadEvent = ConsentLoadOptional();
      final submitEvent = ConsentSubmitOptional();
      final skipEvent = ConsentSkipOptional();
      const toggleEvent = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.marketingCommunications,
        isAccepted: true,
      );

      expect(loadEvent, isA<ConsentLoadOptional>());
      expect(submitEvent, isA<ConsentSubmitOptional>());
      expect(skipEvent, isA<ConsentSkipOptional>());
      expect(toggleEvent, isA<ConsentToggleOptional>());

      expect(loadEvent, isNot(isA<ConsentSubmitOptional>()));
      expect(submitEvent, isNot(isA<ConsentSkipOptional>()));
      expect(skipEvent, isNot(isA<ConsentLoadOptional>()));
    });

    test('decline confirmation events are distinct', () {
      final confirmEvent = ConsentConfirmDecline();
      final cancelEvent = ConsentCancelDecline();

      expect(confirmEvent, isA<ConsentConfirmDecline>());
      expect(cancelEvent, isA<ConsentCancelDecline>());
      expect(confirmEvent, isNot(isA<ConsentCancelDecline>()));
      expect(cancelEvent, isNot(isA<ConsentConfirmDecline>()));
    });
  });

  group('Age verification flow events', () {
    test('can create complete age verification flow', () {
      // Start verification
      final startEvent = ConsentStartAgeVerification();
      expect(startEvent, isA<ConsentStartAgeVerification>());

      // Submit age
      final submitEvent = ConsentSubmitAge(birthDate: DateTime(1990, 5, 15));
      expect(submitEvent.birthDate.year, 1990);
    });
  });

  group('Document flow events', () {
    test('can create complete document flow', () {
      // Load document
      const loadEvent = ConsentLoadDocument(
        consentTypeId: ConsentTypeId.termsAndConditions,
      );
      expect(loadEvent.consentTypeId, ConsentTypeId.termsAndConditions);

      // Scroll to bottom
      final scrollEvent = ConsentScrolledToBottom();
      expect(scrollEvent, isA<ConsentScrolledToBottom>());

      // Accept document
      const acceptEvent = ConsentAcceptDocument(documentId: 'terms-v1');
      expect(acceptEvent.documentId, 'terms-v1');

      // Navigate next
      final nextEvent = ConsentNavigateNext();
      expect(nextEvent, isA<ConsentNavigateNext>());
    });

    test('can create decline flow', () {
      // Decline document
      const declineEvent = ConsentDeclineDocument(documentId: 'terms-v1');
      expect(declineEvent.documentId, 'terms-v1');

      // Cancel decline
      final cancelEvent = ConsentCancelDecline();
      expect(cancelEvent, isA<ConsentCancelDecline>());

      // Or confirm decline
      final confirmEvent = ConsentConfirmDecline();
      expect(confirmEvent, isA<ConsentConfirmDecline>());
    });
  });

  group('Optional consents flow events', () {
    test('can create complete optional consents flow', () {
      // Load optional consents
      final loadEvent = ConsentLoadOptional();
      expect(loadEvent, isA<ConsentLoadOptional>());

      // Toggle some consents
      const toggleEvent1 = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.marketingCommunications,
        isAccepted: true,
      );
      const toggleEvent2 = ConsentToggleOptional(
        consentTypeId: ConsentTypeId.dataSharing,
        isAccepted: false,
      );

      expect(toggleEvent1.isAccepted, true);
      expect(toggleEvent2.isAccepted, false);

      // Submit optional consents
      final submitEvent = ConsentSubmitOptional();
      expect(submitEvent, isA<ConsentSubmitOptional>());
    });

    test('can skip optional consents', () {
      final loadEvent = ConsentLoadOptional();
      expect(loadEvent, isA<ConsentLoadOptional>());

      final skipEvent = ConsentSkipOptional();
      expect(skipEvent, isA<ConsentSkipOptional>());
    });
  });

  group('Error recovery flow events', () {
    test('can create error recovery flow', () {
      final retryEvent = ConsentRetryFromError();
      expect(retryEvent, isA<ConsentRetryFromError>());
    });
  });

  group('Completion flow events', () {
    test('can create completion event', () {
      final completeEvent = ConsentComplete();
      expect(completeEvent, isA<ConsentComplete>());
    });
  });
}
