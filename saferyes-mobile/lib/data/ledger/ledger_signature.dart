// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:saferyes/data/ledger/secure_ledger_signer.dart'
    show SecureLedgerSigner;

/// Pure-Dart NIST P-256 (secp256r1) ECDSA-SHA256 signature verification for the
/// audit ledger.
///
/// The device signer ([SecureLedgerSigner]) produces DER-encoded ECDSA
/// signatures over `SHA-256(message)` with an X9.62 uncompressed public key —
/// the standard output of an iOS Secure Enclave key and an Android Keystore key
/// — so an exported ledger can be verified offline here, or by any standard
/// tool (e.g. `openssl dgst -sha256 -verify`). No native dependency: the field
/// and curve arithmetic is done with [BigInt].
class LedgerSignatureVerifier {
  const LedgerSignatureVerifier._();

  /// Verifies that [signatureBase64] is a valid P-256 ECDSA-SHA256 signature by
  /// [publicKeyBase64] over the UTF-8 bytes of [message] (the ledger record's
  /// hash hex). Returns false on any empty or malformed input rather than
  /// throwing, so a corrupt export fails closed.
  static bool verify({
    required final String message,
    required final String signatureBase64,
    required final String publicKeyBase64,
  }) {
    if (signatureBase64.isEmpty || publicKeyBase64.isEmpty) {
      return false;
    }
    try {
      final (BigInt r, BigInt s) = _parseDerSignature(
        base64.decode(signatureBase64),
      );
      final _Point q = _parsePublicKey(base64.decode(publicKeyBase64));
      final BigInt e = _hashToInt(utf8.encode(message));
      return _verify(e, r, s, q);
    } on Object {
      return false;
    }
  }

  // ── secp256r1 domain parameters ─────────────────────────────────────────
  static final BigInt _p = BigInt.parse(
    'ffffffff00000001000000000000000000000000ffffffffffffffffffffffff',
    radix: 16,
  );
  static final BigInt _a = _p - BigInt.from(3);
  static final BigInt _n = BigInt.parse(
    'ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551',
    radix: 16,
  );
  static final _Point _g = _Point(
    BigInt.parse(
      '6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296',
      radix: 16,
    ),
    BigInt.parse(
      '4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5',
      radix: 16,
    ),
  );

  static bool _verify(
    final BigInt e,
    final BigInt r,
    final BigInt s,
    final _Point q,
  ) {
    if (r < BigInt.one || r >= _n || s < BigInt.one || s >= _n) {
      return false;
    }
    final BigInt w = s.modInverse(_n);
    final BigInt u1 = (e * w) % _n;
    final BigInt u2 = (r * w) % _n;
    final _Point? point = _add(_mul(u1, _g), _mul(u2, q));
    if (point == null) {
      return false;
    }
    return point.x % _n == r;
  }

  // ── EC point arithmetic over the prime field (affine; null = infinity) ───
  static _Point? _add(final _Point? p1, final _Point? p2) {
    if (p1 == null) {
      return p2;
    }
    if (p2 == null) {
      return p1;
    }
    if (p1.x == p2.x) {
      if ((p1.y + p2.y) % _p == BigInt.zero) {
        return null;
      }
      return _double(p1);
    }
    final BigInt slope = ((p2.y - p1.y) * (p2.x - p1.x).modInverse(_p)) % _p;
    final BigInt x3 = (slope * slope - p1.x - p2.x) % _p;
    final BigInt y3 = (slope * (p1.x - x3) - p1.y) % _p;
    return _Point(x3, y3);
  }

  static _Point? _double(final _Point p) {
    if (p.y == BigInt.zero) {
      return null;
    }
    final BigInt slope =
        ((BigInt.from(3) * p.x * p.x + _a) *
            (BigInt.two * p.y).modInverse(_p)) %
        _p;
    final BigInt x3 = (slope * slope - BigInt.two * p.x) % _p;
    final BigInt y3 = (slope * (p.x - x3) - p.y) % _p;
    return _Point(x3, y3);
  }

  static _Point? _mul(final BigInt scalar, final _Point point) {
    _Point? result;
    _Point? addend = point;
    BigInt k = scalar;
    while (k > BigInt.zero) {
      if (k.isOdd) {
        result = _add(result, addend);
      }
      addend = _double(addend!);
      k = k >> 1;
    }
    return result;
  }

  // ── Encoding ─────────────────────────────────────────────────────────────
  static BigInt _hashToInt(final List<int> message) =>
      _bytesToBigInt(sha256.convert(message).bytes);

  static BigInt _bytesToBigInt(final List<int> bytes) {
    BigInt result = BigInt.zero;
    for (final int b in bytes) {
      result = (result << 8) | BigInt.from(b & 0xff);
    }
    return result;
  }

  /// Parses a DER `SEQUENCE { INTEGER r, INTEGER s }` ECDSA signature.
  static (BigInt, BigInt) _parseDerSignature(final List<int> der) {
    int i = 0;
    if (der[i++] != 0x30) {
      throw const FormatException('not a DER sequence');
    }
    i++; // sequence length (short form for a two-256-bit-integer signature)
    if (der[i++] != 0x02) {
      throw const FormatException('expected INTEGER r');
    }
    final int rLen = der[i++];
    final BigInt r = _bytesToBigInt(der.sublist(i, i + rLen));
    i += rLen;
    if (der[i++] != 0x02) {
      throw const FormatException('expected INTEGER s');
    }
    final int sLen = der[i++];
    final BigInt s = _bytesToBigInt(der.sublist(i, i + sLen));
    return (r, s);
  }

  /// Parses an X9.62 uncompressed point (`0x04 || X || Y`, 65 bytes). Also
  /// accepts an X.509 SubjectPublicKeyInfo DER by taking its trailing point.
  static _Point _parsePublicKey(final List<int> bytes) {
    if (bytes.length == 65 && bytes[0] == 0x04) {
      return _Point(
        _bytesToBigInt(bytes.sublist(1, 33)),
        _bytesToBigInt(bytes.sublist(33, 65)),
      );
    }
    if (bytes.length > 65 && bytes[bytes.length - 65] == 0x04) {
      return _parsePublicKey(bytes.sublist(bytes.length - 65));
    }
    throw const FormatException('unsupported public key encoding');
  }
}

class _Point {
  const _Point(this.x, this.y);

  final BigInt x;
  final BigInt y;
}
