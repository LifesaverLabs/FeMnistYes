// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/ledger/ledger_signature.dart';

void main() {
  // Known-answer vector generated with OpenSSL (prime256v1, ECDSA-SHA256) —
  // the exact format the device signers emit: a DER signature over
  // SHA-256(message) and an X9.62 uncompressed (0x04||X||Y) public key.
  //   openssl ecparam -name prime256v1 -genkey -noout -out key.pem
  //   printf '%s' 'safer-yes-ledger-kat' | openssl dgst -sha256 -sign key.pem
  const String message = 'safer-yes-ledger-kat';
  const String publicKey =
      'BFcjCMpP9zBHpkMBhMmg0JZaFz5lpbBKDFj8T4bmgPo5yRZbPdiJfnpojtkxCCN7'
      'gr7FyA4S3bYFAky7h3wOWK4=';
  const String signature =
      'MEYCIQDLgehOgbbA6hqU2vX4dWyGaWFg+wd2iUnczSV/8ewmJgIhAOMLUHV/g+0Z'
      'LYYdb2v8ol1AFUVUFdzIQZdjx3Vn5c4x';

  group('LedgerSignatureVerifier (P-256 ECDSA-SHA256)', () {
    test('accepts a valid device-style signature', () {
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: signature,
          publicKeyBase64: publicKey,
        ),
        isTrue,
      );
    });

    test('rejects a tampered message', () {
      expect(
        LedgerSignatureVerifier.verify(
          message: 'safer-yes-ledger-KAT', // one byte different
          signatureBase64: signature,
          publicKeyBase64: publicKey,
        ),
        isFalse,
      );
    });

    test('rejects a tampered signature', () {
      // Flip the last base64 char.
      final String bad = '${signature.substring(0, signature.length - 1)}A';
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: bad,
          publicKeyBase64: publicKey,
        ),
        isFalse,
      );
    });

    test('rejects a different public key', () {
      // A different, valid P-256 public key (independent OpenSSL keypair).
      const String otherKey =
          'BBHfvW6SXtHxrIF9WiTUanvpV7/5SUN1uhn53U0IHMyHPRq+vFbSHlgbPHZk1zv'
          'OHLU3MWjlzTuiruGBAmalJWI=';
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: signature,
          publicKeyBase64: otherKey,
        ),
        isFalse,
      );
    });

    test('empty signature or key fails closed', () {
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: '',
          publicKeyBase64: publicKey,
        ),
        isFalse,
      );
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: signature,
          publicKeyBase64: '',
        ),
        isFalse,
      );
    });

    test('garbage input fails closed rather than throwing', () {
      expect(
        LedgerSignatureVerifier.verify(
          message: message,
          signatureBase64: 'not-base64-@@@',
          publicKeyBase64: publicKey,
        ),
        isFalse,
      );
    });
  });
}
