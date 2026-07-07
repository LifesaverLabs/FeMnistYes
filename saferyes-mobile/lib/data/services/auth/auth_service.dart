// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The signed-in account (identity only — no consent/journal data ever leaves
/// the device; Firebase is used for auth continuity alone).
class AuthUser {
  const AuthUser({required this.uid, required this.name, required this.email});

  final String uid;
  final String name;
  final String email;
}

/// Platform-free authentication seam (spec: Firebase is auth-only). Each sign-in
/// resolves to the [AuthUser] on success or null on cancel/failure. Injected so
/// onboarding is testable; the app supplies [LocalAuthService] for the demo or
/// `FirebaseAuthService` on device.
abstract interface class AuthService {
  /// The current account, or null when signed out.
  AuthUser? get currentUser;

  Future<AuthUser?> signInWithApple();

  Future<AuthUser?> signInWithGoogle();

  Future<AuthUser?> signInWithEmail({
    required final String email,
    required final String password,
    final String? displayName,
  });

  Future<void> signOut();

  /// Permanently deletes the signed-in account (delete-account flow). Never
  /// throws: providers that require a recent login fall back to signing out
  /// (the local data wipe is what protects the user; the cloud identity can
  /// be re-deleted on next sign-in).
  Future<void> deleteAccount();
}

/// Demo / offline implementation: creates a local profile with no cloud, and
/// never fails. Used until a Firebase-backed [AuthService] is wired at the
/// composition root (MANDATORY_INTEGRATION_SETUP §2).
class LocalAuthService implements AuthService {
  AuthUser? _current;
  int _seq = 0;

  @override
  AuthUser? get currentUser => _current;

  @override
  Future<AuthUser?> signInWithApple() async =>
      _set(name: 'You', email: 'you@icloud.com');

  @override
  Future<AuthUser?> signInWithGoogle() async =>
      _set(name: 'You', email: 'you@gmail.com');

  @override
  Future<AuthUser?> signInWithEmail({
    required final String email,
    required final String password,
    final String? displayName,
  }) async => _set(name: displayName ?? 'You', email: email);

  @override
  Future<void> signOut() async {
    _current = null;
  }

  @override
  Future<void> deleteAccount() async {
    _current = null;
  }

  AuthUser _set({required final String name, required final String email}) {
    _current = AuthUser(uid: 'local-${_seq++}', name: name, email: email);
    return _current!;
  }
}
