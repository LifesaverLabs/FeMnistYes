// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart' hide Table;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_state.dart';
import 'package:safeword/models/partner_device.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/partner_verification.dart';

import 'package:safeword/database/drift_database.dart'
    hide PartnerDevice, PartnerVerification;

/// Cubit for managing partner profiles, relationships, and transitions
class PartnerManagementCubit extends Cubit<PartnerManagementState> {
  PartnerManagementCubit({required final SafewordDatabase database})
    : _database = database,
      super(PartnerManagementInitial()) {
    _initialize();
  }
  final SafewordDatabase _database;

  /// Initialize by loading current partner data
  Future<void> _initialize() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        return;
      }
    } catch (e) {
      // Firebase not initialized yet (early startup or tests); callers can
      // trigger loadPartnerData() explicitly once auth is available.
      debugPrint('PartnerManagementCubit: Firebase unavailable: $e');
      return;
    }
    await loadPartnerData();
  }

  /// Load all partner data for the current user
  Future<void> loadPartnerData() async {
    // Get the phone owner's user ID (always the first user)
    final userId = await _database.getCurrentUserId();
    if (userId == null) {
      emit(const PartnerManagementError(message: 'No user profile found'));
      return;
    }

    emit(PartnerManagementLoading());

    try {
      // Load current partner
      final currentPartnerResult = await _database
          .customSelect(
            'SELECT * FROM partners WHERE user_id = ? AND is_current_partner = 1',
            variables: [Variable.withString(userId)],
          )
          .getSingleOrNull();

      PartnerProfile? currentPartner;
      List<PartnerVerification> verifications = [];
      List<PartnerDevice> devices = [];

      if (currentPartnerResult != null) {
        currentPartner = PartnerProfile.fromDatabase(currentPartnerResult.data);

        // Load verifications for current partner
        final verificationsResult = await _database
            .customSelect(
              'SELECT * FROM partner_verifications WHERE partner_id = ? ORDER BY created_at DESC',
              variables: [Variable.withInt(currentPartner.partnerId)],
            )
            .get();

        verifications = verificationsResult
            .map((final row) => PartnerVerification.fromDatabase(row.data))
            .toList();

        // Load devices for current partner
        final devicesResult = await _database
            .customSelect(
              'SELECT * FROM partner_devices WHERE partner_id = ? ORDER BY last_seen DESC',
              variables: [Variable.withInt(currentPartner.partnerId)],
            )
            .get();

        devices = devicesResult
            .map((final row) => PartnerDevice.fromDatabase(row.data))
            .toList();
      }

      // Load partner history
      final historyResult = await _database
          .customSelect(
            'SELECT * FROM partners WHERE user_id = ? ORDER BY updated_at DESC',
            variables: [Variable.withString(userId)],
          )
          .get();

      final partnerHistory = historyResult
          .map((final row) => PartnerProfile.fromDatabase(row.data))
          .toList();

      emit(
        PartnerManagementLoaded(
          currentPartner: currentPartner,
          partnerHistory: partnerHistory,
          verifications: verifications,
          devices: devices,
        ),
      );
    } catch (e) {
      debugPrint('Error loading partner data: $e');
      emit(PartnerManagementError(message: 'Failed to load partner data: $e'));
    }
  }

  /// Create a new partner profile
  Future<void> createPartner({
    required final String displayName,
    final String? realName,
    final String? preferredPronouns,
    final String? bio,
    final DateTime? dateOfBirth,
    final String? phoneNumber,
    final String? emailAddress,
    final bool emergencyContact = false,
    final String? profilePhotoUrl,
    final String relationshipType = 'dating',
    final DateTime? relationshipStartDate,
  }) async {
    // Get the phone owner's user ID
    final userId = await _database.getCurrentUserId();
    if (userId == null) {
      emit(const PartnerManagementError(message: 'No user profile found'));
      return;
    }

    emit(PartnerManagementCreating());

    try {
      // First, ensure no other partner is marked as current
      await _database.customStatement(
        'UPDATE partners SET is_current_partner = 0 WHERE user_id = ?',
        [userId],
      );

      // Insert new partner
      final now = DateTime.now();
      await _database.customInsert(
        '''
INSERT INTO partners (
          user_id, display_name, real_name, preferred_pronouns, bio,
          date_of_birth, phone_number, email_address, emergency_contact,
          profile_photo_url, relationship_type, relationship_start_date,
          is_current_partner, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)''',
        variables: [
          Variable.withString(userId),
          Variable.withString(displayName),
          Variable(realName),
          Variable(preferredPronouns),
          Variable(bio),
          Variable(dateOfBirth?.toIso8601String()),
          Variable(phoneNumber),
          Variable(emailAddress),
          Variable.withInt(emergencyContact ? 1 : 0),
          Variable(profilePhotoUrl),
          Variable.withString(relationshipType),
          Variable(relationshipStartDate?.toIso8601String()),
          Variable.withString(now.toIso8601String()),
          Variable.withString(now.toIso8601String()),
        ],
      );

      // Get the created partner ID
      final createdPartner = await _database
          .customSelect(
            'SELECT * FROM partners WHERE user_id = ? AND is_current_partner = 1',
            variables: [Variable.withString(userId)],
          )
          .getSingle();

      final partner = PartnerProfile.fromDatabase(createdPartner.data);

      emit(PartnerManagementCreated(partner: partner));

      // Reload all data
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error creating partner: $e');
      emit(PartnerManagementError(message: 'Failed to create partner: $e'));
    }
  }

  /// Update an existing partner profile
  Future<void> updatePartner(final PartnerProfile updatedProfile) async {
    final currentState = state;
    if (currentState is PartnerManagementLoaded) {
      emit(
        PartnerManagementUpdating(
          currentPartner: currentState.currentPartner,
          partnerHistory: currentState.partnerHistory,
        ),
      );
    }

    try {
      final data = updatedProfile.toDatabase();
      data['updated_at'] = DateTime.now().toIso8601String();

      // Build SET clause dynamically
      final setClause = data.keys
          .where((final key) => key != 'partner_id')
          .map((final key) => '$key = ?')
          .join(', ');

      final values = data.keys
          .where((final key) => key != 'partner_id')
          .map((final key) => Variable(data[key]))
          .toList();

      values.add(Variable.withInt(updatedProfile.partnerId));

      await _database.customStatement(
        'UPDATE partners SET $setClause WHERE partner_id = ?',
        values,
      );

      emit(PartnerManagementUpdated(partner: updatedProfile));

      // Reload data
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error updating partner: $e');
      emit(PartnerManagementError(message: 'Failed to update partner: $e'));
    }
  }

  /// Transition to a new partner (end current, optionally start new)
  Future<void> transitionPartner({
    required final RelationshipStatus endStatus,
    final String? endNotes,
    final int? newPartnerId,
  }) async {
    final currentState = state;
    if (currentState is! PartnerManagementLoaded ||
        currentState.currentPartner == null) {
      emit(
        const PartnerManagementError(
          message: 'No current partner to transition from',
        ),
      );
      return;
    }

    emit(
      PartnerManagementTransitioning(
        currentPartner: currentState.currentPartner,
      ),
    );

    try {
      // End current relationship
      await _database.customStatement(
        '''
UPDATE partners SET 
           relationship_status = ?, 
           relationship_notes = ?,
           is_current_partner = 0,
           updated_at = ?
           WHERE partner_id = ?''',
        [
          endStatus.name,
          endNotes,
          DateTime.now().toIso8601String(),
          currentState.currentPartner!.partnerId,
        ],
      );

      // If new partner specified, make them current
      if (newPartnerId != null) {
        await _database.customStatement(
          '''
UPDATE partners SET 
             is_current_partner = 1,
             relationship_status = 'active',
             updated_at = ?
             WHERE partner_id = ?''',
          [DateTime.now().toIso8601String(), newPartnerId],
        );
      }

      emit(
        PartnerManagementTransitioned(
          previousPartner: currentState.currentPartner,
        ),
      );

      // Reload data
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error transitioning partner: $e');
      emit(PartnerManagementError(message: 'Failed to transition partner: $e'));
    }
  }

  /// Add a verification for the current partner
  Future<void> addVerification({
    required final VerificationType type,
    required final Map<String, dynamic> verificationData,
    final String? notes,
    final DateTime? expiresAt,
  }) async {
    final currentState = state;
    if (currentState is! PartnerManagementLoaded ||
        currentState.currentPartner == null) {
      emit(
        const PartnerManagementError(message: 'No current partner to verify'),
      );
      return;
    }

    try {
      final now = DateTime.now();
      await _database.customInsert(
        '''
INSERT INTO partner_verifications (
          partner_id, verification_type, verification_status,
          verification_data, verified_by, verified_at,
          expires_at, verification_notes, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)''',
        variables: [
          Variable.withInt(currentState.currentPartner!.partnerId),
          Variable.withString(type.name),
          Variable.withString(VerificationStatus.pending.name),
          Variable.withString(jsonEncode(verificationData)),
          Variable.withString(await _database.getCurrentUserId() ?? ''),
          Variable.withString(now.toIso8601String()),
          Variable(expiresAt?.toIso8601String()),
          Variable(notes),
          Variable.withString(now.toIso8601String()),
        ],
      );

      // Reload data to get updated verifications
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error adding verification: $e');
      emit(
        PartnerManagementError(
          message: 'Failed to add verification: $e',
          currentPartner: currentState.currentPartner,
          partnerHistory: currentState.partnerHistory,
        ),
      );
    }
  }

  /// Add a device for the current partner
  Future<void> addDevice({
    required final DeviceType type,
    required final String identifier,
    final String? name,
    final int trustLevel = 1,
  }) async {
    final currentState = state;
    if (currentState is! PartnerManagementLoaded ||
        currentState.currentPartner == null) {
      emit(
        const PartnerManagementError(
          message: 'No current partner to add device for',
        ),
      );
      return;
    }

    try {
      final now = DateTime.now();
      await _database.customInsert(
        '''
INSERT INTO partner_devices (
          partner_id, device_type, device_identifier,
          device_name, trust_level, last_seen,
          is_active, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, 1, ?)''',
        variables: [
          Variable.withInt(currentState.currentPartner!.partnerId),
          Variable.withString(type.name),
          Variable.withString(identifier),
          Variable(name),
          Variable.withInt(trustLevel),
          Variable.withString(now.toIso8601String()),
          Variable.withString(now.toIso8601String()),
        ],
      );

      // Reload data to get updated devices
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error adding device: $e');
      emit(
        PartnerManagementError(
          message: 'Failed to add device: $e',
          currentPartner: currentState.currentPartner,
          partnerHistory: currentState.partnerHistory,
        ),
      );
    }
  }

  /// Update device last seen time
  Future<void> updateDeviceLastSeen(final String deviceIdentifier) async {
    try {
      await _database.customStatement(
        'UPDATE partner_devices SET last_seen = ? WHERE device_identifier = ?',
        [DateTime.now().toIso8601String(), deviceIdentifier],
      );

      // Only reload if we're in loaded state
      if (state is PartnerManagementLoaded) {
        await loadPartnerData();
      }
    } catch (e) {
      debugPrint('Error updating device last seen: $e');
    }
  }

  /// Find partner by device identifier
  Future<PartnerProfile?> findPartnerByDevice(
    final String deviceIdentifier,
  ) async {
    try {
      final result = await _database
          .customSelect(
            '''
SELECT p.* FROM partners p
           JOIN partner_devices d ON p.partner_id = d.partner_id
           WHERE d.device_identifier = ? AND d.is_active = 1''',
            variables: [Variable.withString(deviceIdentifier)],
          )
          .getSingleOrNull();

      if (result != null) {
        return PartnerProfile.fromDatabase(result.data);
      }
    } catch (e) {
      debugPrint('Error finding partner by device: $e');
    }
    return null;
  }

  /// Delete a partner profile (for ended relationships with privacy request)
  Future<void> deletePartner(final int partnerId) async {
    try {
      // Delete in order due to foreign key constraints
      await _database.customStatement(
        'DELETE FROM partner_devices WHERE partner_id = ?',
        [partnerId],
      );

      await _database.customStatement(
        'DELETE FROM partner_verifications WHERE partner_id = ?',
        [partnerId],
      );

      await _database.customStatement(
        'DELETE FROM partners WHERE partner_id = ?',
        [partnerId],
      );

      // Reload data
      await loadPartnerData();
    } catch (e) {
      debugPrint('Error deleting partner: $e');
      emit(PartnerManagementError(message: 'Failed to delete partner: $e'));
    }
  }
}
