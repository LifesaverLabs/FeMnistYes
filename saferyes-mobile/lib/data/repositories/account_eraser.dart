// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart'
    show SecureStore;

/// The REAL delete-account: wipes every trace of the user from this phone
/// and revokes the cloud identity. Behind the biometric gate — this is the
/// destructive action the gate exists for.
///
/// Order matters: on-device data first (the privacy-critical part that must
/// never survive), then the cloud identity (best-effort — a provider that
/// demands a recent login falls back to sign-out; the account can be
/// re-deleted on next sign-in, and nothing sensitive lives in the cloud
/// beyond the identity itself).
///
/// Each step is isolated: one failing wipe never blocks the others.
class AccountEraser {
  AccountEraser({
    required final AppDatabase db,
    required final SecureStore secureStore,
    required final VoiceprintStore voiceprints,
    final AuthService? auth,
  }) : _db = db,
       _secureStore = secureStore,
       _voiceprints = voiceprints,
       _auth = auth;

  final AppDatabase _db;
  final SecureStore _secureStore;
  final VoiceprintStore _voiceprints;
  final AuthService? _auth;

  /// Erases everything. Never throws — deletion must run to the end even if
  /// one store misbehaves.
  Future<void> eraseAll() async {
    // 1. The encrypted database: settings (incl. the durable partner record,
    //    consents, journal/session prefs) and every sealed recording's
    //    metadata + ciphertext blob.
    await _step('database', _db.eraseEverything);
    // 2. Enrolled voiceprints (biometric data) — own AND partner's.
    await _step('voiceprints', _voiceprints.clear);
    // 3. Every keychain secret: pairing identity, couple session keys, the
    //    at-rest clip key (ciphertext without it is noise), backup + duress
    //    PINs, invite code.
    await _step('keychain', _secureStore.deleteAll);
    // 4. The cloud identity (best-effort, see class doc).
    final AuthService? auth = _auth;
    if (auth != null) {
      await _step('auth', auth.deleteAccount);
    }
  }

  Future<void> _step(final String name, final Future<void> Function() run) async {
    try {
      await run();
    } on Object catch (e) {
      debugPrint('[AccountEraser] $name wipe failed: $e');
    }
  }
}
