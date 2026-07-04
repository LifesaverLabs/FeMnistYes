// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:saferyes/app.dart';
import 'package:saferyes/data/db/connection.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/auth/firebase_auth_service.dart';
import 'package:saferyes/data/services/listening/sherpa_listening_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';

/// Device entry point: wires the real platform implementations. Widget tests
/// construct [SaferYesApp] directly and get the simulated/local fallbacks.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is auth-only. If it isn't configured yet (see
  // MANDATORY_INTEGRATION_SETUP §2) the app degrades to an on-device profile.
  AuthService authService = LocalAuthService();
  try {
    await Firebase.initializeApp();
    authService = FirebaseAuthService();
  } on Exception {
    // No Firebase config — keep the local fallback.
  }

  // Real QR pairing crypto backed by the platform keychain/keystore.
  const SecureStore secureStore = FlutterSecureStore();
  final QrPairingService qrPairingService = QrPairingService(
    keys: EcdhKeyService(store: secureStore),
    store: secureStore,
  );

  // On-device SQLCipher-encrypted settings store. If it can't be opened, run
  // without persistence rather than block launch.
  SettingsStore? settingsStore;
  try {
    settingsStore = SettingsStore(await openEncryptedAppDatabase());
  } on Exception {
    settingsStore = null;
  }

  runApp(
    SaferYesApp(
      authService: authService,
      // Real on-device safeword detection (needs `mise run models` + mic
      // permission) and real Face ID / fingerprint confirmation.
      listeningService: SherpaListeningService(),
      biometricAuthenticator: LocalAuthAuthenticator(),
      qrPairingService: qrPairingService,
      settingsStore: settingsStore,
    ),
  );
}
