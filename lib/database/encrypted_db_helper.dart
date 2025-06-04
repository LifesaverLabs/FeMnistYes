import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:random_string/random_string.dart';
import 'drift_database_helper.dart';

/// Handles secure storage and retrieval of the database password
class DatabasePasswordProvider {
  static const _storageKey = 'safer_yes_encrypted_db_password';
  final FlutterSecureStorage _storage;

  DatabasePasswordProvider({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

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
}

/// Helper for opening and accessing the encrypted database
/// This is now a wrapper around the new Drift database for backward compatibility
class EncryptedDatabaseHelper {
  EncryptedDatabaseHelper({DatabasePasswordProvider? passwordProvider});

  /// Ensure database is initialized - useful for app startup
  Future<void> ensureInitialized() async {
    await DriftDatabaseHelper.ensureInitialized();
  }

  // CRUD for speaker embeddings - delegates to Drift database
  Future<void> insertSpeakerEmbedding(
    String speakerName,
    List<int> embeddingBytes,
  ) async {
    await DriftDatabaseHelper.insertSpeakerEmbedding(speakerName, embeddingBytes);
  }

  Future<List<Map<String, dynamic>>> getAllSpeakerEmbeddings() async {
    final embeddings = await DriftDatabaseHelper.getAllSpeakerEmbeddings();
    // Convert Drift objects to Map format for backward compatibility
    return embeddings.map((e) => {
      'id': e.id,
      'speaker_name': e.speakerName,
      'embedding': e.embedding,
      'created_at': e.createdAt.toIso8601String(),
    }).toList();
  }

  Future<void> deleteAllSpeakerEmbeddings() async {
    await DriftDatabaseHelper.deleteAllSpeakerEmbeddings();
  }

  Future<void> deleteSpeakerEmbedding(String speakerName) async {
    await DriftDatabaseHelper.deleteSpeakerEmbedding(speakerName);
  }

  // User CRUD operations - delegates to Drift database
  Future<void> createUser({
    required String email,
    required String displayName,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
    String? gender,
    String? pronouns,
    String? emergencyContact,
  }) async {
    await DriftDatabaseHelper.createUser(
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

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final user = await DriftDatabaseHelper.getUserByEmail(email);
      if (user == null) return null;
      
      // Convert Drift object to Map format for backward compatibility
      return {
        'user_id': user.userId,
        'user_state': user.userState,
        'first_name': user.firstName,
        'last_name': user.lastName,
        'display_name': user.displayName,
        'age': user.age,
        'date_of_birth': user.dateOfBirth.toIso8601String().split('T')[0],
        'gender': user.gender,
        'id_verified': user.idVerified,
        'identification': user.identification,
        'email': user.email,
        'phone': user.phone,
        'secret_pin': user.secretPin,
        'decoy_pin': user.decoyPin,
        'secret_cancel_phrase': user.secretCancelPhrase,
        'alias': user.alias,
        'city': user.city,
        'state': user.state,
        'zip': user.zip,
        'created_at': user.createdAt.toIso8601String(),
        'updated_at': user.updatedAt.toIso8601String(),
      };
    } catch (e) {
      debugPrint('Error querying user by email: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final user = await DriftDatabaseHelper.getUserById(userId);
    if (user == null) return null;
    
    // Convert Drift object to Map format for backward compatibility
    return {
      'user_id': user.userId,
      'user_state': user.userState,
      'first_name': user.firstName,
      'last_name': user.lastName,
      'display_name': user.displayName,
      'age': user.age,
      'date_of_birth': user.dateOfBirth.toIso8601String().split('T')[0],
      'gender': user.gender,
      'id_verified': user.idVerified,
      'identification': user.identification,
      'email': user.email,
      'phone': user.phone,
      'secret_pin': user.secretPin,
      'decoy_pin': user.decoyPin,
      'secret_cancel_phrase': user.secretCancelPhrase,
      'alias': user.alias,
      'city': user.city,
      'state': user.state,
      'zip': user.zip,
      'created_at': user.createdAt.toIso8601String(),
      'updated_at': user.updatedAt.toIso8601String(),
    };
  }

  // Example CRUD operation - delegates to Drift database
  Future<int> insertExample(String name) async {
    return await DriftDatabaseHelper.insertExample(name);
  }

  Future<List<Map<String, dynamic>>> getExamples() async {
    return await DriftDatabaseHelper.getExamples();
  }

  // Geo-location CRUD operations - delegates to Drift database
  Future<int> saveLocation({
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
    return await DriftDatabaseHelper.saveLocation(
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

  Future<List<Map<String, dynamic>>> getLocationsByUserId(String userId) async {
    final locations = await DriftDatabaseHelper.getLocationsByUserId(userId);
    // Convert Drift objects to Map format for backward compatibility
    return locations.map((loc) => {
      'location_id': loc.locationId,
      'latitude': loc.latitude,
      'longitude': loc.longitude,
      'accuracy_meters': loc.accuracyMeters,
      'associated_user_id': loc.associatedUserId,
      'is_bedroom': loc.isBedroom ? 1 : 0,
      'name': loc.name,
      'street_number': loc.streetNumber,
      'street_name': loc.streetName,
      'city': loc.city,
      'state': loc.state,
      'postal_code': loc.postalCode,
      'country': loc.country,
      'formatted_address': loc.formattedAddress,
      'place_id': loc.placeId,
      'floor_level': loc.floorLevel,
      'room_details': loc.roomDetails,
      'access_code': loc.accessCode,
      'location_notes': loc.locationNotes,
      'created_at': loc.createdAt.toIso8601String(),
    }).toList();
  }

  Future<Map<String, dynamic>?> getLocationById(int locationId) async {
    final loc = await DriftDatabaseHelper.getLocationById(locationId);
    if (loc == null) return null;
    
    // Convert Drift object to Map format for backward compatibility
    return {
      'location_id': loc.locationId,
      'latitude': loc.latitude,
      'longitude': loc.longitude,
      'accuracy_meters': loc.accuracyMeters,
      'associated_user_id': loc.associatedUserId,
      'is_bedroom': loc.isBedroom ? 1 : 0,
      'name': loc.name,
      'street_number': loc.streetNumber,
      'street_name': loc.streetName,
      'city': loc.city,
      'state': loc.state,
      'postal_code': loc.postalCode,
      'country': loc.country,
      'formatted_address': loc.formattedAddress,
      'place_id': loc.placeId,
      'floor_level': loc.floorLevel,
      'room_details': loc.roomDetails,
      'access_code': loc.accessCode,
      'location_notes': loc.locationNotes,
      'created_at': loc.createdAt.toIso8601String(),
    };
  }

  Future<void> deleteLocation(int locationId) async {
    await DriftDatabaseHelper.deleteLocation(locationId);
  }

  Future<void> updateLocationName(int locationId, String newName) async {
    await DriftDatabaseHelper.updateLocationName(locationId, newName);
  }

  Future<String?> getCurrentUserId() async {
    return await DriftDatabaseHelper.getCurrentUserId();
  }
}
