// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';

class _CountingSigner implements LedgerSigner {
  int calls = 0;

  @override
  Future<String> sign(final String hashHex) async {
    calls++;
    return 'sig($hashHex)';
  }

  @override
  Future<String> publicKey() async => 'test-public-key';
}

void main() {
  late InMemoryLedgerStore store;
  late FixedClock clock;
  late AuditLedger ledger;

  setUp(() {
    store = InMemoryLedgerStore();
    clock = FixedClock(DateTime.utc(2026, 7, 3, 20));
    ledger = AuditLedger(store: store, clock: clock);
  });

  test('first record chains from the genesis hash', () async {
    final rec = await ledger.record(
      AuditEventType.sessionStarted,
      {'kind': 'Quick start'},
    );
    expect(rec.seq, 0);
    expect(rec.prevHash, AuditLedger.genesisHash);
    expect(rec.hash, hasLength(64));
  });

  test('records chain to each other and verify clean', () async {
    await ledger.record(AuditEventType.sessionStarted);
    clock.advance(const Duration(minutes: 42));
    await ledger.record(AuditEventType.safewordYellow, {'by': 'you'});
    clock.advance(const Duration(minutes: 3));
    final last = await ledger.record(AuditEventType.sessionEnded);

    final all = await store.all();
    expect(all[1].prevHash, all[0].hash);
    expect(last.prevHash, all[1].hash);

    final v = await ledger.verify();
    expect(v.ok, isTrue);
    expect(v.length, 3);
  });

  test('tampering with a payload is detected at the right seq', () async {
    await ledger.record(AuditEventType.sessionStarted);
    await ledger.record(AuditEventType.safewordRed, {'by': 'partner'});
    await ledger.record(AuditEventType.sessionEnded);

    // Simulate on-disk tamper: rewrite record 1's payload without rehashing.
    final all = await store.all();
    final tampered = AuditRecord(
      seq: all[1].seq,
      timestampUtc: all[1].timestampUtc,
      type: all[1].type,
      payload: const {'by': 'you'},
      prevHash: all[1].prevHash,
      hash: all[1].hash,
      signature: all[1].signature,
    );
    final badStore = InMemoryLedgerStore();
    await badStore.append(all[0]);
    await badStore.append(tampered);
    await badStore.append(all[2]);

    final v = await AuditLedger(store: badStore, clock: clock).verify();
    expect(v.ok, isFalse);
    expect(v.firstBadSeq, 1);
  });

  test('deleting a middle record breaks the chain', () async {
    await ledger.record(AuditEventType.sessionStarted);
    await ledger.record(AuditEventType.safewordYellow);
    await ledger.record(AuditEventType.sessionEnded);

    final all = await store.all();
    final badStore = InMemoryLedgerStore();
    await badStore.append(all[0]);
    await badStore.append(all[2]); // record 1 silently removed

    final v = await AuditLedger(store: badStore, clock: clock).verify();
    expect(v.ok, isFalse);
    expect(v.firstBadSeq, 1);
  });

  test('canonical encoding sorts payload keys (stable hashing)', () {
    final a = AuditLedger.canonical(
      seq: 0,
      timestampUtc: DateTime.utc(2026),
      type: AuditEventType.consentSigned,
      payload: {'b': 1, 'a': 2},
      prevHash: AuditLedger.genesisHash,
    );
    final b = AuditLedger.canonical(
      seq: 0,
      timestampUtc: DateTime.utc(2026),
      type: AuditEventType.consentSigned,
      payload: {'a': 2, 'b': 1},
      prevHash: AuditLedger.genesisHash,
    );
    expect(a, b);
  });

  test('every record is signed and export includes the public key', () async {
    final signer = _CountingSigner();
    final signed = AuditLedger(store: store, signer: signer, clock: clock);
    await signed.record(AuditEventType.partnerPaired);
    await signed.record(AuditEventType.bondCertified);
    expect(signer.calls, 2);

    final exported = jsonDecode(await signed.export()) as Map<String, dynamic>;
    expect(exported['publicKey'], 'test-public-key');
    expect((exported['records'] as List), hasLength(2));
    final rec0 = (exported['records'] as List).first as Map<String, dynamic>;
    expect(rec0['signature'], startsWith('sig('));
  });

  test('round-trips through JSON', () async {
    final rec = await ledger.record(
      AuditEventType.clipAccessed,
      {'plays': 1},
    );
    final restored = AuditRecord.fromJson(
      jsonDecode(jsonEncode(rec.toJson())) as Map<String, Object?>,
    );
    expect(restored.hash, rec.hash);
    expect(restored.payload, rec.payload);
    expect(restored.type, AuditEventType.clipAccessed);
  });
}
