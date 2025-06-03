import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:saferyes/features/user_consents/domain/user_consent.dart';
import 'package:saferyes/features/user_consents/domain/consent_repository.dart';
import 'package:saferyes/features/user_consents/data/consent_repository_impl.dart';
import 'package:saferyes/database/encrypted_db_helper.dart';

@GenerateMocks([], customMocks: [
  MockSpec<Database>(as: #MockConsentDatabase),
  MockSpec<EncryptedDatabaseHelper>(as: #MockConsentDbHelper),
])
void main() {
  group('Consent Recording Tests', () {
    late MockConsentDatabase mockDatabase;
    late MockConsentDbHelper mockDbHelper;
    late ConsentRepository repository;

    setUp(() {
      mockDatabase = MockConsentDatabase();
      mockDbHelper = MockConsentDbHelper();
      when(mockDbHelper.database).thenAnswer((_) async => mockDatabase);
      repository = ConsentRepositoryImpl(dbHelper: mockDbHelper);
    });

    test('should capture all required consent data fields', () async {
      // Arrange
      final consentData = UserConsent(
        consentId: 'test_consent_123',
        userId: 'user_456',
        documentId: 'doc_789',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        ipAddress: '192.168.1.1',
        deviceId: 'device_abc',
        deviceInfo: 'iPhone 14,iOS 17.0',
        locationLat: 37.7749,
        locationLon: -122.4194,
        method: ConsentMethod.checkbox,
      );

      // Act
      await repository.recordConsent(consentData);

      // Assert
      verify(mockDatabase.insert(
        'user_consents',
        argThat(allOf(
          containsPair('consent_id', 'test_consent_123'),
          containsPair('user_id', 'user_456'),
          containsPair('document_id', 'doc_789'),
          containsPair('action', 'ACCEPTED'),
          containsPair('ip_address', '192.168.1.1'),
          containsPair('device_id', 'device_abc'),
          containsPair('device_info', 'iPhone 14,iOS 17.0'),
          containsPair('location_lat', 37.7749),
          containsPair('location_lon', -122.4194),
          containsPair('method', 'CHECKBOX'),
        )),
      )).called(1);
    });

    test('should set sync status to PENDING for new consents', () async {
      // Arrange
      final consent = UserConsent(
        consentId: 'test_123',
        userId: 'user_123',
        documentId: 'doc_123',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.button,
      );

      // Act
      await repository.recordConsent(consent);

      // Assert
      verify(mockDatabase.insert(
        'user_consents',
        argThat(containsPair('sync_status', 'PENDING')),
      )).called(1);
    });

    test('should create immutable audit log entry', () async {
      // Arrange
      final consent = UserConsent(
        consentId: 'test_123',
        userId: 'user_123',
        documentId: 'doc_123',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.biometric,
      );

      when(mockDatabase.insert(any, any)).thenAnswer((_) async => 1);

      // Act
      await repository.recordConsent(consent);

      // Assert
      verify(mockDatabase.insert(
        'consent_audit_log',
        argThat(allOf(
          containsPair('user_id', 'user_123'),
          containsPair('action', 'ACCEPTED'),
          containsKey('hash'),
          containsKey('timestamp'),
        )),
      )).called(1);
    });

    test('should validate consent document exists before recording', () async {
      // Arrange
      final consent = UserConsent(
        consentId: 'test_123',
        userId: 'user_123',
        documentId: 'non_existent_doc',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      );

      when(mockDatabase.query(
        'consent_documents',
        where: 'document_id = ?',
        whereArgs: ['non_existent_doc'],
      )).thenAnswer((_) async => []);

      // Act & Assert
      expect(
        () => repository.recordConsent(consent),
        throwsA(isA<ConsentDocumentNotFoundError>()),
      );
    });

    test('should handle offline consent recording with queue', () async {
      // Arrange
      final consent = UserConsent(
        consentId: 'offline_consent_123',
        userId: 'user_123',
        documentId: 'doc_123',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.voice,
      );

      // Simulate offline mode
      repository.setOfflineMode(true);

      // Act
      await repository.recordConsent(consent);

      // Assert
      verify(mockDatabase.insert(
        'consent_sync_queue',
        argThat(containsPair('consent_id', 'offline_consent_123')),
      )).called(1);
    });
  });

  group('Consent Method Tests', () {
    test('should support all specified consent methods', () {
      // Arrange
      final methods = [
        ConsentMethod.checkbox,
        ConsentMethod.button,
        ConsentMethod.signature,
        ConsentMethod.voice,
        ConsentMethod.biometric,
        ConsentMethod.automatic,
      ];

      // Act & Assert
      for (final method in methods) {
        expect(method.toString(), isNotEmpty);
        expect(method.toDatabaseValue(), matches(RegExp(r'^[A-Z_]+$')));
      }
    });

    test('should validate biometric consent requires authentication', () async {
      // Arrange
      final repository = ConsentRepository();
      final consent = UserConsent(
        consentId: 'bio_consent_123',
        userId: 'user_123',
        documentId: 'doc_123',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.biometric,
      );

      // Mock biometric auth failure
      when(mockBiometricAuth.authenticate()).thenAnswer((_) async => false);

      // Act & Assert
      expect(
        () => repository.recordConsent(consent),
        throwsA(isA<BiometricAuthenticationRequiredError>()),
      );
    });
  });
}

// Mock classes and enums
class MockDatabase extends Mock implements Database {}
class MockBiometricAuth extends Mock implements BiometricAuth {}

enum ConsentAction { accepted, declined, withdrawn, expired }
enum ConsentMethod { checkbox, button, signature, voice, biometric, automatic }

class UserConsent {
  final String consentId;
  final String userId;
  final String documentId;
  final ConsentAction action;
  final DateTime timestamp;
  final String? ipAddress;
  final String? deviceId;
  final String? deviceInfo;
  final double? locationLat;
  final double? locationLon;
  final ConsentMethod method;

  UserConsent({
    required this.consentId,
    required this.userId,
    required this.documentId,
    required this.action,
    required this.timestamp,
    this.ipAddress,
    this.deviceId,
    this.deviceInfo,
    this.locationLat,
    this.locationLon,
    required this.method,
  });
}

class ConsentRepository {
  final Database? database;
  bool _offlineMode = false;

  ConsentRepository({this.database});

  Future<void> recordConsent(UserConsent consent) async {
    throw UnimplementedError();
  }

  void setOfflineMode(bool offline) {
    _offlineMode = offline;
  }
}

class ConsentDocumentNotFoundError extends Error {}
class BiometricAuthenticationRequiredError extends Error {}
class BiometricAuth {
  Future<bool> authenticate() async => throw UnimplementedError();
}

extension ConsentMethodExtension on ConsentMethod {
  String toDatabaseValue() {
    return toString().split('.').last.toUpperCase();
  }
}