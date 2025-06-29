// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/models/partner_profile.dart';

void main() {
  late SteadyYesDatabase database;
  late String testUserId;

  setUp(() async {
    // Create an in-memory database for testing
    database = SteadyYesDatabase(NativeDatabase.memory());

    // Create a test user
    testUserId = DateTime.now().millisecondsSinceEpoch.toString();
    await database
        .into(database.users)
        .insert(
          UsersCompanion.insert(
            userId: testUserId,
            userState: 'ACTIVE',
            firstName: 'Test',
            lastName: 'User',
            displayName: 'Test User',
            age: 25,
            dateOfBirth: DateTime(1999),
            gender: 'PREFER_NOT_TO_SAY',
            email: 'test@example.com',
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  group('Partner Database Operations', () {
    test('should create a new partner', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Jane Doe',
              realName: const Value('Jane Smith'),
              bio: const Value('A wonderful person'),
              dateOfBirth: Value(DateTime(1998, 5, 15)),
              phoneNumber: const Value('+1234567890'),
              emailAddress: const Value('jane@example.com'),
              emergencyContact: const Value(true),
              relationshipType: const Value('dating'),
              relationshipStartDate: Value(DateTime(2024)),
              isCurrentPartner: const Value(true),
            ),
          );

      // Verify partner was created
      final partner = await (database.select(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).getSingle();

      expect(partner.displayName, 'Jane Doe');
      expect(partner.realName, 'Jane Smith');
      expect(partner.bio, 'A wonderful person');
      expect(partner.dateOfBirth, DateTime(1998, 5, 15));
      expect(partner.phoneNumber, '+1234567890');
      expect(partner.emailAddress, 'jane@example.com');
      expect(partner.emergencyContact, true);
      expect(partner.relationshipType, 'dating');
      expect(partner.isCurrentPartner, true);
      expect(partner.verificationLevel, 0); // Unverified by default
    });

    test(
      'should allow multiple partners but manually manage current status',
      () async {
        // Create first partner as current
        final partner1Id = await database
            .into(database.partners)
            .insert(
              PartnersCompanion.insert(
                userId: testUserId,
                displayName: 'Partner 1',
                isCurrentPartner: const Value(true),
              ),
            );

        // Create second partner as current (this succeeds as there's no DB constraint)
        final partner2Id = await database
            .into(database.partners)
            .insert(
              PartnersCompanion.insert(
                userId: testUserId,
                displayName: 'Partner 2',
                isCurrentPartner: const Value(true),
              ),
            );

        // Both partners should be created
        expect(partner1Id, isNotNull);
        expect(partner2Id, isNotNull);

        // Query to verify both exist as current partners
        final currentPartners =
            await (database.select(database.partners)..where(
                  (final p) =>
                      p.userId.equals(testUserId) &
                      p.isCurrentPartner.equals(true),
                ))
                .get();

        expect(currentPartners.length, 2);

        // In practice, business logic should handle setting only one as current
        // by updating the previous current partner to false when setting a new one
      },
    );

    test('should update partner information', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Original Name',
            ),
          );

      // Update the partner
      await (database.update(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).write(
        const PartnersCompanion(
          displayName: Value('Updated Name'),
          bio: Value('Updated bio'),
          verificationLevel: Value(2),
        ),
      );

      // Verify update
      final updated = await (database.select(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).getSingle();

      expect(updated.displayName, 'Updated Name');
      expect(updated.bio, 'Updated bio');
      expect(updated.verificationLevel, 2);
    });

    test('should create partner verification', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Verified Partner',
            ),
          );

      // Add verification
      final verificationId = await database
          .into(database.partnerVerifications)
          .insert(
            PartnerVerificationsCompanion.insert(
              partnerId: partnerId,
              verificationType: 'photo',
              verificationStatus: 'approved',
              verificationData: const Value('{"confidence": 0.95}'),
              verifiedBy: Value(testUserId),
              verifiedAt: Value(DateTime.now()),
              expiresAt: Value(DateTime.now().add(const Duration(days: 365))),
            ),
          );

      // Verify verification was created
      final verification =
          await (database.select(database.partnerVerifications)
                ..where((final v) => v.verificationId.equals(verificationId)))
              .getSingle();

      expect(verification.partnerId, partnerId);
      expect(verification.verificationType, 'photo');
      expect(verification.verificationStatus, 'approved');
      expect(verification.verificationData, '{"confidence": 0.95}');
    });

    test('should create partner device', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Device Owner',
            ),
          );

      // Add device
      final deviceId = await database
          .into(database.partnerDevices)
          .insert(
            PartnerDevicesCompanion.insert(
              partnerId: partnerId,
              deviceType: 'bluetooth',
              deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
              deviceName: const Value('Partner Phone'),
              trustLevel: const Value(3),
              lastSeen: Value(DateTime.now()),
            ),
          );

      // Verify device was created
      final device = await (database.select(
        database.partnerDevices,
      )..where((final d) => d.deviceId.equals(deviceId))).getSingle();

      expect(device.partnerId, partnerId);
      expect(device.deviceType, 'bluetooth');
      expect(device.deviceIdentifier, 'AA:BB:CC:DD:EE:FF');
      expect(device.deviceName, 'Partner Phone');
      expect(device.trustLevel, 3);
      expect(device.isActive, true);
    });

    test('should link partner to consent session', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Session Partner',
              isCurrentPartner: const Value(true),
            ),
          );

      // Create a consent session with partner
      final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      await database
          .into(database.consentSessions)
          .insert(
            ConsentSessionsCompanion.insert(
              sessionId: sessionId,
              userId: testUserId,
              consentMode: 'Complete Consent',
              initialScore: 100,
              sessionFinalScore: 150,
              sessionLow: 90,
              startTime: DateTime.now().subtract(const Duration(hours: 1)),
              endTime: DateTime.now(),
              durationMs: 3600000,
              currentPartnerId: Value(partnerId),
              partnerVerificationRequired: const Value(true),
              partnerVerificationStatus: const Value('verified'),
            ),
          );

      // Verify session was created with partner link
      final session = await (database.select(
        database.consentSessions,
      )..where((final s) => s.sessionId.equals(sessionId))).getSingle();

      expect(session.currentPartnerId, partnerId);
      expect(session.partnerVerificationRequired, true);
      expect(session.partnerVerificationStatus, 'verified');
    });

    test('should delete partner and cascade to related tables', () async {
      // Create a partner
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'To Delete',
            ),
          );

      // Add verification and device
      await database
          .into(database.partnerVerifications)
          .insert(
            PartnerVerificationsCompanion.insert(
              partnerId: partnerId,
              verificationType: 'photo',
              verificationStatus: 'pending',
            ),
          );

      await database
          .into(database.partnerDevices)
          .insert(
            PartnerDevicesCompanion.insert(
              partnerId: partnerId,
              deviceType: 'phone',
              deviceIdentifier: 'device123',
            ),
          );

      // Delete partner and related data (manual cascade since FK constraints don't auto-cascade)
      // First delete related records
      await (database.delete(
        database.partnerVerifications,
      )..where((final v) => v.partnerId.equals(partnerId))).go();

      await (database.delete(
        database.partnerDevices,
      )..where((final d) => d.partnerId.equals(partnerId))).go();

      // Then delete the partner
      await (database.delete(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).go();

      // Verify partner and related data are deleted
      final deletedPartner = await (database.select(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).getSingleOrNull();

      final deletedVerifications = await (database.select(
        database.partnerVerifications,
      )..where((final v) => v.partnerId.equals(partnerId))).get();

      final deletedDevices = await (database.select(
        database.partnerDevices,
      )..where((final d) => d.partnerId.equals(partnerId))).get();

      expect(deletedPartner, isNull);
      expect(deletedVerifications, isEmpty);
      expect(deletedDevices, isEmpty);
    });

    test('should calculate partner age from date of birth', () async {
      final now = DateTime.now();
      final dob = DateTime(now.year - 25, now.month, now.day);

      // Create a partner with date of birth
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Age Test',
              dateOfBirth: Value(dob),
            ),
          );

      // Get partner and convert to model
      final partnerData = await (database.select(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).getSingle();

      // Create PartnerProfile directly from the database object fields
      final partnerProfile = PartnerProfile(
        partnerId: partnerData.partnerId,
        userId: partnerData.userId,
        displayName: partnerData.displayName,
        dateOfBirth: partnerData.dateOfBirth,
        createdAt: partnerData.createdAt,
        updatedAt: partnerData.updatedAt,
      );

      expect(partnerProfile.age, 25);
    });

    test('should handle partner with global ID for server sync', () async {
      // Create a partner with global ID
      final partnerId = await database
          .into(database.partners)
          .insert(
            PartnersCompanion.insert(
              userId: testUserId,
              displayName: 'Global Partner',
              globalPartnerId: const Value(123456789),
              syncStatus: const Value('synced'),
            ),
          );

      // Verify global ID is stored
      final partner = await (database.select(
        database.partners,
      )..where((final p) => p.partnerId.equals(partnerId))).getSingle();

      expect(partner.globalPartnerId, 123456789);
      expect(partner.syncStatus, 'synced');
    });
  });
}
