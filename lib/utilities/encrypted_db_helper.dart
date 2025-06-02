import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import 'package:random_string/random_string.dart';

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
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    final password = await _passwordProvider.getPassword();
    
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onDowngrade: _onDowngrade,
      password: password,
    );
    
    return _database!;
  }
  
  /// Ensure database is initialized - useful for app startup
  Future<void> ensureInitialized() async {
    await database;
  }

  Future<void> _onCreate(Database db, int version) async {
    // Consent Management System Database Schema
    // Privacy-focused design with encrypted storage and secure relationships
    
    // Enable foreign key constraints
    await db.execute('PRAGMA foreign_keys = ON');
    
    // Users table - Core user information
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
          user_id TEXT PRIMARY KEY CHECK (length(user_id) >= 8 AND length(user_id) <= 64),
          user_state TEXT NOT NULL CHECK (user_state IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING_VERIFICATION', 'DELETED')),
          first_name TEXT NOT NULL CHECK (length(trim(first_name)) >= 1 AND length(trim(first_name)) <= 50),
          last_name TEXT NOT NULL CHECK (length(trim(last_name)) >= 1 AND length(trim(last_name)) <= 50),
          display_name TEXT NOT NULL CHECK (length(trim(display_name)) >= 1 AND length(trim(display_name)) <= 50),
          age INTEGER NOT NULL CHECK (age >= 18 AND age <= 120),
          date_of_birth DATE NOT NULL,
          gender TEXT NOT NULL CHECK (gender IN ('MALE', 'FEMALE', 'NON_BINARY', 'OTHER', 'PREFER_NOT_TO_SAY')),
          id_verified BOOLEAN DEFAULT FALSE,
          identification TEXT CHECK (identification IS NULL OR length(identification) <= 500),
          email TEXT UNIQUE NOT NULL CHECK (
              length(email) >= 5 AND 
              length(email) <= 254 AND 
              email LIKE '%_@_%._%' AND
              email NOT LIKE '%..%' AND
              email NOT LIKE '.%' AND
              email NOT LIKE '%.'
          ),
          phone TEXT CHECK (
              phone IS NULL OR 
              (length(phone) >= 10 AND length(phone) <= 30)
          ),
          secret_pin INTEGER CHECK (secret_pin IS NULL OR (secret_pin >= 1000 AND secret_pin <= 999999)),
          decoy_pin INTEGER CHECK (decoy_pin IS NULL OR (decoy_pin >= 1000 AND decoy_pin <= 999999)),
          secret_cancel_phrase TEXT CHECK (
              secret_cancel_phrase IS NULL OR 
              (length(trim(secret_cancel_phrase)) >= 3 AND length(trim(secret_cancel_phrase)) <= 100)
          ),
          alias TEXT CHECK (
              alias IS NULL OR 
              (length(trim(alias)) >= 2 AND length(trim(alias)) <= 30 AND alias NOT GLOB '*[<>"''&]*')
          ),
          city TEXT CHECK (
              city IS NULL OR 
              (length(trim(city)) >= 1 AND length(trim(city)) <= 100)
          ),
          state TEXT CHECK (
              state IS NULL OR 
              (length(trim(state)) >= 2 AND length(trim(state)) <= 50)
          ),
          zip TEXT CHECK (
              zip IS NULL OR 
              (length(zip) >= 3 AND length(zip) <= 20)
          ),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Partner connections between users
    await db.execute('''
      CREATE TABLE IF NOT EXISTS partner_connections (
          connection_id TEXT PRIMARY KEY CHECK (length(connection_id) >= 8 AND length(connection_id) <= 64),
          connection_state TEXT NOT NULL CHECK (connection_state IN ('PENDING', 'ACTIVE', 'PAUSED', 'ENDED', 'BLOCKED')),
          user_a_id TEXT NOT NULL CHECK (length(user_a_id) >= 8 AND length(user_a_id) <= 64),
          user_b_id TEXT NOT NULL CHECK (length(user_b_id) >= 8 AND length(user_b_id) <= 64),
          first_date DATE,
          first_kiss DATE,
          link_date DATETIME NOT NULL,
          end_date DATETIME,
          is_stable BOOLEAN DEFAULT FALSE,
          connection_quality_a_view INTEGER CHECK (connection_quality_a_view IS NULL OR (connection_quality_a_view >= 1 AND connection_quality_a_view <= 10)),
          connection_quality_b_view INTEGER CHECK (connection_quality_b_view IS NULL OR (connection_quality_b_view >= 1 AND connection_quality_b_view <= 10)),
          connection_safety_a_view INTEGER CHECK (connection_safety_a_view IS NULL OR (connection_safety_a_view >= 1 AND connection_safety_a_view <= 10)),
          connection_safety_b_view INTEGER CHECK (connection_safety_b_view IS NULL OR (connection_safety_b_view >= 1 AND connection_safety_b_view <= 10)),
          love_tank_a INTEGER DEFAULT 0 CHECK (love_tank_a >= 0 AND love_tank_a <= 100),
          love_tank_b INTEGER DEFAULT 0 CHECK (love_tank_b >= 0 AND love_tank_b <= 100),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_a_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (user_b_id) REFERENCES users(user_id) ON DELETE CASCADE,
          CHECK (user_a_id != user_b_id),
          CHECK (end_date IS NULL OR end_date > link_date)
      )
    ''');

    // Geo locations for privacy-sensitive location tracking
    await db.execute('''
      CREATE TABLE IF NOT EXISTS geo_locations (
          location_id INTEGER PRIMARY KEY AUTOINCREMENT,
          latitude REAL NOT NULL CHECK (latitude >= -90 AND latitude <= 90),
          longitude REAL NOT NULL CHECK (longitude >= -180 AND longitude <= 180),
          accuracy_meters REAL CHECK (accuracy_meters IS NULL OR accuracy_meters >= 0),
          associated_user_id TEXT NOT NULL CHECK (length(associated_user_id) >= 8 AND length(associated_user_id) <= 64),
          is_bedroom BOOLEAN DEFAULT FALSE,
          name TEXT CHECK (
              name IS NULL OR 
              (length(trim(name)) >= 1 AND length(trim(name)) <= 100 AND name NOT GLOB '*[<>"'']*')
          ),
          street_number TEXT CHECK (street_number IS NULL OR (length(trim(street_number)) >= 1 AND length(trim(street_number)) <= 20)),
          street_name TEXT CHECK (street_name IS NULL OR (length(trim(street_name)) >= 1 AND length(trim(street_name)) <= 200)),
          city TEXT CHECK (city IS NULL OR (length(trim(city)) >= 1 AND length(trim(city)) <= 100)),
          state TEXT CHECK (state IS NULL OR (length(trim(state)) >= 2 AND length(trim(state)) <= 50)),
          postal_code TEXT CHECK (postal_code IS NULL OR (length(trim(postal_code)) >= 3 AND length(trim(postal_code)) <= 20)),
          country TEXT CHECK (country IS NULL OR (length(trim(country)) >= 2 AND length(trim(country)) <= 100)),
          formatted_address TEXT CHECK (formatted_address IS NULL OR (length(trim(formatted_address)) >= 5 AND length(trim(formatted_address)) <= 500)),
          place_id TEXT CHECK (place_id IS NULL OR (length(trim(place_id)) >= 10 AND length(trim(place_id)) <= 200)),
          floor_level TEXT CHECK (floor_level IS NULL OR (length(trim(floor_level)) >= 1 AND length(trim(floor_level)) <= 50)),
          room_details TEXT CHECK (room_details IS NULL OR (length(trim(room_details)) >= 1 AND length(trim(room_details)) <= 100)),
          access_code TEXT CHECK (access_code IS NULL OR (length(trim(access_code)) >= 1 AND length(trim(access_code)) <= 50)),
          location_notes TEXT CHECK (location_notes IS NULL OR (length(trim(location_notes)) <= 500)),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (associated_user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Consent records - central to the privacy system
    await db.execute('''
      CREATE TABLE IF NOT EXISTS consents (
          consent_id TEXT PRIMARY KEY CHECK (length(consent_id) >= 8 AND length(consent_id) <= 64),
          consent_state TEXT NOT NULL CHECK (consent_state IN ('CREATED', 'VIEWED', 'AGREED', 'ACTIVE', 'COMPLETED', 'CANCELLED', 'REVOKED', 'EXPIRED')),
          created_on DATETIME NOT NULL,
          viewed_on DATETIME,
          agreed_on DATETIME,
          biometric_signature_a TEXT CHECK (
              biometric_signature_a IS NULL OR 
              (length(biometric_signature_a) >= 10 AND length(biometric_signature_a) <= 2048)
          ),
          biometric_signature_b TEXT CHECK (
              biometric_signature_b IS NULL OR 
              (length(biometric_signature_b) >= 10 AND length(biometric_signature_b) <= 2048)
          ),
          cancelled_on DATETIME,
          revoked_on DATETIME,
          location_id INTEGER,
          initiator_id TEXT NOT NULL CHECK (length(initiator_id) >= 8 AND length(initiator_id) <= 64),
          recipient_id TEXT NOT NULL CHECK (length(recipient_id) >= 8 AND length(recipient_id) <= 64),
          connection_id TEXT NOT NULL CHECK (length(connection_id) >= 8 AND length(connection_id) <= 64),
          FOREIGN KEY (location_id) REFERENCES geo_locations(location_id),
          FOREIGN KEY (initiator_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (recipient_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (connection_id) REFERENCES partner_connections(connection_id) ON DELETE CASCADE,
          CHECK (initiator_id != recipient_id),
          CHECK (viewed_on IS NULL OR viewed_on >= created_on),
          CHECK (agreed_on IS NULL OR agreed_on >= viewed_on),
          CHECK (cancelled_on IS NULL OR cancelled_on >= created_on),
          CHECK (revoked_on IS NULL OR revoked_on >= created_on)
      )
    ''');

    // Consent scoring system
    await db.execute('''
      CREATE TABLE IF NOT EXISTS consent_scores (
          score_id TEXT PRIMARY KEY CHECK (length(score_id) >= 8 AND length(score_id) <= 64),
          consent_id TEXT NOT NULL CHECK (length(consent_id) >= 8 AND length(consent_id) <= 64),
          score_type TEXT NOT NULL CHECK (score_type IN ('PRE_SCORE', 'EVENT_SCORE', 'POST_SCORE', 'FINAL_SCORE')),
          communication INTEGER CHECK (communication IS NULL OR (communication >= 1 AND communication <= 10)),
          mutuality INTEGER CHECK (mutuality IS NULL OR (mutuality >= 1 AND mutuality <= 10)),
          respect INTEGER CHECK (respect IS NULL OR (respect >= 1 AND respect <= 10)),
          coercion INTEGER CHECK (coercion IS NULL OR (coercion >= 1 AND coercion <= 10)),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (consent_id) REFERENCES consents(consent_id) ON DELETE CASCADE
      )
    ''');

    // Additional score factors for consent scores
    await db.execute('''
      CREATE TABLE IF NOT EXISTS consent_score_factors (
          score_id TEXT CHECK (length(score_id) >= 8 AND length(score_id) <= 64),
          factor_name TEXT CHECK (
              length(trim(factor_name)) >= 1 AND 
              length(trim(factor_name)) <= 50 AND 
              factor_name NOT GLOB '*[<>"''&]*'
          ),
          factor_value INTEGER CHECK (factor_value >= 1 AND factor_value <= 10),
          PRIMARY KEY (score_id, factor_name),
          FOREIGN KEY (score_id) REFERENCES consent_scores(score_id) ON DELETE CASCADE
      )
    ''');

    // Wake words for voice activation
    await db.execute('''
      CREATE TABLE IF NOT EXISTS wakewords (
          wakeword_id TEXT PRIMARY KEY CHECK (length(wakeword_id) >= 8 AND length(wakeword_id) <= 64),
          phrase TEXT NOT NULL CHECK (
              length(trim(phrase)) >= 2 AND 
              length(trim(phrase)) <= 100 AND 
              phrase NOT GLOB '*[<>"''&]*'
          ),
          is_active BOOLEAN DEFAULT TRUE,
          reliability_rating REAL CHECK (reliability_rating IS NULL OR (reliability_rating >= 0 AND reliability_rating <= 1.0)),
          trained_for_user_id TEXT NOT NULL CHECK (length(trained_for_user_id) >= 8 AND length(trained_for_user_id) <= 64),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (trained_for_user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Wake word usage tracking
    await db.execute('''
      CREATE TABLE IF NOT EXISTS wakeword_uses (
          use_id INTEGER PRIMARY KEY AUTOINCREMENT,
          wakeword_id TEXT NOT NULL CHECK (length(wakeword_id) >= 8 AND length(wakeword_id) <= 64),
          consent_id TEXT NOT NULL CHECK (length(consent_id) >= 8 AND length(consent_id) <= 64),
          timestamp DATETIME NOT NULL,
          use_type TEXT NOT NULL CHECK (use_type IN ('PRAISEWORD', 'SAFEWORD')),
          FOREIGN KEY (wakeword_id) REFERENCES wakewords(wakeword_id) ON DELETE CASCADE,
          FOREIGN KEY (consent_id) REFERENCES consents(consent_id) ON DELETE CASCADE
      )
    ''');

    // Device pairing for secure communication
    await db.execute('''
      CREATE TABLE IF NOT EXISTS device_pairings (
          pairing_id TEXT PRIMARY KEY CHECK (length(pairing_id) >= 8 AND length(pairing_id) <= 64),
          user_a_id TEXT NOT NULL CHECK (length(user_a_id) >= 8 AND length(user_a_id) <= 64),
          user_b_id TEXT NOT NULL CHECK (length(user_b_id) >= 8 AND length(user_b_id) <= 64),
          initiated_by_id TEXT NOT NULL CHECK (length(initiated_by_id) >= 8 AND length(initiated_by_id) <= 64),
          established_at DATETIME NOT NULL,
          public_key_a TEXT NOT NULL CHECK (length(public_key_a) >= 32 AND length(public_key_a) <= 8192),
          public_key_b TEXT NOT NULL CHECK (length(public_key_b) >= 32 AND length(public_key_b) <= 8192),
          shared_secret_hash TEXT NOT NULL CHECK (length(shared_secret_hash) >= 32 AND length(shared_secret_hash) <= 512),
          status TEXT NOT NULL CHECK (status IN ('PENDING', 'ESTABLISHED', 'ACTIVE', 'SUSPENDED', 'REVOKED')),
          associated_connection_id TEXT CHECK (
              associated_connection_id IS NULL OR 
              (length(associated_connection_id) >= 8 AND length(associated_connection_id) <= 64)
          ),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_a_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (user_b_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (initiated_by_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (associated_connection_id) REFERENCES partner_connections(connection_id),
          CHECK (user_a_id != user_b_id),
          CHECK (initiated_by_id IN (user_a_id, user_b_id))
      )
    ''');

    // Transport methods for device communication
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transport_methods (
          method_id INTEGER PRIMARY KEY AUTOINCREMENT,
          pairing_id TEXT NOT NULL CHECK (length(pairing_id) >= 8 AND length(pairing_id) <= 64),
          method_type TEXT NOT NULL CHECK (method_type IN ('BLUETOOTH', 'WIFI', 'NFC', 'CELLULAR', 'ZIGBEE')),
          is_active BOOLEAN DEFAULT TRUE,
          FOREIGN KEY (pairing_id) REFERENCES device_pairings(pairing_id) ON DELETE CASCADE
      )
    ''');

    // Connected devices (lights, panic buttons, etc.)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS connected_devices (
          device_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL CHECK (length(user_id) >= 8 AND length(user_id) <= 64),
          device_type TEXT NOT NULL CHECK (device_type IN ('LIGHT', 'PANIC_BUTTON', 'SENSOR', 'SPEAKER', 'DISPLAY', 'OTHER')),
          is_light BOOLEAN DEFAULT FALSE,
          is_panic_button BOOLEAN DEFAULT FALSE,
          device_name TEXT CHECK (
              device_name IS NULL OR 
              (length(trim(device_name)) >= 1 AND length(trim(device_name)) <= 50 AND device_name NOT GLOB '*[<>"''&]*')
          ),
          is_active BOOLEAN DEFAULT TRUE,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Encrypted messages between partners
    await db.execute('''
      CREATE TABLE IF NOT EXISTS encrypted_messages (
          message_id TEXT PRIMARY KEY CHECK (length(message_id) >= 8 AND length(message_id) <= 64),
          sender_id TEXT NOT NULL CHECK (length(sender_id) >= 8 AND length(sender_id) <= 64),
          recipient_id TEXT NOT NULL CHECK (length(recipient_id) >= 8 AND length(recipient_id) <= 64),
          connection_id TEXT NOT NULL CHECK (length(connection_id) >= 8 AND length(connection_id) <= 64),
          content_cipher_text TEXT NOT NULL CHECK (length(content_cipher_text) >= 16 AND length(content_cipher_text) <= 16384),
          timestamp DATETIME NOT NULL,
          is_readable_by_recipient BOOLEAN DEFAULT TRUE,
          is_readable_by_server BOOLEAN DEFAULT FALSE,
          FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (recipient_id) REFERENCES users(user_id) ON DELETE CASCADE,
          FOREIGN KEY (connection_id) REFERENCES partner_connections(connection_id) ON DELETE CASCADE,
          CHECK (sender_id != recipient_id)
      )
    ''');

    // Emergency contacts
    await db.execute('''
      CREATE TABLE IF NOT EXISTS emergency_contacts (
          contact_id TEXT PRIMARY KEY CHECK (length(contact_id) >= 8 AND length(contact_id) <= 64),
          associated_user_id TEXT NOT NULL CHECK (length(associated_user_id) >= 8 AND length(associated_user_id) <= 64),
          name TEXT NOT NULL CHECK (length(trim(name)) >= 1 AND length(trim(name)) <= 100),
          phone TEXT NOT NULL CHECK (length(phone) >= 10 AND length(phone) <= 30),
          email TEXT CHECK (
              email IS NULL OR (
                  length(email) >= 5 AND 
                  length(email) <= 254 AND 
                  email LIKE '%_@_%._%' AND
                  email NOT LIKE '%..%' AND
                  email NOT LIKE '.%' AND
                  email NOT LIKE '%.'
              )
          ),
          relationship TEXT NOT NULL CHECK (
              relationship IN ('PARENT', 'SIBLING', 'PARTNER', 'FRIEND', 'PROFESSIONAL', 'EMERGENCY_SERVICES', 'OTHER') AND
              length(trim(relationship)) >= 1 AND 
              length(trim(relationship)) <= 50
          ),
          is_active BOOLEAN DEFAULT TRUE,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (associated_user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Emergency contact engagements (when they were contacted)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS emergency_contact_engagements (
          engagement_id INTEGER PRIMARY KEY AUTOINCREMENT,
          contact_id TEXT NOT NULL CHECK (length(contact_id) >= 8 AND length(contact_id) <= 64),
          engagement_timestamp DATETIME NOT NULL,
          engagement_type TEXT CHECK (
              engagement_type IS NULL OR 
              engagement_type IN ('SMS', 'CALL', 'EMAIL', 'APP_NOTIFICATION')
          ),
          FOREIGN KEY (contact_id) REFERENCES emergency_contacts(contact_id) ON DELETE CASCADE
      )
    ''');

    // Emergency alerts
    await db.execute('''
      CREATE TABLE IF NOT EXISTS emergency_alerts (
          alert_id TEXT PRIMARY KEY CHECK (length(alert_id) >= 8 AND length(alert_id) <= 64),
          triggered_by_id TEXT CHECK (
              triggered_by_id IS NULL OR 
              (length(triggered_by_id) >= 8 AND length(triggered_by_id) <= 64)
          ),
          connection_id TEXT CHECK (
              connection_id IS NULL OR 
              (length(connection_id) >= 8 AND length(connection_id) <= 64)
          ),
          timestamp DATETIME NOT NULL,
          trigger_type TEXT NOT NULL CHECK (trigger_type IN ('PANIC_BUTTON', 'SAFEWORD', 'TIMEOUT', 'MANUAL', 'SYSTEM', 'LOCATION_ALERT')),
          location_id INTEGER,
          message TEXT CHECK (
              message IS NULL OR 
              (length(trim(message)) >= 1 AND length(trim(message)) <= 500)
          ),
          sent_to_911_contact_id TEXT CHECK (
              sent_to_911_contact_id IS NULL OR 
              (length(sent_to_911_contact_id) >= 8 AND length(sent_to_911_contact_id) <= 64)
          ),
          FOREIGN KEY (triggered_by_id) REFERENCES users(user_id) ON DELETE SET NULL,
          FOREIGN KEY (connection_id) REFERENCES partner_connections(connection_id) ON DELETE SET NULL,
          FOREIGN KEY (location_id) REFERENCES geo_locations(location_id),
          FOREIGN KEY (sent_to_911_contact_id) REFERENCES emergency_contacts(contact_id)
      )
    ''');

    // Emergency alert recipients
    await db.execute('''
      CREATE TABLE IF NOT EXISTS emergency_alert_recipients (
          alert_id TEXT CHECK (length(alert_id) >= 8 AND length(alert_id) <= 64),
          contact_id TEXT CHECK (length(contact_id) >= 8 AND length(contact_id) <= 64),
          sent_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          PRIMARY KEY (alert_id, contact_id),
          FOREIGN KEY (alert_id) REFERENCES emergency_alerts(alert_id) ON DELETE CASCADE,
          FOREIGN KEY (contact_id) REFERENCES emergency_contacts(contact_id) ON DELETE CASCADE
      )
    ''');

    // User achievements
    await db.execute('''
      CREATE TABLE IF NOT EXISTS achievements (
          achievement_id TEXT PRIMARY KEY CHECK (length(achievement_id) >= 8 AND length(achievement_id) <= 64),
          user_id TEXT NOT NULL CHECK (length(user_id) >= 8 AND length(user_id) <= 64),
          name TEXT NOT NULL CHECK (length(trim(name)) >= 1 AND length(trim(name)) <= 100),
          description TEXT CHECK (
              description IS NULL OR 
              (length(trim(description)) >= 1 AND length(trim(description)) <= 500)
          ),
          earned_at DATETIME NOT NULL,
          expires DATETIME CHECK (expires IS NULL OR expires > earned_at),
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Birth control tracking
    await db.execute('''
      CREATE TABLE IF NOT EXISTS birth_control (
          control_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL CHECK (length(user_id) >= 8 AND length(user_id) <= 64),
          control_type TEXT NOT NULL CHECK (
              control_type IN ('PILL', 'IUD', 'IMPLANT', 'INJECTION', 'PATCH', 'RING', 'CONDOM', 'DIAPHRAGM', 'STERILIZATION', 'OTHER') AND
              length(trim(control_type)) >= 1 AND 
              length(trim(control_type)) <= 50
          ),
          start_date DATE,
          end_date DATE CHECK (end_date IS NULL OR end_date >= start_date),
          is_active BOOLEAN DEFAULT TRUE,
          notes TEXT CHECK (
              notes IS NULL OR 
              (length(trim(notes)) >= 1 AND length(trim(notes)) <= 1000)
          ),
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // STD control tracking
    await db.execute('''
      CREATE TABLE IF NOT EXISTS std_control (
          control_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL CHECK (length(user_id) >= 8 AND length(user_id) <= 64),
          test_date DATE NOT NULL,
          test_type TEXT NOT NULL CHECK (
              test_type IN ('FULL_PANEL', 'HIV', 'SYPHILIS', 'GONORRHEA', 'CHLAMYDIA', 'HERPES', 'HPV', 'HEPATITIS', 'OTHER') AND
              length(trim(test_type)) >= 1 AND 
              length(trim(test_type)) <= 50
          ),
          result TEXT CHECK (
              result IS NULL OR 
              result IN ('NEGATIVE', 'POSITIVE', 'PENDING', 'INCONCLUSIVE')
          ),
          next_test_date DATE CHECK (next_test_date IS NULL OR next_test_date > test_date),
          notes TEXT CHECK (
              notes IS NULL OR 
              (length(trim(notes)) >= 1 AND length(trim(notes)) <= 1000)
          ),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Aftercare responses
    await db.execute('''
      CREATE TABLE IF NOT EXISTS aftercare_responses (
          response_id TEXT PRIMARY KEY CHECK (length(response_id) >= 8 AND length(response_id) <= 64),
          connection_id TEXT NOT NULL CHECK (length(connection_id) >= 8 AND length(connection_id) <= 64),
          consent_id TEXT NOT NULL CHECK (length(consent_id) >= 8 AND length(consent_id) <= 64),
          submitted_by_id TEXT NOT NULL CHECK (length(submitted_by_id) >= 8 AND length(submitted_by_id) <= 64),
          timestamp DATETIME NOT NULL,
          emotional_state TEXT CHECK (
              emotional_state IS NULL OR (
                  emotional_state IN ('EXCELLENT', 'GOOD', 'NEUTRAL', 'CONCERNED', 'DISTRESSED') AND
                  length(trim(emotional_state)) >= 1 AND 
                  length(trim(emotional_state)) <= 50
              )
          ),
          feedback TEXT CHECK (
              feedback IS NULL OR 
              (length(trim(feedback)) >= 1 AND length(trim(feedback)) <= 2000)
          ),
          FOREIGN KEY (connection_id) REFERENCES partner_connections(connection_id) ON DELETE CASCADE,
          FOREIGN KEY (consent_id) REFERENCES consents(consent_id) ON DELETE CASCADE,
          FOREIGN KEY (submitted_by_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Periodic relationship check-ins
    await db.execute('''
      CREATE TABLE IF NOT EXISTS periodic_checkins (
          checkin_id TEXT PRIMARY KEY CHECK (length(checkin_id) >= 8 AND length(checkin_id) <= 64),
          connection_id TEXT NOT NULL CHECK (length(connection_id) >= 8 AND length(connection_id) <= 64),
          submitted_by_id TEXT NOT NULL CHECK (length(submitted_by_id) >= 8 AND length(submitted_by_id) <= 64),
          timestamp DATETIME NOT NULL,
          relationship_rating INTEGER CHECK (relationship_rating IS NULL OR (relationship_rating >= 1 AND relationship_rating <= 10)),
          comment TEXT CHECK (
              comment IS NULL OR 
              (length(trim(comment)) >= 1 AND length(trim(comment)) <= 2000)
          ),
          FOREIGN KEY (connection_id) REFERENCES partner_connections(connection_id) ON DELETE CASCADE,
          FOREIGN KEY (submitted_by_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Speaker embeddings table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS speaker_embeddings (
        speaker_name TEXT PRIMARY KEY,
        embedding BLOB NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s','now'))
      )
    ''');

    // Indexes for performance on frequently queried columns
    await db.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_partner_connections_users ON partner_connections(user_a_id, user_b_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_consents_connection ON consents(connection_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_consents_timestamp ON consents(created_on)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_emergency_alerts_timestamp ON emergency_alerts(timestamp)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_encrypted_messages_connection ON encrypted_messages(connection_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_wakeword_uses_consent ON wakeword_uses(consent_id)');

    // Views for commonly accessed data (with privacy considerations)
    await db.execute('''
      CREATE VIEW IF NOT EXISTS active_connections AS
      SELECT 
          pc.*,
          ua.alias as user_a_alias,
          ub.alias as user_b_alias
      FROM partner_connections pc
      JOIN users ua ON pc.user_a_id = ua.user_id
      JOIN users ub ON pc.user_b_id = ub.user_id
      WHERE pc.end_date IS NULL
    ''');

    await db.execute('''
      CREATE VIEW IF NOT EXISTS recent_consents AS
      SELECT 
          c.*,
          pc.connection_id,
          i.alias as initiator_alias,
          r.alias as recipient_alias
      FROM consents c
      JOIN partner_connections pc ON c.connection_id = pc.connection_id
      JOIN users i ON c.initiator_id = i.user_id
      JOIN users r ON c.recipient_id = r.user_id
      WHERE c.created_on >= datetime('now', '-30 days')
    ''');

    // Triggers for audit logging and data integrity
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS update_user_timestamp 
      AFTER UPDATE ON users
      BEGIN
          UPDATE users SET updated_at = CURRENT_TIMESTAMP WHERE user_id = NEW.user_id;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS update_connection_timestamp 
      AFTER UPDATE ON partner_connections
      BEGIN
          UPDATE partner_connections SET updated_at = CURRENT_TIMESTAMP WHERE connection_id = NEW.connection_id;
      END
    ''');

    // Privacy compliance trigger - automatic data expiration
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS expire_old_location_data
      AFTER INSERT ON geo_locations
      BEGIN
          DELETE FROM geo_locations 
          WHERE created_at < datetime('now', '-1 year') 
          AND is_bedroom = FALSE;
      END
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations between versions
    // Each migration should check the oldVersion and apply changes incrementally

    if (oldVersion < 2) {
      // Migration from version 1 to 2
      // Example: Add new columns or tables introduced in version 2

      // Since speaker_embeddings table might not exist in version 1,
      // we can add it here as part of the migration
      await db.execute('''
        CREATE TABLE IF NOT EXISTS speaker_embeddings (
          speaker_name TEXT PRIMARY KEY,
          embedding BLOB NOT NULL,
          created_at INTEGER DEFAULT (strftime('%s','now'))
        )
      ''');

      // Add any other schema changes for version 2 here
      // Example: Adding new columns to existing tables
      // await db.execute('ALTER TABLE users ADD COLUMN new_feature_flag BOOLEAN DEFAULT FALSE');
    }

    if (oldVersion < 3) {
      // Create user_achievements table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_achievements (
          user_id TEXT NOT NULL,
          achievement_icon TEXT NOT NULL,
          earned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          PRIMARY KEY (user_id, achievement_icon),
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
        )
      ''');
      
      // Create consent_sessions table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS consent_sessions (
          session_id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          mode TEXT NOT NULL CHECK (mode IN ('instant_bystander', 'quick_consent', 'healthy_consent')),
          started_at DATETIME NOT NULL,
          ended_at DATETIME,
          final_score INTEGER,
          letter_grade TEXT,
          condom_used BOOLEAN,
          validated BOOLEAN DEFAULT FALSE,
          FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
        )
      ''');
      
      // Create safeword_events table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS safeword_events (
          event_id INTEGER PRIMARY KEY AUTOINCREMENT,
          session_id TEXT NOT NULL,
          safeword TEXT NOT NULL,
          timestamp DATETIME NOT NULL,
          score_before INTEGER,
          score_after INTEGER,
          FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id) ON DELETE CASCADE
        )
      ''');
      
      // Create afternoon_after_checkins table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS afternoon_after_checkins (
          checkin_id INTEGER PRIMARY KEY AUTOINCREMENT,
          session_id TEXT NOT NULL,
          scheduled_for DATETIME NOT NULL,
          completed_at DATETIME,
          response TEXT,
          FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 6) {
      // Migration for enhanced geo_locations table with comprehensive address fields
      // Add new columns to existing geo_locations table (idempotent)
      await _addColumnIfNotExists(db, 'geo_locations', 'street_number', 'TEXT CHECK (street_number IS NULL OR (length(trim(street_number)) >= 1 AND length(trim(street_number)) <= 20))');
      await _addColumnIfNotExists(db, 'geo_locations', 'street_name', 'TEXT CHECK (street_name IS NULL OR (length(trim(street_name)) >= 1 AND length(trim(street_name)) <= 200))');
      await _addColumnIfNotExists(db, 'geo_locations', 'city', 'TEXT CHECK (city IS NULL OR (length(trim(city)) >= 1 AND length(trim(city)) <= 100))');
      await _addColumnIfNotExists(db, 'geo_locations', 'state', 'TEXT CHECK (state IS NULL OR (length(trim(state)) >= 2 AND length(trim(state)) <= 50))');
      await _addColumnIfNotExists(db, 'geo_locations', 'postal_code', 'TEXT CHECK (postal_code IS NULL OR (length(trim(postal_code)) >= 3 AND length(trim(postal_code)) <= 20))');
      await _addColumnIfNotExists(db, 'geo_locations', 'country', 'TEXT CHECK (country IS NULL OR (length(trim(country)) >= 2 AND length(trim(country)) <= 100))');
      await _addColumnIfNotExists(db, 'geo_locations', 'formatted_address', 'TEXT CHECK (formatted_address IS NULL OR (length(trim(formatted_address)) >= 5 AND length(trim(formatted_address)) <= 500))');
      await _addColumnIfNotExists(db, 'geo_locations', 'place_id', 'TEXT CHECK (place_id IS NULL OR (length(trim(place_id)) >= 10 AND length(trim(place_id)) <= 200))');
      await _addColumnIfNotExists(db, 'geo_locations', 'floor_level', 'TEXT CHECK (floor_level IS NULL OR (length(trim(floor_level)) >= 1 AND length(trim(floor_level)) <= 50))');
      await _addColumnIfNotExists(db, 'geo_locations', 'room_details', 'TEXT CHECK (room_details IS NULL OR (length(trim(room_details)) >= 1 AND length(trim(room_details)) <= 100))');
      await _addColumnIfNotExists(db, 'geo_locations', 'access_code', 'TEXT CHECK (access_code IS NULL OR (length(trim(access_code)) >= 1 AND length(trim(access_code)) <= 50))');
      await _addColumnIfNotExists(db, 'geo_locations', 'location_notes', 'TEXT CHECK (location_notes IS NULL OR (length(trim(location_notes)) <= 500))');
    }
  }

  Future<void> _onDowngrade(Database db, int oldVersion, int newVersion) async {
    // Handle database downgrades (rarely used in production)
    // This is called when the database version on disk is higher than the requested version

    // For safety, you might want to throw an exception to prevent data loss
    throw Exception(
      'Database downgrade from version $oldVersion to $newVersion is not supported',
    );

    // Alternatively, you could implement specific downgrade logic:
    // if (oldVersion == 2 && newVersion == 1) {
    //   // Remove features added in version 2
    //   await db.execute('DROP TABLE IF EXISTS speaker_embeddings');
    // }
  }

  /// Helper method to add a column only if it doesn't already exist (idempotent)
  Future<void> _addColumnIfNotExists(
    Database db,
    String tableName,
    String columnName,
    String columnDefinition,
  ) async {
    try {
      // Try to query the column to see if it exists
      await db.rawQuery('SELECT $columnName FROM $tableName LIMIT 1');
      debugPrint('Column $columnName already exists in $tableName, skipping');
    } catch (e) {
      // Column doesn't exist, add it
      try {
        await db.execute('ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition');
        debugPrint('Added column $columnName to $tableName');
      } catch (addError) {
        debugPrint('Error adding column $columnName to $tableName: $addError');
        rethrow;
      }
    }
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
