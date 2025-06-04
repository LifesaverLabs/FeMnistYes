import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:random_string/random_string.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'drift_migrations.dart';
import 'simple_sqlcipher_executor.dart';

part 'drift_database.g.dart';

// User table
@DataClassName('User')
class Users extends Table {
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get userState => text().check(const CustomExpression("user_state IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING_VERIFICATION', 'DELETED')"))();
  TextColumn get firstName => text().withLength(min: 1, max: 50)();
  TextColumn get lastName => text().withLength(min: 1, max: 50)();
  TextColumn get displayName => text().withLength(min: 1, max: 50)();
  IntColumn get age => integer().check(const CustomExpression("age >= 18 AND age <= 120"))();
  DateTimeColumn get dateOfBirth => dateTime()();
  TextColumn get gender => text().check(const CustomExpression("gender IN ('MALE', 'FEMALE', 'NON_BINARY', 'OTHER', 'PREFER_NOT_TO_SAY')"))();
  BoolColumn get idVerified => boolean().withDefault(const Constant(false))();
  TextColumn get identification => text().nullable().withLength(max: 500)();
  TextColumn get email => text().unique().withLength(min: 5, max: 254)();
  TextColumn get phone => text().nullable().withLength(min: 10, max: 30)();
  IntColumn get secretPin => integer().nullable().check(const CustomExpression("secret_pin >= 1000 AND secret_pin <= 999999"))();
  IntColumn get decoyPin => integer().nullable().check(const CustomExpression("decoy_pin >= 1000 AND decoy_pin <= 999999"))();
  TextColumn get secretCancelPhrase => text().nullable().withLength(min: 3, max: 100)();
  TextColumn get alias => text().nullable().withLength(min: 2, max: 30)();
  TextColumn get city => text().nullable().withLength(min: 1, max: 100)();
  TextColumn get state => text().nullable().withLength(min: 2, max: 50)();
  TextColumn get zip => text().nullable().withLength(min: 3, max: 20)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {userId};
}

// Partner connections table
@DataClassName('PartnerConnection')
class PartnerConnections extends Table {
  TextColumn get connectionId => text().withLength(min: 8, max: 64)();
  TextColumn get connectionState => text().check(const CustomExpression("connection_state IN ('PENDING', 'ACTIVE', 'PAUSED', 'ENDED', 'BLOCKED')"))();
  TextColumn get userAId => text().withLength(min: 8, max: 64)();
  TextColumn get userBId => text().withLength(min: 8, max: 64)();
  DateTimeColumn get firstDate => dateTime().nullable()();
  DateTimeColumn get firstKiss => dateTime().nullable()();
  DateTimeColumn get linkDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isStable => boolean().withDefault(const Constant(false))();
  IntColumn get connectionQualityAView => integer().nullable().check(const CustomExpression("connection_quality_a_view >= 1 AND connection_quality_a_view <= 10"))();
  IntColumn get connectionQualityBView => integer().nullable().check(const CustomExpression("connection_quality_b_view >= 1 AND connection_quality_b_view <= 10"))();
  IntColumn get connectionSafetyAView => integer().nullable().check(const CustomExpression("connection_safety_a_view >= 1 AND connection_safety_a_view <= 10"))();
  IntColumn get connectionSafetyBView => integer().nullable().check(const CustomExpression("connection_safety_b_view >= 1 AND connection_safety_b_view <= 10"))();
  IntColumn get loveTankA => integer().withDefault(const Constant(0)).check(const CustomExpression("love_tank_a >= 0 AND love_tank_a <= 100"))();
  IntColumn get loveTankB => integer().withDefault(const Constant(0)).check(const CustomExpression("love_tank_b >= 0 AND love_tank_b <= 100"))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {connectionId};
}

// Geo locations table
@DataClassName('GeoLocation')
class GeoLocations extends Table {
  IntColumn get locationId => integer().autoIncrement()();
  RealColumn get latitude => real().check(const CustomExpression("latitude >= -90 AND latitude <= 90"))();
  RealColumn get longitude => real().check(const CustomExpression("longitude >= -180 AND longitude <= 180"))();
  RealColumn get accuracyMeters => real().nullable().check(const CustomExpression("accuracy_meters >= 0"))();
  TextColumn get associatedUserId => text().withLength(min: 8, max: 64)();
  BoolColumn get isBedroom => boolean().withDefault(const Constant(false))();
  TextColumn get name => text().nullable().withLength(min: 1, max: 100)();
  TextColumn get streetNumber => text().nullable()();
  TextColumn get streetName => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get state => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get formattedAddress => text().nullable()();
  TextColumn get placeId => text().nullable()();
  TextColumn get floorLevel => text().nullable()();
  TextColumn get roomDetails => text().nullable()();
  TextColumn get accessCode => text().nullable()();
  TextColumn get locationNotes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Speaker embeddings table
@DataClassName('SpeakerEmbedding')
class SpeakerEmbeddings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get speakerName => text().withLength(min: 1, max: 100)();
  BlobColumn get embedding => blob()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Consent types table
@DataClassName('ConsentType')
class ConsentTypes extends Table {
  TextColumn get consentTypeId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get isMandatory => boolean().withDefault(const Constant(true))();
  TextColumn get category => text().check(const CustomExpression("category IN ('LEGAL', 'PRIVACY', 'SAFETY', 'MARKETING', 'RESEARCH')"))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {consentTypeId};
}

// Consent documents table
@DataClassName('ConsentDocument')
class ConsentDocuments extends Table {
  TextColumn get documentId => text()();
  TextColumn get consentTypeId => text()();
  TextColumn get version => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get summary => text().nullable()();
  DateTimeColumn get effectiveDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get requiresReConsent => boolean().withDefault(const Constant(false))();
  
  @override
  Set<Column> get primaryKey => {documentId};
}

// User consents table
@DataClassName('UserConsent')
class UserConsents extends Table {
  TextColumn get consentId => text()();
  TextColumn get userId => text()();
  TextColumn get documentId => text()();
  TextColumn get action => text().check(const CustomExpression("action IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN', 'EXPIRED')"))();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get ipAddress => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get deviceInfo => text().nullable()();
  RealColumn get locationLat => real().nullable()();
  RealColumn get locationLon => real().nullable()();
  TextColumn get method => text().check(const CustomExpression("method IN ('CHECKBOX', 'BUTTON', 'SIGNATURE', 'VOICE', 'BIOMETRIC', 'AUTOMATIC')"))();
  TextColumn get serverConsentId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING')).check(const CustomExpression("sync_status IN ('PENDING', 'SYNCED', 'FAILED')"))();
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncAttempt => dateTime().nullable()();
  TextColumn get syncError => text().nullable()();
  DateTimeColumn get createdAtLocal => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {consentId};
}

// User achievements table
@DataClassName('UserAchievement')
class UserAchievements extends Table {
  TextColumn get achievementId => text().withLength(min: 8, max: 64)();
  TextColumn get userId => text().withLength(min: 8, max: 64)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable().withLength(min: 1, max: 500)();
  DateTimeColumn get earnedAt => dateTime()();
  DateTimeColumn get expires => dateTime().nullable()();
  
  @override
  Set<Column> get primaryKey => {achievementId};
}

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

@DriftDatabase(tables: [
  Users,
  PartnerConnections,
  GeoLocations,
  SpeakerEmbeddings,
  ConsentTypes,
  ConsentDocuments,
  UserConsents,
  UserAchievements,
])
class SaferYesDatabase extends _$SaferYesDatabase {
  SaferYesDatabase(super.e);

  @override
  int get schemaVersion => 7;

  static SaferYesDatabase? _instance;
  static final DatabasePasswordProvider _passwordProvider = DatabasePasswordProvider();

  /// Get the singleton database instance
  static Future<SaferYesDatabase> get instance async {
    if (_instance != null) return _instance!;
    
    final password = await _passwordProvider.getPassword();
    final dbPath = await _getDatabasePath();
    
    // Open SQLCipher database and create Drift instance
    final database = await sqflite.openDatabase(
      dbPath,
      password: password,
      version: 7,
      onCreate: (db, version) async {
        debugPrint('SQLCipher database created, version: $version');
        // Let Drift handle schema creation, just set pragmas
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        debugPrint('SQLCipher database upgrade: $oldVersion -> $newVersion');
        // Let Drift handle schema upgrades, just set pragmas
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onDowngrade: (db, oldVersion, newVersion) async {
        debugPrint('SQLCipher database downgrade: $oldVersion -> $newVersion');
        // Prevent data loss by throwing an error on downgrade
        throw Exception('Database downgrade not supported. Cannot downgrade from version $oldVersion to $newVersion. Please update the app to the latest version.');
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    
    _instance = SaferYesDatabase(SimpleSQLCipherExecutor(database));
    
    // Ensure Drift schema is properly initialized
    // This will trigger the migration strategy to create/update tables
    try {
      debugPrint('Initializing Drift database schema...');
      
      // Try to access a table to trigger schema initialization
      final tables = await _instance!.customSelect(
        'SELECT name FROM sqlite_master WHERE type="table"'
      ).get();
      
      debugPrint('Database tables found: ${tables.map((t) => t.data['name']).join(', ')}');
      
      // If no tables exist, try to trigger table creation by accessing a Drift table
      if (tables.isEmpty) {
        debugPrint('No tables found, triggering schema creation...');
        try {
          await _instance!.select(_instance!.users).get();
        } catch (e) {
          debugPrint('Expected error during schema creation: $e');
        }
      }
      
    } catch (e) {
      debugPrint('Schema initialization completed with: $e');
    }
    
    return _instance!;
  }

  /// Get the database file path
  static Future<String> _getDatabasePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'safer_yes_encrypted_app.db');
  }

  @override
  MigrationStrategy get migration => DriftMigrations.migrationStrategy;

  // CRUD operations for speaker embeddings
  Future<void> insertSpeakerEmbedding(String speakerName, List<int> embeddingBytes) async {
    await into(speakerEmbeddings).insert(
      SpeakerEmbeddingsCompanion.insert(
        speakerName: speakerName,
        embedding: Uint8List.fromList(embeddingBytes),
      ),
    );
  }

  Future<List<SpeakerEmbedding>> getAllSpeakerEmbeddings() async {
    return await select(speakerEmbeddings).get();
  }

  Future<void> deleteAllSpeakerEmbeddings() async {
    await delete(speakerEmbeddings).go();
  }

  Future<void> deleteSpeakerEmbedding(String speakerName) async {
    await (delete(speakerEmbeddings)
      ..where((tbl) => tbl.speakerName.equals(speakerName))
    ).go();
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
    
    await into(users).insert(
      UsersCompanion.insert(
        userId: userId,
        userState: 'ACTIVE',
        firstName: firstName,
        lastName: lastName,
        displayName: displayName,
        age: age,
        dateOfBirth: dateOfBirth,
        gender: gender?.toUpperCase() ?? 'PREFER_NOT_TO_SAY',
        email: email.toLowerCase(),
      ),
    );
  }

  Future<User?> getUserByEmail(String email) async {
    try {
      return await (select(users)
        ..where((tbl) => tbl.email.equals(email.toLowerCase()))
        ..limit(1)
      ).getSingleOrNull();
    } catch (e) {
      // If table doesn't exist, return null (no user found)
      return null;
    }
  }

  Future<User?> getUserById(String userId) async {
    return await (select(users)
      ..where((tbl) => tbl.userId.equals(userId))
      ..limit(1)
    ).getSingleOrNull();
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
    return await into(geoLocations).insert(
      GeoLocationsCompanion.insert(
        latitude: latitude,
        longitude: longitude,
        associatedUserId: associatedUserId,
        isBedroom: Value(isBedroom),
        accuracyMeters: Value(accuracyMeters),
        name: Value(name),
        streetNumber: Value(streetNumber),
        streetName: Value(streetName),
        city: Value(city),
        state: Value(state),
        postalCode: Value(postalCode),
        country: Value(country),
        formattedAddress: Value(formattedAddress),
        placeId: Value(placeId),
        floorLevel: Value(floorLevel),
        roomDetails: Value(roomDetails),
        accessCode: Value(accessCode),
        locationNotes: Value(locationNotes),
      ),
    );
  }

  Future<List<GeoLocation>> getLocationsByUserId(String userId) async {
    return await (select(geoLocations)
      ..where((tbl) => tbl.associatedUserId.equals(userId))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<GeoLocation?> getLocationById(int locationId) async {
    return await (select(geoLocations)
      ..where((tbl) => tbl.locationId.equals(locationId))
      ..limit(1)
    ).getSingleOrNull();
  }

  Future<void> deleteLocation(int locationId) async {
    await (delete(geoLocations)
      ..where((tbl) => tbl.locationId.equals(locationId))
    ).go();
  }

  Future<void> updateLocationName(int locationId, String newName) async {
    await (update(geoLocations)
      ..where((tbl) => tbl.locationId.equals(locationId))
    ).write(GeoLocationsCompanion(name: Value(newName)));
  }

  Future<String?> getCurrentUserId() async {
    final user = await (select(users)..limit(1)).getSingleOrNull();
    return user?.userId;
  }

  // Consent management operations
  Future<void> insertConsentType(ConsentType consentType) async {
    await into(consentTypes).insert(consentType, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertConsentDocument(ConsentDocument document) async {
    await into(consentDocuments).insert(document, mode: InsertMode.insertOrReplace);
  }

  Future<void> insertUserConsent(UserConsent consent) async {
    await into(userConsents).insert(consent, mode: InsertMode.insertOrReplace);
  }

  Future<List<ConsentType>> getAllConsentTypes() async {
    return await select(consentTypes).get();
  }

  Future<List<ConsentDocument>> getActiveConsentDocuments() async {
    return await (select(consentDocuments)
      ..where((tbl) => tbl.isActive.equals(true))
    ).get();
  }

  Future<List<UserConsent>> getUserConsents(String userId) async {
    return await (select(userConsents)
      ..where((tbl) => tbl.userId.equals(userId))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)])
    ).get();
  }

  Future<List<UserConsent>> getPendingSyncConsents() async {
    return await (select(userConsents)
      ..where((tbl) => tbl.syncStatus.equals('PENDING'))
    ).get();
  }

  /// Close the database connection
  Future<void> closeDatabase() async {
    await close();
    _instance = null;
  }
}