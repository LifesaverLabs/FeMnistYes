// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// The subject id legal consents are recorded under BEFORE a profile
/// exists (APP-310 FR-2).
///
/// Age verification and document acceptance must precede any profile
/// data collection, but the real user id is only minted when the
/// profile row is created. So onboarding consents are keyed to this
/// provisional id (a UUID persisted across restarts, so a user who
/// kills the app mid-onboarding isn't asked twice), and
/// the consent re-key step moves them to the real user.
class ProvisionalConsentSubject {
  /// SharedPreferences key holding the provisional id.
  static const String storageKey = 'onboarding_consent_subject_id';

  /// Returns the provisional id, minting and persisting one if needed.
  Future<String> obtain() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(storageKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final minted = 'prov-${const Uuid().v4()}';
    await prefs.setString(storageKey, minted);
    return minted;
  }

  /// The current provisional id, or null when none was minted.
  Future<String?> peek() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(storageKey);
  }

  /// Forgets the provisional id (after re-keying to the real user).
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
