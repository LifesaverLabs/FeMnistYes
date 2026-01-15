// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/partner_profile.dart';

void main() {
  group('PartnerProfile', () {
    final now = DateTime.now();

    PartnerProfile createTestProfile({
      final int partnerId = 1,
      final String displayName = 'Test Partner',
      final String userId = 'user-123',
      final DateTime? createdAt,
      final DateTime? updatedAt,
      final DateTime? dateOfBirth,
      final VerificationLevel verificationLevel = VerificationLevel.unverified,
      final RelationshipStatus relationshipStatus = RelationshipStatus.active,
      final double trustScore = 0.0,
      final bool isCurrentPartner = false,
      final int totalSessions = 0,
    }) {
      return PartnerProfile(
        partnerId: partnerId,
        displayName: displayName,
        userId: userId,
        createdAt: createdAt ?? now,
        updatedAt: updatedAt ?? now,
        dateOfBirth: dateOfBirth,
        verificationLevel: verificationLevel,
        relationshipStatus: relationshipStatus,
        trustScore: trustScore,
        isCurrentPartner: isCurrentPartner,
        totalSessions: totalSessions,
      );
    }

    group('Construction', () {
      test('creates with required fields only', () {
        final profile = createTestProfile();

        expect(profile.partnerId, 1);
        expect(profile.displayName, 'Test Partner');
        expect(profile.userId, 'user-123');
        expect(profile.globalPartnerId, isNull);
        expect(profile.realName, isNull);
        expect(profile.preferredPronouns, isNull);
        expect(profile.bio, isNull);
      });

      test('creates with all optional fields', () {
        final profile = PartnerProfile(
          partnerId: 1,
          globalPartnerId: 100,
          userId: 'user-123',
          displayName: 'Full Partner',
          realName: 'John Doe',
          preferredPronouns: 'they/them',
          bio: 'Test bio',
          dateOfBirth: DateTime.utc(1990, 6, 15),
          ageRange: '30-35',
          phoneNumber: '+1234567890',
          emailAddress: 'test@example.com',
          emergencyContact: true,
          verificationLevel: VerificationLevel.enhanced,
          verificationMethod: 'photo',
          verificationTimestamp: now,
          verificationExpiry: now.add(const Duration(days: 365)),
          trustScore: 85.5,
          profilePhotoUrl: 'https://example.com/photo.jpg',
          profilePhotos: ['photo1.jpg', 'photo2.jpg'],
          socialMediaHandles: {'twitter': '@test'},
          accessibilityNeeds: {'screenReader': true},
          communicationPreferences: {'email': true},
          privacySettings: {'showAge': false},
          relationshipStatus: RelationshipStatus.active,
          relationshipType: 'committed',
          relationshipStartDate: DateTime.utc(2024, 1, 1),
          relationshipNotes: 'Met at work',
          isCurrentPartner: true,
          practiceMode: false,
          totalSessions: 10,
          consentSettingsMetadata: {'setting1': 'value1'},
          syncStatus: SyncStatus.synced,
          lastSyncAttempt: now,
          syncError: null,
          createdAt: now,
          updatedAt: now,
        );

        expect(profile.globalPartnerId, 100);
        expect(profile.realName, 'John Doe');
        expect(profile.preferredPronouns, 'they/them');
        expect(profile.emergencyContact, true);
        expect(profile.trustScore, 85.5);
        expect(profile.isCurrentPartner, true);
        expect(profile.totalSessions, 10);
      });
    });

    group('Age Calculation', () {
      test('returns null when dateOfBirth is null', () {
        final profile = createTestProfile();
        expect(profile.age, isNull);
      });

      test('calculates age correctly', () {
        final birthdate = DateTime.utc(DateTime.now().year - 30, 1, 1);
        final profile = createTestProfile(dateOfBirth: birthdate);

        // Age should be 30 if we're past Jan 1
        if (DateTime.now().month > 1 ||
            (DateTime.now().month == 1 && DateTime.now().day >= 1)) {
          expect(profile.age, 30);
        }
      });

      test('handles birthday not yet occurred this year', () {
        final currentDate = DateTime.now();
        final birthdate = DateTime.utc(
          currentDate.year - 25,
          12,
          31,
        );
        final profile = createTestProfile(dateOfBirth: birthdate);

        if (currentDate.month < 12 ||
            (currentDate.month == 12 && currentDate.day < 31)) {
          expect(profile.age, 24);
        } else {
          expect(profile.age, 25);
        }
      });
    });

    group('Legacy Compatibility', () {
      test('partnerName returns displayName', () {
        final profile = createTestProfile(displayName: 'Legacy Name');
        expect(profile.partnerName, 'Legacy Name');
      });

      test('partnerPhotoUrl returns empty string when null', () {
        final profile = createTestProfile();
        expect(profile.partnerPhotoUrl, '');
      });

      test('partnerPhotoUrl returns URL when set', () {
        final profile = PartnerProfile(
          partnerId: 1,
          userId: 'user-123',
          displayName: 'Test',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          createdAt: now,
          updatedAt: now,
        );
        expect(profile.partnerPhotoUrl, 'https://example.com/photo.jpg');
      });
    });

    group('fromDatabase', () {
      test('parses minimal database data', () {
        final data = {
          'partner_id': 1,
          'user_id': 'user-123',
          'display_name': 'DB Partner',
          'emergency_contact': 0,
          'verification_level': 0,
          'trust_score': 0.0,
          'relationship_status': 'active',
          'relationship_type': 'dating',
          'is_current_partner': 0,
          'practice_mode': 0,
          'total_sessions': 0,
          'sync_status': 'pending',
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
        };

        final profile = PartnerProfile.fromDatabase(data);

        expect(profile.partnerId, 1);
        expect(profile.displayName, 'DB Partner');
        expect(profile.emergencyContact, false);
        expect(profile.verificationLevel, VerificationLevel.unverified);
      });

      test('parses full database data', () {
        final data = {
          'partner_id': 42,
          'global_partner_id': 999,
          'user_id': 'user-abc',
          'display_name': 'Full DB Partner',
          'real_name': 'Jane Smith',
          'preferred_pronouns': 'she/her',
          'bio': 'A test bio',
          'date_of_birth': '1990-06-15T00:00:00.000Z',
          'age_range': '30-35',
          'phone_number': '+1234567890',
          'email_address': 'jane@example.com',
          'emergency_contact': 1,
          'verification_level': 3,
          'verification_method': 'id_check',
          'verification_timestamp': now.toIso8601String(),
          'verification_expiry': now.add(const Duration(days: 365)).toIso8601String(),
          'trust_score': 95.5,
          'profile_photo_url': 'https://example.com/jane.jpg',
          'profile_photos': jsonEncode(['photo1.jpg', 'photo2.jpg']),
          'social_media_handles': jsonEncode({'instagram': '@jane'}),
          'accessibility_needs': jsonEncode({'captions': true}),
          'communication_preferences': jsonEncode({'sms': true}),
          'privacy_settings': jsonEncode({'hideAge': true}),
          'relationship_status': 'active',
          'relationship_type': 'committed',
          'relationship_start_date': '2024-01-15T00:00:00.000Z',
          'relationship_notes': 'Met at a party',
          'is_current_partner': 1,
          'practice_mode': 0,
          'total_sessions': 25,
          'consent_settings_metadata': jsonEncode({'key': 'value'}),
          'sync_status': 'synced',
          'last_sync_attempt': now.toIso8601String(),
          'sync_error': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
        };

        final profile = PartnerProfile.fromDatabase(data);

        expect(profile.partnerId, 42);
        expect(profile.globalPartnerId, 999);
        expect(profile.realName, 'Jane Smith');
        expect(profile.preferredPronouns, 'she/her');
        expect(profile.emergencyContact, true);
        expect(profile.verificationLevel, VerificationLevel.enhanced);
        expect(profile.trustScore, 95.5);
        expect(profile.profilePhotos, ['photo1.jpg', 'photo2.jpg']);
        expect(profile.socialMediaHandles['instagram'], '@jane');
        expect(profile.isCurrentPartner, true);
        expect(profile.totalSessions, 25);
        expect(profile.syncStatus, SyncStatus.synced);
      });

      test('handles null optional fields in database', () {
        final data = {
          'partner_id': 1,
          'user_id': 'user-123',
          'display_name': 'Minimal',
          'emergency_contact': 0,
          'verification_level': 0,
          'trust_score': 0.0,
          'relationship_status': 'active',
          'relationship_type': 'dating',
          'is_current_partner': 0,
          'practice_mode': 0,
          'sync_status': 'pending',
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          // All optional fields are null/missing
          'profile_photos': null,
          'social_media_handles': null,
          'accessibility_needs': null,
          'communication_preferences': null,
          'privacy_settings': null,
          'consent_settings_metadata': null,
        };

        final profile = PartnerProfile.fromDatabase(data);

        expect(profile.profilePhotos, isEmpty);
        expect(profile.socialMediaHandles, isEmpty);
        expect(profile.accessibilityNeeds, isEmpty);
      });
    });

    group('toDatabase', () {
      test('converts to database map correctly', () {
        final profile = createTestProfile(
          partnerId: 5,
          displayName: 'To DB Partner',
          trustScore: 75.0,
        );

        final dbMap = profile.toDatabase();

        expect(dbMap['partner_id'], 5);
        expect(dbMap['display_name'], 'To DB Partner');
        expect(dbMap['trust_score'], 75.0);
        expect(dbMap['emergency_contact'], 0);
        expect(dbMap['is_current_partner'], 0);
      });

      test('serializes lists and maps as JSON', () {
        final profile = PartnerProfile(
          partnerId: 1,
          userId: 'user-123',
          displayName: 'JSON Partner',
          profilePhotos: ['a.jpg', 'b.jpg'],
          socialMediaHandles: {'twitter': '@test'},
          createdAt: now,
          updatedAt: now,
        );

        final dbMap = profile.toDatabase();

        expect(dbMap['profile_photos'], isA<String>());
        expect(jsonDecode(dbMap['profile_photos'] as String), ['a.jpg', 'b.jpg']);
        expect(dbMap['social_media_handles'], isA<String>());
      });

      test('handles boolean to integer conversion', () {
        final profile = PartnerProfile(
          partnerId: 1,
          userId: 'user-123',
          displayName: 'Bool Partner',
          emergencyContact: true,
          isCurrentPartner: true,
          practiceMode: true,
          createdAt: now,
          updatedAt: now,
        );

        final dbMap = profile.toDatabase();

        expect(dbMap['emergency_contact'], 1);
        expect(dbMap['is_current_partner'], 1);
        expect(dbMap['practice_mode'], 1);
      });
    });

    group('copyWith', () {
      test('creates copy with updated displayName', () {
        final original = createTestProfile(displayName: 'Original');
        final copy = original.copyWith(displayName: 'Updated');

        expect(original.displayName, 'Original');
        expect(copy.displayName, 'Updated');
        expect(copy.partnerId, original.partnerId);
      });

      test('creates copy with updated trustScore', () {
        final original = createTestProfile(trustScore: 50.0);
        final copy = original.copyWith(trustScore: 90.0);

        expect(original.trustScore, 50.0);
        expect(copy.trustScore, 90.0);
      });

      test('creates copy with updated verificationLevel', () {
        final original = createTestProfile(
          verificationLevel: VerificationLevel.basic,
        );
        final copy = original.copyWith(
          verificationLevel: VerificationLevel.premium,
        );

        expect(original.verificationLevel, VerificationLevel.basic);
        expect(copy.verificationLevel, VerificationLevel.premium);
      });

      test('creates copy with updated relationshipStatus', () {
        final original = createTestProfile(
          relationshipStatus: RelationshipStatus.active,
        );
        final copy = original.copyWith(
          relationshipStatus: RelationshipStatus.paused,
        );

        expect(original.relationshipStatus, RelationshipStatus.active);
        expect(copy.relationshipStatus, RelationshipStatus.paused);
      });

      test('preserves unchanged fields', () {
        final original = createTestProfile(
          partnerId: 42,
          displayName: 'Original',
          trustScore: 80.0,
        );
        final copy = original.copyWith(displayName: 'New Name');

        expect(copy.partnerId, 42);
        expect(copy.trustScore, 80.0);
        expect(copy.userId, original.userId);
      });
    });

    group('Round-trip Database Conversion', () {
      test('toDatabase then fromDatabase preserves data', () {
        final original = PartnerProfile(
          partnerId: 99,
          globalPartnerId: 500,
          userId: 'round-trip-user',
          displayName: 'Round Trip Partner',
          realName: 'Real Name',
          preferredPronouns: 'he/him',
          bio: 'Test biography',
          dateOfBirth: DateTime.utc(1985, 3, 20),
          ageRange: '35-40',
          phoneNumber: '+1987654321',
          emailAddress: 'roundtrip@test.com',
          emergencyContact: true,
          verificationLevel: VerificationLevel.standard,
          trustScore: 88.8,
          profilePhotos: ['rt1.jpg', 'rt2.jpg'],
          socialMediaHandles: {'linkedin': 'roundtrip'},
          relationshipType: 'serious',
          isCurrentPartner: true,
          totalSessions: 50,
          createdAt: now,
          updatedAt: now,
        );

        final dbMap = original.toDatabase();
        final restored = PartnerProfile.fromDatabase(dbMap);

        expect(restored.partnerId, original.partnerId);
        expect(restored.globalPartnerId, original.globalPartnerId);
        expect(restored.displayName, original.displayName);
        expect(restored.realName, original.realName);
        expect(restored.emergencyContact, original.emergencyContact);
        expect(restored.trustScore, original.trustScore);
        expect(restored.profilePhotos, original.profilePhotos);
        expect(restored.isCurrentPartner, original.isCurrentPartner);
        expect(restored.totalSessions, original.totalSessions);
      });
    });
  });

  group('VerificationLevel', () {
    test('has correct enum values', () {
      expect(VerificationLevel.values.length, 5);
      expect(VerificationLevel.unverified.index, 0);
      expect(VerificationLevel.basic.index, 1);
      expect(VerificationLevel.standard.index, 2);
      expect(VerificationLevel.enhanced.index, 3);
      expect(VerificationLevel.premium.index, 4);
    });

    test('can be looked up by index', () {
      expect(VerificationLevel.values[0], VerificationLevel.unverified);
      expect(VerificationLevel.values[4], VerificationLevel.premium);
    });
  });

  group('RelationshipStatus', () {
    test('has correct enum values', () {
      expect(RelationshipStatus.values.length, 4);
      expect(RelationshipStatus.active.name, 'active');
      expect(RelationshipStatus.paused.name, 'paused');
      expect(RelationshipStatus.ended.name, 'ended');
      expect(RelationshipStatus.blocked.name, 'blocked');
    });

    test('can find by name', () {
      expect(
        RelationshipStatus.values.firstWhere((final e) => e.name == 'active'),
        RelationshipStatus.active,
      );
    });
  });

  group('SyncStatus', () {
    test('has correct enum values', () {
      expect(SyncStatus.values.length, 3);
      expect(SyncStatus.pending.name, 'pending');
      expect(SyncStatus.synced.name, 'synced');
      expect(SyncStatus.failed.name, 'failed');
    });
  });
}
