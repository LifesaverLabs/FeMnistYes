// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/consent_document.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';
import 'package:safeword/features/user_consents/presentation/bloc/consent_state.dart';

void main() {
  group('ConsentInitial', () {
    test('can be instantiated', () {
      final state = ConsentInitial();
      expect(state, isA<ConsentState>());
    });

    test('is a ConsentState', () {
      final state = ConsentInitial();
      expect(state, isA<ConsentInitial>());
    });
  });

  group('ConsentLoading', () {
    test('can be instantiated', () {
      final state = ConsentLoading();
      expect(state, isA<ConsentState>());
    });

    test('is a ConsentState', () {
      final state = ConsentLoading();
      expect(state, isA<ConsentLoading>());
    });
  });

  group('ConsentAgeVerification', () {
    test('can be instantiated', () {
      final state = ConsentAgeVerification();
      expect(state, isA<ConsentState>());
    });

    test('is a ConsentState', () {
      final state = ConsentAgeVerification();
      expect(state, isA<ConsentAgeVerification>());
    });
  });

  group('ConsentAgeVerified', () {
    test('stores birth date', () {
      final birthDate = DateTime(1990, 5, 15);
      final state = ConsentAgeVerified(birthDate: birthDate);

      expect(state.birthDate.year, 1990);
      expect(state.birthDate.month, 5);
      expect(state.birthDate.day, 15);
    });

    test('is a ConsentState', () {
      final state = ConsentAgeVerified(birthDate: DateTime(2000, 1, 1));
      expect(state, isA<ConsentState>());
    });

    test('stores different birth dates', () {
      final birthDate1 = DateTime(1985, 12, 25);
      final birthDate2 = DateTime(2002, 7, 4);

      final state1 = ConsentAgeVerified(birthDate: birthDate1);
      final state2 = ConsentAgeVerified(birthDate: birthDate2);

      expect(state1.birthDate, birthDate1);
      expect(state2.birthDate, birthDate2);
    });
  });

  group('ConsentAgeVerificationFailed', () {
    test('stores message', () {
      const state = ConsentAgeVerificationFailed(message: 'Must be 18 or older');
      expect(state.message, 'Must be 18 or older');
    });

    test('is a ConsentState', () {
      const state =
          ConsentAgeVerificationFailed(message: 'Age verification failed');
      expect(state, isA<ConsentState>());
    });

    test('stores different error messages', () {
      const state1 =
          ConsentAgeVerificationFailed(message: 'You must be 18 or older');
      const state2 =
          ConsentAgeVerificationFailed(message: 'Invalid date of birth');
      const state3 =
          ConsentAgeVerificationFailed(message: 'Date cannot be in the future');

      expect(state1.message, 'You must be 18 or older');
      expect(state2.message, 'Invalid date of birth');
      expect(state3.message, 'Date cannot be in the future');
    });

    test('handles empty message', () {
      const state = ConsentAgeVerificationFailed(message: '');
      expect(state.message, isEmpty);
    });
  });

  group('ConsentDocumentDisplay', () {
    late ConsentDocument document;
    late ConsentType consentType;

    setUp(() {
      document = ConsentDocument(
        documentId: 'doc-1',
        consentTypeId: ConsentTypeId.termsAndConditions,
        version: '1.0',
        title: 'Terms and Conditions',
        content: 'Test content',
        effectiveDate: DateTime(2025, 1, 1),
        createdAt: DateTime(2025, 1, 1),
      );
      consentType = ConsentType.fromId(ConsentTypeId.termsAndConditions);
    });

    test('stores all required fields', () {
      final state = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
      );

      expect(state.document, document);
      expect(state.consentType, consentType);
    });

    test('has default values for optional fields', () {
      final state = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
      );

      expect(state.hasScrolledToBottom, false);
      expect(state.canAccept, false);
    });

    test('stores custom values for optional fields', () {
      final state = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
        hasScrolledToBottom: true,
        canAccept: true,
      );

      expect(state.hasScrolledToBottom, true);
      expect(state.canAccept, true);
    });

    test('is a ConsentState', () {
      final state = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
      );

      expect(state, isA<ConsentState>());
    });

    group('copyWith', () {
      test('returns new instance with same values when no parameters', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
          hasScrolledToBottom: true,
          canAccept: true,
        );

        final copy = original.copyWith();

        expect(copy.document, original.document);
        expect(copy.consentType, original.consentType);
        expect(copy.hasScrolledToBottom, original.hasScrolledToBottom);
        expect(copy.canAccept, original.canAccept);
      });

      test('updates document', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        );

        final newDocument = ConsentDocument(
          documentId: 'doc-2',
          consentTypeId: ConsentTypeId.privacyPolicy,
          version: '2.0',
          title: 'Privacy Policy',
          content: 'New content',
          effectiveDate: DateTime(2025, 2, 1),
          createdAt: DateTime(2025, 2, 1),
        );

        final copy = original.copyWith(document: newDocument);

        expect(copy.document, newDocument);
        expect(copy.consentType, original.consentType);
      });

      test('updates consentType', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        );

        final newConsentType = ConsentType.fromId(ConsentTypeId.privacyPolicy);

        final copy = original.copyWith(consentType: newConsentType);

        expect(copy.consentType, newConsentType);
        expect(copy.document, original.document);
      });

      test('updates hasScrolledToBottom', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        );

        final copy = original.copyWith(hasScrolledToBottom: true);

        expect(copy.hasScrolledToBottom, true);
      });

      test('updates canAccept', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        );

        final copy = original.copyWith(canAccept: true);

        expect(copy.canAccept, true);
      });

      test('updates multiple fields', () {
        final original = ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        );

        final copy = original.copyWith(
          hasScrolledToBottom: true,
          canAccept: true,
        );

        expect(copy.hasScrolledToBottom, true);
        expect(copy.canAccept, true);
        expect(copy.document, original.document);
        expect(copy.consentType, original.consentType);
      });
    });
  });

  group('ConsentOptionalDisplay', () {
    late List<ConsentType> optionalConsents;
    late Map<ConsentTypeId, bool> selections;

    setUp(() {
      optionalConsents = [
        ConsentType.fromId(ConsentTypeId.marketingCommunications),
        ConsentType.fromId(ConsentTypeId.dataSharing),
        ConsentType.fromId(ConsentTypeId.researchParticipation),
      ];
      selections = {
        ConsentTypeId.marketingCommunications: true,
        ConsentTypeId.dataSharing: false,
        ConsentTypeId.researchParticipation: true,
      };
    });

    test('stores optional consents list', () {
      final state = ConsentOptionalDisplay(
        optionalConsents: optionalConsents,
        selections: selections,
      );

      expect(state.optionalConsents, optionalConsents);
      expect(state.optionalConsents.length, 3);
    });

    test('stores selections map', () {
      final state = ConsentOptionalDisplay(
        optionalConsents: optionalConsents,
        selections: selections,
      );

      expect(state.selections, selections);
      expect(state.selections[ConsentTypeId.marketingCommunications], true);
      expect(state.selections[ConsentTypeId.dataSharing], false);
      expect(state.selections[ConsentTypeId.researchParticipation], true);
    });

    test('is a ConsentState', () {
      final state = ConsentOptionalDisplay(
        optionalConsents: optionalConsents,
        selections: selections,
      );

      expect(state, isA<ConsentState>());
    });

    test('handles empty lists', () {
      final state = ConsentOptionalDisplay(
        optionalConsents: [],
        selections: {},
      );

      expect(state.optionalConsents, isEmpty);
      expect(state.selections, isEmpty);
    });

    group('copyWith', () {
      test('returns new instance with same values when no parameters', () {
        final original = ConsentOptionalDisplay(
          optionalConsents: optionalConsents,
          selections: selections,
        );

        final copy = original.copyWith();

        expect(copy.optionalConsents, original.optionalConsents);
        expect(copy.selections, original.selections);
      });

      test('updates optionalConsents', () {
        final original = ConsentOptionalDisplay(
          optionalConsents: optionalConsents,
          selections: selections,
        );

        final newOptionalConsents = [
          ConsentType.fromId(ConsentTypeId.marketingCommunications),
        ];

        final copy = original.copyWith(optionalConsents: newOptionalConsents);

        expect(copy.optionalConsents, newOptionalConsents);
        expect(copy.selections, original.selections);
      });

      test('updates selections', () {
        final original = ConsentOptionalDisplay(
          optionalConsents: optionalConsents,
          selections: selections,
        );

        final newSelections = {
          ConsentTypeId.marketingCommunications: false,
          ConsentTypeId.dataSharing: true,
        };

        final copy = original.copyWith(selections: newSelections);

        expect(copy.selections, newSelections);
        expect(copy.optionalConsents, original.optionalConsents);
      });

      test('updates both fields', () {
        final original = ConsentOptionalDisplay(
          optionalConsents: optionalConsents,
          selections: selections,
        );

        final newOptionalConsents = <ConsentType>[];
        final newSelections = <ConsentTypeId, bool>{};

        final copy = original.copyWith(
          optionalConsents: newOptionalConsents,
          selections: newSelections,
        );

        expect(copy.optionalConsents, isEmpty);
        expect(copy.selections, isEmpty);
      });
    });
  });

  group('ConsentProgress', () {
    test('stores current step', () {
      const state = ConsentProgress(
        currentStep: 2,
        totalSteps: 5,
        completedConsents: [],
      );

      expect(state.currentStep, 2);
    });

    test('stores total steps', () {
      const state = ConsentProgress(
        currentStep: 1,
        totalSteps: 4,
        completedConsents: [],
      );

      expect(state.totalSteps, 4);
    });

    test('stores completed consents', () {
      final completedConsents = [
        UserConsent(
          consentId: 'consent-1',
          userId: 'user-1',
          documentId: 'doc-1',
          action: ConsentAction.accepted,
          timestamp: DateTime(2025, 1, 15),
          method: ConsentMethod.checkbox,
        ),
      ];

      final state = ConsentProgress(
        currentStep: 1,
        totalSteps: 3,
        completedConsents: completedConsents,
      );

      expect(state.completedConsents.length, 1);
      expect(state.completedConsents.first.consentId, 'consent-1');
    });

    test('is a ConsentState', () {
      const state = ConsentProgress(
        currentStep: 0,
        totalSteps: 1,
        completedConsents: [],
      );

      expect(state, isA<ConsentState>());
    });

    test('handles zero-based current step', () {
      const state = ConsentProgress(
        currentStep: 0,
        totalSteps: 5,
        completedConsents: [],
      );

      expect(state.currentStep, 0);
    });

    test('handles single step flow', () {
      const state = ConsentProgress(
        currentStep: 1,
        totalSteps: 1,
        completedConsents: [],
      );

      expect(state.currentStep, 1);
      expect(state.totalSteps, 1);
    });

    test('handles many steps', () {
      const state = ConsentProgress(
        currentStep: 50,
        totalSteps: 100,
        completedConsents: [],
      );

      expect(state.currentStep, 50);
      expect(state.totalSteps, 100);
    });
  });

  group('ConsentCompleted', () {
    test('stores accepted consents', () {
      final acceptedConsents = [
        UserConsent(
          consentId: 'consent-1',
          userId: 'user-1',
          documentId: 'doc-1',
          action: ConsentAction.accepted,
          timestamp: DateTime(2025, 1, 15),
          method: ConsentMethod.checkbox,
        ),
        UserConsent(
          consentId: 'consent-2',
          userId: 'user-1',
          documentId: 'doc-2',
          action: ConsentAction.accepted,
          timestamp: DateTime(2025, 1, 15),
          method: ConsentMethod.button,
        ),
      ];

      final state = ConsentCompleted(acceptedConsents: acceptedConsents);

      expect(state.acceptedConsents.length, 2);
      expect(state.acceptedConsents[0].consentId, 'consent-1');
      expect(state.acceptedConsents[1].consentId, 'consent-2');
    });

    test('is a ConsentState', () {
      const state = ConsentCompleted(acceptedConsents: []);
      expect(state, isA<ConsentState>());
    });

    test('handles empty list', () {
      const state = ConsentCompleted(acceptedConsents: []);
      expect(state.acceptedConsents, isEmpty);
    });

    test('handles single consent', () {
      final acceptedConsents = [
        UserConsent(
          consentId: 'single-consent',
          userId: 'user-1',
          documentId: 'doc-1',
          action: ConsentAction.accepted,
          timestamp: DateTime(2025, 1, 15),
          method: ConsentMethod.biometric,
        ),
      ];

      final state = ConsentCompleted(acceptedConsents: acceptedConsents);

      expect(state.acceptedConsents.length, 1);
    });
  });

  group('ConsentError', () {
    test('stores error message', () {
      const state = ConsentError(message: 'Something went wrong');
      expect(state.message, 'Something went wrong');
    });

    test('is a ConsentState', () {
      const state = ConsentError(message: 'Error');
      expect(state, isA<ConsentState>());
    });

    test('stores null previous state by default', () {
      const state = ConsentError(message: 'Error');
      expect(state.previousState, isNull);
    });

    test('stores previous state', () {
      final previousState = ConsentLoading();
      final state = ConsentError(
        message: 'Error',
        previousState: previousState,
      );

      expect(state.previousState, previousState);
    });

    test('stores different previous states', () {
      final initialState = ConsentInitial();
      final loadingState = ConsentLoading();
      final ageVerificationState = ConsentAgeVerification();

      final error1 = ConsentError(
        message: 'Error 1',
        previousState: initialState,
      );
      final error2 = ConsentError(
        message: 'Error 2',
        previousState: loadingState,
      );
      final error3 = ConsentError(
        message: 'Error 3',
        previousState: ageVerificationState,
      );

      expect(error1.previousState, isA<ConsentInitial>());
      expect(error2.previousState, isA<ConsentLoading>());
      expect(error3.previousState, isA<ConsentAgeVerification>());
    });

    test('handles empty message', () {
      const state = ConsentError(message: '');
      expect(state.message, isEmpty);
    });

    test('handles long error message', () {
      final longMessage = 'Error ' * 100;
      final state = ConsentError(message: longMessage);
      expect(state.message, longMessage);
    });
  });

  group('ConsentDeclineWarning', () {
    test('stores consent type', () {
      final consentType = ConsentType.fromId(ConsentTypeId.termsAndConditions);
      final previousState = ConsentLoading();

      final state = ConsentDeclineWarning(
        consentType: consentType,
        previousState: previousState,
      );

      expect(state.consentType, consentType);
    });

    test('stores previous state', () {
      final consentType = ConsentType.fromId(ConsentTypeId.privacyPolicy);
      final previousState = ConsentAgeVerification();

      final state = ConsentDeclineWarning(
        consentType: consentType,
        previousState: previousState,
      );

      expect(state.previousState, previousState);
    });

    test('is a ConsentState', () {
      final consentType = ConsentType.fromId(ConsentTypeId.ageVerification);
      final previousState = ConsentInitial();

      final state = ConsentDeclineWarning(
        consentType: consentType,
        previousState: previousState,
      );

      expect(state, isA<ConsentState>());
    });

    test('handles different consent types', () {
      final previousState = ConsentLoading();

      final termsState = ConsentDeclineWarning(
        consentType: ConsentType.fromId(ConsentTypeId.termsAndConditions),
        previousState: previousState,
      );
      final privacyState = ConsentDeclineWarning(
        consentType: ConsentType.fromId(ConsentTypeId.privacyPolicy),
        previousState: previousState,
      );
      final safetyState = ConsentDeclineWarning(
        consentType: ConsentType.fromId(ConsentTypeId.safetyCommitment),
        previousState: previousState,
      );

      expect(
        termsState.consentType.id,
        ConsentTypeId.termsAndConditions,
      );
      expect(privacyState.consentType.id, ConsentTypeId.privacyPolicy);
      expect(safetyState.consentType.id, ConsentTypeId.safetyCommitment);
    });

    test('can have document display as previous state', () {
      final document = ConsentDocument(
        documentId: 'doc-1',
        consentTypeId: ConsentTypeId.termsAndConditions,
        version: '1.0',
        title: 'Terms',
        content: 'Content',
        effectiveDate: DateTime(2025, 1, 1),
        createdAt: DateTime(2025, 1, 1),
      );
      final consentType = ConsentType.fromId(ConsentTypeId.termsAndConditions);

      final documentDisplay = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
        hasScrolledToBottom: true,
        canAccept: true,
      );

      final state = ConsentDeclineWarning(
        consentType: consentType,
        previousState: documentDisplay,
      );

      expect(state.previousState, isA<ConsentDocumentDisplay>());
      expect(
        (state.previousState as ConsentDocumentDisplay).hasScrolledToBottom,
        true,
      );
    });
  });

  group('State type checking', () {
    test('all states extend ConsentState', () {
      final states = <ConsentState>[
        ConsentInitial(),
        ConsentLoading(),
        ConsentAgeVerification(),
        ConsentAgeVerified(birthDate: DateTime(1990, 1, 1)),
        const ConsentAgeVerificationFailed(message: 'Error'),
        ConsentDocumentDisplay(
          document: ConsentDocument(
            documentId: 'doc-1',
            consentTypeId: ConsentTypeId.termsAndConditions,
            version: '1.0',
            title: 'Terms',
            content: 'Content',
            effectiveDate: DateTime(2025, 1, 1),
            createdAt: DateTime(2025, 1, 1),
          ),
          consentType: ConsentType.fromId(ConsentTypeId.termsAndConditions),
        ),
        ConsentOptionalDisplay(
          optionalConsents: [],
          selections: {},
        ),
        const ConsentProgress(
          currentStep: 1,
          totalSteps: 5,
          completedConsents: [],
        ),
        const ConsentCompleted(acceptedConsents: []),
        const ConsentError(message: 'Error'),
        ConsentDeclineWarning(
          consentType: ConsentType.fromId(ConsentTypeId.termsAndConditions),
          previousState: ConsentInitial(),
        ),
      ];

      for (final state in states) {
        expect(state, isA<ConsentState>());
      }
    });
  });
}
