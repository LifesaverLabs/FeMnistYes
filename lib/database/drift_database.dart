// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:io';

// Package imports:
import 'package:drift/drift.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:random_string/random_string.dart';
// Project imports:
import 'package:safeword/database/database_config.dart';
import 'package:safeword/database/drift_migrations.dart';
import 'package:safeword/database/simple_sqlcipher_executor.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;

part 'drift_database.g.dart';

// User table
@DataClassName('User')
class Users extends Table {
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  IntColumn get globalUserId =>
      integer().nullable()(); // Server-managed global ID
  TextColumn get userState => text().check(
    const CustomExpression(
      "user_state IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING_VERIFICATION', 'DELETED')",
    ),
  )();
  TextColumn get firstName => text().withLength(min: 1, max: 50)();
  TextColumn get lastName => text().withLength(min: 1, max: 50)();
  TextColumn get displayName => text().withLength(min: 1, max: 50)();
  IntColumn get age =>
      integer().check(const CustomExpression('age >= 18 AND age <= 120'))();
  DateTimeColumn get dateOfBirth => dateTime()();
  TextColumn get gender => text().check(
    const CustomExpression(
      "gender IN ('MALE', 'FEMALE', 'NON_BINARY', 'OTHER', 'PREFER_NOT_TO_SAY')",
    ),
  )();
  TextColumn get preferredPronouns => text().nullable().withLength(max: 50)();

  /// Optional self-described sexual orientation (APP-307). Local-only:
  /// never synced, logged, or sent to analytics.
  TextColumn get orientation => text().nullable().withLength(max: 30)();

  /// Experience division wire value (APP-307). Defaults to the most
  /// conservative division; sessions run at the most conservative of the
  /// two partners' divisions.
  TextColumn get experienceDivision => text()
      .withDefault(const Constant('conservative'))
      .check(
        const CustomExpression(
          "experience_division IN ('conservative', "
          "'centripetal', 'liberal', 'libertine')",
        ),
      )();

  /// When this user last unpaired from a partner device (APP-308,
  /// cheating-aware pairing). Disclosed E2EE to a new partner at pairing
  /// time; a disconnection within 7 days is surfaced to them.
  TextColumn get lastUnpairedAt => text().nullable()();
  BoolColumn get idVerified => boolean().withDefault(const Constant(false))();
  TextColumn get identification => text().nullable().withLength(max: 500)();
  TextColumn get email => text().unique().withLength(min: 5, max: 254)();
  TextColumn get phone => text().nullable().withLength(min: 10, max: 30)();
  IntColumn get secretPin => integer().nullable().check(
    const CustomExpression('secret_pin >= 1000 AND secret_pin <= 999999'),
  )();
  IntColumn get decoyPin => integer().nullable().check(
    const CustomExpression('decoy_pin >= 1000 AND decoy_pin <= 999999'),
  )();
  TextColumn get secretCancelPhrase =>
      text().nullable().withLength(min: 3, max: 100)();
  TextColumn get alias => text().nullable().withLength(min: 2, max: 30)();
  TextColumn get city => text().nullable().withLength(min: 1, max: 100)();
  TextColumn get state => text().nullable().withLength(min: 2, max: 50)();
  TextColumn get zip => text().nullable().withLength(min: 3, max: 20)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}

// Partner connections table
@DataClassName('PartnerConnection')
class PartnerConnections extends Table {
  TextColumn get connectionId => text().withLength(min: 8, max: 64)();
  TextColumn get connectionState => text().check(
    const CustomExpression(
      "connection_state IN ('PENDING', 'ACTIVE', 'PAUSED', 'ENDED', 'BLOCKED')",
    ),
  )();
  TextColumn get userAId => text().withLength(min: 8, max: 64)();
  TextColumn get userBId => text().withLength(min: 8, max: 64)();
  DateTimeColumn get firstDate => dateTime().nullable()();
  DateTimeColumn get firstKiss => dateTime().nullable()();
  DateTimeColumn get linkDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isStable => boolean().withDefault(const Constant(false))();
  IntColumn get connectionQualityAView => integer().nullable().check(
    const CustomExpression(
      'connection_quality_a_view >= 1 AND connection_quality_a_view <= 10',
    ),
  )();
  IntColumn get connectionQualityBView => integer().nullable().check(
    const CustomExpression(
      'connection_quality_b_view >= 1 AND connection_quality_b_view <= 10',
    ),
  )();
  IntColumn get connectionSafetyAView => integer().nullable().check(
    const CustomExpression(
      'connection_safety_a_view >= 1 AND connection_safety_a_view <= 10',
    ),
  )();
  IntColumn get connectionSafetyBView => integer().nullable().check(
    const CustomExpression(
      'connection_safety_b_view >= 1 AND connection_safety_b_view <= 10',
    ),
  )();
  IntColumn get loveTankA => integer()
      .withDefault(const Constant(0))
      .check(
        const CustomExpression('love_tank_a >= 0 AND love_tank_a <= 100'),
      )();
  IntColumn get loveTankB => integer()
      .withDefault(const Constant(0))
      .check(
        const CustomExpression('love_tank_b >= 0 AND love_tank_b <= 100'),
      )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {connectionId};
}

// Geo locations table
@DataClassName('GeoLocation')
class GeoLocations extends Table {
  IntColumn get locationId => integer().autoIncrement()();
  RealColumn get latitude => real().check(
    const CustomExpression('latitude >= -90 AND latitude <= 90'),
  )();
  RealColumn get longitude => real().check(
    const CustomExpression('longitude >= -180 AND longitude <= 180'),
  )();
  RealColumn get accuracyMeters =>
      real().nullable().check(const CustomExpression('accuracy_meters >= 0'))();
  TextColumn get associatedUserId => text().withLength(min: 8, max: 64)();
  BoolColumn get isBedroom => boolean().withDefault(const Constant(false))();
  TextColumn get name => text().nullable().withLength(min: 1, max: 100)();
  TextColumn get streetNumber => text().nullable()();
  TextColumn get streetName => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get state => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get formattedAddress => text().nullable()();
  TextColumn get placeId => text().nullable()();
  TextColumn get floorLevel => text().nullable()();
  TextColumn get roomDetails => text().nullable()();
  TextColumn get accessCode => text().nullable()();
  TextColumn get locationNotes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Speaker embeddings table
@DataClassName('SpeakerEmbedding')
class SpeakerEmbeddings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get speakerName => text().withLength(min: 1, max: 100)();
  BlobColumn get embedding => blob()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Consent types table
@DataClassName('ConsentType')
class ConsentTypes extends Table {
  TextColumn get consentTypeId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get isMandatory => boolean().withDefault(const Constant(true))();
  TextColumn get category => text().check(
    const CustomExpression(
      "category IN ('LEGAL', 'PRIVACY', 'SAFETY', 'MARKETING', 'RESEARCH')",
    ),
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {consentTypeId};
}

// Consent documents table
@DataClassName('ConsentDocument')
class ConsentDocuments extends Table {
  TextColumn get documentId => text()();
  TextColumn get consentTypeId => text()();
  TextColumn get version => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get summary => text().nullable()();
  DateTimeColumn get effectiveDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get requiresReConsent =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {documentId};
}

// User consents table
@DataClassName('UserConsent')
class UserConsents extends Table {
  TextColumn get consentId => text()();
  TextColumn get userId => text()();
  TextColumn get documentId => text()();
  TextColumn get action => text().check(
    const CustomExpression(
      "action IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN', 'EXPIRED')",
    ),
  )();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get ipAddress => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get deviceInfo => text().nullable()();
  RealColumn get locationLat => real().nullable()();
  RealColumn get locationLon => real().nullable()();
  TextColumn get method => text().check(
    const CustomExpression(
      "method IN ('CHECKBOX', 'BUTTON', 'SIGNATURE', 'VOICE', 'BIOMETRIC', 'AUTOMATIC')",
    ),
  )();
  TextColumn get serverConsentId => text().nullable()();
  TextColumn get syncStatus => text()
      .withDefault(const Constant('PENDING'))
      .check(
        const CustomExpression(
          "sync_status IN ('PENDING', 'SYNCED', 'FAILED')",
        ),
      )();
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncAttempt => dateTime().nullable()();
  TextColumn get syncError => text().nullable()();
  DateTimeColumn get createdAtLocal =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {consentId};
}

// User achievements table
@DataClassName('UserAchievement')
class UserAchievements extends Table {
  TextColumn get achievementId => text().withLength(min: 8, max: 64)();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description =>
      text().nullable().withLength(min: 1, max: 500)();
  DateTimeColumn get earnedAt => dateTime()();
  DateTimeColumn get expires => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {achievementId};
}

// Consent sessions table
@DataClassName('ConsentSession')
class ConsentSessions extends Table {
  TextColumn get sessionId => text().withLength(min: 8, max: 64)();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get consentMode => text().check(
    const CustomExpression(
      "consent_mode IN ('Fast Bystander', 'Complete Consent', 'Healthy Consent')",
    ),
  )();
  BoolColumn get practiceMode => boolean().withDefault(const Constant(false))();
  IntColumn get initialScore => integer().check(
    const CustomExpression('initial_score >= 0 AND initial_score <= 200'),
  )();
  IntColumn get sessionFinalScore => integer().check(
    const CustomExpression(
      'session_final_score >= 0 AND session_final_score <= 200',
    ),
  )();
  IntColumn get sessionLow => integer().check(
    const CustomExpression('session_low >= 0 AND session_low <= 200'),
  )();
  IntColumn get userRatedFinalScore => integer().nullable().check(
    const CustomExpression(
      'user_rated_final_score IS NULL OR (user_rated_final_score >= 0 AND user_rated_final_score <= 200)',
    ),
  )();
  IntColumn get partnerRatedFinalScore => integer().nullable().check(
    const CustomExpression(
      'partner_rated_final_score IS NULL OR (partner_rated_final_score >= 0 AND partner_rated_final_score <= 200)',
    ),
  )();
  RealColumn get timeWeightedScore => real().nullable().check(
    const CustomExpression(
      'time_weighted_score IS NULL OR (time_weighted_score >= 0 AND time_weighted_score <= 200)',
    ),
  )();
  TextColumn get condomBreakageCheck => text().nullable().check(
    const CustomExpression("condom_breakage_check IN ('checked', 'not_used')"),
  )();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  IntColumn get durationMs =>
      integer().check(const CustomExpression('duration_ms >= 0'))();
  IntColumn get locationId => integer().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get currentPartnerId =>
      integer().nullable()(); // Link to current partner
  BoolColumn get partnerVerificationRequired =>
      boolean().withDefault(const Constant(false))();
  TextColumn get partnerVerificationStatus => text().nullable()();
  TextColumn get partnerSpecificSettings =>
      text().nullable()(); // JSON for partner preferences
  TextColumn get retentionOverride =>
      text().nullable()(); // Session-specific retention policy
  DateTimeColumn get scheduledPurgeDate =>
      dateTime().nullable()(); // When to purge this session
  DateTimeColumn get viewedAt =>
      dateTime().nullable()(); // When session details were viewed
  TextColumn get afternoonAfterData =>
      text().nullable()(); // JSON for follow-up data
  TextColumn get severityData =>
      text().nullable()(); // JSON for severity assessment
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {sessionId};
}

// Safeword events table
@DataClassName('SafewordEventRecord')
class SafewordEvents extends Table {
  IntColumn get eventId => integer().autoIncrement()();
  TextColumn get sessionId => text().withLength(min: 8, max: 64)();
  TextColumn get safeword => text().withLength(min: 1, max: 100)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get timepointMs =>
      integer().check(const CustomExpression('timepoint_ms >= 0'))();
  IntColumn get scoreBefore => integer().check(
    const CustomExpression('score_before >= 0 AND score_before <= 200'),
  )();
  IntColumn get scoreAfter => integer().check(
    const CustomExpression('score_after >= 0 AND score_after <= 200'),
  )();
  TextColumn get safewordType => text().nullable().check(
    const CustomExpression(
      "safeword_type IN ('positive', 'yellow', 'red') OR safeword_type IS NULL",
    ),
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Conflict recordings table
@DataClassName('ConflictRecording')
class ConflictRecordings extends Table {
  IntColumn get recordingId => integer().autoIncrement()();
  TextColumn get sessionId => text().withLength(min: 8, max: 64)();
  TextColumn get filePath => text()();
  TextColumn get displayName =>
      text().withDefault(const Constant('Conflict Recording'))();
  DateTimeColumn get recordingStart => dateTime()();
  DateTimeColumn get recordingEnd => dateTime().nullable()();
  IntColumn get fileSizeBytes => integer().nullable().check(
    const CustomExpression('file_size_bytes >= 0'),
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Partners table
@DataClassName('Partner')
class Partners extends Table {
  IntColumn get partnerId => integer().autoIncrement()();
  IntColumn get globalPartnerId =>
      integer().nullable()(); // Server-managed global ID
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get displayName => text().withLength(min: 1, max: 100)();
  TextColumn get realName => text().nullable().withLength(max: 100)();
  TextColumn get preferredPronouns => text().nullable().withLength(max: 50)();

  /// Optional partner gender for couple configuration (APP-307);
  /// local-only like the user's orientation.
  TextColumn get gender => text().nullable().withLength(max: 30)();

  /// Experience division the partner stated (APP-307); null until
  /// disclosed. Verified when received over the sealed pairing channel,
  /// unverified when recorded manually "as told to you".
  TextColumn get statedDivision => text().nullable().check(
    const CustomExpression(
      "stated_division IS NULL OR stated_division IN ('conservative', "
      "'centripetal', 'liberal', 'libertine')",
    ),
  )();
  BoolColumn get divisionVerified =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get divisionDisclosedAt => dateTime().nullable()();

  /// What this partner disclosed at pairing time about their own most
  /// recent unpair (APP-308). Null when nothing was disclosed or the
  /// disclosure was older than the 7-day window.
  TextColumn get disclosedLastUnpairAt => text().nullable()();
  TextColumn get bio => text().nullable()();
  DateTimeColumn get dateOfBirth => dateTime().nullable()();
  TextColumn get ageRange =>
      text().nullable().withLength(max: 30)(); // Computed or for privacy
  TextColumn get phoneNumber => text().nullable().withLength(max: 30)();
  TextColumn get emailAddress => text().nullable().withLength(max: 254)();
  BoolColumn get emergencyContact =>
      boolean().withDefault(const Constant(false))();
  IntColumn get verificationLevel => integer()
      .withDefault(const Constant(0))
      .check(
        const CustomExpression(
          'verification_level >= 0 AND verification_level <= 4',
        ),
      )();
  TextColumn get verificationMethod => text().nullable()();
  DateTimeColumn get verificationTimestamp => dateTime().nullable()();
  DateTimeColumn get verificationExpiry => dateTime().nullable()();
  RealColumn get trustScore => real()
      .withDefault(const Constant(0))
      .check(
        const CustomExpression('trust_score >= 0.0 AND trust_score <= 10.0'),
      )();
  TextColumn get profilePhotoUrl => text().nullable()();
  TextColumn get profilePhotos => text().nullable()(); // JSON array
  TextColumn get socialMediaHandles => text().nullable()(); // JSON object
  TextColumn get accessibilityNeeds => text().nullable()(); // JSON object
  TextColumn get communicationPreferences => text().nullable()(); // JSON object
  TextColumn get privacySettings => text().nullable()(); // JSON object
  TextColumn get relationshipStatus => text()
      .withDefault(const Constant('active'))
      .check(
        const CustomExpression(
          "relationship_status IN ('active', 'paused', 'ended', 'blocked')",
        ),
      )();
  TextColumn get relationshipType =>
      text().withDefault(const Constant('dating'))();
  DateTimeColumn get relationshipStartDate => dateTime().nullable()();
  TextColumn get relationshipNotes => text().nullable()();
  BoolColumn get isCurrentPartner =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get practiceMode => boolean().withDefault(const Constant(false))();
  IntColumn get totalSessions => integer().withDefault(const Constant(0))();
  TextColumn get consentSettingsMetadata => text().nullable()(); // JSON object
  TextColumn get syncStatus => text()
      .withDefault(const Constant('pending'))
      .check(
        const CustomExpression(
          "sync_status IN ('pending', 'synced', 'failed')",
        ),
      )();
  DateTimeColumn get lastSyncAttempt => dateTime().nullable()();
  TextColumn get syncError => text().nullable()();
  TextColumn get retentionOverride =>
      text().nullable()(); // Partner-specific retention policy
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Partner verifications table
@DataClassName('PartnerVerification')
class PartnerVerifications extends Table {
  IntColumn get verificationId => integer().autoIncrement()();
  IntColumn get partnerId => integer()();
  TextColumn get verificationType => text().check(
    const CustomExpression(
      "verification_type IN ('photo', 'mutual', 'id', 'social')",
    ),
  )();
  TextColumn get verificationStatus => text().check(
    const CustomExpression(
      "verification_status IN ('pending', 'approved', 'rejected', 'expired')",
    ),
  )();
  TextColumn get verificationData => text().nullable()(); // JSON blob
  TextColumn get verifiedBy => text().nullable().withLength(min: 8, max: 64)();
  DateTimeColumn get verifiedAt => dateTime().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  TextColumn get verificationNotes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Partner devices table
@DataClassName('PartnerDevice')
class PartnerDevices extends Table {
  IntColumn get deviceId => integer().autoIncrement()();
  IntColumn get partnerId => integer()();
  TextColumn get deviceType => text().check(
    const CustomExpression("device_type IN ('bluetooth', 'phone', 'wearable')"),
  )();
  TextColumn get deviceIdentifier => text()();
  TextColumn get deviceName => text().nullable()();
  IntColumn get trustLevel => integer()
      .withDefault(const Constant(1))
      .check(const CustomExpression('trust_level >= 1 AND trust_level <= 5'))();
  DateTimeColumn get lastSeen => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Partner proximity (migration 019): the RSSI calibration sample from
  // the QR ceremony, the local ambient-sensing opt-in, the partner's
  // last-seen opt-in/platform from status_sync. Never zones or samples.
  IntColumn get referenceRssi => integer().nullable()();
  BoolColumn get proximityOptIn =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get partnerOptInSeen => boolean().nullable()();
  TextColumn get partnerOptInSeenAt => text().nullable()();
  TextColumn get partnerPlatform => text().nullable()();

  /// When this device was explicitly unpaired (APP-308). Set alongside
  /// the is_active flip so unpair recency stops being inferential.
  TextColumn get unpairedAt => text().nullable()();
}

/// Per-partner proceptivity ("Green mode") state: my status, the partner's
/// last relayed status, and the session-suggestion rate limiter.
class ProceptivityStates extends Table {
  IntColumn get stateId => integer().autoIncrement()();
  IntColumn get partnerId => integer().unique()();
  TextColumn get myStatus => text()
      .withDefault(const Constant('red'))
      .check(
        const CustomExpression(
          "my_status IN ('dark_green','light_green','yellow','red')",
        ),
      )();
  TextColumn get myStatusMode => text()
      .withDefault(const Constant('manual'))
      .check(
        const CustomExpression("my_status_mode IN ('manual','schedule')"),
      )();
  TextColumn get manualExpiresAt => text().nullable()();
  TextColumn get myStatusUpdatedAt => text().nullable()();
  TextColumn get partnerStatus => text().nullable().check(
    const CustomExpression(
      'partner_status IS NULL OR partner_status IN '
      "('dark_green','light_green','yellow','red')",
    ),
  )();
  TextColumn get partnerStatusUpdatedAt => text().nullable()();
  TextColumn get lastSuggestionAt => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Weekly recurring proceptivity windows, each with its green intensity.
class ProceptivitySchedules extends Table {
  IntColumn get scheduleId => integer().autoIncrement()();
  IntColumn get partnerId => integer()();
  IntColumn get dayOfWeek =>
      integer().check(const CustomExpression('day_of_week BETWEEN 0 AND 6'))();
  IntColumn get startMinute => integer().check(
    const CustomExpression('start_minute BETWEEN 0 AND 1439'),
  )();
  IntColumn get endMinute => integer().check(
    const CustomExpression('end_minute BETWEEN 1 AND 1440'),
  )();
  TextColumn get windowStatus => text()
      .withDefault(const Constant('light_green'))
      .check(
        const CustomExpression("window_status IN ('dark_green','light_green')"),
      )();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

// Partner relationships table for consent history
@DataClassName('PartnerRelationship')
class PartnerRelationships extends Table {
  TextColumn get relationshipId => text()();
  TextColumn get userId => text()();
  TextColumn get partnerIdentifier => text()();
  TextColumn get relationshipName => text().nullable()();
  TextColumn get retentionOverride => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {relationshipId};
}

// Session follow-up data table
@DataClassName('SessionFollowupData')
class SessionFollowupDataTable extends Table {
  TextColumn get followupId => text()();
  TextColumn get sessionId => text()();
  TextColumn get afternoonAfterData => text().nullable()(); // JSON blob
  TextColumn get severityData => text().nullable()(); // JSON blob
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {followupId};
}

// User retention preferences table
@DataClassName('UserRetentionPreference')
class UserRetentionPreferences extends Table {
  TextColumn get userId => text()();
  TextColumn get globalRetentionPolicy =>
      text().withDefault(const Constant('delete_after_6_months'))();
  TextColumn get sessionMetadataRetention =>
      text().withDefault(const Constant('same_as_global'))();
  TextColumn get safewordEventsRetention =>
      text().withDefault(const Constant('same_as_global'))();
  TextColumn get audioRecordingsRetention =>
      text().withDefault(const Constant('delete_after_1_month'))();
  TextColumn get followupDataRetention =>
      text().withDefault(const Constant('same_as_global'))();
  TextColumn get analyticsDataRetention =>
      text().withDefault(const Constant('delete_after_12_months'))();
  TextColumn get privacyAcknowledgments => text().nullable()(); // JSON array
  DateTimeColumn get lastUpdated =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}

// Partner consent configurations table
@DataClassName('PartnerConsentConfig')
class PartnerConsentConfigs extends Table {
  IntColumn get configId => integer().autoIncrement()();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  IntColumn get partnerId => integer()();
  TextColumn get topicId => text().withLength(min: 1, max: 100)();
  TextColumn get configData =>
      text()(); // JSON data specific to each topic type
  TextColumn get configSummary => text().nullable()(); // Human readable summary
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get scoreContribution => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get topicVersion =>
      text().withDefault(const Constant('1.0')).withLength(max: 20)();
  IntColumn get refreshIntervalDays => integer().nullable()();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  IntColumn get displayOrder => integer().withDefault(const Constant(100))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userId, partnerId, topicId},
  ];
}

// Consent topic registry table
@DataClassName('ConsentTopicRegistry')
class ConsentTopicRegistries extends Table {
  TextColumn get topicId => text().withLength(min: 1, max: 100)();
  TextColumn get displayName => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  TextColumn get iconName => text().nullable().withLength(max: 100)();
  TextColumn get topicType => text().check(
    const CustomExpression(
      "topic_type IN ('configuration', 'discussion', 'practice', 'toggle', 'custom')",
    ),
  )();
  IntColumn get defaultDisplayOrder => integer()();
  TextColumn get schemaVersion =>
      text().withDefault(const Constant('1.0')).withLength(max: 20)();
  TextColumn get minAppVersion => text().nullable().withLength(max: 20)();
  IntColumn get maxScoreContribution =>
      integer().withDefault(const Constant(0))();
  IntColumn get refreshIntervalDays => integer().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {topicId};
}

// Relationship milestones table
@DataClassName('RelationshipMilestone')
class RelationshipMilestones extends Table {
  IntColumn get milestoneId => integer().autoIncrement()();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  IntColumn get partnerId => integer()();
  TextColumn get milestoneType => text().withLength(min: 1, max: 100)();
  DateTimeColumn get milestoneDate => dateTime()();
  TextColumn get description => text().nullable()();
  BoolColumn get isCelebrated => boolean().withDefault(const Constant(false))();
  TextColumn get celebrationData =>
      text().nullable()(); // JSON for celebration details
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userId, partnerId, milestoneType, milestoneDate},
  ];
}

// STD test documents table
@DataClassName('StdTestDocument')
class StdTestDocuments extends Table {
  IntColumn get documentId => integer().autoIncrement()();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get fileName => text().withLength(min: 1, max: 255)();
  TextColumn get filePath => text()();
  IntColumn get fileSizeBytes =>
      integer().check(const CustomExpression('file_size_bytes >= 0'))();
  DateTimeColumn get testDate => dateTime()();
  DateTimeColumn get healthcareVisitDate => dateTime()();
  TextColumn get testResultsJson =>
      text()(); // JSON: {"HIV": "negative", "Chlamydia": "negative", ...}
  BoolColumn get attestationSawHealthcareWorker =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get attestationTookRecommendedTests =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get attestationAccurateSummary =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get attestationAcceptedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// STD test reminder settings table
@DataClassName('StdTestReminderSetting')
class StdTestReminderSettings extends Table {
  IntColumn get settingId => integer().autoIncrement()();
  TextColumn get userId => text().unique().withLength(min: 8, max: 64)();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get reminderFrequencyDays => integer()
      .withDefault(const Constant(90))
      .check(const CustomExpression('reminder_frequency_days >= 1'))();
  DateTimeColumn get lastReminderSent => dateTime().nullable()();
  DateTimeColumn get nextReminderDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Handles secure storage and retrieval of the database password
class DatabasePasswordProvider {
  DatabasePasswordProvider({final FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  static const _storageKey = 'safeword_encrypted_db_password';
  final FlutterSecureStorage _storage;

  /// Retrieves the password from secure storage, or generates and stores one if not present
  Future<String> getPassword() async {
    String? password = await _storage.read(key: _storageKey);
    if (password == null) {
      // Generate a strong random password
      password = randomAlphaNumeric(32);
      await _storage.write(key: _storageKey, value: password);
    }
    return password;
  }

  /// Clears the stored password from secure storage (for database reset)
  Future<void> clearPassword() async {
    await _storage.delete(key: _storageKey);
  }
}

@DriftDatabase(
  tables: [
    Users,
    PartnerConnections,
    GeoLocations,
    SpeakerEmbeddings,
    ConsentTypes,
    ConsentDocuments,
    UserConsents,
    UserAchievements,
    ConsentSessions,
    SafewordEvents,
    ConflictRecordings,
    Partners,
    PartnerVerifications,
    PartnerDevices,
    PartnerRelationships,
    SessionFollowupDataTable,
    UserRetentionPreferences,
    PartnerConsentConfigs,
    ConsentTopicRegistries,
    RelationshipMilestones,
    StdTestDocuments,
    StdTestReminderSettings,
    ProceptivityStates,
    ProceptivitySchedules,
  ],
)
class SafewordDatabase extends _$SafewordDatabase {
  SafewordDatabase(super.e);

  @override
  int get schemaVersion => DatabaseConfig.currentSchemaVersion;

  static SafewordDatabase? _instance;
  static final DatabasePasswordProvider _passwordProvider =
      DatabasePasswordProvider();

  /// Get the singleton database instance
  static Future<SafewordDatabase> get instance async {
    if (_instance != null) {
      return _instance!;
    }

    final password = await _passwordProvider.getPassword();
    final dbPath = await _getDatabasePath();

    // Open SQLCipher database and create Drift instance
    final database = await sqflite.openDatabase(
      dbPath,
      password: password,
      version: DatabaseConfig.currentSchemaVersion,
      onCreate: (final db, final version) async {
        debugPrint('SQLCipher database created, version: $version');
        // Let Drift handle schema creation, just set pragmas
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (final db, final oldVersion, final newVersion) async {
        debugPrint('SQLCipher database upgrade: $oldVersion -> $newVersion');
        // Let Drift handle schema upgrades, just set pragmas
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onDowngrade: (final db, final oldVersion, final newVersion) async {
        debugPrint('SQLCipher database downgrade: $oldVersion -> $newVersion');
        // Prevent data loss by throwing an error on downgrade
        throw Exception(
          'Database downgrade not supported. Cannot downgrade from version $oldVersion to $newVersion. Please update the app to the latest version.',
        );
      },
      onOpen: (final db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );

    _instance = SafewordDatabase(SimpleSQLCipherExecutor(database));

    // Trigger initial database access to ensure migration strategy runs
    try {
      debugPrint('Initializing Drift database schema...');

      // This will trigger the ensureOpen method in SimpleSQLCipherExecutor
      // which will call the migration strategy
      final tables = await _instance!
          .customSelect('SELECT name FROM sqlite_master WHERE type="table"')
          .get();

      final tableNames = tables
          .map((final t) => t.data['name'] as String)
          .toSet();
      debugPrint('Database tables found: ${tableNames.join(', ')}');

      // Verify critical tables exist - if missing, attempt to create them
      await _verifyAndRepairCriticalTables(_instance!, tableNames);
    } catch (e) {
      debugPrint('Schema initialization error: $e');
      rethrow;
    }

    return _instance!;
  }

  /// Get the database file path
  static Future<String> _getDatabasePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'safeword_encrypted_app.db');
  }

  /// Verify critical tables exist and attempt to create missing ones
  ///
  /// This is a safety net to handle cases where migrations may have failed
  /// or tables were not properly created during schema upgrades.
  static Future<void> _verifyAndRepairCriticalTables(
    final SafewordDatabase db,
    final Set<String> existingTables,
  ) async {
    // List of tables that should exist for the current schema version
    const criticalTables = ['std_test_documents', 'std_test_reminder_settings'];

    for (final tableName in criticalTables) {
      if (!existingTables.contains(tableName)) {
        debugPrint(
          '[SafewordDatabase] CRITICAL: Missing table $tableName - attempting repair',
        );
        await _createMissingTable(db, tableName);
      }
    }
  }

  /// Create a missing table by running its creation SQL directly
  static Future<void> _createMissingTable(
    final SafewordDatabase db,
    final String tableName,
  ) async {
    try {
      switch (tableName) {
        case 'std_test_documents':
          await db.customStatement('''
            CREATE TABLE IF NOT EXISTS std_test_documents (
              document_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              file_name TEXT NOT NULL CHECK(length(file_name) >= 1 AND length(file_name) <= 255),
              file_path TEXT NOT NULL,
              file_size_bytes INTEGER NOT NULL CHECK(file_size_bytes >= 0),
              test_date TEXT NOT NULL,
              healthcare_visit_date TEXT NOT NULL,
              test_results_json TEXT NOT NULL,
              attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
              attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
              attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
              attestation_accepted_at TEXT,
              created_at TEXT NOT NULL DEFAULT (datetime('now')),
              updated_at TEXT NOT NULL DEFAULT (datetime('now'))
            )
          ''');
          await db.customStatement('''
            CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
            ON std_test_documents(user_id)
          ''');
          await db.customStatement('''
            CREATE INDEX IF NOT EXISTS idx_std_test_documents_test_date
            ON std_test_documents(test_date)
          ''');
          debugPrint('[SafewordDatabase] Created missing table: $tableName');

        case 'std_test_reminder_settings':
          await db.customStatement('''
            CREATE TABLE IF NOT EXISTS std_test_reminder_settings (
              setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id TEXT NOT NULL UNIQUE CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
              reminder_enabled INTEGER NOT NULL DEFAULT 1,
              reminder_frequency_days INTEGER NOT NULL DEFAULT 90 CHECK(reminder_frequency_days >= 1),
              last_reminder_sent TEXT,
              next_reminder_date TEXT,
              created_at TEXT NOT NULL DEFAULT (datetime('now')),
              updated_at TEXT NOT NULL DEFAULT (datetime('now'))
            )
          ''');
          await db.customStatement('''
            CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_user
            ON std_test_reminder_settings(user_id)
          ''');
          await db.customStatement('''
            CREATE INDEX IF NOT EXISTS idx_std_test_reminder_settings_next_reminder
            ON std_test_reminder_settings(next_reminder_date)
          ''');
          debugPrint('[SafewordDatabase] Created missing table: $tableName');

        default:
          debugPrint(
            '[SafewordDatabase] Unknown table $tableName - cannot create',
          );
      }
    } catch (e) {
      debugPrint('[SafewordDatabase] Error creating table $tableName: $e');
      rethrow;
    }
  }

  /// Reset the database by deleting the file and password (for development/debugging)
  static Future<void> resetDatabase() async {
    try {
      debugPrint('[SafewordDatabase] Resetting database...');

      // Close current instance if it exists
      if (_instance != null) {
        await _instance!.close();
        _instance = null;
        debugPrint('[SafewordDatabase] Closed existing database instance');
      }

      // Delete database file
      final dbPath = await _getDatabasePath();
      final file = File(dbPath);
      if (file.existsSync()) {
        file.deleteSync();
        debugPrint('[SafewordDatabase] Deleted database file: $dbPath');
      }

      // Clear password from secure storage to force fresh database
      await _passwordProvider.clearPassword();
      debugPrint('[SafewordDatabase] Cleared database password');

      debugPrint(
        '[SafewordDatabase] Database reset completed. Next access will create fresh database.',
      );
    } catch (e) {
      debugPrint('[SafewordDatabase] Error resetting database: $e');
      rethrow;
    }
  }

  @override
  MigrationStrategy get migration => DriftMigrations.migrationStrategy;

  // CRUD operations for speaker embeddings
  Future<void> insertSpeakerEmbedding(
    final String speakerName,
    final List<int> embeddingBytes,
  ) async {
    await into(speakerEmbeddings).insert(
      SpeakerEmbeddingsCompanion.insert(
        speakerName: speakerName,
        embedding: Uint8List.fromList(embeddingBytes),
      ),
    );
  }

  Future<List<SpeakerEmbedding>> getAllSpeakerEmbeddings() async =>
      select(speakerEmbeddings).get();

  Future<void> deleteAllSpeakerEmbeddings() async {
    await delete(speakerEmbeddings).go();
  }

  Future<void> deleteSpeakerEmbedding(final String speakerName) async {
    await (delete(
      speakerEmbeddings,
    )..where((final tbl) => tbl.speakerName.equals(speakerName))).go();
  }

  // User CRUD operations
  Future<void> createUser({
    required final String email,
    required final String displayName,
    required final String firstName,
    required final String lastName,
    required final DateTime dateOfBirth,
    final String? gender,
    final String? pronouns,
    final String? emergencyContact,
    final String? orientation,
    final String? experienceDivision,
  }) async {
    // Generate a UUID for user_id
    final userId =
        DateTime.now().millisecondsSinceEpoch.toString() +
        (email.hashCode.abs().toString());

    // Calculate age from date of birth
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }

    await into(users).insert(
      UsersCompanion.insert(
        userId: userId,
        userState: 'ACTIVE',
        firstName: firstName,
        lastName: lastName,
        displayName: displayName,
        age: age,
        dateOfBirth: dateOfBirth,
        gender: gender?.toUpperCase() ?? 'PREFER_NOT_TO_SAY',
        email: email.toLowerCase(),
        preferredPronouns: Value(pronouns),
        orientation: Value(orientation),
        experienceDivision: experienceDivision == null
            ? const Value.absent() // Schema default: conservative.
            : Value(experienceDivision),
      ),
    );
  }

  Future<User?> getUserByEmail(final String email) async {
    try {
      return await (select(users)
            ..where((final tbl) => tbl.email.equals(email.toLowerCase()))
            ..limit(1))
          .getSingleOrNull();
    } catch (e) {
      // If table doesn't exist, return null (no user found)
      return null;
    }
  }

  Future<User?> getUserById(final String userId) async =>
      (select(users)
            ..where((final tbl) => tbl.userId.equals(userId))
            ..limit(1))
          .getSingleOrNull();

  // Geo-location CRUD operations
  Future<int> saveLocation({
    required final double latitude,
    required final double longitude,
    required final String associatedUserId,
    final double? accuracyMeters,
    final bool isBedroom = false,
    final String? name,
    final String? streetNumber,
    final String? streetName,
    final String? city,
    final String? state,
    final String? postalCode,
    final String? country,
    final String? formattedAddress,
    final String? placeId,
    final String? floorLevel,
    final String? roomDetails,
    final String? accessCode,
    final String? locationNotes,
  }) async => into(geoLocations).insert(
    GeoLocationsCompanion.insert(
      latitude: latitude,
      longitude: longitude,
      associatedUserId: associatedUserId,
      isBedroom: Value(isBedroom),
      accuracyMeters: Value(accuracyMeters),
      name: Value(name),
      streetNumber: Value(streetNumber),
      streetName: Value(streetName),
      city: Value(city),
      state: Value(state),
      postalCode: Value(postalCode),
      country: Value(country),
      formattedAddress: Value(formattedAddress),
      placeId: Value(placeId),
      floorLevel: Value(floorLevel),
      roomDetails: Value(roomDetails),
      accessCode: Value(accessCode),
      locationNotes: Value(locationNotes),
    ),
  );

  Future<List<GeoLocation>> getLocationsByUserId(final String userId) async =>
      (select(geoLocations)
            ..where((final tbl) => tbl.associatedUserId.equals(userId))
            ..orderBy([(final tbl) => OrderingTerm.desc(tbl.createdAt)]))
          .get();

  Future<GeoLocation?> getLocationById(final int locationId) async =>
      (select(geoLocations)
            ..where((final tbl) => tbl.locationId.equals(locationId))
            ..limit(1))
          .getSingleOrNull();

  Future<void> deleteLocation(final int locationId) async {
    await (delete(
      geoLocations,
    )..where((final tbl) => tbl.locationId.equals(locationId))).go();
  }

  Future<void> updateLocationName(
    final int locationId,
    final String newName,
  ) async {
    await (update(geoLocations)
          ..where((final tbl) => tbl.locationId.equals(locationId)))
        .write(GeoLocationsCompanion(name: Value(newName)));
  }

  Future<String?> getCurrentUserId() async {
    final user = await (select(users)..limit(1)).getSingleOrNull();
    return user?.userId;
  }

  // Consent management operations
  Future<void> insertConsentType(final ConsentType consentType) async {
    await into(
      consentTypes,
    ).insert(consentType, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertConsentDocument(final ConsentDocument document) async {
    await into(
      consentDocuments,
    ).insert(document, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertUserConsent(final UserConsent consent) async {
    await into(userConsents).insert(consent, mode: InsertMode.insertOrReplace);
  }

  Future<List<ConsentType>> getAllConsentTypes() async =>
      select(consentTypes).get();

  /// Active consent documents, newest first — getCurrentDocument takes
  /// the first match per type, so without this ordering a freshly
  /// published v2 would never become current (APP-310).
  Future<List<ConsentDocument>> getActiveConsentDocuments() async =>
      (select(consentDocuments)
            ..where((final tbl) => tbl.isActive.equals(true))
            ..orderBy([(final tbl) => OrderingTerm.desc(tbl.effectiveDate)]))
          .get();

  Future<List<UserConsent>> getUserConsents(final String userId) async =>
      (select(userConsents)
            ..where((final tbl) => tbl.userId.equals(userId))
            ..orderBy([(final tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .get();

  Future<List<UserConsent>> getPendingSyncConsents() async => (select(
    userConsents,
  )..where((final tbl) => tbl.syncStatus.equals('PENDING'))).get();

  // Consent session CRUD operations
  Future<void> insertConsentSession(
    final ConsentSessionsCompanion session,
  ) async {
    await into(
      consentSessions,
    ).insert(session, mode: InsertMode.insertOrReplace);
  }

  Future<ConsentSession?> getConsentSession(final String sessionId) async =>
      (select(consentSessions)
            ..where((final tbl) => tbl.sessionId.equals(sessionId))
            ..limit(1))
          .getSingleOrNull();

  Future<List<ConsentSession>> getConsentSessionsByUserId(
    final String userId,
  ) async =>
      (select(consentSessions)
            ..where((final tbl) => tbl.userId.equals(userId))
            ..orderBy([(final tbl) => OrderingTerm.desc(tbl.startTime)]))
          .get();

  Future<void> updateConsentSessionEnd(
    final String sessionId,
    final DateTime endTime,
    final int finalScore,
    final int sessionLow,
    final int durationMs,
  ) async {
    await (update(
      consentSessions,
    )..where((final tbl) => tbl.sessionId.equals(sessionId))).write(
      ConsentSessionsCompanion(
        endTime: Value(endTime),
        sessionFinalScore: Value(finalScore),
        sessionLow: Value(sessionLow),
        durationMs: Value(durationMs),
      ),
    );
  }

  // Safeword event CRUD operations
  Future<int> insertSafewordEvent(final SafewordEventsCompanion event) async =>
      into(safewordEvents).insert(event);

  Future<List<SafewordEventRecord>> getSafewordEventsBySession(
    final String sessionId,
  ) async =>
      (select(safewordEvents)
            ..where((final tbl) => tbl.sessionId.equals(sessionId))
            ..orderBy([(final tbl) => OrderingTerm.asc(tbl.timestamp)]))
          .get();

  // Conflict recording CRUD operations
  Future<int> insertConflictRecording(
    final ConflictRecordingsCompanion recording,
  ) async => into(conflictRecordings).insert(recording);

  Future<void> updateConflictRecordingEnd(
    final int recordingId,
    final DateTime endTime,
    final int? fileSizeBytes,
  ) async {
    await (update(
      conflictRecordings,
    )..where((final tbl) => tbl.recordingId.equals(recordingId))).write(
      ConflictRecordingsCompanion(
        recordingEnd: Value(endTime),
        fileSizeBytes: Value(fileSizeBytes),
      ),
    );
  }

  Future<List<ConflictRecording>> getConflictRecordingsBySession(
    final String sessionId,
  ) async =>
      (select(conflictRecordings)
            ..where((final tbl) => tbl.sessionId.equals(sessionId))
            ..orderBy([(final tbl) => OrderingTerm.asc(tbl.recordingStart)]))
          .get();

  /// Close the database connection
  Future<void> closeDatabase() async {
    await close();
    _instance = null;
  }
}
