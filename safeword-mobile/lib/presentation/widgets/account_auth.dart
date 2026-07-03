// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:firebase_auth/firebase_auth.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AccountAuthWidget extends StatefulWidget {
  const AccountAuthWidget({super.key, this.onSignedIn});
  final void Function(String idToken)? onSignedIn;

  @override
  State<AccountAuthWidget> createState() => _AccountAuthWidgetState();
}

class _AccountAuthWidgetState extends State<AccountAuthWidget> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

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

      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final idToken = await userCred.user?.getIdToken();

      if (idToken != null && widget.onSignedIn != null) {
        widget.onSignedIn!(idToken);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _signInWithEmail() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final userCred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final idToken = await userCred.user?.getIdToken();

      if (idToken != null && widget.onSignedIn != null) {
        widget.onSignedIn!(idToken);
      }
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Authentication error.');
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(final String message) {
    setState(() => _error = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(final BuildContext context) => Center(
    child: Card(
      elevation: 8,
      margin: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Sign In', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _signInWithEmail,
                icon: const Icon(Icons.email),
                label: const Text('Sign in with Email'),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(),
            ),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _loading ? null : _signInWithGoogle,
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: const Text('Sign in with Google'),
              ),
            ),

            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: CircularProgressIndicator(),
              ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    ),
  );
}
