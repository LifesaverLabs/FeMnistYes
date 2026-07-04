// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent_terms.dart';
import 'package:saferyes/features/sti/health/health_records_service.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

class _FakeHealth implements HealthRecordsService {
  _FakeHealth(this.results);
  final List<StiTestResult> results;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<bool> requestAuthorization() async => true;
  @override
  Future<List<StiTestResult>> readStiResults() async => results;
}

void main() {
  final DateTime now = DateTime.utc(2026, 7, 4, 12);
  late AppDatabase db;
  late SettingsStore store;
  late ConsumerHealthConsentRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
    repo = ConsumerHealthConsentRepository(store, clock: FixedClock(now));
  });

  tearDown(() => db.close());

  group('consent version is derived from the disclosed material', () {
    test(
      'version = SHA-256 of the categories + disclosure (no hardcoded bump)',
      () {
        final String canonical = jsonEncode(<String, Object?>{
          'categories': ConsumerHealthConsentTerms.categories,
          'disclosure': ConsumerHealthConsentTerms.disclosure,
        });
        final String expected =
            'chc-${sha256.convert(utf8.encode(canonical)).toString().substring(0, 16)}';
        expect(ConsumerHealthConsentTerms.version, expected);
        expect(kConsumerHealthConsentVersion, expected);
        // Deterministic + stable across calls.
        expect(
          ConsumerHealthConsentTerms.version,
          ConsumerHealthConsentTerms.version,
        );
      },
    );

    test(
      'categories track the panel model (adding a panel would re-version)',
      () {
        expect(
          ConsumerHealthConsentTerms.categories,
          StiPanel.values.map((final StiPanel p) => p.label).toList(),
        );
      },
    );
  });

  group('ConsumerHealthConsentRepository', () {
    test('starts ungranted; grant records version + timestamp', () async {
      expect((await repo.collectConsent()).isCurrent, isFalse);
      await repo.grantCollect();
      final ConsumerHealthConsent c = await repo.collectConsent();
      expect(c.granted, isTrue);
      expect(c.version, kConsumerHealthConsentVersion);
      expect(c.at, now);
      expect(c.isCurrent, isTrue);
    });

    test(
      'collect and share consent are separate and distinct (MHMDA)',
      () async {
        await repo.grantCollect();
        expect((await repo.collectConsent()).isCurrent, isTrue);
        // Granting collect does NOT grant share.
        expect((await repo.shareConsent()).isCurrent, isFalse);
        await repo.grantShare();
        expect((await repo.shareConsent()).isCurrent, isTrue);
        // Withdrawing share leaves collect intact.
        await repo.withdrawShare();
        expect((await repo.shareConsent()).granted, isFalse);
        expect((await repo.collectConsent()).isCurrent, isTrue);
      },
    );

    test('withdraw revokes consent', () async {
      await repo.grantCollect();
      await repo.withdrawCollect();
      expect((await repo.collectConsent()).granted, isFalse);
      expect((await repo.collectConsent()).isCurrent, isFalse);
    });

    test(
      'a stale/older consent version is not current (forces re-consent)',
      () async {
        await store.setBool('health.consent.collect.granted', value: true);
        await store.setString('health.consent.collect.version', '2020-01-01');
        expect((await repo.collectConsent()).granted, isTrue);
        expect((await repo.collectConsent()).isCurrent, isFalse);
      },
    );
  });

  group('StiCubit health-records read is gated on collect consent', () {
    StiCubit build() => StiCubit(
      healthConsent: repo,
      health: _FakeHealth(<StiTestResult>[
        StiTestResult(
          panel: StiPanel.hiv,
          effectiveDate: now,
          interpretation: StiResultInterpretation.negative,
          loincCode: '56888-1',
          source: 'Quest',
        ),
      ]),
    );

    test('without consent it does NOT read — it asks for consent', () async {
      final StiCubit cubit = build();
      cubit.openVerify();
      await cubit.connectHealthRecords();
      expect(cubit.state.needsHealthConsent, isTrue);
      expect(
        cubit.state.panels,
        isEmpty,
        reason: 'no records read without consent',
      );
      await cubit.close();
    });

    test('granting consent records it and then reads the records', () async {
      final StiCubit cubit = build();
      cubit.openVerify();
      await cubit.grantHealthCollectConsent();
      expect(cubit.state.needsHealthConsent, isFalse);
      expect(cubit.state.panels[StiPanel.hiv], isNotNull);
      expect((await repo.collectConsent()).isCurrent, isTrue);
      await cubit.close();
    });

    test('withdrawing consent deletes the records-sourced data', () async {
      final StiCubit cubit = build();
      cubit.openVerify();
      await cubit.grantHealthCollectConsent();
      expect(cubit.state.panels[StiPanel.hiv], isNotNull);
      await cubit.withdrawHealthConsent();
      expect(cubit.state.panels[StiPanel.hiv], isNull);
      expect((await repo.collectConsent()).granted, isFalse);
      await cubit.close();
    });

    test(
      'consent, read, and deletion are recorded in the audit ledger',
      () async {
        final InMemoryLedgerStore ledgerStore = InMemoryLedgerStore();
        final AuditLedger ledger = AuditLedger(store: ledgerStore);
        final StiCubit cubit = StiCubit(
          healthConsent: repo,
          ledger: ledger,
          health: _FakeHealth(<StiTestResult>[
            StiTestResult(
              panel: StiPanel.hiv,
              effectiveDate: now,
              interpretation: StiResultInterpretation.negative,
              loincCode: '56888-1',
              source: 'Quest',
            ),
          ]),
        );
        cubit.openVerify();
        await cubit.grantHealthCollectConsent();
        await cubit.withdrawHealthConsent();
        // Flush the fire-and-forget ledger writes.
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final List<AuditEventType> types = (await ledgerStore.all())
            .map((final AuditRecord r) => r.type)
            .toList();
        expect(
          types,
          containsAll(<AuditEventType>[
            AuditEventType.healthDataConsentGranted,
            AuditEventType.healthDataRead,
            AuditEventType.healthDataConsentWithdrawn,
            AuditEventType.healthDataDeleted,
          ]),
        );
        await cubit.close();
      },
    );
  });
}
