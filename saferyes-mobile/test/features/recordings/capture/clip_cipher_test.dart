// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';

void main() {
  // A deterministic 32-byte key for tests.
  final key = List<int>.generate(32, (final i) => i);

  group('ClipCipher', () {
    test('round-trips a small payload', () async {
      final cipher = ClipCipher(key);
      final plaintext = Uint8List.fromList([1, 2, 3, 4, 5]);

      final sealed = await cipher.encrypt(plaintext);
      final recovered = await cipher.decrypt(sealed);

      expect(recovered, equals(plaintext));
    });

    test('round-trips a larger ~5000-byte payload', () async {
      final cipher = ClipCipher(key);
      final plaintext = Uint8List.fromList(
        List<int>.generate(5000, (final i) => i % 256),
      );

      final sealed = await cipher.encrypt(plaintext);
      final recovered = await cipher.decrypt(sealed);

      expect(recovered, equals(plaintext));
    });

    test(
      'two encrypts of the same plaintext differ but both decrypt',
      () async {
        final cipher = ClipCipher(key);
        final plaintext = Uint8List.fromList([9, 8, 7, 6, 5, 4, 3, 2, 1]);

        final sealedA = await cipher.encrypt(plaintext);
        final sealedB = await cipher.encrypt(plaintext);

        // Fresh random nonce per call ⇒ different sealed bytes.
        expect(sealedA, isNot(equals(sealedB)));

        expect(await cipher.decrypt(sealedA), equals(plaintext));
        expect(await cipher.decrypt(sealedB), equals(plaintext));
      },
    );

    test('a different key fails to decrypt', () async {
      final cipher = ClipCipher(key);
      final plaintext = Uint8List.fromList([10, 20, 30, 40]);
      final sealed = await cipher.encrypt(plaintext);

      final otherKey = List<int>.generate(32, (final i) => 255 - i);
      final otherCipher = ClipCipher(otherKey);

      expect(
        () => otherCipher.decrypt(sealed),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('flipping a sealed byte fails to decrypt', () async {
      final cipher = ClipCipher(key);
      final plaintext = Uint8List.fromList([42, 43, 44, 45, 46, 47]);
      final sealed = await cipher.encrypt(plaintext);

      // Tamper with a byte in the ciphertext region.
      final tampered = Uint8List.fromList(sealed);
      tampered[ClipCipher.nonceLength] ^= 0xFF;

      expect(
        () => cipher.decrypt(tampered),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('a 31-byte key throws ArgumentError at construction', () {
      final shortKey = List<int>.filled(31, 0);
      expect(() => ClipCipher(shortKey), throwsArgumentError);
    });
  });
}
