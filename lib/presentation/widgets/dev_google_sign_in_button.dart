// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:firebase_auth/firebase_auth.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class DevGoogleSignInButton extends StatefulWidget {
  const DevGoogleSignInButton({super.key});

  @override
  State<DevGoogleSignInButton> createState() => _DevGoogleSignInButtonState();
}

class _DevGoogleSignInButtonState extends State<DevGoogleSignInButton> {
  bool _isSigningIn = true;
  bool _silentFailed = false;

  @override
  void initState() {
    super.initState();
    _attemptSilentSignIn();
  }

  Future<void> _attemptSilentSignIn() async {
    if (!kDebugMode) {
      return;
    }

    try {
      final googleSignIn = GoogleSignIn.instance;

      // Initialize GoogleSignIn if not already initialized
      await googleSignIn.initialize();

      // Attempt lightweight authentication (replaces signInSilently in v7.0+)
      await googleSignIn.attemptLightweightAuthentication();

      // Check if we're signed in by listening to authentication events
      // For simplicity, we'll just mark silent sign-in as failed and let user click button
      setState(() {
        _silentFailed = true;
        _isSigningIn = false;
      });
    } catch (e) {
      debugPrint('Silent sign-in failed: $e');
      setState(() {
        _silentFailed = true;
        _isSigningIn = false;
      });
    }
  }

  Future<void> _manualSignIn() async {
    try {
      final googleSignIn = GoogleSignIn.instance;

      // Initialize GoogleSignIn if not already initialized
      await googleSignIn.initialize();

      // Authenticate with Google (replaces signIn() in v7.0+)
      final googleUser = await googleSignIn.authenticate();

      // Get authentication tokens (v7.0+ only returns idToken)
      final googleAuth = googleUser.authentication;

      // For Firebase, we only need the idToken
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed in with test Google account')),
        );
      }
    } catch (e) {
      debugPrint('Manual sign-in failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Sign-in failed: $e')));
      }
    }
  }

  @override
  Widget build(final BuildContext context) {
    if (!kDebugMode || FirebaseAuth.instance.currentUser != null) {
      return const SizedBox.shrink();
    }

    if (_isSigningIn) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_silentFailed) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.login),
        label: const Text('Dev Google Sign-In'),
        onPressed: _manualSignIn,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
      );
    }

    return const SizedBox.shrink();
  }
}
