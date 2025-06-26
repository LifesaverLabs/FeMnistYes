// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../../../database/drift_database_helper.dart';
import '../domain/consent_audit_log.dart';
import '../domain/consent_document.dart';
import '../domain/consent_repository.dart';
import '../domain/consent_type.dart';
import '../domain/user_consent.dart';

class ConsentRepositoryImpl implements ConsentRepository {
  ConsentRepositoryImpl();

  @override
  Future<List<ConsentType>> getAllConsentTypes() async {
    return ConsentType.all;
  }

  @override
  Future<List<ConsentType>> getMandatoryConsents() async {
    return ConsentType.mandatory;
  }

  @override
  Future<ConsentType?> getConsentType(ConsentTypeId typeId) async {
    try {
      return ConsentType.fromId(typeId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<ConsentDocument?> getCurrentDocument(
    ConsentTypeId consentTypeId,
  ) async {
    // Use Drift database helper for consent documents
    final documents = await DriftDatabaseHelper.getActiveConsentDocuments();

    // Find the latest document for this consent type
    for (final doc in documents) {
      if (doc.consentTypeId == consentTypeId.value) {
        return ConsentDocument(
          documentId: doc.documentId,
          consentTypeId: ConsentTypeId.fromString(doc.consentTypeId),
          version: doc.version,
          title: doc.title,
          content: doc.content,
          summary: doc.summary,
          effectiveDate: doc.effectiveDate,
          createdAt: doc.createdAt,
          isActive: doc.isActive,
          requiresReConsent: doc.requiresReConsent,
        );
      }
    }
    return null;
  }

  @override
  Future<ConsentDocument?> getDocumentById(String documentId) async {
    // This would need a specific method in DriftDatabaseHelper
    // For now, get all active documents and filter
    final documents = await DriftDatabaseHelper.getActiveConsentDocuments();

    for (final doc in documents) {
      if (doc.documentId == documentId) {
        return ConsentDocument(
          documentId: doc.documentId,
          consentTypeId: ConsentTypeId.fromString(doc.consentTypeId),
          version: doc.version,
          title: doc.title,
          content: doc.content,
          summary: doc.summary,
          effectiveDate: doc.effectiveDate,
          createdAt: doc.createdAt,
          isActive: doc.isActive,
          requiresReConsent: doc.requiresReConsent,
        );
      }
    }
    return null;
  }

  @override
  Future<List<ConsentDocument>> getDocumentHistory(
    ConsentTypeId consentTypeId,
  ) async {
    // This would need a specific method in DriftDatabaseHelper
    // For now, return empty list
    debugPrint(
      'getDocumentHistory needs Drift implementation for ${consentTypeId.value}',
    );
    return [];
  }

  @override
  Future<void> saveDocument(ConsentDocument document) async {
    // Use DriftDatabaseHelper to insert consent document
    await DriftDatabaseHelper.insertConsentDocumentFromParams(
      documentId: document.documentId,
      consentTypeId: document.consentTypeId.value,
      version: document.version,
      title: document.title,
      content: document.content,
      summary: document.summary,
      effectiveDate: document.effectiveDate,
      isActive: document.isActive,
      requiresReConsent: document.requiresReConsent,
    );
  }

  @override
  Future<void> recordConsent(UserConsent consent) async {
    try {
      debugPrint('Recording consent for document: ${consent.documentId}');

      // Use DriftDatabaseHelper to insert user consent
      await DriftDatabaseHelper.insertUserConsentFromParams(
        consentId: consent.consentId,
        userId: consent.userId,
        documentId: consent.documentId,
        action: consent.action.value,
        timestamp: consent.timestamp,
        ipAddress: consent.ipAddress,
        deviceId: consent.deviceId,
        deviceInfo: consent.deviceInfo,
        locationLat: consent.locationLat,
        locationLon: consent.locationLon,
        method: consent.method.value,
        serverConsentId: consent.serverConsentId,
        syncStatus: consent.syncStatus.value,
      );

      // Create audit log separately
      try {
        final auditLog = await _createAuditLog(consent);
        // TODO: Add audit log insertion to DriftDatabaseHelper
        debugPrint('Created audit log for consent: ${auditLog.userId}');
      } catch (e) {
        debugPrint('Warning: Failed to create audit log: $e');
        // Continue even if audit log fails
      }

      debugPrint('Consent recorded successfully');
    } catch (e) {
      debugPrint('Error recording consent: $e');
      rethrow;
    }
  }

  @override
  Future<List<UserConsent>> getUserConsents(String userId) async {
    final consents = await DriftDatabaseHelper.getUserConsents(userId);

    return consents
        .map(
          (c) => UserConsent(
            consentId: c.consentId,
            userId: c.userId,
            documentId: c.documentId,
            action: ConsentAction.values.firstWhere((a) => a.value == c.action),
            timestamp: c.timestamp,
            ipAddress: c.ipAddress,
            deviceId: c.deviceId,
            deviceInfo: c.deviceInfo,
            locationLat: c.locationLat,
            locationLon: c.locationLon,
            method: ConsentMethod.values.firstWhere((m) => m.value == c.method),
            serverConsentId: c.serverConsentId,
            syncStatus: SyncStatus.values.firstWhere(
              (s) => s.value == c.syncStatus,
            ),
            syncAttempts: c.syncAttempts,
            lastSyncAttempt: c.lastSyncAttempt,
            syncError: c.syncError,
            createdAtLocal: c.createdAtLocal,
          ),
        )
        .toList();
  }

  @override
  Future<UserConsent?> getUserConsent(
    String userId,
    ConsentTypeId consentTypeId,
  ) async {
    final consents = await getUserConsents(userId);

    // Get the latest consent for this type by checking documents
    for (final consent in consents) {
      final document = await getDocumentById(consent.documentId);
      if (document?.consentTypeId == consentTypeId) {
        return consent;
      }
    }
    return null;
  }

  @override
  Future<List<UserConsent>> getPendingConsents() async {
    final consents = await DriftDatabaseHelper.getPendingSyncConsents();

    return consents
        .map(
          (c) => UserConsent(
            consentId: c.consentId,
            userId: c.userId,
            documentId: c.documentId,
            action: ConsentAction.values.firstWhere((a) => a.value == c.action),
            timestamp: c.timestamp,
            ipAddress: c.ipAddress,
            deviceId: c.deviceId,
            deviceInfo: c.deviceInfo,
            locationLat: c.locationLat,
            locationLon: c.locationLon,
            method: ConsentMethod.values.firstWhere((m) => m.value == c.method),
            serverConsentId: c.serverConsentId,
            syncStatus: SyncStatus.values.firstWhere(
              (s) => s.value == c.syncStatus,
            ),
            syncAttempts: c.syncAttempts,
            lastSyncAttempt: c.lastSyncAttempt,
            syncError: c.syncError,
            createdAtLocal: c.createdAtLocal,
          ),
        )
        .toList();
  }

  @override
  Future<void> updateSyncStatus(
    String consentId,
    SyncStatus status, {
    String? serverConsentId,
    String? error,
  }) async {
    // TODO: Add updateSyncStatus method to DriftDatabaseHelper
    debugPrint('updateSyncStatus needs Drift implementation for $consentId');
  }

  @override
  Future<void> incrementSyncAttempts(String consentId) async {
    // TODO: Add incrementSyncAttempts method to DriftDatabaseHelper
    debugPrint(
      'incrementSyncAttempts needs Drift implementation for $consentId',
    );
  }

  @override
  Future<void> createAuditLog(ConsentAuditLog log) async {
    // TODO: Add audit log support to DriftDatabaseHelper
    debugPrint('createAuditLog needs Drift implementation');
  }

  @override
  Future<List<ConsentAuditLog>> getPendingAuditLogs() async {
    // TODO: Add audit log support to DriftDatabaseHelper
    debugPrint('getPendingAuditLogs needs Drift implementation');
    return [];
  }

  @override
  Future<void> updateAuditLogSyncStatus(
    int logId,
    SyncStatus status, {
    String? serverLogId,
  }) async {
    // TODO: Add audit log support to DriftDatabaseHelper
    debugPrint('updateAuditLogSyncStatus needs Drift implementation');
  }

  @override
  Future<bool> documentExists(String documentId) async {
    final document = await getDocumentById(documentId);
    return document != null;
  }

  @override
  Future<bool> hasAllMandatoryConsents(String userId) async {
    final mandatoryTypes = await getMandatoryConsents();

    for (final type in mandatoryTypes) {
      final consent = await getUserConsent(userId, type.id);
      if (consent == null || consent.action != ConsentAction.accepted) {
        return false;
      }
    }

    return true;
  }

  @override
  Future<void> addToSyncQueue(UserConsent consent) async {
    // TODO: Add sync queue support to DriftDatabaseHelper
    debugPrint('addToSyncQueue needs Drift implementation');
  }

  @override
  Future<List<UserConsent>> getSyncQueue() async {
    // Use getPendingConsents as equivalent
    return await getPendingConsents();
  }

  @override
  Future<void> clearSyncQueue() async {
    // TODO: Add sync queue support to DriftDatabaseHelper
    debugPrint('clearSyncQueue needs Drift implementation');
  }

  @override
  Future<void> logConflict(
    String consentId,
    Map<String, dynamic> conflictData,
  ) async {
    debugPrint('Consent conflict for $consentId: $conflictData');
    // In a real implementation, this would store conflicts in a table
  }

  @override
  Future<List<UserConsent>> getAllUserConsents(String userId) async {
    return getUserConsents(userId);
  }

  @override
  Future<void> logDataExport(String userId, DateTime timestamp) async {
    debugPrint('Data export for user $userId at $timestamp');
    // In a real implementation, this would log to an audit table
  }

  @override
  Future<List<UserConsent>> getConsentsOlderThan(DateTime date) async {
    // TODO: Add date filtering to DriftDatabaseHelper
    debugPrint('getConsentsOlderThan needs Drift implementation');
    return [];
  }

  @override
  Future<void> archiveConsent(String consentId) async {
    // In a real implementation, this would move to archive table
    debugPrint('Archiving consent: $consentId');
  }

  @override
  Future<void> deleteConsent(String consentId) async {
    // TODO: Add deleteConsent method to DriftDatabaseHelper
    debugPrint('deleteConsent needs Drift implementation for $consentId');
  }

  @override
  Future<void> overwriteConsent(String consentId, String randomData) async {
    // TODO: Add overwriteConsent method to DriftDatabaseHelper
    debugPrint('overwriteConsent needs Drift implementation for $consentId');
  }

  @override
  Future<bool> verifyDeletion(String consentId) async {
    // TODO: Add verifyDeletion method to DriftDatabaseHelper
    debugPrint('verifyDeletion needs Drift implementation for $consentId');
    return false;
  }

  // Helper method to create audit log with hash
  Future<ConsentAuditLog> _createAuditLog(UserConsent consent) async {
    final document = await getDocumentById(consent.documentId);
    final consentTypeId = document?.consentTypeId.value ?? 'unknown';

    // Create hash of critical fields
    final dataToHash =
        '${consent.userId}|$consentTypeId|'
        '${consent.documentId}|${consent.action.value}|'
        '${consent.timestamp.toIso8601String()}';

    final hash = sha256.convert(utf8.encode(dataToHash)).toString();

    return ConsentAuditLog(
      userId: consent.userId,
      consentTypeId: consentTypeId,
      documentId: consent.documentId,
      action: consent.action.value,
      timestamp: consent.timestamp,
      hash: hash,
      metadata: jsonEncode({
        'method': consent.method.value,
        'device_id': consent.deviceId,
        'ip_address': consent.ipAddress,
      }),
    );
  }
}
