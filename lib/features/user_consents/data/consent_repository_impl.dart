import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../database/encrypted_db_helper.dart';
import '../domain/consent_audit_log.dart';
import '../domain/consent_document.dart';
import '../domain/consent_repository.dart';
import '../domain/consent_type.dart';
import '../domain/user_consent.dart';

class ConsentRepositoryImpl implements ConsentRepository {
  final EncryptedDatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  ConsentRepositoryImpl({EncryptedDatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? EncryptedDatabaseHelper();

  Future<Database> get _database async => await _dbHelper.database;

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
  Future<ConsentDocument?> getCurrentDocument(ConsentTypeId consentTypeId) async {
    final db = await _database;
    final results = await db.query(
      'consent_documents',
      where: 'consent_type_id = ? AND is_active = ?',
      whereArgs: [consentTypeId.value, 1],
      orderBy: 'effective_date DESC',
      limit: 1,
    );

    if (results.isEmpty) return null;
    return ConsentDocument.fromMap(results.first);
  }

  @override
  Future<ConsentDocument?> getDocumentById(String documentId) async {
    final db = await _database;
    final results = await db.query(
      'consent_documents',
      where: 'document_id = ?',
      whereArgs: [documentId],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return ConsentDocument.fromMap(results.first);
  }

  @override
  Future<List<ConsentDocument>> getDocumentHistory(ConsentTypeId consentTypeId) async {
    final db = await _database;
    final results = await db.query(
      'consent_documents',
      where: 'consent_type_id = ?',
      whereArgs: [consentTypeId.value],
      orderBy: 'effective_date DESC',
    );

    return results.map((map) => ConsentDocument.fromMap(map)).toList();
  }

  @override
  Future<void> saveDocument(ConsentDocument document) async {
    final db = await _database;
    await db.insert(
      'consent_documents',
      document.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> recordConsent(UserConsent consent) async {
    try {
      final db = await _database;
      
      debugPrint('Recording consent for document: ${consent.documentId}');
      
      // Insert consent record directly (no transaction to avoid locks)
      await db.insert(
        'user_consents',
        consent.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Failed to record consent - database timeout');
        },
      );

      // Create audit log separately
      try {
        final auditLog = await _createAuditLog(consent);
        await db.insert(
          'consent_audit_log',
          auditLog.toMap(),
        );
      } catch (e) {
        debugPrint('Warning: Failed to create audit log: $e');
        // Continue even if audit log fails
      }

      // Add to sync queue if offline (optional operation)
      try {
        if (consent.syncStatus == SyncStatus.pending) {
          await db.insert(
            'consent_sync_queue',
            {'consent_id': consent.consentId},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      } catch (e) {
        debugPrint('Warning: Failed to add to sync queue: $e');
        // Continue even if sync queue fails
      }
      
      debugPrint('Consent recorded successfully');
    } catch (e) {
      debugPrint('Error recording consent: $e');
      rethrow;
    }
  }

  @override
  Future<List<UserConsent>> getUserConsents(String userId) async {
    final db = await _database;
    final results = await db.query(
      'user_consents',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );

    return results.map((map) => UserConsent.fromMap(map)).toList();
  }

  @override
  Future<UserConsent?> getUserConsent(String userId, ConsentTypeId consentTypeId) async {
    final db = await _database;
    
    // Get the latest consent for this type
    final results = await db.rawQuery('''
      SELECT uc.* FROM user_consents uc
      JOIN consent_documents cd ON uc.document_id = cd.document_id
      WHERE uc.user_id = ? AND cd.consent_type_id = ?
      ORDER BY uc.timestamp DESC
      LIMIT 1
    ''', [userId, consentTypeId.value]);

    if (results.isEmpty) return null;
    return UserConsent.fromMap(results.first);
  }

  @override
  Future<List<UserConsent>> getPendingConsents() async {
    final db = await _database;
    final results = await db.query(
      'user_consents',
      where: 'sync_status = ? AND sync_attempts < ?',
      whereArgs: [SyncStatus.pending.value, 5], // Max 5 attempts
      orderBy: 'created_at_local ASC',
    );

    return results.map((map) => UserConsent.fromMap(map)).toList();
  }

  @override
  Future<void> updateSyncStatus(
    String consentId,
    SyncStatus status, {
    String? serverConsentId,
    String? error,
  }) async {
    final db = await _database;
    final updates = <String, dynamic>{
      'sync_status': status.value,
      'last_sync_attempt': DateTime.now().toIso8601String(),
    };

    if (serverConsentId != null) {
      updates['server_consent_id'] = serverConsentId;
    }
    if (error != null) {
      updates['sync_error'] = error;
    }

    await db.update(
      'user_consents',
      updates,
      where: 'consent_id = ?',
      whereArgs: [consentId],
    );
  }

  @override
  Future<void> incrementSyncAttempts(String consentId) async {
    final db = await _database;
    await db.rawUpdate('''
      UPDATE user_consents 
      SET sync_attempts = sync_attempts + 1,
          last_sync_attempt = ?
      WHERE consent_id = ?
    ''', [DateTime.now().toIso8601String(), consentId]);
  }

  @override
  Future<void> createAuditLog(ConsentAuditLog log) async {
    final db = await _database;
    await db.insert('consent_audit_log', log.toMap());
  }

  @override
  Future<List<ConsentAuditLog>> getPendingAuditLogs() async {
    final db = await _database;
    final results = await db.query(
      'consent_audit_log',
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.pending.value],
      orderBy: 'timestamp ASC',
    );

    return results.map((map) => ConsentAuditLog.fromMap(map)).toList();
  }

  @override
  Future<void> updateAuditLogSyncStatus(
    int logId,
    SyncStatus status, {
    String? serverLogId,
  }) async {
    final db = await _database;
    final updates = <String, dynamic>{
      'sync_status': status.value,
    };

    if (serverLogId != null) {
      updates['server_log_id'] = serverLogId;
    }

    await db.update(
      'consent_audit_log',
      updates,
      where: 'log_id = ?',
      whereArgs: [logId],
    );
  }

  @override
  Future<bool> documentExists(String documentId) async {
    final db = await _database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM consent_documents WHERE document_id = ?',
      [documentId],
    ));
    return (count ?? 0) > 0;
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
    final db = await _database;
    await db.insert(
      'consent_sync_queue',
      {'consent_id': consent.consentId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<List<UserConsent>> getSyncQueue() async {
    final db = await _database;
    final results = await db.rawQuery('''
      SELECT uc.* FROM user_consents uc
      JOIN consent_sync_queue sq ON uc.consent_id = sq.consent_id
      ORDER BY uc.created_at_local ASC
    ''');

    return results.map((map) => UserConsent.fromMap(map)).toList();
  }

  @override
  Future<void> clearSyncQueue() async {
    final db = await _database;
    await db.delete('consent_sync_queue');
  }

  @override
  Future<void> logConflict(String consentId, Map<String, dynamic> conflictData) async {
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
    final db = await _database;
    final results = await db.query(
      'user_consents',
      where: 'timestamp < ?',
      whereArgs: [date.toIso8601String()],
    );

    return results.map((map) => UserConsent.fromMap(map)).toList();
  }

  @override
  Future<void> archiveConsent(String consentId) async {
    // In a real implementation, this would move to archive table
    debugPrint('Archiving consent: $consentId');
  }

  @override
  Future<void> deleteConsent(String consentId) async {
    final db = await _database;
    await db.delete(
      'user_consents',
      where: 'consent_id = ?',
      whereArgs: [consentId],
    );
  }

  @override
  Future<void> overwriteConsent(String consentId, String randomData) async {
    final db = await _database;
    await db.update(
      'user_consents',
      {'document_id': randomData}, // Overwrite with random data
      where: 'consent_id = ?',
      whereArgs: [consentId],
    );
  }

  @override
  Future<bool> verifyDeletion(String consentId) async {
    final db = await _database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM user_consents WHERE consent_id = ?',
      [consentId],
    ));
    return (count ?? 0) == 0;
  }

  // Helper method to create audit log with hash
  Future<ConsentAuditLog> _createAuditLog(UserConsent consent) async {
    final document = await getDocumentById(consent.documentId);
    final consentTypeId = document?.consentTypeId.value ?? 'unknown';
    
    // Create hash of critical fields
    final dataToHash = '${consent.userId}|$consentTypeId|'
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