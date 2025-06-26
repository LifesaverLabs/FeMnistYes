// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

/// Partner verification model for tracking identity verification
class PartnerVerification {
  final int verificationId;
  final int partnerId;
  final VerificationType verificationType;
  final VerificationStatus verificationStatus;
  final Map<String, dynamic>? verificationData;
  final String? verifiedBy; // User ID who performed verification
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final String? verificationNotes;
  final DateTime createdAt;

  PartnerVerification({
    required this.verificationId,
    required this.partnerId,
    required this.verificationType,
    required this.verificationStatus,
    this.verificationData,
    this.verifiedBy,
    this.verifiedAt,
    this.expiresAt,
    this.verificationNotes,
    required this.createdAt,
  });

  /// Check if verification is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Check if verification is valid (approved and not expired)
  bool get isValid {
    return verificationStatus == VerificationStatus.approved && !isExpired;
  }

  /// Create from database PartnerVerification object
  factory PartnerVerification.fromDatabase(Map<String, dynamic> data) {
    return PartnerVerification(
      verificationId: data['verification_id'] as int,
      partnerId: data['partner_id'] as int,
      verificationType: VerificationType.values.firstWhere(
        (e) => e.name == data['verification_type'],
      ),
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == data['verification_status'],
      ),
      verificationData: data['verification_data'] != null
          ? jsonDecode(data['verification_data'] as String)
                as Map<String, dynamic>
          : null,
      verifiedBy: data['verified_by'] as String?,
      verifiedAt: data['verified_at'] != null
          ? DateTime.parse(data['verified_at'] as String)
          : null,
      expiresAt: data['expires_at'] != null
          ? DateTime.parse(data['expires_at'] as String)
          : null,
      verificationNotes: data['verification_notes'] as String?,
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }

  /// Convert to database map
  Map<String, dynamic> toDatabase() {
    return {
      'verification_id': verificationId,
      'partner_id': partnerId,
      'verification_type': verificationType.name,
      'verification_status': verificationStatus.name,
      'verification_data': verificationData != null
          ? jsonEncode(verificationData)
          : null,
      'verified_by': verifiedBy,
      'verified_at': verifiedAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'verification_notes': verificationNotes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  PartnerVerification copyWith({
    int? verificationId,
    int? partnerId,
    VerificationType? verificationType,
    VerificationStatus? verificationStatus,
    Map<String, dynamic>? verificationData,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? expiresAt,
    String? verificationNotes,
    DateTime? createdAt,
  }) {
    return PartnerVerification(
      verificationId: verificationId ?? this.verificationId,
      partnerId: partnerId ?? this.partnerId,
      verificationType: verificationType ?? this.verificationType,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationData: verificationData ?? this.verificationData,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Types of verification methods
enum VerificationType {
  photo, // Photo verification
  mutual, // Mutual verification between partners
  id, // Government ID verification
  social, // Social media verification
}

/// Verification status
enum VerificationStatus {
  pending, // Verification submitted, awaiting review
  approved, // Verification approved
  rejected, // Verification rejected
  expired, // Verification expired
}

/// Extension methods for verification types
extension VerificationTypeExtension on VerificationType {
  String get displayName {
    switch (this) {
      case VerificationType.photo:
        return 'Photo Verification';
      case VerificationType.mutual:
        return 'Mutual Verification';
      case VerificationType.id:
        return 'ID Verification';
      case VerificationType.social:
        return 'Social Media Verification';
    }
  }

  String get description {
    switch (this) {
      case VerificationType.photo:
        return 'Verify identity through photo matching';
      case VerificationType.mutual:
        return 'Both partners verify each other';
      case VerificationType.id:
        return 'Government-issued ID verification';
      case VerificationType.social:
        return 'Verification through social media profiles';
    }
  }
}

/// Extension methods for verification status
extension VerificationStatusExtension on VerificationStatus {
  String get displayName {
    switch (this) {
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.approved:
        return 'Approved';
      case VerificationStatus.rejected:
        return 'Rejected';
      case VerificationStatus.expired:
        return 'Expired';
    }
  }

  bool get isActive => this == VerificationStatus.approved;
  bool get isPending => this == VerificationStatus.pending;
  bool get isFinal =>
      this == VerificationStatus.approved ||
      this == VerificationStatus.rejected;
}
