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
  static const _dbVersion = 1;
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
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      password: password,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Example table. Replace or extend as needed.
    await db.execute('''
      CREATE TABLE example_table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE consent_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE speaker_embeddings (
        speaker_name TEXT PRIMARY KEY,
        embedding BLOB NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s','now'))
      )
    ''');
  }

  // CRUD for speaker embeddings
  Future<void> insertSpeakerEmbedding(String speakerName, List<int> embeddingBytes) async {
    final db = await database;
    await db.insert(
      'speaker_embeddings',
      {
        'speaker_name': speakerName,
        'embedding': embeddingBytes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
    await db.delete('speaker_embeddings', where: 'speaker_name = ?', whereArgs: [speakerName]);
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
}
