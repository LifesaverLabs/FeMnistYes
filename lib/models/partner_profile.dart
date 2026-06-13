// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

/// Enhanced partner profile model with comprehensive metadata
class PartnerProfile {
  PartnerProfile({
    required this.partnerId,
    required this.userId,
    required this.displayName,
    required this.createdAt,
    required this.updatedAt,
    this.globalPartnerId,
    this.realName,
    this.preferredPronouns,
    this.gender,
    this.bio,
    this.dateOfBirth,
    this.ageRange,
    this.phoneNumber,
    this.emailAddress,
    this.emergencyContact = false,
    this.verificationLevel = VerificationLevel.unverified,
    this.verificationMethod,
    this.verificationTimestamp,
    this.verificationExpiry,
    this.trustScore = 0.0,
    this.profilePhotoUrl,
    this.profilePhotos = const [],
    this.socialMediaHandles = const {},
    this.accessibilityNeeds = const {},
    this.communicationPreferences = const {},
    this.privacySettings = const {},
    this.relationshipStatus = RelationshipStatus.active,
    this.relationshipType = 'dating',
    this.relationshipStartDate,
    this.relationshipNotes,
    this.isCurrentPartner = false,
    this.practiceMode = false,
    this.totalSessions = 0,
    this.consentSettingsMetadata = const {},
    this.syncStatus = SyncStatus.pending,
    this.lastSyncAttempt,
    this.syncError,
  });

  /// Create from database Partner object
  factory PartnerProfile.fromDatabase(final Map<String, dynamic> data) =>
      PartnerProfile(
        partnerId: data['partner_id'] as int,
        globalPartnerId: data['global_partner_id'] as int?,
        userId: data['user_id'] as String,
        displayName: data['display_name'] as String,
        realName: data['real_name'] as String?,
        preferredPronouns: data['preferred_pronouns'] as String?,
        gender: data['gender'] as String?,
        bio: data['bio'] as String?,
        dateOfBirth: data['date_of_birth'] != null
            ? DateTime.parse(data['date_of_birth'] as String)
            : null,
        ageRange: data['age_range'] as String?,
        phoneNumber: data['phone_number'] as String?,
        emailAddress: data['email_address'] as String?,
        emergencyContact: data['emergency_contact'] == 1,
        verificationLevel:
            VerificationLevel.values[data['verification_level'] as int],
        verificationMethod: data['verification_method'] as String?,
        verificationTimestamp: data['verification_timestamp'] != null
            ? DateTime.parse(data['verification_timestamp'] as String)
            : null,
        verificationExpiry: data['verification_expiry'] != null
            ? DateTime.parse(data['verification_expiry'] as String)
            : null,
        trustScore: data['trust_score'] as double,
        profilePhotoUrl: data['profile_photo_url'] as String?,
        profilePhotos: data['profile_photos'] != null
            ? List<String>.from(
                jsonDecode(data['profile_photos'] as String) as Iterable,
              )
            : [],
        socialMediaHandles: data['social_media_handles'] != null
            ? Map<String, String>.from(
                jsonDecode(data['social_media_handles'] as String) as Map,
              )
            : {},
        accessibilityNeeds: data['accessibility_needs'] != null
            ? jsonDecode(data['accessibility_needs'] as String)
                  as Map<String, dynamic>
            : {},
        communicationPreferences: data['communication_preferences'] != null
            ? jsonDecode(data['communication_preferences'] as String)
                  as Map<String, dynamic>
            : {},
        privacySettings: data['privacy_settings'] != null
            ? jsonDecode(data['privacy_settings'] as String)
                  as Map<String, dynamic>
            : {},
        relationshipStatus: RelationshipStatus.values.firstWhere(
          (final e) => e.name == data['relationship_status'],
          orElse: () => RelationshipStatus.active,
        ),
        relationshipType: data['relationship_type'] as String,
        relationshipStartDate: data['relationship_start_date'] != null
            ? DateTime.parse(data['relationship_start_date'] as String)
            : null,
        relationshipNotes: data['relationship_notes'] as String?,
        isCurrentPartner: data['is_current_partner'] == 1,
        practiceMode: data['practice_mode'] == 1,
        totalSessions: data['total_sessions'] as int? ?? 0,
        consentSettingsMetadata: data['consent_settings_metadata'] != null
            ? jsonDecode(data['consent_settings_metadata'] as String)
                  as Map<String, dynamic>
            : {},
        syncStatus: SyncStatus.values.firstWhere(
          (final e) => e.name == data['sync_status'],
          orElse: () => SyncStatus.pending,
        ),
        lastSyncAttempt: data['last_sync_attempt'] != null
            ? DateTime.parse(data['last_sync_attempt'] as String)
            : null,
        syncError: data['sync_error'] as String?,
        createdAt: DateTime.parse(data['created_at'] as String),
        updatedAt: DateTime.parse(data['updated_at'] as String),
      );
  // Core identification
  final int partnerId;
  final int? globalPartnerId; // Server-managed global ID
  final String userId;
  final String displayName;
  final String? realName;
  final String? preferredPronouns;

  /// Partner gender for couple configuration (APP-307); null when unset.
  final String? gender;
  final String? bio;
  final DateTime? dateOfBirth;
  final String?
  ageRange; // Can be computed from DOB or manually set for privacy

  // Contact information (encrypted in database)
  final String? phoneNumber;
  final String? emailAddress;
  final bool emergencyContact;

  // Verification data
  final VerificationLevel verificationLevel;
  final String? verificationMethod;
  final DateTime? verificationTimestamp;
  final DateTime? verificationExpiry;
  final double trustScore;

  // Profile media
  final String? profilePhotoUrl;
  final List<String> profilePhotos;

  // Social and accessibility
  final Map<String, String> socialMediaHandles;
  final Map<String, dynamic> accessibilityNeeds;
  final Map<String, dynamic> communicationPreferences;
  final Map<String, dynamic> privacySettings;

  // Relationship metadata
  final RelationshipStatus relationshipStatus;
  final String relationshipType;
  final DateTime? relationshipStartDate;
  final String? relationshipNotes;
  final bool isCurrentPartner;

  // Consent settings
  final bool practiceMode;
  final int totalSessions;
  final Map<String, dynamic> consentSettingsMetadata;

  // Sync metadata
  final SyncStatus syncStatus;
  final DateTime? lastSyncAttempt;
  final String? syncError;

  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Calculate age from date of birth
  int? get age {
    if (dateOfBirth == null) {
      return null;
    }
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  /// Convert to database map
  Map<String, dynamic> toDatabase() => {
    'partner_id': partnerId,
    'global_partner_id': globalPartnerId,
    'user_id': userId,
    'display_name': displayName,
    'real_name': realName,
    'preferred_pronouns': preferredPronouns,
    'gender': gender,
    'bio': bio,
    'date_of_birth': dateOfBirth?.toIso8601String(),
    'age_range': ageRange,
    'phone_number': phoneNumber,
    'email_address': emailAddress,
    'emergency_contact': emergencyContact ? 1 : 0,
    'verification_level': verificationLevel.index,
    'verification_method': verificationMethod,
    'verification_timestamp': verificationTimestamp?.toIso8601String(),
    'verification_expiry': verificationExpiry?.toIso8601String(),
    'trust_score': trustScore,
    'profile_photo_url': profilePhotoUrl,
    'profile_photos': jsonEncode(profilePhotos),
    'social_media_handles': jsonEncode(socialMediaHandles),
    'accessibility_needs': jsonEncode(accessibilityNeeds),
    'communication_preferences': jsonEncode(communicationPreferences),
    'privacy_settings': jsonEncode(privacySettings),
    'relationship_status': relationshipStatus.name,
    'relationship_type': relationshipType,
    'relationship_start_date': relationshipStartDate?.toIso8601String(),
    'relationship_notes': relationshipNotes,
    'is_current_partner': isCurrentPartner ? 1 : 0,
    'practice_mode': practiceMode ? 1 : 0,
    'total_sessions': totalSessions,
    'consent_settings_metadata': jsonEncode(consentSettingsMetadata),
    'sync_status': syncStatus.name,
    'last_sync_attempt': lastSyncAttempt?.toIso8601String(),
    'sync_error': syncError,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  /// Create a copy with updated fields
  PartnerProfile copyWith({
    final int? partnerId,
    final int? globalPartnerId,
    final String? userId,
    final String? displayName,
    final String? realName,
    final String? preferredPronouns,
    final String? gender,
    final String? bio,
    final DateTime? dateOfBirth,
    final String? ageRange,
    final String? phoneNumber,
    final String? emailAddress,
    final bool? emergencyContact,
    final VerificationLevel? verificationLevel,
    final String? verificationMethod,
    final DateTime? verificationTimestamp,
    final DateTime? verificationExpiry,
    final double? trustScore,
    final String? profilePhotoUrl,
    final List<String>? profilePhotos,
    final Map<String, String>? socialMediaHandles,
    final Map<String, dynamic>? accessibilityNeeds,
    final Map<String, dynamic>? communicationPreferences,
    final Map<String, dynamic>? privacySettings,
    final RelationshipStatus? relationshipStatus,
    final String? relationshipType,
    final DateTime? relationshipStartDate,
    final String? relationshipNotes,
    final bool? isCurrentPartner,
    final SyncStatus? syncStatus,
    final DateTime? lastSyncAttempt,
    final String? syncError,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) => PartnerProfile(
    partnerId: partnerId ?? this.partnerId,
    globalPartnerId: globalPartnerId ?? this.globalPartnerId,
    userId: userId ?? this.userId,
    displayName: displayName ?? this.displayName,
    realName: realName ?? this.realName,
    preferredPronouns: preferredPronouns ?? this.preferredPronouns,
    gender: gender ?? this.gender,
    bio: bio ?? this.bio,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    ageRange: ageRange ?? this.ageRange,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    emailAddress: emailAddress ?? this.emailAddress,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    verificationLevel: verificationLevel ?? this.verificationLevel,
    verificationMethod: verificationMethod ?? this.verificationMethod,
    verificationTimestamp: verificationTimestamp ?? this.verificationTimestamp,
    verificationExpiry: verificationExpiry ?? this.verificationExpiry,
    trustScore: trustScore ?? this.trustScore,
    profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
    profilePhotos: profilePhotos ?? this.profilePhotos,
    socialMediaHandles: socialMediaHandles ?? this.socialMediaHandles,
    accessibilityNeeds: accessibilityNeeds ?? this.accessibilityNeeds,
    communicationPreferences:
        communicationPreferences ?? this.communicationPreferences,
    privacySettings: privacySettings ?? this.privacySettings,
    relationshipStatus: relationshipStatus ?? this.relationshipStatus,
    relationshipType: relationshipType ?? this.relationshipType,
    relationshipStartDate: relationshipStartDate ?? this.relationshipStartDate,
    relationshipNotes: relationshipNotes ?? this.relationshipNotes,
    isCurrentPartner: isCurrentPartner ?? this.isCurrentPartner,
    syncStatus: syncStatus ?? this.syncStatus,
    lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
    syncError: syncError ?? this.syncError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// Legacy compatibility - returns display name
  String get partnerName => displayName;

  /// Legacy compatibility - returns profile photo URL or empty string
  String get partnerPhotoUrl => profilePhotoUrl ?? '';
}

/// Verification levels for partner profiles
enum VerificationLevel { unverified, basic, standard, enhanced, premium }

/// Relationship status options
enum RelationshipStatus { active, paused, ended, blocked }

/// Sync status for server synchronization
enum SyncStatus { pending, synced, failed }
