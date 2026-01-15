// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/partner_device.dart';

void main() {
  final createdAt = DateTime(2025, 1, 15, 10, 30, 0);
  final lastSeen = DateTime(2025, 1, 14, 15, 0, 0);
  final recentLastSeen = DateTime.now().subtract(const Duration(days: 5));
  final oldLastSeen = DateTime.now().subtract(const Duration(days: 60));

  group('DeviceType', () {
    group('values', () {
      test('has 3 device types', () {
        expect(DeviceType.values.length, 3);
      });

      test('contains bluetooth', () {
        expect(DeviceType.values, contains(DeviceType.bluetooth));
      });

      test('contains phone', () {
        expect(DeviceType.values, contains(DeviceType.phone));
      });

      test('contains wearable', () {
        expect(DeviceType.values, contains(DeviceType.wearable));
      });
    });
  });

  group('DeviceTypeExtension', () {
    group('displayName', () {
      test('bluetooth has correct display name', () {
        expect(DeviceType.bluetooth.displayName, 'Bluetooth Device');
      });

      test('phone has correct display name', () {
        expect(DeviceType.phone.displayName, 'Mobile Phone');
      });

      test('wearable has correct display name', () {
        expect(DeviceType.wearable.displayName, 'Wearable Device');
      });
    });

    group('icon', () {
      test('bluetooth has correct icon', () {
        expect(DeviceType.bluetooth.icon, '📡');
      });

      test('phone has correct icon', () {
        expect(DeviceType.phone.icon, '📱');
      });

      test('wearable has correct icon', () {
        expect(DeviceType.wearable.icon, '⌚');
      });
    });

    group('description', () {
      test('bluetooth has correct description', () {
        expect(
          DeviceType.bluetooth.description,
          'Bluetooth-enabled device for proximity detection',
        );
      });

      test('phone has correct description', () {
        expect(DeviceType.phone.description, "Partner's mobile phone");
      });

      test('wearable has correct description', () {
        expect(DeviceType.wearable.description, 'Smartwatch or fitness tracker');
      });
    });
  });

  group('TrustLevelExtension', () {
    group('trustLevelDescription', () {
      test('level 1 is New Device', () {
        expect(1.trustLevelDescription, 'New Device');
      });

      test('level 2 is Basic Trust', () {
        expect(2.trustLevelDescription, 'Basic Trust');
      });

      test('level 3 is Moderate Trust', () {
        expect(3.trustLevelDescription, 'Moderate Trust');
      });

      test('level 4 is High Trust', () {
        expect(4.trustLevelDescription, 'High Trust');
      });

      test('level 5 is Fully Trusted', () {
        expect(5.trustLevelDescription, 'Fully Trusted');
      });

      test('level 0 is Unknown', () {
        expect(0.trustLevelDescription, 'Unknown');
      });

      test('level 6 is Unknown', () {
        expect(6.trustLevelDescription, 'Unknown');
      });

      test('negative level is Unknown', () {
        expect((-1).trustLevelDescription, 'Unknown');
      });
    });

    group('trustLevelEmoji', () {
      test('level 1 has new emoji', () {
        expect(1.trustLevelEmoji, '🆕');
      });

      test('level 2 has check emoji', () {
        expect(2.trustLevelEmoji, '✅');
      });

      test('level 3 has lock emoji', () {
        expect(3.trustLevelEmoji, '🔒');
      });

      test('level 4 has shield emoji', () {
        expect(4.trustLevelEmoji, '🛡️');
      });

      test('level 5 has star emoji', () {
        expect(5.trustLevelEmoji, '⭐');
      });

      test('level 0 has question emoji', () {
        expect(0.trustLevelEmoji, '❓');
      });

      test('level 6 has question emoji', () {
        expect(6.trustLevelEmoji, '❓');
      });
    });
  });

  group('PartnerDevice', () {
    group('constructor', () {
      test('creates with required fields', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          createdAt: createdAt,
        );

        expect(device.deviceId, 1);
        expect(device.partnerId, 100);
        expect(device.deviceType, DeviceType.bluetooth);
        expect(device.deviceIdentifier, 'AA:BB:CC:DD:EE:FF');
        expect(device.createdAt, createdAt);
      });

      test('defaults trustLevel to 1', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          createdAt: createdAt,
        );

        expect(device.trustLevel, 1);
      });

      test('defaults isActive to true', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          createdAt: createdAt,
        );

        expect(device.isActive, true);
      });

      test('stores optional device name', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'device-uuid-123',
          deviceName: "Partner's iPhone",
          createdAt: createdAt,
        );

        expect(device.deviceName, "Partner's iPhone");
      });

      test('stores optional last seen', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          lastSeen: lastSeen,
          createdAt: createdAt,
        );

        expect(device.lastSeen, lastSeen);
      });

      test('can set trust level', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          trustLevel: 5,
          createdAt: createdAt,
        );

        expect(device.trustLevel, 5);
      });

      test('can set isActive to false', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          isActive: false,
          createdAt: createdAt,
        );

        expect(device.isActive, false);
      });
    });

    group('fromDatabase factory', () {
      test('creates device from database map', () {
        final data = {
          'device_id': 2,
          'partner_id': 200,
          'device_type': 'phone',
          'device_identifier': 'phone-uuid-456',
          'device_name': 'Samsung Galaxy',
          'trust_level': 3,
          'last_seen': '2025-01-14T15:00:00.000',
          'is_active': 1,
          'created_at': '2025-01-15T10:30:00.000',
        };

        final device = PartnerDevice.fromDatabase(data);

        expect(device.deviceId, 2);
        expect(device.partnerId, 200);
        expect(device.deviceType, DeviceType.phone);
        expect(device.deviceIdentifier, 'phone-uuid-456');
        expect(device.deviceName, 'Samsung Galaxy');
        expect(device.trustLevel, 3);
        expect(device.isActive, true);
      });

      test('handles inactive device', () {
        final data = {
          'device_id': 3,
          'partner_id': 300,
          'device_type': 'wearable',
          'device_identifier': 'watch-uuid-789',
          'device_name': null,
          'trust_level': 2,
          'last_seen': null,
          'is_active': 0,
          'created_at': '2025-01-15T10:30:00.000',
        };

        final device = PartnerDevice.fromDatabase(data);

        expect(device.isActive, false);
        expect(device.deviceName, isNull);
        expect(device.lastSeen, isNull);
      });

      test('parses all device types', () {
        for (final type in DeviceType.values) {
          final data = {
            'device_id': 1,
            'partner_id': 100,
            'device_type': type.name,
            'device_identifier': 'test-id',
            'device_name': null,
            'trust_level': 1,
            'last_seen': null,
            'is_active': 1,
            'created_at': '2025-01-15T10:30:00.000',
          };

          final device = PartnerDevice.fromDatabase(data);
          expect(device.deviceType, type);
        }
      });
    });

    group('toDatabase method', () {
      test('converts device to database map', () {
        final device = PartnerDevice(
          deviceId: 5,
          partnerId: 500,
          deviceType: DeviceType.wearable,
          deviceIdentifier: 'watch-xyz',
          deviceName: 'Apple Watch',
          trustLevel: 4,
          lastSeen: lastSeen,
          isActive: true,
          createdAt: createdAt,
        );

        final map = device.toDatabase();

        expect(map['device_id'], 5);
        expect(map['partner_id'], 500);
        expect(map['device_type'], 'wearable');
        expect(map['device_identifier'], 'watch-xyz');
        expect(map['device_name'], 'Apple Watch');
        expect(map['trust_level'], 4);
        expect(map['is_active'], 1);
      });

      test('converts inactive device to 0', () {
        final device = PartnerDevice(
          deviceId: 6,
          partnerId: 600,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          isActive: false,
          createdAt: createdAt,
        );

        final map = device.toDatabase();
        expect(map['is_active'], 0);
      });

      test('converts null last seen to null', () {
        final device = PartnerDevice(
          deviceId: 7,
          partnerId: 700,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          createdAt: createdAt,
        );

        final map = device.toDatabase();
        expect(map['last_seen'], isNull);
      });

      test('converts last seen to ISO8601 string', () {
        final device = PartnerDevice(
          deviceId: 8,
          partnerId: 800,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          lastSeen: lastSeen,
          createdAt: createdAt,
        );

        final map = device.toDatabase();
        expect(map['last_seen'], contains('2025-01-14'));
      });
    });

    group('isRecentlyActive getter', () {
      test('returns false when lastSeen is null', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          createdAt: createdAt,
        );

        expect(device.isRecentlyActive, false);
      });

      test('returns true when seen within 30 days', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          lastSeen: recentLastSeen,
          createdAt: createdAt,
        );

        expect(device.isRecentlyActive, true);
      });

      test('returns false when seen more than 30 days ago', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          lastSeen: oldLastSeen,
          createdAt: createdAt,
        );

        expect(device.isRecentlyActive, false);
      });

      test('returns true when seen exactly today', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          lastSeen: DateTime.now(),
          createdAt: createdAt,
        );

        expect(device.isRecentlyActive, true);
      });
    });

    group('trustPercentage getter', () {
      test('returns 20% for trust level 1', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          trustLevel: 1,
          createdAt: createdAt,
        );

        expect(device.trustPercentage, 20.0);
      });

      test('returns 40% for trust level 2', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          trustLevel: 2,
          createdAt: createdAt,
        );

        expect(device.trustPercentage, 40.0);
      });

      test('returns 60% for trust level 3', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          trustLevel: 3,
          createdAt: createdAt,
        );

        expect(device.trustPercentage, 60.0);
      });

      test('returns 80% for trust level 4', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          trustLevel: 4,
          createdAt: createdAt,
        );

        expect(device.trustPercentage, 80.0);
      });

      test('returns 100% for trust level 5', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'bt-device',
          trustLevel: 5,
          createdAt: createdAt,
        );

        expect(device.trustPercentage, 100.0);
      });
    });

    group('displayName getter', () {
      test('returns device name when set', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'abc123def456ghi789',
          deviceName: 'My Phone',
          createdAt: createdAt,
        );

        expect(device.displayName, 'My Phone');
      });

      test('returns formatted name when device name is null', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'AA:BB:CC:DD:EE:FF',
          createdAt: createdAt,
        );

        // displayName uses first 8 chars of identifier
        expect(device.displayName, 'Bluetooth Device (AA:BB:CC...)');
      });

      test('returns first 8 chars of identifier in fallback', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: '12345678901234567890',
          createdAt: createdAt,
        );

        expect(device.displayName, 'Mobile Phone (12345678...)');
      });

      test('uses device type display name in fallback', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.wearable,
          deviceIdentifier: 'watch-identifier-12345',
          createdAt: createdAt,
        );

        expect(device.displayName, contains('Wearable Device'));
      });
    });

    group('copyWith method', () {
      test('copies with new device name', () {
        final original = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          createdAt: createdAt,
        );

        final copied = original.copyWith(deviceName: 'New Phone Name');

        expect(copied.deviceName, 'New Phone Name');
        expect(copied.deviceId, original.deviceId);
      });

      test('copies with new trust level', () {
        final original = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          trustLevel: 1,
          createdAt: createdAt,
        );

        final copied = original.copyWith(trustLevel: 5);

        expect(copied.trustLevel, 5);
      });

      test('copies with new last seen', () {
        final newLastSeen = DateTime.now();
        final original = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          createdAt: createdAt,
        );

        final copied = original.copyWith(lastSeen: newLastSeen);

        expect(copied.lastSeen, newLastSeen);
      });

      test('copies with isActive false', () {
        final original = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'phone-id',
          isActive: true,
          createdAt: createdAt,
        );

        final copied = original.copyWith(isActive: false);

        expect(copied.isActive, false);
      });

      test('preserves all fields when copying with no changes', () {
        final original = PartnerDevice(
          deviceId: 10,
          partnerId: 1000,
          deviceType: DeviceType.wearable,
          deviceIdentifier: 'full-device-id',
          deviceName: 'Full Device',
          trustLevel: 4,
          lastSeen: lastSeen,
          isActive: true,
          createdAt: createdAt,
        );

        final copied = original.copyWith();

        expect(copied.deviceId, original.deviceId);
        expect(copied.partnerId, original.partnerId);
        expect(copied.deviceType, original.deviceType);
        expect(copied.deviceIdentifier, original.deviceIdentifier);
        expect(copied.deviceName, original.deviceName);
        expect(copied.trustLevel, original.trustLevel);
        expect(copied.lastSeen, original.lastSeen);
        expect(copied.isActive, original.isActive);
        expect(copied.createdAt, original.createdAt);
      });
    });

    group('device type scenarios', () {
      test('Flic button as bluetooth device', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'flic-button-mac',
          deviceName: 'Flic Button',
          trustLevel: 3,
          createdAt: createdAt,
        );

        expect(device.deviceType, DeviceType.bluetooth);
        expect(device.deviceName, 'Flic Button');
      });

      test('partner phone device', () {
        final device = PartnerDevice(
          deviceId: 2,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'partner-phone-uuid',
          deviceName: "Partner's iPhone 15",
          trustLevel: 5,
          createdAt: createdAt,
        );

        expect(device.deviceType, DeviceType.phone);
        expect(device.trustLevel, 5);
      });

      test('smartwatch as wearable', () {
        final device = PartnerDevice(
          deviceId: 3,
          partnerId: 100,
          deviceType: DeviceType.wearable,
          deviceIdentifier: 'apple-watch-uuid',
          deviceName: 'Apple Watch Series 9',
          createdAt: createdAt,
        );

        expect(device.deviceType, DeviceType.wearable);
      });
    });

    group('trust level scenarios', () {
      test('new device starts at level 1', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.bluetooth,
          deviceIdentifier: 'new-device',
          createdAt: createdAt,
        );

        expect(device.trustLevel, 1);
        expect(1.trustLevelDescription, 'New Device');
      });

      test('verified device at level 3', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'verified-phone',
          trustLevel: 3,
          createdAt: createdAt,
        );

        expect(device.trustLevel, 3);
        expect(device.trustPercentage, 60.0);
      });

      test('fully trusted device at level 5', () {
        final device = PartnerDevice(
          deviceId: 1,
          partnerId: 100,
          deviceType: DeviceType.phone,
          deviceIdentifier: 'trusted-phone',
          trustLevel: 5,
          createdAt: createdAt,
        );

        expect(device.trustLevel, 5);
        expect(device.trustPercentage, 100.0);
        expect(5.trustLevelDescription, 'Fully Trusted');
      });
    });

    group('round-trip serialization', () {
      test('toDatabase fromDatabase round-trip preserves data', () {
        final original = PartnerDevice(
          deviceId: 99,
          partnerId: 999,
          deviceType: DeviceType.wearable,
          deviceIdentifier: 'roundtrip-device',
          deviceName: 'Round Trip Watch',
          trustLevel: 3,
          lastSeen: lastSeen,
          isActive: true,
          createdAt: createdAt,
        );

        final map = original.toDatabase();
        final recreated = PartnerDevice.fromDatabase(map);

        expect(recreated.deviceId, original.deviceId);
        expect(recreated.partnerId, original.partnerId);
        expect(recreated.deviceType, original.deviceType);
        expect(recreated.deviceIdentifier, original.deviceIdentifier);
        expect(recreated.deviceName, original.deviceName);
        expect(recreated.trustLevel, original.trustLevel);
        expect(recreated.isActive, original.isActive);
      });
    });
  });
}
