// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';
import 'package:uuid/uuid.dart';

/// Just-in-time data-sharing consent (APP-310 FR-5): recorded at the
/// moment the cloud relay is toggled — granted on enable, withdrawn on
/// disable. This is the paper trail, not a second gate: the toggle works
/// regardless, and a recording failure only logs.
Future<void> recordDataSharingConsent({required final bool granted}) async {
  try {
    final database = await DriftDatabaseHelper.database;
    final userId = await database.getCurrentUserId();
    if (userId == null || userId.isEmpty) {
      return;
    }
    final repository = ConsentRepositoryImpl();
    final document = await repository.getCurrentDocument(
      ConsentTypeId.dataSharing,
    );
    if (document == null) {
      return;
    }
    await repository.recordConsent(
      UserConsent(
        consentId: const Uuid().v4(),
        userId: userId,
        documentId: document.documentId,
        action: granted ? ConsentAction.accepted : ConsentAction.withdrawn,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      ),
    );
  } catch (e) {
    debugPrint('JIT data-sharing consent skipped: $e');
  }
}
