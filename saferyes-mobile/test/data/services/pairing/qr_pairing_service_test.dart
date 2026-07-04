// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';

void main() {
  group('QrPairingService', () {
    late FixedClock clock;
    late InMemorySecureStore aliceStore;
    late InMemorySecureStore bobStore;
    late EcdhKeyService aliceKeys;
    late EcdhKeyService bobKeys;
    late QrPairingService alice;
    late QrPairingService bob;

    const aliceDob = '1994-03-21';
    const bobDob = '1996-11-02';

    setUp(() {
      clock = FixedClock(DateTime(2026, 7, 3, 21, 30));
      aliceStore = InMemorySecureStore();
      bobStore = InMemorySecureStore();
      aliceKeys = EcdhKeyService(store: aliceStore);
      bobKeys = EcdhKeyService(store: bobStore);
      alice = QrPairingService(
        keys: aliceKeys,
        store: aliceStore,
        clock: clock,
      );
      bob = QrPairingService(keys: bobKeys, store: bobStore, clock: clock);
    });

    Future<String> aliceQr() => alice.buildQrPayload(
      deviceId: 'alice-device',
      displayName: 'Alice',
      dateOfBirth: DateTime.parse(aliceDob),
    );

    test('build → parse round trip preserves every field', () async {
      final payload = await bob.parseQrPayload(await aliceQr());

      expect(payload.version, PairingPayload.currentVersion);
      expect(payload.deviceId, 'alice-device');
      expect(payload.displayName, 'Alice');
      expect(payload.dateOfBirthIso, aliceDob);
      expect(payload.createdAt, clock.now());
      expect(payload.publicKey, await aliceKeys.agreementPublicKeyBase64());
      expect(payload.signingKey, await aliceKeys.signingPublicKeyBase64());
    });

    test('deviceId is minted once and stays stable across instances', () async {
      final first = await alice.deviceId();
      final second = await alice.deviceId();
      expect(first, isNotEmpty);
      expect(second, first);
      // A fresh service over the same store reads the persisted id.
      final again = QrPairingService(
        keys: aliceKeys,
        store: aliceStore,
        clock: clock,
      );
      expect(await again.deviceId(), first);
    });

    test(
      'buildMyQrText carries the persisted deviceId and round-trips',
      () async {
        final qr = await alice.buildMyQrText(
          displayName: 'Alice',
          dateOfBirth: DateTime.parse(aliceDob),
        );
        final payload = await bob.parseQrPayload(qr);
        expect(payload.deviceId, await alice.deviceId());
        expect(payload.displayName, 'Alice');
        expect(payload.dateOfBirthIso, aliceDob);
        // Bob can derive the pairing from Alice's self-built code.
        final partner = await bob.derivePairing(
          payload,
          ownDeviceId: await bob.deviceId(),
        );
        expect(partner.name, 'Alice');
        expect(partner.id, await alice.deviceId());
      },
    );

    test('tampered display name is rejected as bad_signature', () async {
      final qrText = await aliceQr();
      final json =
          jsonDecode(utf8.decode(base64Url.decode(qrText)))
              as Map<String, dynamic>;
      json['name'] = 'Mallory'; // Signature still covers 'Alice'.
      final tampered = base64UrlEncode(utf8.encode(jsonEncode(json)));

      await expectLater(
        bob.parseQrPayload(tampered),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'bad_signature',
          ),
        ),
      );
    });

    test('tampered attested DOB is rejected as bad_signature', () async {
      final qrText = await aliceQr();
      final json =
          jsonDecode(utf8.decode(base64Url.decode(qrText)))
              as Map<String, dynamic>;
      json['dob'] = '2010-01-01';
      final tampered = base64UrlEncode(utf8.encode(jsonEncode(json)));

      await expectLater(
        bob.parseQrPayload(tampered),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'bad_signature',
          ),
        ),
      );
    });

    test('substituted agreement key is rejected as bad_signature', () async {
      final qrText = await aliceQr();
      final json =
          jsonDecode(utf8.decode(base64Url.decode(qrText)))
              as Map<String, dynamic>;
      await bobKeys.initialize();
      json['pk'] = await bobKeys.agreementPublicKeyBase64();
      final tampered = base64UrlEncode(utf8.encode(jsonEncode(json)));

      await expectLater(
        bob.parseQrPayload(tampered),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'bad_signature',
          ),
        ),
      );
    });

    test('garbage text is rejected as bad_payload', () async {
      await expectLater(
        bob.parseQrPayload('definitely not a pairing code'),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'bad_payload',
          ),
        ),
      );
    });

    test('unsupported version is rejected as bad_version', () async {
      final qrText = await aliceQr();
      final json =
          jsonDecode(utf8.decode(base64Url.decode(qrText)))
              as Map<String, dynamic>;
      json['v'] = 99;
      final wrongVersion = base64UrlEncode(utf8.encode(jsonEncode(json)));

      await expectLater(
        bob.parseQrPayload(wrongVersion),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'bad_version',
          ),
        ),
      );
    });

    test('expired code is rejected as stale', () async {
      final qrText = await aliceQr();
      clock.advance(
        QrPairingService.freshnessWindow + const Duration(seconds: 1),
      );

      await expectLater(
        bob.parseQrPayload(qrText),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'stale',
          ),
        ),
      );
    });

    test('scanning your own code is rejected as self_pair', () async {
      final payload = await alice.parseQrPayload(await aliceQr());
      await expectLater(
        alice.derivePairing(payload, ownDeviceId: 'alice-device'),
        throwsA(
          isA<QrPairingException>().having(
            (final e) => e.code,
            'code',
            'self_pair',
          ),
        ),
      );
    });

    test('both phones derive the identical session key on scan', () async {
      // Alice shows, Bob scans; then Bob shows, Alice scans.
      final bobSide = await bob.derivePairing(
        await bob.parseQrPayload(await aliceQr()),
        ownDeviceId: 'bob-device',
      );
      final aliceSide = await alice.derivePairing(
        await alice.parseQrPayload(
          await bob.buildQrPayload(
            deviceId: 'bob-device',
            displayName: 'Bob',
            dateOfBirth: DateTime.parse(bobDob),
          ),
        ),
        ownDeviceId: 'alice-device',
      );

      expect(bobSide.id, 'alice-device');
      expect(bobSide.name, 'Alice');
      expect(aliceSide.id, 'bob-device');
      expect(aliceSide.name, 'Bob');
      expect(bobSide.pairedAt, clock.now());
      expect(
        bobSide.sharedSecretRef,
        '${QrPairingService.sharedSecretRefPrefix}alice-device',
      );

      final bobSessionKey = await bobStore.read(bobSide.sharedSecretRef);
      final aliceSessionKey = await aliceStore.read(aliceSide.sharedSecretRef);
      expect(bobSessionKey, isNotNull);
      expect(bobSessionKey, equals(aliceSessionKey));
    });

    test('forgetPairing deletes the stored session key', () async {
      final partner = await bob.derivePairing(
        await bob.parseQrPayload(await aliceQr()),
        ownDeviceId: 'bob-device',
      );
      expect(await bobStore.read(partner.sharedSecretRef), isNotNull);
      await bob.forgetPairing(partner);
      expect(await bobStore.read(partner.sharedSecretRef), isNull);
    });

    test('PairedPartner JSON round trip', () {
      final partner = PairedPartner(
        id: 'p1',
        name: 'Alice',
        publicKey: 'pk',
        sharedSecretRef: 'ref',
        pairedAt: DateTime.utc(2026, 7, 3),
      );
      final restored = PairedPartner.fromJson(partner.toJson());
      expect(restored.id, partner.id);
      expect(restored.name, partner.name);
      expect(restored.publicKey, partner.publicKey);
      expect(restored.sharedSecretRef, partner.sharedSecretRef);
      expect(restored.pairedAt, partner.pairedAt);
    });
  });
}
