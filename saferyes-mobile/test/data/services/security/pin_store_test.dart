// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/ecdh_key_service.dart'
    show InMemorySecureStore;
import 'package:saferyes/data/services/security/pin_store.dart';

void main() {
  late InMemorySecureStore secure;
  late PinStore pins;

  setUp(() {
    secure = InMemorySecureStore();
    pins = PinStore(store: secure, random: Random(7));
  });

  test('no PIN stored → notSet (the gate fails closed)', () async {
    expect(await pins.hasPin(), isFalse);
    expect(await pins.verify('1234'), PinVerdict.notSet);
  });

  test('round-trips: right PIN matches, wrong PIN does not', () async {
    await pins.setPin('4821');
    expect(await pins.hasPin(), isTrue);
    expect(await pins.verify('4821'), PinVerdict.match);
    expect(await pins.verify('4822'), PinVerdict.noMatch);
    expect(await pins.verify('0000'), PinVerdict.noMatch);
  });

  test('digits are never stored in the clear', () async {
    await pins.setPin('4821');
    await pins.setDuressPin('9999');
    for (final key in ['security.pin', 'security.duress_pin']) {
      final stored = await secure.read(key);
      expect(stored, isNotNull);
      expect(stored, isNot(contains('4821')));
      expect(stored, isNot(contains('9999')));
    }
  });

  test('the duress PIN wins, even over the backup PIN check order', () async {
    await pins.setPin('4821');
    await pins.setDuressPin('7365');
    expect(await pins.verify('7365'), PinVerdict.duress);
    expect(await pins.verify('4821'), PinVerdict.match);
  });

  test('setPin replaces; removeDuressPin forgets only the decoy', () async {
    await pins.setPin('1111');
    await pins.setPin('2222');
    expect(await pins.verify('1111'), PinVerdict.noMatch);
    expect(await pins.verify('2222'), PinVerdict.match);

    await pins.setDuressPin('3333');
    await pins.removeDuressPin();
    expect(await pins.hasDuressPin(), isFalse);
    expect(await pins.verify('3333'), PinVerdict.noMatch);
    expect(await pins.verify('2222'), PinVerdict.match);
  });

  test('clear forgets everything (account deletion)', () async {
    await pins.setPin('2222');
    await pins.setDuressPin('3333');
    await pins.clear();
    expect(await pins.verify('2222'), PinVerdict.notSet);
    expect(await pins.hasDuressPin(), isFalse);
  });

  test('same PIN encodes to different ciphertexts (per-PIN salt)', () async {
    await pins.setPin('4821');
    final first = await secure.read('security.pin');
    await pins.setPin('4821');
    final second = await secure.read('security.pin');
    expect(first, isNot(second));
    expect(await pins.verify('4821'), PinVerdict.match);
  });
}
