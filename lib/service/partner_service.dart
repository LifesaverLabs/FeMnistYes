// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:drift/drift.dart' as drift;
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/models/partner_profile.dart';
import 'dart:convert';

/// Service for managing partner profiles
class PartnerService {
  PartnerService({required this.database});

  final SteadyYesDatabase database;

  /// Create a new partner
  Future<PartnerProfile> createPartner({
    required String name,
    DateTime? firstKissDate,
    String userId = 'default-user',
  }) async {
    final now = DateTime.now();
    final companion = PartnersCompanion(
      userId: drift.Value(userId),
      displayName: drift.Value(name),
      relationshipStartDate: drift.Value(firstKissDate),
      practiceMode: const drift.Value(false),
      totalSessions: const drift.Value(0),
      isCurrentPartner: const drift.Value(true),
      createdAt: drift.Value(now),
      updatedAt: drift.Value(now),
    );

    // Set all other partners as not current
    await (database.update(database.partners)
          ..where((p) => p.userId.equals(userId)))
        .write(const PartnersCompanion(isCurrentPartner: drift.Value(false)));

    final id = await database.into(database.partners).insert(companion);

    return PartnerProfile(
      partnerId: id,
      userId: userId,
      displayName: name,
      relationshipStartDate: firstKissDate,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Update partner information
  Future<PartnerProfile> updatePartner({
    required int partnerId,
    String? name,
    DateTime? firstKissDate,
    bool? practiceMode,
    int? totalSessions,
  }) async {
    final companion = PartnersCompanion(
      displayName: name != null
          ? drift.Value(name)
          : const drift.Value.absent(),
      relationshipStartDate: firstKissDate != null
          ? drift.Value(firstKissDate)
          : const drift.Value.absent(),
      practiceMode: practiceMode != null
          ? drift.Value(practiceMode)
          : const drift.Value.absent(),
      totalSessions: totalSessions != null
          ? drift.Value(totalSessions)
          : const drift.Value.absent(),
      updatedAt: drift.Value(DateTime.now()),
    );

    await (database.update(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).write(companion);

    final partner = await (database.select(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    if (partner == null) {
      throw Exception('Partner not found');
    }

    return _partnerFromRow(partner);
  }

  /// Get current partner
  Future<PartnerProfile?> getCurrentPartner({
    String userId = 'default-user',
  }) async {
    final partner =
        await (database.select(database.partners)..where(
              (p) => p.userId.equals(userId) & p.isCurrentPartner.equals(true),
            ))
            .getSingleOrNull();

    return partner != null ? _partnerFromRow(partner) : null;
  }

  /// Get partner by ID
  Future<PartnerProfile?> getPartnerById(int partnerId) async {
    final partner = await (database.select(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    return partner != null ? _partnerFromRow(partner) : null;
  }

  /// Get all partners for a user
  Future<List<PartnerProfile>> getAllPartners({
    String userId = 'default-user',
  }) async {
    final partners =
        await (database.select(database.partners)
              ..where((p) => p.userId.equals(userId))
              ..orderBy([
                (p) => drift.OrderingTerm(
                  expression: p.updatedAt,
                  mode: drift.OrderingMode.desc,
                ),
              ]))
            .get();

    return partners.map(_partnerFromRow).toList();
  }

  /// Set current partner
  Future<void> setCurrentPartner(
    int partnerId, {
    String userId = 'default-user',
  }) async {
    // Set all partners as not current
    await (database.update(database.partners)
          ..where((p) => p.userId.equals(userId)))
        .write(const PartnersCompanion(isCurrentPartner: drift.Value(false)));

    // Set specified partner as current
    await (database.update(database.partners)..where(
          (p) => p.partnerId.equals(partnerId) & p.userId.equals(userId),
        ))
        .write(const PartnersCompanion(isCurrentPartner: drift.Value(true)));
  }

  /// Delete a partner
  Future<void> deletePartner(int partnerId) async {
    // Delete partner - cascade deletes should handle related data
    await (database.delete(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).go();
  }

  /// Update partner's practice mode setting
  Future<void> updatePracticeMode(int partnerId, bool enabled) async {
    await (database.update(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).write(
      PartnersCompanion(
        practiceMode: drift.Value(enabled),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );
  }

  /// Get partner's practice mode setting
  Future<bool> getPracticeMode(int partnerId) async {
    final partner = await (database.select(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    return partner?.practiceMode ?? false;
  }

  /// Update partner's session count
  Future<void> incrementSessionCount(int partnerId) async {
    final partner = await (database.select(
      database.partners,
    )..where((p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    if (partner != null) {
      await (database.update(
        database.partners,
      )..where((p) => p.partnerId.equals(partnerId))).write(
        PartnersCompanion(
          totalSessions: drift.Value(partner.totalSessions + 1),
          updatedAt: drift.Value(DateTime.now()),
        ),
      );
    }
  }

  /// Helper method to convert database row to PartnerProfile
  PartnerProfile _partnerFromRow(Partner partner) {
    // Parse JSON fields if they exist
    Map<String, dynamic> privacySettings = {};
    Map<String, dynamic> commPrefs = {};
    Map<String, dynamic> metadata = {};

    if (partner.privacySettings != null) {
      try {
        privacySettings = jsonDecode(partner.privacySettings!);
      } catch (_) {}
    }

    if (partner.communicationPreferences != null) {
      try {
        commPrefs = jsonDecode(partner.communicationPreferences!);
      } catch (_) {}
    }

    if (partner.consentSettingsMetadata != null) {
      try {
        metadata = jsonDecode(partner.consentSettingsMetadata!);
      } catch (_) {}
    }

    return PartnerProfile(
      partnerId: partner.partnerId,
      userId: partner.userId,
      displayName: partner.displayName,
      relationshipStartDate: partner.relationshipStartDate,
      privacySettings: privacySettings,
      communicationPreferences: commPrefs,
      createdAt: partner.createdAt,
      updatedAt: partner.updatedAt,
    );
  }
}
