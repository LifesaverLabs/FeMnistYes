// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

// Package imports:
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/ecdh_key_service.dart';
import 'package:safeword/service/pairing_crypto_service.dart';

Uint8List _hexToBytes(final String hex) {
  final cleaned = hex.replaceAll(RegExp(r'\s'), '');
  final result = Uint8List(cleaned.length ~/ 2);
  for (int i = 0; i < result.length; i++) {
    result[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return result;
}

String _bytesToHex(final List<int> bytes) =>
    bytes.map((final b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('hmacSha256', () {
    test('matches RFC 4231 test case 1', () {
      final key = Uint8List.fromList(List.filled(20, 0x0b));
      final data = utf8.encode('Hi There');
      final mac = PairingCryptoService.hmacSha256(key: key, message: data);
      expect(
        _bytesToHex(mac),
        'b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7',
      );
    });

    test('matches RFC 4231 test case 2', () {
      final key = utf8.encode('Jefe');
      final data = utf8.encode('what do ya want for nothing?');
      final mac = PairingCryptoService.hmacSha256(key: key, message: data);
      expect(
        _bytesToHex(mac),
        '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
      );
    });
  });

  group('hkdfSha256', () {
    test('matches RFC 5869 test case 1', () async {
      final ikm = Uint8List.fromList(List.filled(22, 0x0b));
      final salt = _hexToBytes('000102030405060708090a0b0c');
      final info = _hexToBytes('f0f1f2f3f4f5f6f7f8f9');
      final okm = await PairingCryptoService.hkdfSha256(
        ikm: ikm,
        salt: salt,
        info: info,
        length: 42,
      );
      expect(
        _bytesToHex(okm),
        '3cb25f25faacd57a90434f64d0362f2a'
        '2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
        '34007208d5b887185865',
      );
    });

    test('different info produces different keys', () async {
      final ikm = Uint8List.fromList(List.filled(32, 0x42));
      final salt = Uint8List.fromList(List.filled(16, 0x01));
      final a = await PairingCryptoService.hkdfSha256(
        ikm: ikm,
        salt: salt,
        info: utf8.encode('context-a'),
        length: 32,
      );
      final b = await PairingCryptoService.hkdfSha256(
        ikm: ikm,
        salt: salt,
        info: utf8.encode('context-b'),
        length: 32,
      );
      expect(_bytesToHex(a), isNot(_bytesToHex(b)));
    });
  });

  group('sha256Bytes', () {
    test('matches known vector for "abc"', () {
      final digest = PairingCryptoService.sha256Bytes(utf8.encode('abc'));
      expect(
        _bytesToHex(digest),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });
  });

  group('constantTimeEquals', () {
    test('returns true for equal byte lists', () {
      expect(
        PairingCryptoService.constantTimeEquals([1, 2, 3, 255], [1, 2, 3, 255]),
        isTrue,
      );
    });

    test('returns false for different contents', () {
      expect(
        PairingCryptoService.constantTimeEquals([1, 2, 3], [1, 2, 4]),
        isFalse,
      );
    });

    test('returns false for different lengths', () {
      expect(
        PairingCryptoService.constantTimeEquals([1, 2, 3], [1, 2]),
        isFalse,
      );
    });
  });

  group('AES-GCM seal/open', () {
    test('round-trips plaintext', () async {
      final key = Uint8List.fromList(List.generate(32, (final i) => i));
      const plaintext = 'Hello, secure pairing! 🎉';
      final sealed = await PairingCryptoService.aesGcmSeal(
        key: key,
        plaintext: utf8.encode(plaintext),
      );
      final opened = await PairingCryptoService.aesGcmOpen(
        key: key,
        sealed: sealed,
      );
      expect(utf8.decode(opened), plaintext);
    });

    test('produces distinct ciphertexts for the same plaintext', () async {
      final key = Uint8List.fromList(List.generate(32, (final i) => i));
      final plaintext = utf8.encode('same message');
      final a = await PairingCryptoService.aesGcmSeal(
        key: key,
        plaintext: plaintext,
      );
      final b = await PairingCryptoService.aesGcmSeal(
        key: key,
        plaintext: plaintext,
      );
      expect(_bytesToHex(a), isNot(_bytesToHex(b)));
    });

    test('rejects tampered ciphertext', () async {
      final key = Uint8List.fromList(List.generate(32, (final i) => i));
      final sealed = await PairingCryptoService.aesGcmSeal(
        key: key,
        plaintext: utf8.encode('attack at dawn'),
      );
      sealed[sealed.length ~/ 2] ^= 0xFF;
      await expectLater(
        PairingCryptoService.aesGcmOpen(key: key, sealed: sealed),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('rejects wrong key', () async {
      final key = Uint8List.fromList(List.generate(32, (final i) => i));
      final wrongKey = Uint8List.fromList(
        List.generate(32, (final i) => i + 1),
      );
      final sealed = await PairingCryptoService.aesGcmSeal(
        key: key,
        plaintext: utf8.encode('attack at dawn'),
      );
      await expectLater(
        PairingCryptoService.aesGcmOpen(key: wrongKey, sealed: sealed),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('rejects truncated input', () async {
      final key = Uint8List.fromList(List.generate(32, (final i) => i));
      await expectLater(
        PairingCryptoService.aesGcmOpen(
          key: key,
          sealed: Uint8List(10), // shorter than nonce + tag
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('generateToken', () {
    test('produces tokens of the requested length', () {
      final token = PairingCryptoService.generateToken(random: Random(7));
      expect(token.length, 16);
      final longer = PairingCryptoService.generateToken(
        random: Random(7),
        length: 32,
      );
      expect(longer.length, 32);
    });

    test('is deterministic for a seeded Random and varies across seeds', () {
      final a = PairingCryptoService.generateToken(random: Random(1));
      final b = PairingCryptoService.generateToken(random: Random(1));
      final c = PairingCryptoService.generateToken(random: Random(2));
      expect(_bytesToHex(a), _bytesToHex(b));
      expect(_bytesToHex(a), isNot(_bytesToHex(c)));
    });
  });

  group('EcdhKeyService cross-derivation', () {
    test('two parties derive the identical shared secret', () async {
      final alice = EcdhKeyService();
      final bob = EcdhKeyService();
      await alice.generateKeyPair();
      await bob.generateKeyPair();

      final alicePubB64 = await alice.getPublicKeyBase64();
      final bobPubB64 = await bob.getPublicKeyBase64();

      final aliceSecret = await alice.deriveSharedSecretFromBase64(bobPubB64);
      final bobSecret = await bob.deriveSharedSecretFromBase64(alicePubB64);

      final aliceBytes = await aliceSecret.extractBytes();
      final bobBytes = await bobSecret.extractBytes();
      expect(_bytesToHex(aliceBytes), _bytesToHex(bobBytes));
      expect(aliceBytes.length, 32);
    });
  });
}
