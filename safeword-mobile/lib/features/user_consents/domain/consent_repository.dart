// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Project imports:
import 'package:safeword/features/user_consents/domain/consent_audit_log.dart';
import 'package:safeword/features/user_consents/domain/consent_document.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';

/// Repository interface for consent operations
abstract class ConsentRepository {
  // Consent types
  Future<List<ConsentType>> getAllConsentTypes();
  Future<List<ConsentType>> getMandatoryConsents();
  Future<ConsentType?> getConsentType(final ConsentTypeId typeId);

  // Consent documents
  Future<ConsentDocument?> getCurrentDocument(
    final ConsentTypeId consentTypeId,
  );
  Future<ConsentDocument?> getDocumentById(final String documentId);
  Future<List<ConsentDocument>> getDocumentHistory(
    final ConsentTypeId consentTypeId,
  );
  Future<void> saveDocument(final ConsentDocument document);

  // User consents
  Future<void> recordConsent(final UserConsent consent);

  /// Re-keys consents recorded under a provisional onboarding subject id
  /// to the real user id created at profile time (APP-310 FR-2).
  Future<void> reassignUser({
    required final String fromUserId,
    required final String toUserId,
  });
  Future<List<UserConsent>> getUserConsents(final String userId);
  Future<UserConsent?> getUserConsent(
    final String userId,
    final ConsentTypeId consentTypeId,
  );
  Future<List<UserConsent>> getPendingConsents();
  Future<void> updateSyncStatus(
    final String consentId,
    final SyncStatus status, {
    final String? serverConsentId,
    final String? error,
  });
  Future<void> incrementSyncAttempts(final String consentId);

  // Audit log
  Future<void> createAuditLog(final ConsentAuditLog log);
  Future<List<ConsentAuditLog>> getPendingAuditLogs();
  Future<void> updateAuditLogSyncStatus(
    final int logId,
    final SyncStatus status, {
    final String? serverLogId,
  });

  // Validation
  Future<bool> documentExists(final String documentId);
  Future<bool> hasAllMandatoryConsents(final String userId);

  // Sync queue
  Future<void> addToSyncQueue(final UserConsent consent);
  Future<List<UserConsent>> getSyncQueue();
  Future<void> clearSyncQueue();

  // Conflict resolution
  Future<void> logConflict(
    final String consentId,
    final Map<String, dynamic> conflictData,
  );

  // Data export
  Future<List<UserConsent>> getAllUserConsents(final String userId);
  Future<void> logDataExport(final String userId, final DateTime timestamp);

  // Retention
  Future<List<UserConsent>> getConsentsOlderThan(final DateTime date);
  Future<void> archiveConsent(final String consentId);
  Future<void> deleteConsent(final String consentId);
  Future<void> overwriteConsent(
    final String consentId,
    final String randomData,
  );
  Future<bool> verifyDeletion(final String consentId);
}
