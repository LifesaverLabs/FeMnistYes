// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';

void main() {
  group('Consent Recording Tests', () {
    test('should create user consent with all required data fields', () {
      // Arrange
      final timestamp = DateTime.now();
      
      // Act
      final consent = UserConsent(
        consentId: 'test_consent_123',
        userId: 'user_456',
        documentId: 'doc_789',
        action: ConsentAction.accepted,
        timestamp: timestamp,
        ipAddress: '192.168.1.1',
        deviceId: 'device_abc',
        deviceInfo: 'iPhone 14,iOS 17.0',
        locationLat: 37.7749,
        locationLon: -122.4194,
        method: ConsentMethod.checkbox,
      );
      
      // Assert
      expect(consent.consentId, equals('test_consent_123'));
      expect(consent.userId, equals('user_456'));
      expect(consent.documentId, equals('doc_789'));
      expect(consent.action, equals(ConsentAction.accepted));
      expect(consent.timestamp, equals(timestamp));
      expect(consent.ipAddress, equals('192.168.1.1'));
      expect(consent.deviceId, equals('device_abc'));
      expect(consent.deviceInfo, equals('iPhone 14,iOS 17.0'));
      expect(consent.locationLat, equals(37.7749));
      expect(consent.locationLon, equals(-122.4194));
      expect(consent.method, equals(ConsentMethod.checkbox));
    });

    test('should handle optional fields in user consent', () {
      // Arrange & Act
      final consent = UserConsent(
        consentId: 'minimal_consent_123',
        userId: 'user_456',
        documentId: 'doc_789',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.button,
        // Optional fields not provided
      );
      
      // Assert
      expect(consent.consentId, equals('minimal_consent_123'));
      expect(consent.userId, equals('user_456'));
      expect(consent.action, equals(ConsentAction.accepted));
      expect(consent.method, equals(ConsentMethod.button));
      expect(consent.ipAddress, isNull);
      expect(consent.deviceId, isNull);
      expect(consent.deviceInfo, isNull);
      expect(consent.locationLat, isNull);
      expect(consent.locationLon, isNull);
    });

    test('should convert user consent to map for database storage', () {
      // Arrange
      final timestamp = DateTime.parse('2024-01-15T10:30:00Z');
      final consent = UserConsent(
        consentId: 'test_123',
        userId: 'user_456',
        documentId: 'doc_789',
        action: ConsentAction.accepted,
        timestamp: timestamp,
        ipAddress: '192.168.1.1',
        deviceId: 'device_abc',
        method: ConsentMethod.checkbox,
      );
      
      // Act
      final map = consent.toMap();
      
      // Assert
      expect(map['consent_id'], equals('test_123'));
      expect(map['user_id'], equals('user_456'));
      expect(map['document_id'], equals('doc_789'));
      expect(map['action'], equals('ACCEPTED'));
      expect(map['timestamp'], equals('2024-01-15T10:30:00.000Z'));
      expect(map['ip_address'], equals('192.168.1.1'));
      expect(map['device_id'], equals('device_abc'));
      expect(map['method'], equals('CHECKBOX'));
    });

    test('should create user consent from database map', () {
      // Arrange
      final map = {
        'consent_id': 'test_123',
        'user_id': 'user_456',
        'document_id': 'doc_789',
        'action': 'DECLINED',
        'timestamp': '2024-01-15T10:30:00.000Z',
        'ip_address': '192.168.1.1',
        'device_id': 'device_abc',
        'device_info': 'iPhone 14,iOS 17.0',
        'location_lat': 37.7749,
        'location_lon': -122.4194,
        'method': 'VOICE',
        'sync_status': 'PENDING',
        'sync_attempts': 0,
        'created_at_local': '2024-01-15T10:30:00.000Z',
      };
      
      // Act
      final consent = UserConsent.fromMap(map);
      
      // Assert
      expect(consent.consentId, equals('test_123'));
      expect(consent.userId, equals('user_456'));
      expect(consent.documentId, equals('doc_789'));
      expect(consent.action, equals(ConsentAction.declined));
      expect(consent.timestamp, equals(DateTime.parse('2024-01-15T10:30:00.000Z')));
      expect(consent.ipAddress, equals('192.168.1.1'));
      expect(consent.deviceId, equals('device_abc'));
      expect(consent.deviceInfo, equals('iPhone 14,iOS 17.0'));
      expect(consent.locationLat, equals(37.7749));
      expect(consent.locationLon, equals(-122.4194));
      expect(consent.method, equals(ConsentMethod.voice));
    });

    test('should handle different consent actions', () {
      final actions = [
        ConsentAction.accepted,
        ConsentAction.declined,
        ConsentAction.withdrawn,
        ConsentAction.expired,
      ];
      
      for (final action in actions) {
        // Act
        final consent = UserConsent(
          consentId: 'test_${action.name}',
          userId: 'user_123',
          documentId: 'doc_456',
          action: action,
          timestamp: DateTime.now(),
          method: ConsentMethod.checkbox,
        );
        
        // Assert
        expect(consent.action, equals(action));
        
        // Test serialization
        final map = consent.toMap();
        final restored = UserConsent.fromMap(map);
        expect(restored.action, equals(action));
      }
    });

    test('should handle different consent methods', () {
      final methods = [
        ConsentMethod.checkbox,
        ConsentMethod.button,
        ConsentMethod.signature,
        ConsentMethod.voice,
        ConsentMethod.biometric,
        ConsentMethod.automatic,
      ];
      
      for (final method in methods) {
        // Act
        final consent = UserConsent(
          consentId: 'test_${method.name}',
          userId: 'user_123',
          documentId: 'doc_456',
          action: ConsentAction.accepted,
          timestamp: DateTime.now(),
          method: method,
        );
        
        // Assert
        expect(consent.method, equals(method));
        
        // Test serialization
        final map = consent.toMap();
        final restored = UserConsent.fromMap(map);
        expect(restored.method, equals(method));
      }
    });

    test('should validate consent data integrity', () {
      // Arrange
      final originalConsent = UserConsent(
        consentId: 'integrity_test_123',
        userId: 'user_456',
        documentId: 'terms_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        ipAddress: '192.168.1.100',
        deviceId: 'iPhone_ABC123',
        deviceInfo: 'iPhone 14 Pro, iOS 17.2',
        locationLat: 40.7128,
        locationLon: -74.0060,
        method: ConsentMethod.biometric,
      );
      
      // Act - Round trip through serialization
      final map = originalConsent.toMap();
      final restoredConsent = UserConsent.fromMap(map);
      
      // Assert - All fields should match exactly
      expect(restoredConsent.consentId, equals(originalConsent.consentId));
      expect(restoredConsent.userId, equals(originalConsent.userId));
      expect(restoredConsent.documentId, equals(originalConsent.documentId));
      expect(restoredConsent.action, equals(originalConsent.action));
      expect(restoredConsent.timestamp, equals(originalConsent.timestamp));
      expect(restoredConsent.ipAddress, equals(originalConsent.ipAddress));
      expect(restoredConsent.deviceId, equals(originalConsent.deviceId));
      expect(restoredConsent.deviceInfo, equals(originalConsent.deviceInfo));
      expect(restoredConsent.locationLat, equals(originalConsent.locationLat));
      expect(restoredConsent.locationLon, equals(originalConsent.locationLon));
      expect(restoredConsent.method, equals(originalConsent.method));
    });
  });
}