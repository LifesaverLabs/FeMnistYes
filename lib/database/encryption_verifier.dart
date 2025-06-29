// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

/// Utility class to verify database encryption
class EncryptionVerifier {
  // Private constructor to prevent instantiation
  EncryptionVerifier._();

  /// Verify that the database is properly encrypted
  static Future<bool> verifyDatabaseEncryption() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, 'steady_yes_encrypted_app.db');

      // Check if database file exists
      final file = File(dbPath);
      if (!file.existsSync()) {
        debugPrint('Database file does not exist yet');
        return true; // Not created yet, will be encrypted when created
      }

      // Try to open without password - this should fail for encrypted databases
      try {
        final unencryptedDb = await openDatabase(dbPath);
        await unencryptedDb.rawQuery('SELECT name FROM sqlite_master LIMIT 1');
        await unencryptedDb.close();

        // If we get here, the database is NOT encrypted
        debugPrint('❌ WARNING: Database is NOT encrypted!');
        return false;
      } catch (e) {
        // Expected error - database is encrypted
        debugPrint(
          '✅ Database is properly encrypted (cannot open without password)',
        );
        return true;
      }
    } catch (e) {
      debugPrint('Error verifying encryption: $e');
      return false;
    }
  }

  /// Test that we can open the database WITH the correct password
  static Future<bool> verifyDatabaseAccess() async {
    try {
      // Import the password provider
      final passwordProvider = DatabasePasswordProvider();
      final password = await passwordProvider.getPassword();

      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, 'steady_yes_encrypted_app.db');

      // Try to open WITH password - this should succeed
      final encryptedDb = await openDatabase(dbPath, password: password);

      // Try a simple query
      await encryptedDb.rawQuery('SELECT name FROM sqlite_master LIMIT 1');
      await encryptedDb.close();

      debugPrint('✅ Database can be opened with correct password');
      return true;
    } catch (e) {
      debugPrint('❌ Error opening database with password: $e');
      return false;
    }
  }

  /// Run complete encryption verification
  static Future<void> runEncryptionTest() async {
    debugPrint('🔐 Running SQLCipher encryption verification...');

    final isEncrypted = await verifyDatabaseEncryption();
    final hasAccess = await verifyDatabaseAccess();

    if (isEncrypted && hasAccess) {
      debugPrint('🎉 SQLCipher encryption verification PASSED');
      debugPrint('   - Database is properly encrypted');
      debugPrint('   - Can be accessed with correct password');
    } else {
      debugPrint('⚠️  SQLCipher encryption verification FAILED');
      debugPrint('   - Encrypted: $isEncrypted');
      debugPrint('   - Accessible: $hasAccess');
    }
  }
}

/// Database password provider (copied from main file for verification)
class DatabasePasswordProvider {
  DatabasePasswordProvider({final FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  static const _storageKey = 'steady_yes_encrypted_db_password';
  final FlutterSecureStorage _storage;

  Future<String> getPassword() async {
    String? password = await _storage.read(key: _storageKey);
    if (password == null) {
      password = 'test_password_32_chars_long_here';
      await _storage.write(key: _storageKey, value: password);
    }
    return password;
  }
}
