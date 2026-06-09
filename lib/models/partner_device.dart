// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

/// Partner device model for tracking trusted devices
class PartnerDevice {
  PartnerDevice({
    required this.deviceId,
    required this.partnerId,
    required this.deviceType,
    required this.deviceIdentifier,
    required this.createdAt,
    this.deviceName,
    this.trustLevel = 1,
    this.lastSeen,
    this.isActive = true,
  });

  /// Create from database PartnerDevice object
  factory PartnerDevice.fromDatabase(final Map<String, dynamic> data) =>
      PartnerDevice(
        deviceId: data['device_id'] as int,
        partnerId: data['partner_id'] as int,
        deviceType: DeviceType.values.firstWhere(
          (final e) => e.name == data['device_type'],
        ),
        deviceIdentifier: data['device_identifier'] as String,
        deviceName: data['device_name'] as String?,
        trustLevel: data['trust_level'] as int,
        lastSeen: data['last_seen'] != null
            ? DateTime.parse(data['last_seen'] as String)
            : null,
        isActive: data['is_active'] == 1,
        createdAt: DateTime.parse(data['created_at'] as String),
      );
  final int deviceId;
  final int partnerId;
  final DeviceType deviceType;
  final String deviceIdentifier; // MAC address, device UUID, etc.
  final String? deviceName;
  final int trustLevel; // 1-5, higher is more trusted
  final DateTime? lastSeen;
  final bool isActive;
  final DateTime createdAt;

  /// Check if device was seen recently (within last 30 days)
  bool get isRecentlyActive {
    if (lastSeen == null) {
      return false;
    }
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return lastSeen!.isAfter(thirtyDaysAgo);
  }

  /// Get trust level as percentage
  double get trustPercentage => (trustLevel / 5.0) * 100;

  /// Get device display name
  String get displayName {
    if (deviceName != null) {
      return deviceName!;
    }
    // User-entered identifiers can be arbitrarily short.
    final shortId = deviceIdentifier.length <= 8
        ? deviceIdentifier
        : '${deviceIdentifier.substring(0, 8)}...';
    return '${deviceType.displayName} ($shortId)';
  }

  /// Convert to database map
  Map<String, dynamic> toDatabase() => {
    'device_id': deviceId,
    'partner_id': partnerId,
    'device_type': deviceType.name,
    'device_identifier': deviceIdentifier,
    'device_name': deviceName,
    'trust_level': trustLevel,
    'last_seen': lastSeen?.toIso8601String(),
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  /// Create a copy with updated fields
  PartnerDevice copyWith({
    final int? deviceId,
    final int? partnerId,
    final DeviceType? deviceType,
    final String? deviceIdentifier,
    final String? deviceName,
    final int? trustLevel,
    final DateTime? lastSeen,
    final bool? isActive,
    final DateTime? createdAt,
  }) => PartnerDevice(
    deviceId: deviceId ?? this.deviceId,
    partnerId: partnerId ?? this.partnerId,
    deviceType: deviceType ?? this.deviceType,
    deviceIdentifier: deviceIdentifier ?? this.deviceIdentifier,
    deviceName: deviceName ?? this.deviceName,
    trustLevel: trustLevel ?? this.trustLevel,
    lastSeen: lastSeen ?? this.lastSeen,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
}

/// Types of devices that can be associated with a partner
enum DeviceType {
  bluetooth, // Bluetooth device (e.g., Flic button)
  phone, // Mobile phone
  wearable, // Wearable device (smartwatch, fitness tracker)
}

/// Extension methods for device types
extension DeviceTypeExtension on DeviceType {
  String get displayName {
    switch (this) {
      case DeviceType.bluetooth:
        return 'Bluetooth Device';
      case DeviceType.phone:
        return 'Mobile Phone';
      case DeviceType.wearable:
        return 'Wearable Device';
    }
  }

  String get icon {
    switch (this) {
      case DeviceType.bluetooth:
        return '📡';
      case DeviceType.phone:
        return '📱';
      case DeviceType.wearable:
        return '⌚';
    }
  }

  String get description {
    switch (this) {
      case DeviceType.bluetooth:
        return 'Bluetooth-enabled device for proximity detection';
      case DeviceType.phone:
        return "Partner's mobile phone";
      case DeviceType.wearable:
        return 'Smartwatch or fitness tracker';
    }
  }
}

/// Trust level descriptions
extension TrustLevelExtension on int {
  String get trustLevelDescription {
    switch (this) {
      case 1:
        return 'New Device';
      case 2:
        return 'Basic Trust';
      case 3:
        return 'Moderate Trust';
      case 4:
        return 'High Trust';
      case 5:
        return 'Fully Trusted';
      default:
        return 'Unknown';
    }
  }

  String get trustLevelEmoji {
    switch (this) {
      case 1:
        return '🆕';
      case 2:
        return '✅';
      case 3:
        return '🔒';
      case 4:
        return '🛡️';
      case 5:
        return '⭐';
      default:
        return '❓';
    }
  }
}
