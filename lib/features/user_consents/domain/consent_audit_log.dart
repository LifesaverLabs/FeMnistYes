// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Project imports:
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';

/// Model representing an audit log entry for consent actions
class ConsentAuditLog {
  ConsentAuditLog({
    required this.userId,
    required this.consentTypeId,
    required this.documentId,
    required this.action,
    required this.timestamp,
    required this.hash,
    this.logId,
    this.metadata,
    this.serverLogId,
    this.syncStatus = SyncStatus.pending,
  });

  factory ConsentAuditLog.fromMap(final Map<String, dynamic> map) =>
      ConsentAuditLog(
        logId: map['log_id'] as int?,
        userId: map['user_id'] as String,
        consentTypeId: map['consent_type_id'] as String,
        documentId: map['document_id'] as String,
        action: map['action'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        metadata: map['metadata'] as String?,
        hash: map['hash'] as String,
        serverLogId: map['server_log_id'] as String?,
        syncStatus: map['sync_status'] != null
            ? SyncStatus.fromString(map['sync_status'] as String)
            : SyncStatus.pending,
      );
  final int? logId;
  final String userId;
  final String consentTypeId;
  final String documentId;
  final String action;
  final DateTime timestamp;
  final String? metadata;
  final String hash;
  final String? serverLogId;
  final SyncStatus syncStatus;

  Map<String, dynamic> toMap() => {
    if (logId != null) 'log_id': logId,
    'user_id': userId,
    'consent_type_id': consentTypeId,
    'document_id': documentId,
    'action': action,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
    'hash': hash,
    'server_log_id': serverLogId,
    'sync_status': syncStatus.value,
  };
}
