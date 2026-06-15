// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/consent_audit_log.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';

void main() {
  final timestamp = DateTime(2025, 1, 15, 10, 30);

  group('ConsentAuditLog', () {
    group('constructor', () {
      test('creates with required fields', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
        );

        expect(log.userId, 'user-123');
        expect(log.consentTypeId, 'terms_and_conditions');
        expect(log.documentId, 'doc-456');
        expect(log.action, 'ACCEPTED');
        expect(log.timestamp, timestamp);
        expect(log.hash, 'abc123hash');
      });

      test('defaults syncStatus to pending', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
        );

        expect(log.syncStatus, SyncStatus.pending);
      });

      test('stores optional log id', () {
        final log = ConsentAuditLog(
          logId: 1,
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
        );

        expect(log.logId, 1);
      });

      test('handles null log id', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
        );

        expect(log.logId, isNull);
      });

      test('stores optional metadata', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
          metadata: '{"ip": "192.168.1.1", "device": "iPhone"}',
        );

        expect(log.metadata, contains('ip'));
        expect(log.metadata, contains('device'));
      });

      test('stores optional server log id', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
          serverLogId: 'server-log-xyz',
        );

        expect(log.serverLogId, 'server-log-xyz');
      });

      test('can set syncStatus', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'abc123hash',
          syncStatus: SyncStatus.synced,
        );

        expect(log.syncStatus, SyncStatus.synced);
      });
    });

    group('fromMap factory', () {
      test('creates log from map with all fields', () {
        final map = {
          'log_id': 10,
          'user_id': 'user-map-123',
          'consent_type_id': 'privacy_policy',
          'document_id': 'doc-map-456',
          'action': 'DECLINED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': '{"reason": "privacy concerns"}',
          'hash': 'map-hash-abc',
          'server_log_id': 'server-map-log',
          'sync_status': 'SYNCED',
        };

        final log = ConsentAuditLog.fromMap(map);

        expect(log.logId, 10);
        expect(log.userId, 'user-map-123');
        expect(log.consentTypeId, 'privacy_policy');
        expect(log.documentId, 'doc-map-456');
        expect(log.action, 'DECLINED');
        expect(log.metadata, contains('reason'));
        expect(log.hash, 'map-hash-abc');
        expect(log.serverLogId, 'server-map-log');
        expect(log.syncStatus, SyncStatus.synced);
      });

      test('handles null log id', () {
        final map = {
          'log_id': null,
          'user_id': 'user-123',
          'consent_type_id': 'terms_and_conditions',
          'document_id': 'doc-456',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': null,
          'hash': 'test-hash',
          'server_log_id': null,
          'sync_status': null,
        };

        final log = ConsentAuditLog.fromMap(map);

        expect(log.logId, isNull);
        expect(log.syncStatus, SyncStatus.pending);
      });

      test('handles null metadata', () {
        final map = {
          'log_id': 1,
          'user_id': 'user-123',
          'consent_type_id': 'terms_and_conditions',
          'document_id': 'doc-456',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': null,
          'hash': 'test-hash',
          'server_log_id': null,
          'sync_status': 'PENDING',
        };

        final log = ConsentAuditLog.fromMap(map);

        expect(log.metadata, isNull);
      });

      test('handles null server log id', () {
        final map = {
          'log_id': 1,
          'user_id': 'user-123',
          'consent_type_id': 'terms_and_conditions',
          'document_id': 'doc-456',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': null,
          'hash': 'test-hash',
          'server_log_id': null,
          'sync_status': 'PENDING',
        };

        final log = ConsentAuditLog.fromMap(map);

        expect(log.serverLogId, isNull);
      });

      test('parses all sync statuses', () {
        for (final status in SyncStatus.values) {
          final map = {
            'log_id': 1,
            'user_id': 'user-123',
            'consent_type_id': 'terms_and_conditions',
            'document_id': 'doc-456',
            'action': 'ACCEPTED',
            'timestamp': '2025-01-15T10:30:00.000',
            'metadata': null,
            'hash': 'test-hash',
            'server_log_id': null,
            'sync_status': status.value,
          };

          final log = ConsentAuditLog.fromMap(map);
          expect(log.syncStatus, status);
        }
      });

      test('defaults to pending when sync_status is null', () {
        final map = {
          'log_id': 1,
          'user_id': 'user-123',
          'consent_type_id': 'terms_and_conditions',
          'document_id': 'doc-456',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': null,
          'hash': 'test-hash',
          'server_log_id': null,
          'sync_status': null,
        };

        final log = ConsentAuditLog.fromMap(map);
        expect(log.syncStatus, SyncStatus.pending);
      });
    });

    group('toMap method', () {
      test('converts log to map with all fields', () {
        final log = ConsentAuditLog(
          logId: 20,
          userId: 'user-to-map',
          consentTypeId: 'age_verification',
          documentId: 'doc-to-map',
          action: 'WITHDRAWN',
          timestamp: timestamp,
          metadata: '{"withdrawn_at": "2025-01-15"}',
          hash: 'to-map-hash',
          serverLogId: 'server-to-map',
          syncStatus: SyncStatus.synced,
        );

        final map = log.toMap();

        expect(map['log_id'], 20);
        expect(map['user_id'], 'user-to-map');
        expect(map['consent_type_id'], 'age_verification');
        expect(map['document_id'], 'doc-to-map');
        expect(map['action'], 'WITHDRAWN');
        expect(map['metadata'], contains('withdrawn_at'));
        expect(map['hash'], 'to-map-hash');
        expect(map['server_log_id'], 'server-to-map');
        expect(map['sync_status'], 'SYNCED');
      });

      test('excludes log id when null', () {
        final log = ConsentAuditLog(
          userId: 'user-no-id',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-no-id',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'no-id-hash',
        );

        final map = log.toMap();

        expect(map.containsKey('log_id'), false);
      });

      test('includes null metadata', () {
        final log = ConsentAuditLog(
          logId: 1,
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'test-hash',
        );

        final map = log.toMap();

        expect(map['metadata'], isNull);
      });

      test('includes null server log id', () {
        final log = ConsentAuditLog(
          logId: 1,
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'test-hash',
        );

        final map = log.toMap();

        expect(map['server_log_id'], isNull);
      });

      test('converts timestamp to ISO8601 string', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: DateTime(2025, 6, 15, 14, 30, 45),
          hash: 'test-hash',
        );

        final map = log.toMap();

        expect(map['timestamp'], contains('2025-06-15'));
      });
    });

    group('action scenarios', () {
      test('accepted action', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'accepted-hash',
        );

        expect(log.action, 'ACCEPTED');
      });

      test('declined action', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'marketing_communications',
          documentId: 'doc-456',
          action: 'DECLINED',
          timestamp: timestamp,
          hash: 'declined-hash',
        );

        expect(log.action, 'DECLINED');
      });

      test('withdrawn action', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'data_sharing',
          documentId: 'doc-456',
          action: 'WITHDRAWN',
          timestamp: timestamp,
          hash: 'withdrawn-hash',
        );

        expect(log.action, 'WITHDRAWN');
      });

      test('expired action', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-old',
          action: 'EXPIRED',
          timestamp: timestamp,
          hash: 'expired-hash',
        );

        expect(log.action, 'EXPIRED');
      });
    });

    group('consent type id scenarios', () {
      test('terms and conditions', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'terms-hash',
        );

        expect(log.consentTypeId, 'terms_and_conditions');
      });

      test('privacy policy', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'privacy_policy',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'privacy-hash',
        );

        expect(log.consentTypeId, 'privacy_policy');
      });

      test('age verification', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'age_verification',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'age-hash',
        );

        expect(log.consentTypeId, 'age_verification');
      });

      test('marketing communications', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'marketing_communications',
          documentId: 'doc-456',
          action: 'DECLINED',
          timestamp: timestamp,
          hash: 'marketing-hash',
        );

        expect(log.consentTypeId, 'marketing_communications');
      });

      test('data sharing', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'data_sharing',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'data-hash',
        );

        expect(log.consentTypeId, 'data_sharing');
      });

      test('research participation', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'research_participation',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'research-hash',
        );

        expect(log.consentTypeId, 'research_participation');
      });

      test('safety commitment', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'safety_commitment',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'safety-hash',
        );

        expect(log.consentTypeId, 'safety_commitment');
      });
    });

    group('sync status scenarios', () {
      test('new log is pending sync', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'pending-hash',
        );

        expect(log.syncStatus, SyncStatus.pending);
      });

      test('synced log has server id', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'synced-hash',
          serverLogId: 'server-confirmed',
          syncStatus: SyncStatus.synced,
        );

        expect(log.syncStatus, SyncStatus.synced);
        expect(log.serverLogId, isNotNull);
      });

      test('failed sync', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'failed-hash',
          syncStatus: SyncStatus.failed,
        );

        expect(log.syncStatus, SyncStatus.failed);
      });
    });

    group('metadata scenarios', () {
      test('JSON metadata with device info', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'device-hash',
          metadata:
              '{"device": "iPhone 15 Pro", "os": "iOS 17.2", "app_version": "1.0.0"}',
        );

        expect(log.metadata, contains('device'));
        expect(log.metadata, contains('os'));
        expect(log.metadata, contains('app_version'));
      });

      test('JSON metadata with location', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'location-hash',
          metadata: '{"lat": 37.7749, "lon": -122.4194}',
        );

        expect(log.metadata, contains('lat'));
        expect(log.metadata, contains('lon'));
      });

      test('JSON metadata with reason for withdrawal', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'marketing_communications',
          documentId: 'doc-456',
          action: 'WITHDRAWN',
          timestamp: timestamp,
          hash: 'withdrawal-hash',
          metadata:
              '{"reason": "No longer interested", "method": "settings_page"}',
        );

        expect(log.metadata, contains('reason'));
        expect(log.metadata, contains('method'));
      });
    });

    group('hash scenarios', () {
      test('hash for integrity verification', () {
        final log = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'sha256-abc123def456',
        );

        expect(log.hash.isNotEmpty, true);
      });

      test('different logs have different hashes', () {
        final log1 = ConsentAuditLog(
          userId: 'user-123',
          consentTypeId: 'terms_and_conditions',
          documentId: 'doc-456',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'hash-log-1',
        );

        final log2 = ConsentAuditLog(
          userId: 'user-456',
          consentTypeId: 'privacy_policy',
          documentId: 'doc-789',
          action: 'ACCEPTED',
          timestamp: timestamp,
          hash: 'hash-log-2',
        );

        expect(log1.hash, isNot(equals(log2.hash)));
      });
    });

    group('round-trip serialization', () {
      test('fromMap toMap round-trip preserves all data', () {
        final originalMap = {
          'log_id': 100,
          'user_id': 'roundtrip-user',
          'consent_type_id': 'data_sharing',
          'document_id': 'roundtrip-doc',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'metadata': '{"key": "value"}',
          'hash': 'roundtrip-hash',
          'server_log_id': 'roundtrip-server',
          'sync_status': 'SYNCED',
        };

        final log = ConsentAuditLog.fromMap(originalMap);
        final resultMap = log.toMap();

        expect(resultMap['log_id'], originalMap['log_id']);
        expect(resultMap['user_id'], originalMap['user_id']);
        expect(resultMap['consent_type_id'], originalMap['consent_type_id']);
        expect(resultMap['document_id'], originalMap['document_id']);
        expect(resultMap['action'], originalMap['action']);
        expect(resultMap['metadata'], originalMap['metadata']);
        expect(resultMap['hash'], originalMap['hash']);
        expect(resultMap['server_log_id'], originalMap['server_log_id']);
        expect(resultMap['sync_status'], originalMap['sync_status']);
      });

      test('constructor toMap fromMap round-trip preserves data', () {
        final original = ConsentAuditLog(
          logId: 200,
          userId: 'constructor-user',
          consentTypeId: 'safety_commitment',
          documentId: 'constructor-doc',
          action: 'DECLINED',
          timestamp: timestamp,
          metadata: '{"test": true}',
          hash: 'constructor-hash',
          serverLogId: 'constructor-server',
          syncStatus: SyncStatus.failed,
        );

        final map = original.toMap();
        final recreated = ConsentAuditLog.fromMap(map);

        expect(recreated.logId, original.logId);
        expect(recreated.userId, original.userId);
        expect(recreated.consentTypeId, original.consentTypeId);
        expect(recreated.documentId, original.documentId);
        expect(recreated.action, original.action);
        expect(recreated.metadata, original.metadata);
        expect(recreated.hash, original.hash);
        expect(recreated.serverLogId, original.serverLogId);
        expect(recreated.syncStatus, original.syncStatus);
      });
    });
  });
}
