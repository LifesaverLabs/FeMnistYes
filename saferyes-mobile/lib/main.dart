// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:saferyes/app.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/auth/firebase_auth_service.dart';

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

  runApp(SaferYesApp(authService: authService));
}
