// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/features/user_consents/data/consent_default_documents.dart';
import 'package:safeword/features/user_consents/domain/consent_repository.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';

/// Decides whether a user's mandatory legal consents are current
/// (APP-310 FR-1) — the check the app was missing: the consent module
/// recorded acceptances, but nothing ever read them.
///
/// "Current" means: for each mandatory document type (terms & conditions
/// and privacy policy), the user's LATEST consent exists, was accepted,
/// and points at the CURRENT document — so publishing a new document
/// version automatically invalidates old acceptances, and a later
/// withdrawal shadows an earlier acceptance.
///
/// Age verification is deliberately not evaluated here: the onboarding
/// flow hard-blocks under-18 before a profile exists, and the users
/// table's age CHECK is the standing backstop.
///
/// The gate FAILS OPEN: any repository error logs and reports "current",
/// because a database hiccup must never brick app entry. (Legal-risk
/// tradeoff documented in docs/prd_legal_agreements.md.)
class ConsentGateService {
  ConsentGateService({required this.repository});

  final ConsentRepository repository;

  /// The document types whose acceptance gates the app.
  static const List<ConsentTypeId> gatedTypes = [
    ConsentTypeId.termsAndConditions,
    ConsentTypeId.privacyPolicy,
  ];

  /// True when every gated document has a current acceptance from
  /// [userId]; also seeds the default documents so pre-existing
  /// installs evaluate against real documents rather than nulls.
  Future<bool> mandatoryConsentsCurrent(final String userId) async {
    try {
      await _ensureDefaultDocuments();
      for (final typeId in gatedTypes) {
        final current = await repository.getCurrentDocument(typeId);
        if (current == null) {
          continue; // No document to consent to — nothing to gate on.
        }
        final consent = await repository.getUserConsent(userId, typeId);
        if (consent == null ||
            consent.action != ConsentAction.accepted ||
            consent.documentId != current.documentId) {
          return false;
        }
      }
      return true;
    } catch (e) {
      // Fail open: never brick app entry over a consent lookup.
      debugPrint('ConsentGateService failed open: $e');
      return true;
    }
  }

  /// Seeds the built-in default documents for any type that has none
  /// (same behavior as the onboarding bloc's initializer).
  Future<void> _ensureDefaultDocuments() async {
    for (final typeId in ConsentTypeId.values) {
      final existing = await repository.getCurrentDocument(typeId);
      if (existing == null) {
        await repository.saveDocument(
          ConsentDefaultDocuments.getDocument(typeId),
        );
      }
    }
  }
}
