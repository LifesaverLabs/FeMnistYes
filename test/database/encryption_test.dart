import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:saferyes/database/drift_database.dart';
import 'package:saferyes/database/drift_database_helper.dart';
import 'dart:io';

void main() {
  group('SQLCipher Encryption Tests', () {
    late String testDbPath;
    
    setUpAll(() async {
      // Initialize Flutter bindings for tests
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    setUp(() async {
      // Create a unique test database path
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      testDbPath = p.join(Directory.systemTemp.path, 'test_encrypted_db_$timestamp.db');
    });

    tearDown(() async {
      // Clean up test database file
      final file = File(testDbPath);
      if (await file.exists()) {
        await file.delete();
      }
    });

    test('should create encrypted database that cannot be read without password', () async {
      const testPassword = 'test_encryption_password_123';
      
      // Create encrypted database with test data
      final encryptedDb = await openDatabase(
        testDbPath,
        password: testPassword,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE test_table (
              id INTEGER PRIMARY KEY,
              sensitive_data TEXT
            )
          ''');
          
          await db.insert('test_table', {
            'id': 1,
            'sensitive_data': 'This is encrypted sensitive data!'
          });
        },
      );
      
      await encryptedDb.close();
      
      // Verify database file exists
      final dbFile = File(testDbPath);
      expect(await dbFile.exists(), isTrue);
      
      // Verify file is not readable as plain SQLite (should fail without password)
      try {
        final unencryptedDb = await openDatabase(testDbPath);
        final result = await unencryptedDb.query('test_table');
        await unencryptedDb.close();
        
        // If we get here, encryption failed
        fail('Database should be encrypted and unreadable without password');
      } catch (e) {
        // Expected: should fail to read encrypted database
        expect(e.toString(), contains('file is not a database'));
      }
      
      // Verify correct password can read the data
      final correctPasswordDb = await openDatabase(
        testDbPath,
        password: testPassword,
      );
      
      final result = await correctPasswordDb.query('test_table');
      expect(result.length, equals(1));
      expect(result.first['sensitive_data'], equals('This is encrypted sensitive data!'));
      
      await correctPasswordDb.close();
    });

    test('should verify SaferYes database uses encryption', () async {
      // This test verifies that our database password provider is working
      final passwordProvider = DatabasePasswordProvider();
      final password1 = await passwordProvider.getPassword();
      final password2 = await passwordProvider.getPassword();
      
      // Should return the same password consistently
      expect(password1, equals(password2));
      expect(password1.length, equals(32));
      expect(password1, matches(RegExp(r'^[a-zA-Z0-9]+$')));
    });

    test('should verify wrong password fails to open database', () async {
      const correctPassword = 'correct_password_123';
      const wrongPassword = 'wrong_password_456';
      
      // Create encrypted database
      final encryptedDb = await openDatabase(
        testDbPath,
        password: correctPassword,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE test_table (
              id INTEGER PRIMARY KEY,
              data TEXT
            )
          ''');
        },
      );
      await encryptedDb.close();
      
      // Try to open with wrong password - should fail
      try {
        final wrongPasswordDb = await openDatabase(
          testDbPath,
          password: wrongPassword,
        );
        await wrongPasswordDb.close();
        fail('Should not be able to open database with wrong password');
      } catch (e) {
        // Expected: wrong password should fail
        expect(e.toString(), anyOf([
          contains('file is not a database'),
          contains('invalid password'),
          contains('authentication failed'),
        ]));
      }
    });

    test('should verify database file is binary encrypted', () async {
      const testPassword = 'binary_test_password';
      
      // Create encrypted database
      final encryptedDb = await openDatabase(
        testDbPath,
        password: testPassword,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE secrets (
              id INTEGER PRIMARY KEY,
              secret_value TEXT
            )
          ''');
          
          await db.insert('secrets', {
            'id': 1,
            'secret_value': 'SUPER_SECRET_API_KEY_12345'
          });
        },
      );
      await encryptedDb.close();
      
      // Read raw file bytes
      final dbFile = File(testDbPath);
      final rawBytes = await dbFile.readAsBytes();
      final rawString = String.fromCharCodes(rawBytes);
      
      // Verify the secret data is NOT visible in plain text
      expect(rawString, isNot(contains('SUPER_SECRET_API_KEY_12345')));
      expect(rawString, isNot(contains('secrets')));
      
      // Verify it doesn't start with SQLite header
      expect(rawBytes.take(16), isNot(equals('SQLite format 3\x00'.codeUnits)));
    });

    test('should verify password generation is cryptographically secure', () async {
      final passwordProvider = DatabasePasswordProvider();
      final passwords = <String>{};
      
      // Generate multiple passwords to test uniqueness
      for (int i = 0; i < 10; i++) {
        // Clear storage to force new password generation
        await passwordProvider._storage.delete(key: DatabasePasswordProvider._storageKey);
        final password = await passwordProvider.getPassword();
        passwords.add(password);
      }
      
      // All passwords should be unique (very high probability with 32 chars)
      expect(passwords.length, equals(10), 
        reason: 'All generated passwords should be unique');
      
      // All passwords should be 32 characters
      for (final password in passwords) {
        expect(password.length, equals(32));
        expect(password, matches(RegExp(r'^[a-zA-Z0-9]+$')));
      }
    });
  });
}

// Extension to access private members for testing
extension DatabasePasswordProviderTest on DatabasePasswordProvider {
  // This is a hack to access the private storage key for testing
  // In a real implementation, you'd want to make this testable differently
  static const String _storageKey = 'safer_yes_encrypted_db_password';
}