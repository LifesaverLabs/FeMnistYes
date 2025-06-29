// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Project imports:
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';

/// Model representing a consent document version
class ConsentDocument {
  ConsentDocument({
    required this.documentId,
    required this.consentTypeId,
    required this.version,
    required this.title,
    required this.content,
    required this.effectiveDate,
    required this.createdAt,
    this.summary,
    this.isActive = true,
    this.requiresReConsent = false,
  });

  factory ConsentDocument.fromMap(final Map<String, dynamic> map) =>
      ConsentDocument(
        documentId: map['document_id'] as String,
        consentTypeId: ConsentTypeId.fromString(
          map['consent_type_id'] as String,
        ),
        version: map['version'] as String,
        title: map['title'] as String,
        content: map['content'] as String,
        summary: map['summary'] as String?,
        effectiveDate: DateTime.parse(map['effective_date'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
        isActive: (map['is_active'] as int) == 1,
        requiresReConsent: (map['requires_re_consent'] as int) == 1,
      );
  final String documentId;
  final ConsentTypeId consentTypeId;
  final String version;
  final String title;
  final String content;
  final String? summary;
  final DateTime effectiveDate;
  final DateTime createdAt;
  final bool isActive;
  final bool requiresReConsent;

  Map<String, dynamic> toMap() => {
    'document_id': documentId,
    'consent_type_id': consentTypeId.value,
    'version': version,
    'title': title,
    'content': content,
    'summary': summary,
    'effective_date': effectiveDate.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'is_active': isActive ? 1 : 0,
    'requires_re_consent': requiresReConsent ? 1 : 0,
  };
}
