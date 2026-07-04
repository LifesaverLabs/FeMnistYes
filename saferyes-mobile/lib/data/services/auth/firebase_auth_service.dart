// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:saferyes/data/services/auth/auth_service.dart';

/// Firebase-backed [AuthService] (auth continuity only — no app data is stored
/// in Firebase). Google + email/password are live; Apple needs the
/// `sign_in_with_apple` package (MANDATORY_INTEGRATION_SETUP §2). Device/cloud
/// only — validate on-device; the demo/tests use [LocalAuthService].
///
/// Follows the sibling `safeword-mobile` `AuthService` (google_sign_in 7.x:
/// `initialize()` → `authenticate()` → id-token credential).
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({final FirebaseAuth? auth, final GoogleSignIn? google})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AuthUser?> signInWithGoogle() async {
    try {
      await _google.initialize();
      final GoogleSignInAccount account = await _google.authenticate();
      final GoogleSignInAuthentication auth = account.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
      );
      final UserCredential result = await _auth.signInWithCredential(credential);
      return _map(result.user);
    } on Exception {
      return null;
    }
  }

  @override
  Future<AuthUser?> signInWithEmail({
    required final String email,
    required final String password,
    final String? displayName,
  }) async {
    final String trimmed = email.trim();
    try {
      UserCredential result;
      try {
        result = await _auth.signInWithEmailAndPassword(
          email: trimmed,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        // First-time sign-up on the onboarding email path.
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          result = await _auth.createUserWithEmailAndPassword(
            email: trimmed,
            password: password,
          );
        } else {
          rethrow;
        }
      }
      if (displayName != null && displayName.isNotEmpty) {
        await result.user?.updateDisplayName(displayName);
        await result.user?.reload();
      }
      return _map(_auth.currentUser);
    } on Exception {
      return null;
    }
  }

  @override
  Future<AuthUser?> signInWithApple() async {
    throw UnsupportedError(
      'Apple sign-in needs the sign_in_with_apple package → OAuth credential → '
      'signInWithCredential (MANDATORY_INTEGRATION_SETUP §2).',
    );
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _google.signOut();
    } on Exception {
      // Google may not have been used this session; ignore.
    }
  }

  AuthUser? _map(final User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
        );
}
