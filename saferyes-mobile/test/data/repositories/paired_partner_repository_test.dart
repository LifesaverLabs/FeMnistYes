// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/paired_partner_repository.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart';

void main() {
  late AppDatabase db;
  late SettingsStore store;
  late PairedPartnerRepository repo;

  final DurablePairedPartner partner = DurablePairedPartner(
    partnerId: 'partner-device-1',
    name: 'Robin',
    publicKey: 'agreement-pub-key',
    signingPublicKeyBase64: 'signing-pub-key',
    sharedSecretRef: 'saferyes_session_key_partner-device-1',
    pairedAt: DateTime.utc(2026, 7, 3, 21, 30),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
    repo = PairedPartnerRepository(store);
  });

  tearDown(() => db.close());

  test('load returns null before anything is saved (fail-closed)', () async {
    expect(await repo.load(), isNull);
  });

  test('save → load round-trips every durable field', () async {
    await repo.save(partner);
    final DurablePairedPartner? loaded = await repo.load();
    expect(loaded, isNotNull);
    expect(loaded!.partnerId, partner.partnerId);
    expect(loaded.name, partner.name);
    expect(loaded.publicKey, partner.publicKey);
    expect(loaded.signingPublicKeyBase64, partner.signingPublicKeyBase64);
    expect(loaded.sharedSecretRef, partner.sharedSecretRef);
    expect(loaded.pairedAt, partner.pairedAt);
  });

  test(
    'save overwrites a previous record (re-pair to a new partner)',
    () async {
      await repo.save(partner);
      final DurablePairedPartner other = DurablePairedPartner(
        partnerId: 'partner-device-2',
        name: 'Sam',
        publicKey: 'pk2',
        signingPublicKeyBase64: 'spk2',
        sharedSecretRef: 'saferyes_session_key_partner-device-2',
        pairedAt: DateTime.utc(2026, 8),
      );
      await repo.save(other);
      final DurablePairedPartner? loaded = await repo.load();
      expect(loaded!.partnerId, 'partner-device-2');
      expect(loaded.name, 'Sam');
    },
  );

  test('clear drops the record so load is null again (unlink)', () async {
    await repo.save(partner);
    expect(await repo.load(), isNotNull);
    await repo.clear();
    expect(await repo.load(), isNull);
  });

  test('a corrupt stored value decodes to null (fail-closed)', () async {
    await store.setString(PairedPartnerRepository.storageKey, 'not json');
    expect(await repo.load(), isNull);
  });

  test('fromPairedPartner carries the derive result + signing key', () {
    final PairedPartner derived = PairedPartner(
      id: 'partner-device-1',
      name: 'Robin',
      publicKey: 'agreement-pub-key',
      sharedSecretRef: 'saferyes_session_key_partner-device-1',
      pairedAt: DateTime.utc(2026, 7, 3),
    );
    final DurablePairedPartner durable = DurablePairedPartner.fromPairedPartner(
      derived,
      signingPublicKeyBase64: 'signing-pub-key',
    );
    expect(durable.partnerId, 'partner-device-1');
    expect(durable.name, 'Robin');
    expect(durable.publicKey, 'agreement-pub-key');
    expect(durable.sharedSecretRef, derived.sharedSecretRef);
    expect(durable.signingPublicKeyBase64, 'signing-pub-key');
    expect(durable.pairedAt, DateTime.utc(2026, 7, 3));
  });
}
