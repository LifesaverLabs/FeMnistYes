// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'consent_document.dart';
import 'consent_type.dart';
import 'user_consent.dart';
import 'consent_audit_log.dart';

/// Repository interface for consent operations
abstract class ConsentRepository {
  // Consent types
  Future<List<ConsentType>> getAllConsentTypes();
  Future<List<ConsentType>> getMandatoryConsents();
  Future<ConsentType?> getConsentType(ConsentTypeId typeId);
  
  // Consent documents
  Future<ConsentDocument?> getCurrentDocument(ConsentTypeId consentTypeId);
  Future<ConsentDocument?> getDocumentById(String documentId);
  Future<List<ConsentDocument>> getDocumentHistory(ConsentTypeId consentTypeId);
  Future<void> saveDocument(ConsentDocument document);
  
  // User consents
  Future<void> recordConsent(UserConsent consent);
  Future<List<UserConsent>> getUserConsents(String userId);
  Future<UserConsent?> getUserConsent(String userId, ConsentTypeId consentTypeId);
  Future<List<UserConsent>> getPendingConsents();
  Future<void> updateSyncStatus(
    String consentId, 
    SyncStatus status, {
    String? serverConsentId,
    String? error,
  });
  Future<void> incrementSyncAttempts(String consentId);
  
  // Audit log
  Future<void> createAuditLog(ConsentAuditLog log);
  Future<List<ConsentAuditLog>> getPendingAuditLogs();
  Future<void> updateAuditLogSyncStatus(
    int logId,
    SyncStatus status, {
    String? serverLogId,
  });
  
  // Validation
  Future<bool> documentExists(String documentId);
  Future<bool> hasAllMandatoryConsents(String userId);
  
  // Sync queue
  Future<void> addToSyncQueue(UserConsent consent);
  Future<List<UserConsent>> getSyncQueue();
  Future<void> clearSyncQueue();
  
  // Conflict resolution
  Future<void> logConflict(String consentId, Map<String, dynamic> conflictData);
  
  // Data export
  Future<List<UserConsent>> getAllUserConsents(String userId);
  Future<void> logDataExport(String userId, DateTime timestamp);
  
  // Retention
  Future<List<UserConsent>> getConsentsOlderThan(DateTime date);
  Future<void> archiveConsent(String consentId);
  Future<void> deleteConsent(String consentId);
  Future<void> overwriteConsent(String consentId, String randomData);
  Future<bool> verifyDeletion(String consentId);
}