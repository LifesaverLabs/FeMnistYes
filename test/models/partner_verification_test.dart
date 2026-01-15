// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/partner_verification.dart';

void main() {
  group('PartnerVerification', () {
    final now = DateTime.now();
    final futureDate = now.add(const Duration(days: 365));
    final pastDate = now.subtract(const Duration(days: 30));

    group('Construction', () {
      test('creates with required fields only', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 42,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.pending,
          createdAt: now,
        );

        expect(verification.verificationId, 1);
        expect(verification.partnerId, 42);
        expect(verification.verificationType, VerificationType.photo);
        expect(verification.verificationStatus, VerificationStatus.pending);
        expect(verification.verificationData, isNull);
        expect(verification.verifiedBy, isNull);
        expect(verification.verifiedAt, isNull);
        expect(verification.expiresAt, isNull);
        expect(verification.verificationNotes, isNull);
      });

      test('creates with all fields', () {
        final verificationData = {'imageHash': 'abc123', 'score': 0.95};
        final verification = PartnerVerification(
          verificationId: 99,
          partnerId: 50,
          verificationType: VerificationType.id,
          verificationStatus: VerificationStatus.approved,
          verificationData: verificationData,
          verifiedBy: 'admin-user',
          verifiedAt: now,
          expiresAt: futureDate,
          verificationNotes: 'Verified via government ID',
          createdAt: now,
        );

        expect(verification.verificationData, verificationData);
        expect(verification.verifiedBy, 'admin-user');
        expect(verification.verifiedAt, now);
        expect(verification.expiresAt, futureDate);
        expect(verification.verificationNotes, 'Verified via government ID');
      });
    });

    group('isExpired', () {
      test('returns false when expiresAt is null', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          createdAt: now,
        );

        expect(verification.isExpired, false);
      });

      test('returns false when expiresAt is in the future', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          expiresAt: futureDate,
          createdAt: now,
        );

        expect(verification.isExpired, false);
      });

      test('returns true when expiresAt is in the past', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          expiresAt: pastDate,
          createdAt: now,
        );

        expect(verification.isExpired, true);
      });
    });

    group('isValid', () {
      test('returns true when approved and not expired', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          expiresAt: futureDate,
          createdAt: now,
        );

        expect(verification.isValid, true);
      });

      test('returns true when approved with no expiry', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.mutual,
          verificationStatus: VerificationStatus.approved,
          createdAt: now,
        );

        expect(verification.isValid, true);
      });

      test('returns false when pending', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.pending,
          createdAt: now,
        );

        expect(verification.isValid, false);
      });

      test('returns false when rejected', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.rejected,
          createdAt: now,
        );

        expect(verification.isValid, false);
      });

      test('returns false when expired status', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.expired,
          createdAt: now,
        );

        expect(verification.isValid, false);
      });

      test('returns false when approved but expired', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          expiresAt: pastDate,
          createdAt: now,
        );

        expect(verification.isValid, false);
      });
    });

    group('fromDatabase', () {
      test('parses minimal database data', () {
        final data = {
          'verification_id': 1,
          'partner_id': 42,
          'verification_type': 'photo',
          'verification_status': 'pending',
          'created_at': now.toIso8601String(),
        };

        final verification = PartnerVerification.fromDatabase(data);

        expect(verification.verificationId, 1);
        expect(verification.partnerId, 42);
        expect(verification.verificationType, VerificationType.photo);
        expect(verification.verificationStatus, VerificationStatus.pending);
      });

      test('parses full database data', () {
        final verificationData = {'method': 'facial_recognition'};
        final data = {
          'verification_id': 99,
          'partner_id': 50,
          'verification_type': 'id',
          'verification_status': 'approved',
          'verification_data': jsonEncode(verificationData),
          'verified_by': 'system',
          'verified_at': now.toIso8601String(),
          'expires_at': futureDate.toIso8601String(),
          'verification_notes': 'Auto-verified',
          'created_at': now.toIso8601String(),
        };

        final verification = PartnerVerification.fromDatabase(data);

        expect(verification.verificationId, 99);
        expect(verification.verificationType, VerificationType.id);
        expect(verification.verificationStatus, VerificationStatus.approved);
        expect(verification.verificationData, verificationData);
        expect(verification.verifiedBy, 'system');
        expect(verification.verificationNotes, 'Auto-verified');
      });

      test('handles all verification types', () {
        for (final type in VerificationType.values) {
          final data = {
            'verification_id': 1,
            'partner_id': 1,
            'verification_type': type.name,
            'verification_status': 'pending',
            'created_at': now.toIso8601String(),
          };

          final verification = PartnerVerification.fromDatabase(data);
          expect(verification.verificationType, type);
        }
      });

      test('handles all verification statuses', () {
        for (final status in VerificationStatus.values) {
          final data = {
            'verification_id': 1,
            'partner_id': 1,
            'verification_type': 'photo',
            'verification_status': status.name,
            'created_at': now.toIso8601String(),
          };

          final verification = PartnerVerification.fromDatabase(data);
          expect(verification.verificationStatus, status);
        }
      });

      test('handles null optional fields', () {
        final data = {
          'verification_id': 1,
          'partner_id': 1,
          'verification_type': 'photo',
          'verification_status': 'pending',
          'created_at': now.toIso8601String(),
          'verification_data': null,
          'verified_by': null,
          'verified_at': null,
          'expires_at': null,
          'verification_notes': null,
        };

        final verification = PartnerVerification.fromDatabase(data);

        expect(verification.verificationData, isNull);
        expect(verification.verifiedBy, isNull);
        expect(verification.verifiedAt, isNull);
        expect(verification.expiresAt, isNull);
        expect(verification.verificationNotes, isNull);
      });
    });

    group('toDatabase', () {
      test('converts to database map correctly', () {
        final verification = PartnerVerification(
          verificationId: 5,
          partnerId: 10,
          verificationType: VerificationType.mutual,
          verificationStatus: VerificationStatus.approved,
          verifiedBy: 'partner-user',
          verificationNotes: 'Mutual verification complete',
          createdAt: now,
        );

        final dbMap = verification.toDatabase();

        expect(dbMap['verification_id'], 5);
        expect(dbMap['partner_id'], 10);
        expect(dbMap['verification_type'], 'mutual');
        expect(dbMap['verification_status'], 'approved');
        expect(dbMap['verified_by'], 'partner-user');
        expect(dbMap['verification_notes'], 'Mutual verification complete');
      });

      test('serializes verification data as JSON', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.social,
          verificationStatus: VerificationStatus.pending,
          verificationData: {'platform': 'instagram', 'handle': '@test'},
          createdAt: now,
        );

        final dbMap = verification.toDatabase();

        expect(dbMap['verification_data'], isA<String>());
        final decoded =
            jsonDecode(dbMap['verification_data'] as String) as Map<String, dynamic>;
        expect(decoded['platform'], 'instagram');
        expect(decoded['handle'], '@test');
      });

      test('handles null verification data', () {
        final verification = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.pending,
          createdAt: now,
        );

        final dbMap = verification.toDatabase();

        expect(dbMap['verification_data'], isNull);
      });
    });

    group('copyWith', () {
      test('creates copy with updated status', () {
        final original = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.pending,
          createdAt: now,
        );

        final copy = original.copyWith(
          verificationStatus: VerificationStatus.approved,
        );

        expect(original.verificationStatus, VerificationStatus.pending);
        expect(copy.verificationStatus, VerificationStatus.approved);
      });

      test('creates copy with updated verifiedAt', () {
        final original = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.pending,
          createdAt: now,
        );

        final copy = original.copyWith(verifiedAt: now);

        expect(original.verifiedAt, isNull);
        expect(copy.verifiedAt, now);
      });

      test('creates copy with updated expiresAt', () {
        final original = PartnerVerification(
          verificationId: 1,
          partnerId: 1,
          verificationType: VerificationType.photo,
          verificationStatus: VerificationStatus.approved,
          createdAt: now,
        );

        final copy = original.copyWith(expiresAt: futureDate);

        expect(original.expiresAt, isNull);
        expect(copy.expiresAt, futureDate);
      });

      test('preserves unchanged fields', () {
        final original = PartnerVerification(
          verificationId: 42,
          partnerId: 99,
          verificationType: VerificationType.id,
          verificationStatus: VerificationStatus.pending,
          verificationData: {'key': 'value'},
          verificationNotes: 'Original notes',
          createdAt: now,
        );

        final copy = original.copyWith(
          verificationStatus: VerificationStatus.approved,
        );

        expect(copy.verificationId, 42);
        expect(copy.partnerId, 99);
        expect(copy.verificationType, VerificationType.id);
        expect(copy.verificationData, {'key': 'value'});
        expect(copy.verificationNotes, 'Original notes');
      });
    });

    group('Round-trip Database Conversion', () {
      test('toDatabase then fromDatabase preserves data', () {
        final original = PartnerVerification(
          verificationId: 100,
          partnerId: 50,
          verificationType: VerificationType.id,
          verificationStatus: VerificationStatus.approved,
          verificationData: {'docType': 'passport', 'country': 'US'},
          verifiedBy: 'roundtrip-verifier',
          verifiedAt: DateTime.utc(2025, 6, 15, 12, 0),
          expiresAt: DateTime.utc(2026, 6, 15),
          verificationNotes: 'Round trip test',
          createdAt: DateTime.utc(2025, 1, 1),
        );

        final dbMap = original.toDatabase();
        final restored = PartnerVerification.fromDatabase(dbMap);

        expect(restored.verificationId, original.verificationId);
        expect(restored.partnerId, original.partnerId);
        expect(restored.verificationType, original.verificationType);
        expect(restored.verificationStatus, original.verificationStatus);
        expect(
          (restored.verificationData! as Map<String, dynamic>)['docType'],
          'passport',
        );
        expect(restored.verifiedBy, original.verifiedBy);
        expect(restored.verificationNotes, original.verificationNotes);
      });
    });
  });

  group('VerificationType', () {
    test('has correct enum values', () {
      expect(VerificationType.values.length, 4);
      expect(VerificationType.photo.name, 'photo');
      expect(VerificationType.mutual.name, 'mutual');
      expect(VerificationType.id.name, 'id');
      expect(VerificationType.social.name, 'social');
    });

    group('displayName extension', () {
      test('photo returns Photo Verification', () {
        expect(VerificationType.photo.displayName, 'Photo Verification');
      });

      test('mutual returns Mutual Verification', () {
        expect(VerificationType.mutual.displayName, 'Mutual Verification');
      });

      test('id returns ID Verification', () {
        expect(VerificationType.id.displayName, 'ID Verification');
      });

      test('social returns Social Media Verification', () {
        expect(VerificationType.social.displayName, 'Social Media Verification');
      });
    });

    group('description extension', () {
      test('photo has correct description', () {
        expect(
          VerificationType.photo.description,
          'Verify identity through photo matching',
        );
      });

      test('mutual has correct description', () {
        expect(
          VerificationType.mutual.description,
          'Both partners verify each other',
        );
      });

      test('id has correct description', () {
        expect(
          VerificationType.id.description,
          'Government-issued ID verification',
        );
      });

      test('social has correct description', () {
        expect(
          VerificationType.social.description,
          'Verification through social media profiles',
        );
      });
    });
  });

  group('VerificationStatus', () {
    test('has correct enum values', () {
      expect(VerificationStatus.values.length, 4);
      expect(VerificationStatus.pending.name, 'pending');
      expect(VerificationStatus.approved.name, 'approved');
      expect(VerificationStatus.rejected.name, 'rejected');
      expect(VerificationStatus.expired.name, 'expired');
    });

    group('displayName extension', () {
      test('pending returns Pending', () {
        expect(VerificationStatus.pending.displayName, 'Pending');
      });

      test('approved returns Approved', () {
        expect(VerificationStatus.approved.displayName, 'Approved');
      });

      test('rejected returns Rejected', () {
        expect(VerificationStatus.rejected.displayName, 'Rejected');
      });

      test('expired returns Expired', () {
        expect(VerificationStatus.expired.displayName, 'Expired');
      });
    });

    group('isActive extension', () {
      test('returns true only for approved', () {
        expect(VerificationStatus.approved.isActive, true);
        expect(VerificationStatus.pending.isActive, false);
        expect(VerificationStatus.rejected.isActive, false);
        expect(VerificationStatus.expired.isActive, false);
      });
    });

    group('isPending extension', () {
      test('returns true only for pending', () {
        expect(VerificationStatus.pending.isPending, true);
        expect(VerificationStatus.approved.isPending, false);
        expect(VerificationStatus.rejected.isPending, false);
        expect(VerificationStatus.expired.isPending, false);
      });
    });

    group('isFinal extension', () {
      test('returns true for approved and rejected', () {
        expect(VerificationStatus.approved.isFinal, true);
        expect(VerificationStatus.rejected.isFinal, true);
        expect(VerificationStatus.pending.isFinal, false);
        expect(VerificationStatus.expired.isFinal, false);
      });
    });
  });
}
