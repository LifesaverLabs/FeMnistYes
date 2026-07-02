// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/pairing_protocol_service.dart';

void main() {
  group('Bump SAS derivation', () {
    final keyA = List<int>.generate(32, (final i) => i + 1);
    final keyB = List<int>.generate(32, (final i) => 255 - i);

    test('is a 6-digit numeric code', () async {
      final code = await PairingProtocolService.deriveSasCode(keyA);
      expect(code, hasLength(6));
      expect(RegExp(r'^\d{6}$').hasMatch(code), isTrue);
    });

    test('is deterministic: both phones derive the same code', () async {
      // The whole point — two devices holding the same session key show
      // the same code, and the couple confirms they match.
      final mine = await PairingProtocolService.deriveSasCode(keyA);
      final theirs = await PairingProtocolService.deriveSasCode(
        List<int>.from(keyA),
      );
      expect(mine, theirs);
    });

    test('different session keys give different codes', () async {
      // A man-in-the-middle holds a *different* session key with each
      // victim, so the two screens disagree and the couple declines.
      final a = await PairingProtocolService.deriveSasCode(keyA);
      final b = await PairingProtocolService.deriveSasCode(keyB);
      expect(a, isNot(b));
    });

    test('preserves leading zeros as digits', () async {
      // Whatever the key, the rendering contract is exactly six
      // characters — a code of 42 shows as "000042", never "42".
      for (var seed = 0; seed < 8; seed++) {
        final key = List<int>.generate(32, (final i) => (i * 7 + seed) % 256);
        final code = await PairingProtocolService.deriveSasCode(key);
        expect(code, hasLength(6), reason: 'seed $seed produced "$code"');
      }
    });
  });
}
