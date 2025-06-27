// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

/// Actions that can be taken on a consent
enum ConsentAction {
  accepted('ACCEPTED'),
  declined('DECLINED'),
  withdrawn('WITHDRAWN'),
  expired('EXPIRED');

  final String value;
  const ConsentAction(this.value);

  static ConsentAction fromString(final String value) => ConsentAction.values.firstWhere(
      (final action) => action.value == value,
      orElse: () => throw ArgumentError('Unknown action: $value'),
    );
}

/// Methods for capturing consent
enum ConsentMethod {
  checkbox('CHECKBOX'),
  button('BUTTON'),
  signature('SIGNATURE'),
  voice('VOICE'),
  biometric('BIOMETRIC'),
  automatic('AUTOMATIC');

  final String value;
  const ConsentMethod(this.value);

  static ConsentMethod fromString(final String value) => ConsentMethod.values.firstWhere(
      (final method) => method.value == value,
      orElse: () => throw ArgumentError('Unknown method: $value'),
    );
}

/// Sync status for consent records
enum SyncStatus {
  pending('PENDING'),
  synced('SYNCED'),
  failed('FAILED');

  final String value;
  const SyncStatus(this.value);

  static SyncStatus fromString(final String value) => SyncStatus.values.firstWhere(
      (final status) => status.value == value,
      orElse: () => throw ArgumentError('Unknown status: $value'),
    );
}

/// Model representing a user's consent record
class UserConsent {

  UserConsent({
    required this.consentId,
    required this.userId,
    required this.documentId,
    required this.action,
    required this.timestamp,
    required this.method, this.ipAddress,
    this.deviceId,
    this.deviceInfo,
    this.locationLat,
    this.locationLon,
    this.serverConsentId,
    this.syncStatus = SyncStatus.pending,
    this.syncAttempts = 0,
    this.lastSyncAttempt,
    this.syncError,
    final DateTime? createdAtLocal,
  }) : createdAtLocal = createdAtLocal ?? DateTime.now();

  factory UserConsent.fromMap(final Map<String, dynamic> map) => UserConsent(
      consentId: map['consent_id'] as String,
      userId: map['user_id'] as String,
      documentId: map['document_id'] as String,
      action: ConsentAction.fromString(map['action'] as String),
      timestamp: DateTime.parse(map['timestamp'] as String),
      ipAddress: map['ip_address'] as String?,
      deviceId: map['device_id'] as String?,
      deviceInfo: map['device_info'] as String?,
      locationLat: map['location_lat'] as double?,
      locationLon: map['location_lon'] as double?,
      method: ConsentMethod.fromString(map['method'] as String),
      serverConsentId: map['server_consent_id'] as String?,
      syncStatus: SyncStatus.fromString(
        map['sync_status'] as String? ?? 'PENDING',
      ),
      syncAttempts: map['sync_attempts'] as int? ?? 0,
      lastSyncAttempt: map['last_sync_attempt'] != null
          ? DateTime.parse(map['last_sync_attempt'] as String)
          : null,
      syncError: map['sync_error'] as String?,
      createdAtLocal: DateTime.parse(map['created_at_local'] as String),
    );
  final String consentId;
  final String userId;
  final String documentId;
  final ConsentAction action;
  final DateTime timestamp;
  final String? ipAddress;
  final String? deviceId;
  final String? deviceInfo;
  final double? locationLat;
  final double? locationLon;
  final ConsentMethod method;

  // Sync-related fields
  final String? serverConsentId;
  final SyncStatus syncStatus;
  final int syncAttempts;
  final DateTime? lastSyncAttempt;
  final String? syncError;
  final DateTime createdAtLocal;

  Map<String, dynamic> toMap() => {
      'consent_id': consentId,
      'user_id': userId,
      'document_id': documentId,
      'action': action.value,
      'timestamp': timestamp.toIso8601String(),
      'ip_address': ipAddress,
      'device_id': deviceId,
      'device_info': deviceInfo,
      'location_lat': locationLat,
      'location_lon': locationLon,
      'method': method.value,
      'server_consent_id': serverConsentId,
      'sync_status': syncStatus.value,
      'sync_attempts': syncAttempts,
      'last_sync_attempt': lastSyncAttempt?.toIso8601String(),
      'sync_error': syncError,
      'created_at_local': createdAtLocal.toIso8601String(),
    };

  UserConsent copyWith({
    final String? consentId,
    final String? userId,
    final String? documentId,
    final ConsentAction? action,
    final DateTime? timestamp,
    final String? ipAddress,
    final String? deviceId,
    final String? deviceInfo,
    final double? locationLat,
    final double? locationLon,
    final ConsentMethod? method,
    final String? serverConsentId,
    final SyncStatus? syncStatus,
    final int? syncAttempts,
    final DateTime? lastSyncAttempt,
    final String? syncError,
    final DateTime? createdAtLocal,
  }) => UserConsent(
      consentId: consentId ?? this.consentId,
      userId: userId ?? this.userId,
      documentId: documentId ?? this.documentId,
      action: action ?? this.action,
      timestamp: timestamp ?? this.timestamp,
      ipAddress: ipAddress ?? this.ipAddress,
      deviceId: deviceId ?? this.deviceId,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      locationLat: locationLat ?? this.locationLat,
      locationLon: locationLon ?? this.locationLon,
      method: method ?? this.method,
      serverConsentId: serverConsentId ?? this.serverConsentId,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
      syncError: syncError ?? this.syncError,
      createdAtLocal: createdAtLocal ?? this.createdAtLocal,
    );
}
