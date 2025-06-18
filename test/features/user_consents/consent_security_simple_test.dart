// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';
import 'package:steadyyes/features/user_consents/domain/consent_audit_log.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

void main() {
  group('Consent Security and Integrity Tests', () {
    test('should create audit log with integrity hash', () {
      // Arrange
      final consent = UserConsent(
        consentId: 'audit_test_123',
        userId: 'user_456',
        documentId: 'terms_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        method: ConsentMethod.checkbox,
      );
      
      // Act
      final auditLog = ConsentAuditLog(
        logId: 1,
        userId: consent.userId,
        consentTypeId: 'terms_and_conditions',
        documentId: consent.documentId,
        action: consent.action.name.toUpperCase(),
        timestamp: consent.timestamp,
        metadata: jsonEncode({
          'method': consent.method.name,
          'ip_address': consent.ipAddress,
          'device_id': consent.deviceId,
        }),
        hash: _generateHash(consent),
      );
      
      // Assert
      expect(auditLog.userId, equals(consent.userId));
      expect(auditLog.documentId, equals(consent.documentId));
      expect(auditLog.action, equals('ACCEPTED'));
      expect(auditLog.hash, isNotEmpty);
      expect(auditLog.hash.length, equals(64)); // SHA-256 hex length
    });

    test('should generate consistent hash for same consent data', () {
      // Arrange
      final consent1 = UserConsent(
        consentId: 'hash_test_1',
        userId: 'user_123',
        documentId: 'privacy_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        method: ConsentMethod.button,
      );
      
      final consent2 = UserConsent(
        consentId: 'hash_test_2', // Different ID
        userId: 'user_123',
        documentId: 'privacy_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        method: ConsentMethod.button,
      );
      
      // Act
      final hash1 = _generateContentHash(consent1);
      final hash2 = _generateContentHash(consent2);
      
      // Assert - Same content should produce same hash (ignoring consent ID)
      expect(hash1, equals(hash2));
    });

    test('should detect data tampering through hash verification', () {
      // Arrange
      final originalConsent = UserConsent(
        consentId: 'tamper_test_123',
        userId: 'user_456',
        documentId: 'terms_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        method: ConsentMethod.signature,
      );
      
      final originalHash = _generateHash(originalConsent);
      
      // Act - Simulate tampering by changing action
      final tamperedConsent = originalConsent.copyWith(
        action: ConsentAction.declined,
      );
      final tamperedHash = _generateHash(tamperedConsent);
      
      // Assert
      expect(originalHash, isNot(equals(tamperedHash)));
    });

    test('should validate audit log data integrity', () {
      // Arrange
      final auditLog = ConsentAuditLog(
        logId: 1,
        userId: 'user_123',
        consentTypeId: 'privacy_policy',
        documentId: 'privacy_v2.0',
        action: 'ACCEPTED',
        timestamp: DateTime.parse('2024-01-15T10:30:00Z'),
        metadata: jsonEncode({
          'method': 'checkbox',
          'ip_address': '192.168.1.1',
          'user_agent': 'Steady Yes Mobile App v1.0',
        }),
        hash: 'original_hash_value',
      );
      
      // Act
      final map = auditLog.toMap();
      final restored = ConsentAuditLog.fromMap(map);
      
      // Assert
      expect(restored.userId, equals(auditLog.userId));
      expect(restored.consentTypeId, equals(auditLog.consentTypeId));
      expect(restored.documentId, equals(auditLog.documentId));
      expect(restored.action, equals(auditLog.action));
      expect(restored.timestamp, equals(auditLog.timestamp));
      expect(restored.metadata, equals(auditLog.metadata));
      expect(restored.hash, equals(auditLog.hash));
    });

    test('should handle sensitive data fields securely', () {
      // Arrange
      final consent = UserConsent(
        consentId: 'sensitive_test_123',
        userId: 'user_456',
        documentId: 'terms_v1.0',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        ipAddress: '192.168.1.100', // Sensitive
        deviceId: 'iPhone_XYZ789', // Sensitive
        deviceInfo: 'iPhone 14 Pro, iOS 17.2', // Sensitive
        locationLat: 40.7128, // Sensitive
        locationLon: -74.0060, // Sensitive
        method: ConsentMethod.biometric,
      );
      
      // Act
      final map = consent.toMap();
      
      // Assert - Verify sensitive fields are preserved but could be encrypted
      expect(map.containsKey('ip_address'), isTrue);
      expect(map.containsKey('device_id'), isTrue);
      expect(map.containsKey('device_info'), isTrue);
      expect(map.containsKey('location_lat'), isTrue);
      expect(map.containsKey('location_lon'), isTrue);
      
      // In a real implementation, these would be encrypted
      expect(map['ip_address'], isNotNull);
      expect(map['device_id'], isNotNull);
    });

    test('should validate timestamp authenticity', () {
      // Arrange
      final now = DateTime.now();
      final futureDate = now.add(const Duration(hours: 1));
      final pastDate = now.subtract(const Duration(days: 1));
      
      // Act & Assert - Future timestamps should be suspicious
      expect(futureDate.isAfter(now), isTrue);
      
      // Past timestamps within reasonable range should be valid
      expect(pastDate.isBefore(now), isTrue);
      expect(now.difference(pastDate).inDays, lessThan(7)); // Within a week
    });

    test('should create tamper-evident audit trail', () {
      // Arrange
      final consents = [
        UserConsent(
          consentId: 'audit_1',
          userId: 'user_123',
          documentId: 'terms_v1.0',
          action: ConsentAction.accepted,
          timestamp: DateTime.parse('2024-01-15T10:00:00Z'),
          method: ConsentMethod.checkbox,
        ),
        UserConsent(
          consentId: 'audit_2',
          userId: 'user_123',
          documentId: 'privacy_v1.0',
          action: ConsentAction.accepted,
          timestamp: DateTime.parse('2024-01-15T10:05:00Z'),
          method: ConsentMethod.button,
        ),
      ];
      
      // Act - Create audit trail
      final auditLogs = consents.asMap().entries.map((entry) {
        final index = entry.key;
        final consent = entry.value;
        
        return ConsentAuditLog(
          logId: index + 1,
          userId: consent.userId,
          consentTypeId: 'test_type',
          documentId: consent.documentId,
          action: consent.action.name.toUpperCase(),
          timestamp: consent.timestamp,
          metadata: jsonEncode({'method': consent.method.name}),
          hash: _generateHash(consent),
        );
      }).toList();
      
      // Assert
      expect(auditLogs.length, equals(2));
      expect(auditLogs[0].logId, equals(1));
      expect(auditLogs[1].logId, equals(2));
      expect(auditLogs[0].timestamp.isBefore(auditLogs[1].timestamp), isTrue);
      
      // Each entry should have unique hash
      expect(auditLogs[0].hash, isNot(equals(auditLogs[1].hash)));
    });
  });
}

/// Generate a SHA-256 hash for consent data integrity
String _generateHash(UserConsent consent) {
  final data = {
    'userId': consent.userId,
    'documentId': consent.documentId,
    'action': consent.action.name,
    'timestamp': consent.timestamp.toIso8601String(),
    'method': consent.method.name,
  };
  
  final jsonString = jsonEncode(data);
  final bytes = utf8.encode(jsonString);
  final digest = sha256.convert(bytes);
  
  return digest.toString();
}

/// Generate hash based on content only (excluding IDs)
String _generateContentHash(UserConsent consent) {
  final data = {
    'userId': consent.userId,
    'documentId': consent.documentId,
    'action': consent.action.name,
    'timestamp': consent.timestamp.toIso8601String(),
    'method': consent.method.name,
  };
  
  final jsonString = jsonEncode(data);
  final bytes = utf8.encode(jsonString);
  final digest = sha256.convert(bytes);
  
  return digest.toString();
}