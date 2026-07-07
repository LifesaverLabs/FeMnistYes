// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Firebase-backed [AuthService] (auth continuity only — no app data is stored
/// in Firebase). Google, email/password, and Apple are live (Apple via
/// `sign_in_with_apple` → nonce'd OAuth credential → `signInWithCredential`;
/// MANDATORY_INTEGRATION_SETUP §2). Device/cloud only — validate on-device; the
/// demo/tests use [LocalAuthService].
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
      final UserCredential result = await _auth.signInWithCredential(
        credential,
      );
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
    try {
      // Firebase requires a nonce: Apple signs the SHA-256 hash of a raw nonce
      // into the ID token, and Firebase re-checks it against the raw value we
      // pass back in the credential (replay protection).
      final String rawNonce = _generateNonce();
      final AuthorizationCredentialAppleID apple =
          await SignInWithApple.getAppleIDCredential(
            scopes: const <AppleIDAuthorizationScopes>[
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            nonce: _sha256(rawNonce),
          );
      final OAuthCredential credential = OAuthProvider(
        'apple.com',
      ).credential(idToken: apple.identityToken, rawNonce: rawNonce);
      final UserCredential result = await _auth.signInWithCredential(
        credential,
      );
      // Apple hands back the name ONLY on the first authorization; persist it
      // to the Firebase profile then so later sign-ins (name absent) still
      // resolve a display name via [_map].
      final String? appleName = _appleFullName(apple);
      if (appleName != null &&
          (result.user?.displayName == null ||
              result.user!.displayName!.isEmpty)) {
        await result.user?.updateDisplayName(appleName);
        await result.user?.reload();
      }
      return _map(_auth.currentUser);
    } on SignInWithAppleAuthorizationException catch (e) {
      // A user-cancelled sheet is a no-op (null), matching the Google flow.
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      return null;
    } on Exception {
      return null;
    }
  }

  /// Cryptographically-random raw nonce (unreserved URL chars) for the Apple
  /// sign-in / Firebase credential exchange.
  String _generateNonce([final int length = 32]) {
    const String charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final Random random = Random.secure();
    return List<String>.generate(
      length,
      (final _) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256(final String input) =>
      sha256.convert(utf8.encode(input)).toString();

  String? _appleFullName(final AuthorizationCredentialAppleID apple) {
    final String name = <String?>[apple.givenName, apple.familyName]
        .whereType<String>()
        .where((final part) => part.isNotEmpty)
        .join(' ')
        .trim();
    return name.isEmpty ? null : name;
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on Object {
      // requires-recent-login (or offline) — the local wipe still runs;
      // fall through to a plain sign-out so no session lingers.
    }
    await signOut();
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
