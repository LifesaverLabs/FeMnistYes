import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import 'package:random_string/random_string.dart';
import '../database/migration_manager.dart';
import '../database/migrations_initializer.dart';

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
class EncryptedDatabaseHelper {
  static const _dbName = 'safer_yes_encrypted_app.db';
  static const _dbVersion = 6;
  static Database? _database;

  final DatabasePasswordProvider _passwordProvider;

  EncryptedDatabaseHelper({DatabasePasswordProvider? passwordProvider})
    : _passwordProvider = passwordProvider ?? DatabasePasswordProvider();

  Future<Database> get database async {
    if (_database != null) return _database!;
    return await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    // Initialize migrations before opening the database
    initializeMigrations();
    
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    final password = await _passwordProvider.getPassword();
    
    // Create migration manager
    final migrationManager = MigrationManager.fromRegistry();
    
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) => migrationManager.onCreate(db, version),
      onUpgrade: (db, oldVersion, newVersion) => migrationManager.onUpgrade(db, oldVersion, newVersion),
      onDowngrade: (db, oldVersion, newVersion) => migrationManager.onDowngrade(db, oldVersion, newVersion),
      password: password,
    );
    
    return _database!;
  }
  
  /// Ensure database is initialized - useful for app startup
  Future<void> ensureInitialized() async {
    await database;
  }

  // CRUD for speaker embeddings
  Future<void> insertSpeakerEmbedding(
    String speakerName,
    List<int> embeddingBytes,
  ) async {
    final db = await database;
    await db.insert('speaker_embeddings', {
      'speaker_name': speakerName,
      'embedding': embeddingBytes,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllSpeakerEmbeddings() async {
    final db = await database;
    return await db.query('speaker_embeddings');
  }

  Future<void> deleteAllSpeakerEmbeddings() async {
    final db = await database;
    await db.delete('speaker_embeddings');
  }

  Future<void> deleteSpeakerEmbedding(String speakerName) async {
    final db = await database;
    await db.delete(
      'speaker_embeddings',
      where: 'speaker_name = ?',
      whereArgs: [speakerName],
    );
  }

  // User CRUD operations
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
    final db = await database;
    
    // Generate a UUID for user_id
    final userId = DateTime.now().millisecondsSinceEpoch.toString() + 
                   (email.hashCode.abs().toString());
    
    // Calculate age from date of birth
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    
    await db.insert('users', {
      'user_id': userId,
      'user_state': 'ACTIVE',
      'first_name': firstName,
      'last_name': lastName,
      'display_name': displayName,
      'age': age,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
      'gender': gender?.toUpperCase() ?? 'PREFER_NOT_TO_SAY',
      'email': email.toLowerCase(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.toLowerCase()],
        limit: 1,
      );
      return results.isEmpty ? null : results.first;
    } catch (e) {
      debugPrint('Error querying user by email: $e');
      // If table doesn't exist, return null (no user found)
      if (e.toString().contains('no such table')) {
        return null;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  // Example CRUD operation
  Future<int> insertExample(String name) async {
    final db = await database;
    return await db.insert('example_table', {'name': name});
  }

  Future<List<Map<String, dynamic>>> getExamples() async {
    final db = await database;
    return await db.query('example_table');
  }

  // Geo-location CRUD operations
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
    final db = await database;
    
    final Map<String, dynamic> locationData = {
      'latitude': latitude,
      'longitude': longitude,
      'associated_user_id': associatedUserId,
      'is_bedroom': isBedroom ? 1 : 0,
    };

    // Add optional fields only if they're not null
    if (accuracyMeters != null) locationData['accuracy_meters'] = accuracyMeters;
    if (name != null) locationData['name'] = name;
    if (streetNumber != null) locationData['street_number'] = streetNumber;
    if (streetName != null) locationData['street_name'] = streetName;
    if (city != null) locationData['city'] = city;
    if (state != null) locationData['state'] = state;
    if (postalCode != null) locationData['postal_code'] = postalCode;
    if (country != null) locationData['country'] = country;
    if (formattedAddress != null) locationData['formatted_address'] = formattedAddress;
    if (placeId != null) locationData['place_id'] = placeId;
    if (floorLevel != null) locationData['floor_level'] = floorLevel;
    if (roomDetails != null) locationData['room_details'] = roomDetails;
    if (accessCode != null) locationData['access_code'] = accessCode;
    if (locationNotes != null) locationData['location_notes'] = locationNotes;

    return await db.insert('geo_locations', locationData);
  }

  Future<List<Map<String, dynamic>>> getLocationsByUserId(String userId) async {
    final db = await database;
    return await db.query(
      'geo_locations',
      where: 'associated_user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  Future<Map<String, dynamic>?> getLocationById(int locationId) async {
    final db = await database;
    final results = await db.query(
      'geo_locations',
      where: 'location_id = ?',
      whereArgs: [locationId],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  Future<void> deleteLocation(int locationId) async {
    final db = await database;
    await db.delete(
      'geo_locations',
      where: 'location_id = ?',
      whereArgs: [locationId],
    );
  }

  Future<void> updateLocationName(int locationId, String newName) async {
    final db = await database;
    await db.update(
      'geo_locations',
      {'name': newName},
      where: 'location_id = ?',
      whereArgs: [locationId],
    );
  }

  Future<String?> getCurrentUserId() async {
    final db = await database;
    final users = await db.query('users', limit: 1);
    return users.isNotEmpty ? users.first['user_id'] as String : null;
  }
}
