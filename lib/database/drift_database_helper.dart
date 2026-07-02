// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:drift/drift.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
// Project imports:
import 'package:safeword/database/drift_database.dart';

/// New Drift-based database helper that replaces EncryptedDatabaseHelper
class DriftDatabaseHelper {
  // Private constructor to prevent instantiation
  DriftDatabaseHelper._();

  static SafewordDatabase? _database;

  /// Get the database instance
  static Future<SafewordDatabase> get database async {
    _database ??= await SafewordDatabase.instance;
    return _database!;
  }

  /// Initialize the database - useful for app startup
  static Future<void> ensureInitialized() async {
    await database;
  }

  /// Test seam: inject an in-memory database (APP-310).
  @visibleForTesting
  // A named test seam reads clearer at call sites than an
  // assignment-looking setter.
  // ignore: use_setters_to_change_properties
  static void setTestDatabase(final SafewordDatabase db) => _database = db;

  /// Re-keys consent rows recorded under a provisional onboarding subject
  /// id to the real user id created at profile time (APP-310 FR-2).
  static Future<void> reassignUserConsents({
    required final String fromUserId,
    required final String toUserId,
  }) async {
    final db = await database;
    await db.customUpdate(
      'UPDATE user_consents SET user_id = ? WHERE user_id = ?',
      variables: [
        Variable.withString(toUserId),
        Variable.withString(fromUserId),
      ],
      updates: {db.userConsents},
    );
  }

  /// Close the database
  static Future<void> close() async {
    if (_database != null) {
      await _database!.closeDatabase();
      _database = null;
    }
  }

  // Speaker embedding operations
  static Future<void> insertSpeakerEmbedding(
    final String speakerName,
    final List<int> embeddingBytes,
  ) async {
    final db = await database;
    await db.insertSpeakerEmbedding(speakerName, embeddingBytes);
  }

  static Future<List<SpeakerEmbedding>> getAllSpeakerEmbeddings() async {
    final db = await database;
    return db.getAllSpeakerEmbeddings();
  }

  static Future<void> deleteAllSpeakerEmbeddings() async {
    final db = await database;
    await db.deleteAllSpeakerEmbeddings();
  }

  static Future<void> deleteSpeakerEmbedding(final String speakerName) async {
    final db = await database;
    await db.deleteSpeakerEmbedding(speakerName);
  }

  // User operations
  static Future<void> createUser({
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
    final db = await database;
    await db.createUser(
      email: email,
      displayName: displayName,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      pronouns: pronouns,
      emergencyContact: emergencyContact,
      orientation: orientation,
      experienceDivision: experienceDivision,
    );
  }

  static Future<User?> getUserByEmail(final String email) async {
    final db = await database;
    return db.getUserByEmail(email);
  }

  static Future<User?> getUserById(final String userId) async {
    final db = await database;
    return db.getUserById(userId);
  }

  static Future<String?> getCurrentUserId() async {
    final db = await database;
    return db.getCurrentUserId();
  }

  // Location operations
  static Future<int> saveLocation({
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
  }) async {
    final db = await database;
    return db.saveLocation(
      latitude: latitude,
      longitude: longitude,
      associatedUserId: associatedUserId,
      accuracyMeters: accuracyMeters,
      isBedroom: isBedroom,
      name: name,
      streetNumber: streetNumber,
      streetName: streetName,
      city: city,
      state: state,
      postalCode: postalCode,
      country: country,
      formattedAddress: formattedAddress,
      placeId: placeId,
      floorLevel: floorLevel,
      roomDetails: roomDetails,
      accessCode: accessCode,
      locationNotes: locationNotes,
    );
  }

  static Future<List<GeoLocation>> getLocationsByUserId(
    final String userId,
  ) async {
    final db = await database;
    return db.getLocationsByUserId(userId);
  }

  static Future<GeoLocation?> getLocationById(final int locationId) async {
    final db = await database;
    return db.getLocationById(locationId);
  }

  static Future<void> deleteLocation(final int locationId) async {
    final db = await database;
    await db.deleteLocation(locationId);
  }

  static Future<void> updateLocationName(
    final int locationId,
    final String newName,
  ) async {
    final db = await database;
    await db.updateLocationName(locationId, newName);
  }

  // Consent management operations
  static Future<void> insertConsentType(final ConsentType consentType) async {
    final db = await database;
    await db.insertConsentType(consentType);
  }

  static Future<void> insertConsentDocument(
    final ConsentDocument document,
  ) async {
    final db = await database;
    await db.insertConsentDocument(document);
  }

  static Future<void> insertUserConsent(final UserConsent consent) async {
    final db = await database;
    await db.insertUserConsent(consent);
  }

  static Future<List<ConsentType>> getAllConsentTypes() async {
    final db = await database;
    return db.getAllConsentTypes();
  }

  static Future<List<ConsentDocument>> getActiveConsentDocuments() async {
    final db = await database;
    return db.getActiveConsentDocuments();
  }

  static Future<List<UserConsent>> getUserConsents(final String userId) async {
    final db = await database;
    return db.getUserConsents(userId);
  }

  static Future<List<UserConsent>> getPendingSyncConsents() async {
    final db = await database;
    return db.getPendingSyncConsents();
  }

  // Additional consent management methods
  static Future<void> insertConsentDocumentFromParams({
    required final String documentId,
    required final String consentTypeId,
    required final String version,
    required final String title,
    required final String content,
    required final DateTime effectiveDate,
    final String? summary,
    final bool isActive = true,
    final bool requiresReConsent = false,
  }) async {
    final db = await database;
    await db
        .into(db.consentDocuments)
        .insert(
          ConsentDocumentsCompanion.insert(
            documentId: documentId,
            consentTypeId: consentTypeId,
            version: version,
            title: title,
            content: content,
            summary: Value(summary),
            effectiveDate: effectiveDate,
            isActive: Value(isActive),
            requiresReConsent: Value(requiresReConsent),
          ),
        );
  }

  static Future<void> insertUserConsentFromParams({
    required final String consentId,
    required final String userId,
    required final String documentId,
    required final String action,
    required final DateTime timestamp,
    required final String method,
    final String? ipAddress,
    final String? deviceId,
    final String? deviceInfo,
    final double? locationLat,
    final double? locationLon,
    final String? serverConsentId,
    final String syncStatus = 'PENDING',
  }) async {
    final db = await database;
    await db
        .into(db.userConsents)
        .insert(
          UserConsentsCompanion.insert(
            consentId: consentId,
            userId: userId,
            documentId: documentId,
            action: action,
            timestamp: timestamp,
            ipAddress: Value(ipAddress),
            deviceId: Value(deviceId),
            deviceInfo: Value(deviceInfo),
            locationLat: Value(locationLat),
            locationLon: Value(locationLon),
            method: method,
            serverConsentId: Value(serverConsentId),
            syncStatus: Value(syncStatus),
          ),
        );
  }

  // Raw SQL access for debugging purposes
  static Future<List<Map<String, dynamic>>> executeRawQuery(
    final String query,
  ) async {
    final db = await database;
    return db
        .customSelect(query)
        .get()
        .then((final rows) => rows.map((final row) => row.data).toList());
  }

  static Future<int> executeRawUpdate(final String query) async {
    final db = await database;
    return db.customUpdate(query);
  }

  // Legacy compatibility methods for gradual migration

  /// Insert example - for compatibility with old tests
  static Future<int> insertExample(final String name) async {
    // This would map to a new table structure or be removed
    debugPrint(
      'insertExample called with: $name - implement in new schema if needed',
    );
    return 0; // placeholder
  }

  /// Get examples - for compatibility with old tests
  static Future<List<Map<String, dynamic>>> getExamples() async {
    // This would map to a new table structure or be removed
    debugPrint('getExamples called - implement in new schema if needed');
    return []; // placeholder
  }
}
