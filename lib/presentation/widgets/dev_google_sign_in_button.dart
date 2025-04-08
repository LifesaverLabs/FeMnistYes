import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
    if (!kDebugMode) return;

    try {
      final googleUser = await GoogleSignIn().signInSilently();
      if (googleUser == null) {
        setState(() {
          _silentFailed = true;
          _isSigningIn = false;
        });
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed in silently with test Google account')),
        );
      }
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
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode || FirebaseAuth.instance.currentUser != null) {
      return const SizedBox.shrink();
    }

    if (_isSigningIn) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_silentFailed) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.login),
        label: const Text("Dev Google Sign-In"),
        onPressed: _manualSignIn,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
      );
    }

    return const SizedBox.shrink();
  }
}
