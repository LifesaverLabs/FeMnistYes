// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final String baseUrl =
      'https://saferyes-api-995449297107.us-central1.run.app/api/';

  Future<String?> signInWithGoogle() async {
    try {
      // Initialize GoogleSignIn if not already initialized
      await _googleSignIn.initialize();

      // Authenticate with Google (replaces signIn() in v7.0+)
      final googleUser = await _googleSignIn.authenticate();

      // Get authentication tokens (v7.0+ only returns idToken)
      final googleAuth = googleUser.authentication;

      // For Firebase, we only need the idToken
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      return await userCred.user?.getIdToken();
    } on FirebaseAuthException {
      // print('Google sign-in error: ${e.message}');
      return null;
    }
  }

  Future<String?> signInWithEmail(
    final String email,
    final String password,
  ) async {
    try {
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return await userCred.user?.getIdToken();
    } on FirebaseAuthException {
      // print('Email sign-in error: ${e.message}');
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  Future<String?> getIdToken() async {
    final user = _auth.currentUser;
    return user?.getIdToken();
  }

  Future<http.Response> authorizedGet(final String url) async {
    try {
      final token = await getIdToken();
      if (token == null) {
        throw Exception('User not signed in');
      }

      // print('🛰️ Making authorized GET to: $url');
      // print('🔐 Token (first 40 chars): ${token.substring(0, 40)}...');

      final response = await http.get(
        Uri.parse('$baseUrl$url'),
        headers: {'Authorization': 'Bearer $token'},
      );

      // print('📡 Status: ${response.statusCode}');
      // print('📡 Headers: ${response.headers}');
      // print('📡 Body: ${response.body}');

      return response;
    } catch (e) {
      // print('🚨 Authorized GET error: $e');
      return http.Response(
        '{"error": "$e"}',
        500,
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Future<http.Response> authorizedPost(
    final String url,
    final Map<String, dynamic> body,
  ) async {
    try {
      final token = await getIdToken();
      // print('🔐 Using token: $token');
      if (token == null) {
        throw Exception('User not signed in');
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode >= 400) {
        // print('HTTP POST Error ${response.statusCode}: ${response.body}');
      }

      return response;
    } catch (e) {
      // print('Authorized POST error: $e');

      return http.Response(
        '{"error": "$e"}',
        500,
        headers: {'Content-Type': 'application/json'},
      );
    }
  }
}

final authService = AuthService();
