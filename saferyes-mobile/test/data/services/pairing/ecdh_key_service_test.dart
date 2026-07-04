// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';

void main() {
  group('EcdhKeyService', () {
    late InMemorySecureStore aliceStore;
    late InMemorySecureStore bobStore;
    late EcdhKeyService alice;
    late EcdhKeyService bob;

    setUp(() async {
      aliceStore = InMemorySecureStore();
      bobStore = InMemorySecureStore();
      alice = EcdhKeyService(store: aliceStore);
      bob = EcdhKeyService(store: bobStore);
      await alice.initialize();
      await bob.initialize();
    });

    test(
      'two parties derive the same shared secret (ECDH round trip)',
      () async {
        final alicePk = await alice.agreementPublicKeyBase64();
        final bobPk = await bob.agreementPublicKeyBase64();

        final aliceSecret = await alice.sharedSecretWith(bobPk);
        final bobSecret = await bob.sharedSecretWith(alicePk);

        expect(aliceSecret, hasLength(32));
        expect(aliceSecret, equals(bobSecret));
      },
    );

    test('two parties derive the same HKDF session key', () async {
      final alicePk = await alice.agreementPublicKeyBase64();
      final bobPk = await bob.agreementPublicKeyBase64();

      final aliceKey = await alice.deriveSessionKey(
        remotePublicKeyBase64: bobPk,
      );
      final bobKey = await bob.deriveSessionKey(remotePublicKeyBase64: alicePk);

      expect(aliceKey, hasLength(EcdhKeyService.sessionKeyLength));
      expect(aliceKey, equals(bobKey));
      // The session key must never be the raw DH output.
      expect(aliceKey, isNot(equals(await alice.sharedSecretWith(bobPk))));
    });

    test('session keys differ per partner', () async {
      final carolStore = InMemorySecureStore();
      final carol = EcdhKeyService(store: carolStore);
      await carol.initialize();

      final withBob = await alice.deriveSessionKey(
        remotePublicKeyBase64: await bob.agreementPublicKeyBase64(),
      );
      final withCarol = await alice.deriveSessionKey(
        remotePublicKeyBase64: await carol.agreementPublicKeyBase64(),
      );
      expect(withBob, isNot(equals(withCarol)));
    });

    test('keys persist across service instances over the same store', () async {
      final again = EcdhKeyService(store: aliceStore);
      await again.initialize();

      expect(
        await again.agreementPublicKeyBase64(),
        equals(await alice.agreementPublicKeyBase64()),
      );
      expect(
        await again.signingPublicKeyBase64(),
        equals(await alice.signingPublicKeyBase64()),
      );
    });

    test('reset mints a new identity on next initialize', () async {
      final beforePk = await alice.agreementPublicKeyBase64();
      await alice.reset();
      await alice.initialize();
      expect(await alice.agreementPublicKeyBase64(), isNot(equals(beforePk)));
    });

    test('sign/verify round trip; wrong key and tamper are rejected', () async {
      final message = utf8.encode('couple sync envelope');
      final signature = await alice.sign(message);
      final aliceSigningKey = await alice.signingPublicKeyBase64();

      expect(
        await bob.verify(
          message: message,
          signature: signature,
          signingPublicKeyBase64: aliceSigningKey,
        ),
        isTrue,
      );
      expect(
        await bob.verify(
          message: utf8.encode('couple sync envelopE'),
          signature: signature,
          signingPublicKeyBase64: aliceSigningKey,
        ),
        isFalse,
      );
      expect(
        await bob.verify(
          message: message,
          signature: signature,
          signingPublicKeyBase64: await bob.signingPublicKeyBase64(),
        ),
        isFalse,
      );
      expect(
        await bob.verify(
          message: message,
          signature: signature,
          signingPublicKeyBase64: 'not base64!!!',
        ),
        isFalse,
      );
    });

    test('members throw before initialize', () {
      final fresh = EcdhKeyService(store: InMemorySecureStore());
      expect(fresh.agreementPublicKeyBase64(), throwsStateError);
      expect(fresh.sign(const [1, 2, 3]), throwsStateError);
    });
  });
}
