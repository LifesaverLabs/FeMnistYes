// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/database/drift_database_helper.dart';
import 'package:safeword/features/user_consents/domain/provisional_consent_subject.dart';

/// Moves consents recorded under the provisional onboarding subject id
/// to the real user once the profile row exists (APP-310 FR-2).
///
/// Called from the onboarding cubit right after user creation. Fully
/// guarded: a failure here logs and never blocks onboarding completion —
/// the consents remain under the provisional id and the splash
/// gatekeeper's re-consent path is the backstop.
Future<void> rekeyConsentsAfterProfileCreated() async {
  try {
    final subject = ProvisionalConsentSubject();
    final provisionalId = await subject.peek();
    if (provisionalId == null || provisionalId.isEmpty) {
      return; // Nothing was recorded pre-profile.
    }
    final database = await DriftDatabaseHelper.database;
    final realUserId = await database.getCurrentUserId();
    if (realUserId == null || realUserId.isEmpty) {
      return; // No profile yet — keep the provisional rows as-is.
    }
    await DriftDatabaseHelper.reassignUserConsents(
      fromUserId: provisionalId,
      toUserId: realUserId,
    );
    await subject.clear();
    debugPrint('Consent re-key: $provisionalId -> $realUserId');
  } catch (e) {
    debugPrint('Consent re-key skipped (will retry via splash gate): $e');
  }
}
