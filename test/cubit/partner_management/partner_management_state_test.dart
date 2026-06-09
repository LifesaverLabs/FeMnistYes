// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/partner_management/partner_management_state.dart';
import 'package:safeword/models/partner_profile.dart';

void main() {
  final now = DateTime.now();

  PartnerProfile createTestPartner({
    final int partnerId = 1,
    final String userId = 'test-user',
    final String displayName = 'Test Partner',
    final String relationshipType = 'Partner',
    final VerificationLevel verificationLevel = VerificationLevel.unverified,
  }) =>
      PartnerProfile(
        partnerId: partnerId,
        userId: userId,
        displayName: displayName,
        relationshipType: relationshipType,
        verificationLevel: verificationLevel,
        createdAt: now,
        updatedAt: now,
      );

  group('PartnerManagementInitial', () {
    test('can be instantiated', () {
      final state = PartnerManagementInitial();
      expect(state, isA<PartnerManagementState>());
    });

    test('is a PartnerManagementState', () {
      final state = PartnerManagementInitial();
      expect(state, isA<PartnerManagementInitial>());
    });

    test('props is empty', () {
      final state = PartnerManagementInitial();
      expect(state.props, isEmpty);
    });

    test('two instances are equal', () {
      final state1 = PartnerManagementInitial();
      final state2 = PartnerManagementInitial();
      expect(state1, state2);
    });
  });

  group('PartnerManagementLoading', () {
    test('can be instantiated', () {
      final state = PartnerManagementLoading();
      expect(state, isA<PartnerManagementState>());
    });

    test('is a PartnerManagementState', () {
      final state = PartnerManagementLoading();
      expect(state, isA<PartnerManagementLoading>());
    });

    test('props is empty', () {
      final state = PartnerManagementLoading();
      expect(state.props, isEmpty);
    });

    test('two instances are equal', () {
      final state1 = PartnerManagementLoading();
      final state2 = PartnerManagementLoading();
      expect(state1, state2);
    });
  });

  group('PartnerManagementLoaded', () {
    test('creates with default empty lists', () {
      const state = PartnerManagementLoaded();

      expect(state.currentPartner, null);
      expect(state.partnerHistory, isEmpty);
      expect(state.verifications, isEmpty);
      expect(state.devices, isEmpty);
    });

    test('creates with currentPartner', () {
      final partner = createTestPartner();
      final state = PartnerManagementLoaded(
        currentPartner: partner,
      );

      expect(state.currentPartner, partner);
    });

    test('creates with partner history', () {
      final partners = [
        createTestPartner(partnerId: 1, displayName: 'Partner 1'),
        createTestPartner(partnerId: 2, displayName: 'Partner 2'),
        createTestPartner(partnerId: 3, displayName: 'Partner 3'),
      ];

      final state = PartnerManagementLoaded(
        partnerHistory: partners,
        currentPartner: partners.first,
      );

      expect(state.partnerHistory.length, 3);
    });

    test('is a PartnerManagementState', () {
      const state = PartnerManagementLoaded();
      expect(state, isA<PartnerManagementState>());
    });

    test('props contains all fields', () {
      final partner = createTestPartner();
      final state = PartnerManagementLoaded(
        currentPartner: partner,
        partnerHistory: [partner],
        verifications: [],
        devices: [],
      );

      expect(state.props.length, 4);
    });

    test('two states with same values are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementLoaded(
        partnerHistory: [partner],
        currentPartner: partner,
      );
      final state2 = PartnerManagementLoaded(
        partnerHistory: [partner],
        currentPartner: partner,
      );

      expect(state1, state2);
    });

    test('two states with different partners are not equal', () {
      final partner1 = createTestPartner(partnerId: 1, displayName: 'A');
      final partner2 = createTestPartner(partnerId: 2, displayName: 'B');

      final state1 = PartnerManagementLoaded(
        partnerHistory: [partner1],
        currentPartner: partner1,
      );
      final state2 = PartnerManagementLoaded(
        partnerHistory: [partner2],
        currentPartner: partner2,
      );

      expect(state1, isNot(state2));
    });

    test('copyWith updates currentPartner', () {
      final partner1 = createTestPartner(partnerId: 1);
      final partner2 = createTestPartner(partnerId: 2);
      final state = PartnerManagementLoaded(currentPartner: partner1);

      final newState = state.copyWith(currentPartner: partner2);

      expect(newState.currentPartner, partner2);
    });

    test('copyWith updates partnerHistory', () {
      final partners = [createTestPartner()];
      const state = PartnerManagementLoaded();

      final newState = state.copyWith(partnerHistory: partners);

      expect(newState.partnerHistory.length, 1);
    });

    test('copyWith preserves other fields', () {
      final partner = createTestPartner();
      final state = PartnerManagementLoaded(
        currentPartner: partner,
        partnerHistory: [partner],
      );

      final newState = state.copyWith(partnerHistory: []);

      expect(newState.currentPartner, partner);
      expect(newState.partnerHistory, isEmpty);
    });
  });

  group('PartnerManagementCreating', () {
    test('can be instantiated', () {
      final state = PartnerManagementCreating();
      expect(state, isA<PartnerManagementState>());
    });

    test('is a PartnerManagementState', () {
      final state = PartnerManagementCreating();
      expect(state, isA<PartnerManagementCreating>());
    });

    test('props is empty', () {
      final state = PartnerManagementCreating();
      expect(state.props, isEmpty);
    });

    test('two instances are equal', () {
      final state1 = PartnerManagementCreating();
      final state2 = PartnerManagementCreating();
      expect(state1, state2);
    });
  });

  group('PartnerManagementUpdating', () {
    test('can be instantiated', () {
      const state = PartnerManagementUpdating();
      expect(state, isA<PartnerManagementState>());
    });

    test('creates with default values', () {
      const state = PartnerManagementUpdating();
      expect(state.currentPartner, null);
      expect(state.partnerHistory, isEmpty);
    });

    test('creates with current partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdating(currentPartner: partner);
      expect(state.currentPartner, partner);
    });

    test('creates with partner history', () {
      final partners = [createTestPartner()];
      final state = PartnerManagementUpdating(partnerHistory: partners);
      expect(state.partnerHistory.length, 1);
    });

    test('props contains currentPartner and partnerHistory', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdating(
        currentPartner: partner,
        partnerHistory: [partner],
      );
      expect(state.props.length, 2);
    });

    test('two states with same values are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementUpdating(
        currentPartner: partner,
        partnerHistory: [partner],
      );
      final state2 = PartnerManagementUpdating(
        currentPartner: partner,
        partnerHistory: [partner],
      );
      expect(state1, state2);
    });
  });

  group('PartnerManagementTransitioning', () {
    test('can be instantiated', () {
      const state = PartnerManagementTransitioning();
      expect(state, isA<PartnerManagementState>());
    });

    test('creates with default null values', () {
      const state = PartnerManagementTransitioning();
      expect(state.currentPartner, null);
      expect(state.newPartner, null);
    });

    test('creates with current partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementTransitioning(currentPartner: partner);
      expect(state.currentPartner, partner);
    });

    test('creates with new partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementTransitioning(newPartner: partner);
      expect(state.newPartner, partner);
    });

    test('creates with both partners for transition', () {
      final currentPartner = createTestPartner(partnerId: 1, displayName: 'Old');
      final newPartner = createTestPartner(partnerId: 2, displayName: 'New');
      final state = PartnerManagementTransitioning(
        currentPartner: currentPartner,
        newPartner: newPartner,
      );

      expect(state.currentPartner?.displayName, 'Old');
      expect(state.newPartner?.displayName, 'New');
    });

    test('props contains currentPartner and newPartner', () {
      const state = PartnerManagementTransitioning();
      expect(state.props.length, 2);
    });

    test('two states with same values are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementTransitioning(currentPartner: partner);
      final state2 = PartnerManagementTransitioning(currentPartner: partner);
      expect(state1, state2);
    });
  });

  group('PartnerManagementError', () {
    test('creates with required message', () {
      const state = PartnerManagementError(message: 'Something went wrong');
      expect(state.message, 'Something went wrong');
    });

    test('creates with default optional values', () {
      const state = PartnerManagementError(message: 'Error');
      expect(state.currentPartner, null);
      expect(state.partnerHistory, isEmpty);
    });

    test('creates with current partner preserved', () {
      final partner = createTestPartner();
      final state = PartnerManagementError(
        message: 'Error',
        currentPartner: partner,
      );
      expect(state.currentPartner, partner);
    });

    test('creates with partner history preserved', () {
      final partners = [createTestPartner()];
      final state = PartnerManagementError(
        message: 'Error',
        partnerHistory: partners,
      );
      expect(state.partnerHistory.length, 1);
    });

    test('is a PartnerManagementState', () {
      const state = PartnerManagementError(message: 'Error');
      expect(state, isA<PartnerManagementState>());
    });

    test('props contains message, currentPartner, and partnerHistory', () {
      const state = PartnerManagementError(message: 'Test error');
      expect(state.props.length, 3);
    });

    test('two errors with same values are equal', () {
      const state1 = PartnerManagementError(message: 'Same error');
      const state2 = PartnerManagementError(message: 'Same error');
      expect(state1, state2);
    });

    test('two errors with different messages are not equal', () {
      const state1 = PartnerManagementError(message: 'Error 1');
      const state2 = PartnerManagementError(message: 'Error 2');
      expect(state1, isNot(state2));
    });

    test('handles empty message', () {
      const state = PartnerManagementError(message: '');
      expect(state.message, isEmpty);
    });

    test('common error messages', () {
      const networkError = PartnerManagementError(message: 'Network error');
      const notFoundError = PartnerManagementError(message: 'Partner not found');
      const validationError = PartnerManagementError(message: 'Invalid partner data');

      expect(networkError.message, contains('Network'));
      expect(notFoundError.message, contains('not found'));
      expect(validationError.message, contains('Invalid'));
    });
  });

  group('PartnerManagementCreated', () {
    test('creates with required partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementCreated(partner: partner);
      expect(state.partner, partner);
    });

    test('is a PartnerManagementState', () {
      final partner = createTestPartner();
      final state = PartnerManagementCreated(partner: partner);
      expect(state, isA<PartnerManagementState>());
    });

    test('props contains partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementCreated(partner: partner);
      expect(state.props.length, 1);
      expect(state.props.first, partner);
    });

    test('two states with same partner are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementCreated(partner: partner);
      final state2 = PartnerManagementCreated(partner: partner);
      expect(state1, state2);
    });

    test('two states with different partners are not equal', () {
      final partner1 = createTestPartner(partnerId: 1);
      final partner2 = createTestPartner(partnerId: 2);
      final state1 = PartnerManagementCreated(partner: partner1);
      final state2 = PartnerManagementCreated(partner: partner2);
      expect(state1, isNot(state2));
    });
  });

  group('PartnerManagementUpdated', () {
    test('creates with required partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdated(partner: partner);
      expect(state.partner, partner);
    });

    test('is a PartnerManagementState', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdated(partner: partner);
      expect(state, isA<PartnerManagementState>());
    });

    test('props contains partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdated(partner: partner);
      expect(state.props.length, 1);
      expect(state.props.first, partner);
    });

    test('two states with same partner are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementUpdated(partner: partner);
      final state2 = PartnerManagementUpdated(partner: partner);
      expect(state1, state2);
    });
  });

  group('PartnerManagementTransitioned', () {
    test('can be instantiated', () {
      const state = PartnerManagementTransitioned();
      expect(state, isA<PartnerManagementState>());
    });

    test('creates with default null values', () {
      const state = PartnerManagementTransitioned();
      expect(state.previousPartner, null);
      expect(state.newPartner, null);
    });

    test('creates with previous partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementTransitioned(previousPartner: partner);
      expect(state.previousPartner, partner);
    });

    test('creates with new partner', () {
      final partner = createTestPartner();
      final state = PartnerManagementTransitioned(newPartner: partner);
      expect(state.newPartner, partner);
    });

    test('creates with both partners for completed transition', () {
      final oldPartner = createTestPartner(partnerId: 1, displayName: 'Old');
      final newPartner = createTestPartner(partnerId: 2, displayName: 'New');
      final state = PartnerManagementTransitioned(
        previousPartner: oldPartner,
        newPartner: newPartner,
      );

      expect(state.previousPartner?.displayName, 'Old');
      expect(state.newPartner?.displayName, 'New');
    });

    test('props contains previousPartner and newPartner', () {
      const state = PartnerManagementTransitioned();
      expect(state.props.length, 2);
    });

    test('two states with same values are equal', () {
      final partner = createTestPartner();
      final state1 = PartnerManagementTransitioned(newPartner: partner);
      final state2 = PartnerManagementTransitioned(newPartner: partner);
      expect(state1, state2);
    });
  });

  group('State Type Checking', () {
    test('PartnerManagementInitial is Equatable', () {
      final state = PartnerManagementInitial();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementLoading is Equatable', () {
      final state = PartnerManagementLoading();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementLoaded is Equatable', () {
      const state = PartnerManagementLoaded();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementCreating is Equatable', () {
      final state = PartnerManagementCreating();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementUpdating is Equatable', () {
      const state = PartnerManagementUpdating();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementTransitioning is Equatable', () {
      const state = PartnerManagementTransitioning();
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementError is Equatable', () {
      const state = PartnerManagementError(message: 'Error');
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementCreated is Equatable', () {
      final partner = createTestPartner();
      final state = PartnerManagementCreated(partner: partner);
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementUpdated is Equatable', () {
      final partner = createTestPartner();
      final state = PartnerManagementUpdated(partner: partner);
      expect(state.props, isA<List<Object?>>());
    });

    test('PartnerManagementTransitioned is Equatable', () {
      const state = PartnerManagementTransitioned();
      expect(state.props, isA<List<Object?>>());
    });
  });

  group('Partner Scenarios', () {
    test('no partners scenario', () {
      const state = PartnerManagementLoaded();

      expect(state.partnerHistory, isEmpty);
      expect(state.currentPartner, null);
    });

    test('single partner is current', () {
      final partner = createTestPartner();
      final state = PartnerManagementLoaded(
        partnerHistory: [partner],
        currentPartner: partner,
      );

      expect(state.partnerHistory.length, 1);
      expect(state.currentPartner, state.partnerHistory.first);
    });

    test('multiple partners with one current', () {
      final partners = [
        createTestPartner(partnerId: 1, displayName: 'First'),
        createTestPartner(partnerId: 2, displayName: 'Second'),
        createTestPartner(partnerId: 3, displayName: 'Third'),
      ];

      final state = PartnerManagementLoaded(
        partnerHistory: partners,
        currentPartner: partners[1],
      );

      expect(state.currentPartner?.displayName, 'Second');
    });

    test('partner with different verification levels', () {
      final unverified = createTestPartner(
        verificationLevel: VerificationLevel.unverified,
      );
      final basic = createTestPartner(
        partnerId: 2,
        verificationLevel: VerificationLevel.basic,
      );
      final standard = createTestPartner(
        partnerId: 3,
        verificationLevel: VerificationLevel.standard,
      );
      final enhanced = createTestPartner(
        partnerId: 4,
        verificationLevel: VerificationLevel.enhanced,
      );
      final premium = createTestPartner(
        partnerId: 5,
        verificationLevel: VerificationLevel.premium,
      );

      final state = PartnerManagementLoaded(
        partnerHistory: [unverified, basic, standard, enhanced, premium],
        currentPartner: premium,
      );

      expect(state.partnerHistory.length, 5);
      expect(state.currentPartner?.verificationLevel, VerificationLevel.premium);
    });

    test('error recovery with preserved state', () {
      final partner = createTestPartner();
      final partners = [partner];
      final errorState = PartnerManagementError(
        message: 'Network timeout',
        currentPartner: partner,
        partnerHistory: partners,
      );

      expect(errorState.message, 'Network timeout');
      expect(errorState.currentPartner, partner);
      expect(errorState.partnerHistory, partners);
    });

    test('transition workflow', () {
      final oldPartner = createTestPartner(partnerId: 1, displayName: 'Old');
      final newPartner = createTestPartner(partnerId: 2, displayName: 'New');

      // Start transition
      final transitioning = PartnerManagementTransitioning(
        currentPartner: oldPartner,
        newPartner: newPartner,
      );
      expect(transitioning.currentPartner, oldPartner);
      expect(transitioning.newPartner, newPartner);

      // Complete transition
      final transitioned = PartnerManagementTransitioned(
        previousPartner: oldPartner,
        newPartner: newPartner,
      );
      expect(transitioned.previousPartner, oldPartner);
      expect(transitioned.newPartner, newPartner);
    });
  });

  group('Verification Levels', () {
    test('all verification levels are defined', () {
      expect(VerificationLevel.values.length, 5);
    });

    test('verification level order', () {
      expect(VerificationLevel.unverified.index, 0);
      expect(VerificationLevel.basic.index, 1);
      expect(VerificationLevel.standard.index, 2);
      expect(VerificationLevel.enhanced.index, 3);
      expect(VerificationLevel.premium.index, 4);
    });

    test('unverified is lowest', () {
      expect(
        VerificationLevel.unverified.index < VerificationLevel.basic.index,
        true,
      );
    });

    test('premium is highest', () {
      expect(
        VerificationLevel.premium.index > VerificationLevel.enhanced.index,
        true,
      );
    });
  });

  group('Relationship Types', () {
    test('common relationship types', () {
      final types = [
        'Partner',
        'Boyfriend',
        'Girlfriend',
        'Spouse',
        'Fiance',
        'Dating',
        'Friend with Benefits',
        'Casual',
      ];

      for (final type in types) {
        final partner = createTestPartner(relationshipType: type);
        expect(partner.relationshipType, type);
      }
    });

    test('empty relationship type', () {
      final partner = createTestPartner(relationshipType: '');
      expect(partner.relationshipType, isEmpty);
    });
  });
}
