// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'drift_database.dart';

/// New Drift-based database helper that replaces EncryptedDatabaseHelper
class DriftDatabaseHelper {
  static SteadyYesDatabase? _database;

  /// Get the database instance
  static Future<SteadyYesDatabase> get database async {
    _database ??= await SteadyYesDatabase.instance;
    return _database!;
  }

  /// Initialize the database - useful for app startup
  static Future<void> ensureInitialized() async {
    await database;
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
    String speakerName,
    List<int> embeddingBytes,
  ) async {
    final db = await database;
    await db.insertSpeakerEmbedding(speakerName, embeddingBytes);
  }

  static Future<List<SpeakerEmbedding>> getAllSpeakerEmbeddings() async {
    final db = await database;
    return await db.getAllSpeakerEmbeddings();
  }

  static Future<void> deleteAllSpeakerEmbeddings() async {
    final db = await database;
    await db.deleteAllSpeakerEmbeddings();
  }

  static Future<void> deleteSpeakerEmbedding(String speakerName) async {
    final db = await database;
    await db.deleteSpeakerEmbedding(speakerName);
  }

  // User operations
  static Future<void> createUser({
    required String email,
    required String displayName,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
    String? gender,
    String? pronouns,
    String? emergencyContact,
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
    );
  }

  static Future<User?> getUserByEmail(String email) async {
    final db = await database;
    return await db.getUserByEmail(email);
  }

  static Future<User?> getUserById(String userId) async {
    final db = await database;
    return await db.getUserById(userId);
  }

  static Future<String?> getCurrentUserId() async {
    final db = await database;
    return await db.getCurrentUserId();
  }

  // Location operations
  static Future<int> saveLocation({
    required double latitude,
    required double longitude,
    required String associatedUserId,
    double? accuracyMeters,
    bool isBedroom = false,
    String? name,
    String? streetNumber,
    String? streetName,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    String? formattedAddress,
    String? placeId,
    String? floorLevel,
    String? roomDetails,
    String? accessCode,
    String? locationNotes,
  }) async {
    final db = await database;
    return await db.saveLocation(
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

  static Future<List<GeoLocation>> getLocationsByUserId(String userId) async {
    final db = await database;
    return await db.getLocationsByUserId(userId);
  }

  static Future<GeoLocation?> getLocationById(int locationId) async {
    final db = await database;
    return await db.getLocationById(locationId);
  }

  static Future<void> deleteLocation(int locationId) async {
    final db = await database;
    await db.deleteLocation(locationId);
  }

  static Future<void> updateLocationName(int locationId, String newName) async {
    final db = await database;
    await db.updateLocationName(locationId, newName);
  }

  // Consent management operations
  static Future<void> insertConsentType(ConsentType consentType) async {
    final db = await database;
    await db.insertConsentType(consentType);
  }

  static Future<void> insertConsentDocument(ConsentDocument document) async {
    final db = await database;
    await db.insertConsentDocument(document);
  }

  static Future<void> insertUserConsent(UserConsent consent) async {
    final db = await database;
    await db.insertUserConsent(consent);
  }

  static Future<List<ConsentType>> getAllConsentTypes() async {
    final db = await database;
    return await db.getAllConsentTypes();
  }

  static Future<List<ConsentDocument>> getActiveConsentDocuments() async {
    final db = await database;
    return await db.getActiveConsentDocuments();
  }

  static Future<List<UserConsent>> getUserConsents(String userId) async {
    final db = await database;
    return await db.getUserConsents(userId);
  }

  static Future<List<UserConsent>> getPendingSyncConsents() async {
    final db = await database;
    return await db.getPendingSyncConsents();
  }

  // Additional consent management methods
  static Future<void> insertConsentDocumentFromParams({
    required String documentId,
    required String consentTypeId,
    required String version,
    required String title,
    required String content,
    String? summary,
    required DateTime effectiveDate,
    bool isActive = true,
    bool requiresReConsent = false,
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
    required String consentId,
    required String userId,
    required String documentId,
    required String action,
    required DateTime timestamp,
    String? ipAddress,
    String? deviceId,
    String? deviceInfo,
    double? locationLat,
    double? locationLon,
    required String method,
    String? serverConsentId,
    String syncStatus = 'PENDING',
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
    String query,
  ) async {
    final db = await database;
    return await db
        .customSelect(query)
        .get()
        .then((rows) => rows.map((row) => row.data).toList());
  }

  static Future<int> executeRawUpdate(String query) async {
    final db = await database;
    return await db.customUpdate(query);
  }

  // Legacy compatibility methods for gradual migration

  /// Insert example - for compatibility with old tests
  static Future<int> insertExample(String name) async {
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
