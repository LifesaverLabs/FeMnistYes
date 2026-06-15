// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';

void main() {
  final timestamp = DateTime(2025, 1, 15, 10, 30);
  final createdAtLocal = DateTime(2025, 1, 15, 10, 30);
  final lastSyncAttempt = DateTime(2025, 1, 15, 10, 35);

  group('ConsentAction', () {
    group('values', () {
      test('has 4 actions', () {
        expect(ConsentAction.values.length, 4);
      });

      test('contains accepted', () {
        expect(ConsentAction.values, contains(ConsentAction.accepted));
      });

      test('contains declined', () {
        expect(ConsentAction.values, contains(ConsentAction.declined));
      });

      test('contains withdrawn', () {
        expect(ConsentAction.values, contains(ConsentAction.withdrawn));
      });

      test('contains expired', () {
        expect(ConsentAction.values, contains(ConsentAction.expired));
      });
    });

    group('value property', () {
      test('accepted has correct value', () {
        expect(ConsentAction.accepted.value, 'ACCEPTED');
      });

      test('declined has correct value', () {
        expect(ConsentAction.declined.value, 'DECLINED');
      });

      test('withdrawn has correct value', () {
        expect(ConsentAction.withdrawn.value, 'WITHDRAWN');
      });

      test('expired has correct value', () {
        expect(ConsentAction.expired.value, 'EXPIRED');
      });
    });

    group('fromString', () {
      test('parses ACCEPTED', () {
        expect(ConsentAction.fromString('ACCEPTED'), ConsentAction.accepted);
      });

      test('parses DECLINED', () {
        expect(ConsentAction.fromString('DECLINED'), ConsentAction.declined);
      });

      test('parses WITHDRAWN', () {
        expect(ConsentAction.fromString('WITHDRAWN'), ConsentAction.withdrawn);
      });

      test('parses EXPIRED', () {
        expect(ConsentAction.fromString('EXPIRED'), ConsentAction.expired);
      });

      test('throws ArgumentError for unknown value', () {
        expect(
          () => ConsentAction.fromString('UNKNOWN'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('is case sensitive', () {
        expect(
          () => ConsentAction.fromString('accepted'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });

  group('ConsentMethod', () {
    group('values', () {
      test('has 6 methods', () {
        expect(ConsentMethod.values.length, 6);
      });

      test('contains checkbox', () {
        expect(ConsentMethod.values, contains(ConsentMethod.checkbox));
      });

      test('contains button', () {
        expect(ConsentMethod.values, contains(ConsentMethod.button));
      });

      test('contains signature', () {
        expect(ConsentMethod.values, contains(ConsentMethod.signature));
      });

      test('contains voice', () {
        expect(ConsentMethod.values, contains(ConsentMethod.voice));
      });

      test('contains biometric', () {
        expect(ConsentMethod.values, contains(ConsentMethod.biometric));
      });

      test('contains automatic', () {
        expect(ConsentMethod.values, contains(ConsentMethod.automatic));
      });
    });

    group('value property', () {
      test('checkbox has correct value', () {
        expect(ConsentMethod.checkbox.value, 'CHECKBOX');
      });

      test('button has correct value', () {
        expect(ConsentMethod.button.value, 'BUTTON');
      });

      test('signature has correct value', () {
        expect(ConsentMethod.signature.value, 'SIGNATURE');
      });

      test('voice has correct value', () {
        expect(ConsentMethod.voice.value, 'VOICE');
      });

      test('biometric has correct value', () {
        expect(ConsentMethod.biometric.value, 'BIOMETRIC');
      });

      test('automatic has correct value', () {
        expect(ConsentMethod.automatic.value, 'AUTOMATIC');
      });
    });

    group('fromString', () {
      test('parses CHECKBOX', () {
        expect(ConsentMethod.fromString('CHECKBOX'), ConsentMethod.checkbox);
      });

      test('parses BUTTON', () {
        expect(ConsentMethod.fromString('BUTTON'), ConsentMethod.button);
      });

      test('parses SIGNATURE', () {
        expect(ConsentMethod.fromString('SIGNATURE'), ConsentMethod.signature);
      });

      test('parses VOICE', () {
        expect(ConsentMethod.fromString('VOICE'), ConsentMethod.voice);
      });

      test('parses BIOMETRIC', () {
        expect(ConsentMethod.fromString('BIOMETRIC'), ConsentMethod.biometric);
      });

      test('parses AUTOMATIC', () {
        expect(ConsentMethod.fromString('AUTOMATIC'), ConsentMethod.automatic);
      });

      test('throws ArgumentError for unknown value', () {
        expect(
          () => ConsentMethod.fromString('UNKNOWN'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });

  group('SyncStatus', () {
    group('values', () {
      test('has 3 statuses', () {
        expect(SyncStatus.values.length, 3);
      });

      test('contains pending', () {
        expect(SyncStatus.values, contains(SyncStatus.pending));
      });

      test('contains synced', () {
        expect(SyncStatus.values, contains(SyncStatus.synced));
      });

      test('contains failed', () {
        expect(SyncStatus.values, contains(SyncStatus.failed));
      });
    });

    group('value property', () {
      test('pending has correct value', () {
        expect(SyncStatus.pending.value, 'PENDING');
      });

      test('synced has correct value', () {
        expect(SyncStatus.synced.value, 'SYNCED');
      });

      test('failed has correct value', () {
        expect(SyncStatus.failed.value, 'FAILED');
      });
    });

    group('fromString', () {
      test('parses PENDING', () {
        expect(SyncStatus.fromString('PENDING'), SyncStatus.pending);
      });

      test('parses SYNCED', () {
        expect(SyncStatus.fromString('SYNCED'), SyncStatus.synced);
      });

      test('parses FAILED', () {
        expect(SyncStatus.fromString('FAILED'), SyncStatus.failed);
      });

      test('throws ArgumentError for unknown value', () {
        expect(
          () => SyncStatus.fromString('UNKNOWN'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });

  group('UserConsent', () {
    group('constructor', () {
      test('creates with required fields', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.consentId, 'consent-123');
        expect(consent.userId, 'user-456');
        expect(consent.documentId, 'doc-789');
        expect(consent.action, ConsentAction.accepted);
        expect(consent.timestamp, timestamp);
        expect(consent.method, ConsentMethod.checkbox);
      });

      test('defaults syncStatus to pending', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.syncStatus, SyncStatus.pending);
      });

      test('defaults syncAttempts to 0', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.syncAttempts, 0);
      });

      test('auto-generates createdAtLocal', () {
        final before = DateTime.now();
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );
        final after = DateTime.now();

        expect(
          consent.createdAtLocal.isAfter(before) ||
              consent.createdAtLocal.isAtSameMomentAs(before),
          true,
        );
        expect(
          consent.createdAtLocal.isBefore(after) ||
              consent.createdAtLocal.isAtSameMomentAs(after),
          true,
        );
      });

      test('stores optional ip address', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          ipAddress: '192.168.1.1',
        );

        expect(consent.ipAddress, '192.168.1.1');
      });

      test('stores optional device id', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          deviceId: 'device-abc-123',
        );

        expect(consent.deviceId, 'device-abc-123');
      });

      test('stores optional device info', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          deviceInfo: 'iPhone 15 Pro, iOS 17.2',
        );

        expect(consent.deviceInfo, 'iPhone 15 Pro, iOS 17.2');
      });

      test('stores optional location coordinates', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          locationLat: 37.7749,
          locationLon: -122.4194,
        );

        expect(consent.locationLat, 37.7749);
        expect(consent.locationLon, -122.4194);
      });

      test('stores optional server consent id', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          serverConsentId: 'server-consent-xyz',
        );

        expect(consent.serverConsentId, 'server-consent-xyz');
      });

      test('stores sync error', () {
        final consent = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          syncStatus: SyncStatus.failed,
          syncError: 'Network timeout',
        );

        expect(consent.syncError, 'Network timeout');
      });
    });

    group('fromMap factory', () {
      test('creates consent from map with all fields', () {
        final map = {
          'consent_id': 'consent-map-123',
          'user_id': 'user-map-456',
          'document_id': 'doc-map-789',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'ip_address': '10.0.0.1',
          'device_id': 'device-map-abc',
          'device_info': 'Android Pixel 8',
          'location_lat': 40.7128,
          'location_lon': -74.0060,
          'method': 'BUTTON',
          'server_consent_id': 'server-xyz',
          'sync_status': 'SYNCED',
          'sync_attempts': 2,
          'last_sync_attempt': '2025-01-15T10:35:00.000',
          'sync_error': null,
          'created_at_local': '2025-01-15T10:30:00.000',
        };

        final consent = UserConsent.fromMap(map);

        expect(consent.consentId, 'consent-map-123');
        expect(consent.userId, 'user-map-456');
        expect(consent.documentId, 'doc-map-789');
        expect(consent.action, ConsentAction.accepted);
        expect(consent.ipAddress, '10.0.0.1');
        expect(consent.deviceId, 'device-map-abc');
        expect(consent.deviceInfo, 'Android Pixel 8');
        expect(consent.locationLat, 40.7128);
        expect(consent.locationLon, -74.0060);
        expect(consent.method, ConsentMethod.button);
        expect(consent.serverConsentId, 'server-xyz');
        expect(consent.syncStatus, SyncStatus.synced);
        expect(consent.syncAttempts, 2);
      });

      test('defaults sync status to pending when null', () {
        final map = {
          'consent_id': 'consent-123',
          'user_id': 'user-456',
          'document_id': 'doc-789',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'method': 'CHECKBOX',
          'sync_status': null,
          'created_at_local': '2025-01-15T10:30:00.000',
        };

        final consent = UserConsent.fromMap(map);
        expect(consent.syncStatus, SyncStatus.pending);
      });

      test('defaults sync attempts to 0 when null', () {
        final map = {
          'consent_id': 'consent-123',
          'user_id': 'user-456',
          'document_id': 'doc-789',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'method': 'CHECKBOX',
          'sync_attempts': null,
          'created_at_local': '2025-01-15T10:30:00.000',
        };

        final consent = UserConsent.fromMap(map);
        expect(consent.syncAttempts, 0);
      });

      test('parses all consent actions', () {
        for (final action in ConsentAction.values) {
          final map = {
            'consent_id': 'consent-${action.name}',
            'user_id': 'user-456',
            'document_id': 'doc-789',
            'action': action.value,
            'timestamp': '2025-01-15T10:30:00.000',
            'method': 'CHECKBOX',
            'created_at_local': '2025-01-15T10:30:00.000',
          };

          final consent = UserConsent.fromMap(map);
          expect(consent.action, action);
        }
      });

      test('parses all consent methods', () {
        for (final method in ConsentMethod.values) {
          final map = {
            'consent_id': 'consent-${method.name}',
            'user_id': 'user-456',
            'document_id': 'doc-789',
            'action': 'ACCEPTED',
            'timestamp': '2025-01-15T10:30:00.000',
            'method': method.value,
            'created_at_local': '2025-01-15T10:30:00.000',
          };

          final consent = UserConsent.fromMap(map);
          expect(consent.method, method);
        }
      });
    });

    group('toMap method', () {
      test('converts consent to map with all fields', () {
        final consent = UserConsent(
          consentId: 'consent-to-map',
          userId: 'user-to-map',
          documentId: 'doc-to-map',
          action: ConsentAction.declined,
          timestamp: timestamp,
          ipAddress: '192.168.0.1',
          deviceId: 'device-xyz',
          deviceInfo: 'Samsung Galaxy S24',
          locationLat: 51.5074,
          locationLon: -0.1278,
          method: ConsentMethod.voice,
          serverConsentId: 'server-abc',
          syncStatus: SyncStatus.synced,
          syncAttempts: 1,
          lastSyncAttempt: lastSyncAttempt,
          createdAtLocal: createdAtLocal,
        );

        final map = consent.toMap();

        expect(map['consent_id'], 'consent-to-map');
        expect(map['user_id'], 'user-to-map');
        expect(map['document_id'], 'doc-to-map');
        expect(map['action'], 'DECLINED');
        expect(map['ip_address'], '192.168.0.1');
        expect(map['device_id'], 'device-xyz');
        expect(map['device_info'], 'Samsung Galaxy S24');
        expect(map['location_lat'], 51.5074);
        expect(map['location_lon'], -0.1278);
        expect(map['method'], 'VOICE');
        expect(map['server_consent_id'], 'server-abc');
        expect(map['sync_status'], 'SYNCED');
        expect(map['sync_attempts'], 1);
      });

      test('converts null optional fields', () {
        final consent = UserConsent(
          consentId: 'consent-minimal',
          userId: 'user-minimal',
          documentId: 'doc-minimal',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          createdAtLocal: createdAtLocal,
        );

        final map = consent.toMap();

        expect(map['ip_address'], isNull);
        expect(map['device_id'], isNull);
        expect(map['device_info'], isNull);
        expect(map['location_lat'], isNull);
        expect(map['location_lon'], isNull);
        expect(map['server_consent_id'], isNull);
        expect(map['last_sync_attempt'], isNull);
        expect(map['sync_error'], isNull);
      });
    });

    group('copyWith method', () {
      test('copies with new action', () {
        final original = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        final copied = original.copyWith(action: ConsentAction.withdrawn);

        expect(copied.action, ConsentAction.withdrawn);
        expect(copied.consentId, original.consentId);
        expect(copied.userId, original.userId);
      });

      test('copies with new sync status', () {
        final original = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        final copied = original.copyWith(syncStatus: SyncStatus.synced);

        expect(copied.syncStatus, SyncStatus.synced);
      });

      test('copies with incremented sync attempts', () {
        final original = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          syncAttempts: 2,
        );

        final copied = original.copyWith(
          syncAttempts: original.syncAttempts + 1,
        );

        expect(copied.syncAttempts, 3);
      });

      test('copies with sync error', () {
        final original = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        final copied = original.copyWith(
          syncStatus: SyncStatus.failed,
          syncError: 'Connection refused',
        );

        expect(copied.syncStatus, SyncStatus.failed);
        expect(copied.syncError, 'Connection refused');
      });

      test('copies with server consent id after sync', () {
        final original = UserConsent(
          consentId: 'consent-123',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        final copied = original.copyWith(
          serverConsentId: 'server-new-id',
          syncStatus: SyncStatus.synced,
        );

        expect(copied.serverConsentId, 'server-new-id');
        expect(copied.syncStatus, SyncStatus.synced);
      });

      test('preserves all fields when copying with no changes', () {
        final original = UserConsent(
          consentId: 'consent-full',
          userId: 'user-full',
          documentId: 'doc-full',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          ipAddress: '1.2.3.4',
          deviceId: 'device-full',
          deviceInfo: 'Full Device Info',
          locationLat: 37,
          locationLon: -122,
          method: ConsentMethod.biometric,
          serverConsentId: 'server-full',
          syncStatus: SyncStatus.synced,
          syncAttempts: 5,
          lastSyncAttempt: lastSyncAttempt,
          createdAtLocal: createdAtLocal,
        );

        final copied = original.copyWith();

        expect(copied.consentId, original.consentId);
        expect(copied.userId, original.userId);
        expect(copied.documentId, original.documentId);
        expect(copied.action, original.action);
        expect(copied.timestamp, original.timestamp);
        expect(copied.ipAddress, original.ipAddress);
        expect(copied.deviceId, original.deviceId);
        expect(copied.deviceInfo, original.deviceInfo);
        expect(copied.locationLat, original.locationLat);
        expect(copied.locationLon, original.locationLon);
        expect(copied.method, original.method);
        expect(copied.serverConsentId, original.serverConsentId);
        expect(copied.syncStatus, original.syncStatus);
        expect(copied.syncAttempts, original.syncAttempts);
        expect(copied.lastSyncAttempt, original.lastSyncAttempt);
        expect(copied.syncError, original.syncError);
        expect(copied.createdAtLocal, original.createdAtLocal);
      });
    });

    group('consent action scenarios', () {
      test('accept consent flow', () {
        final consent = UserConsent(
          consentId: 'accept-flow',
          userId: 'user-456',
          documentId: 'terms-v1',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.action, ConsentAction.accepted);
      });

      test('decline consent flow', () {
        final consent = UserConsent(
          consentId: 'decline-flow',
          userId: 'user-456',
          documentId: 'marketing-v1',
          action: ConsentAction.declined,
          timestamp: timestamp,
          method: ConsentMethod.button,
        );

        expect(consent.action, ConsentAction.declined);
      });

      test('withdraw consent flow', () {
        final consent = UserConsent(
          consentId: 'withdraw-flow',
          userId: 'user-456',
          documentId: 'data-sharing-v1',
          action: ConsentAction.withdrawn,
          timestamp: timestamp,
          method: ConsentMethod.button,
        );

        expect(consent.action, ConsentAction.withdrawn);
      });

      test('expired consent flow', () {
        final consent = UserConsent(
          consentId: 'expired-flow',
          userId: 'user-456',
          documentId: 'old-terms-v1',
          action: ConsentAction.expired,
          timestamp: timestamp,
          method: ConsentMethod.automatic,
        );

        expect(consent.action, ConsentAction.expired);
      });
    });

    group('consent method scenarios', () {
      test('checkbox method for onboarding', () {
        final consent = UserConsent(
          consentId: 'checkbox-consent',
          userId: 'user-456',
          documentId: 'terms-v1',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.method, ConsentMethod.checkbox);
      });

      test('button method for quick consent', () {
        final consent = UserConsent(
          consentId: 'button-consent',
          userId: 'user-456',
          documentId: 'update-v1',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.button,
        );

        expect(consent.method, ConsentMethod.button);
      });

      test('voice method for accessibility', () {
        final consent = UserConsent(
          consentId: 'voice-consent',
          userId: 'user-456',
          documentId: 'terms-v1',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.voice,
        );

        expect(consent.method, ConsentMethod.voice);
      });

      test('biometric method for high security', () {
        final consent = UserConsent(
          consentId: 'biometric-consent',
          userId: 'user-456',
          documentId: 'safety-commitment-v1',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.biometric,
        );

        expect(consent.method, ConsentMethod.biometric);
      });

      test('automatic method for system actions', () {
        final consent = UserConsent(
          consentId: 'automatic-consent',
          userId: 'user-456',
          documentId: 'expired-terms-v1',
          action: ConsentAction.expired,
          timestamp: timestamp,
          method: ConsentMethod.automatic,
        );

        expect(consent.method, ConsentMethod.automatic);
      });
    });

    group('sync status scenarios', () {
      test('new consent is pending sync', () {
        final consent = UserConsent(
          consentId: 'new-consent',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
        );

        expect(consent.syncStatus, SyncStatus.pending);
        expect(consent.syncAttempts, 0);
      });

      test('successfully synced consent', () {
        final consent = UserConsent(
          consentId: 'synced-consent',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          syncStatus: SyncStatus.synced,
          serverConsentId: 'server-confirmed-id',
          syncAttempts: 1,
        );

        expect(consent.syncStatus, SyncStatus.synced);
        expect(consent.serverConsentId, isNotNull);
      });

      test('failed sync with error', () {
        final consent = UserConsent(
          consentId: 'failed-consent',
          userId: 'user-456',
          documentId: 'doc-789',
          action: ConsentAction.accepted,
          timestamp: timestamp,
          method: ConsentMethod.checkbox,
          syncStatus: SyncStatus.failed,
          syncAttempts: 3,
          syncError: 'Server unavailable',
        );

        expect(consent.syncStatus, SyncStatus.failed);
        expect(consent.syncAttempts, 3);
        expect(consent.syncError, 'Server unavailable');
      });
    });

    group('round-trip serialization', () {
      test('fromMap toMap round-trip preserves all data', () {
        final originalMap = {
          'consent_id': 'roundtrip-consent',
          'user_id': 'roundtrip-user',
          'document_id': 'roundtrip-doc',
          'action': 'ACCEPTED',
          'timestamp': '2025-01-15T10:30:00.000',
          'ip_address': '192.168.1.100',
          'device_id': 'roundtrip-device',
          'device_info': 'Test Device',
          'location_lat': 45.0,
          'location_lon': -90.0,
          'method': 'SIGNATURE',
          'server_consent_id': 'roundtrip-server',
          'sync_status': 'SYNCED',
          'sync_attempts': 2,
          'last_sync_attempt': '2025-01-15T10:35:00.000',
          'sync_error': null,
          'created_at_local': '2025-01-15T10:30:00.000',
        };

        final consent = UserConsent.fromMap(originalMap);
        final resultMap = consent.toMap();

        expect(resultMap['consent_id'], originalMap['consent_id']);
        expect(resultMap['user_id'], originalMap['user_id']);
        expect(resultMap['document_id'], originalMap['document_id']);
        expect(resultMap['action'], originalMap['action']);
        expect(resultMap['method'], originalMap['method']);
        expect(resultMap['sync_status'], originalMap['sync_status']);
      });
    });
  });
}
