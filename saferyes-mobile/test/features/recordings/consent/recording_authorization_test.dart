// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';

void main() {
  const String linkId = 'link-a';

  late AppDatabase db;
  late RecordingConsentRepository repo;
  late RecordingAuthorization auth;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = RecordingConsentRepository(SettingsStore(db));
    auth = RecordingAuthorization(repo);
    addTearDown(db.close);
  });

  Future<void> grantBoth({final String version = 'v1'}) async {
    await auth.acceptTerms(termsVersion: version, now: DateTime.utc(2026, 1, 1));
    await auth.recordPartnerConsent(
      linkId,
      RecordingConsent(
        accepted: true,
        termsVersion: version,
        acceptedAt: DateTime.utc(2026, 1, 1),
      ),
    );
  }

  group('evaluate', () {
    test('blocks with localConsentMissing when nothing is on file', () async {
      final RecordingEligibility result = await auth.evaluate(linkId);
      expect(result.allowed, isFalse);
      expect(result.blockedBy, RecordingBlockReason.localConsentMissing);
    });

    test('blocks with partnerConsentMissing when only local accepted',
        () async {
      await auth.acceptTerms(
        termsVersion: 'v1',
        now: DateTime.utc(2026, 1, 1),
      );
      final RecordingEligibility result = await auth.evaluate(linkId);
      expect(result.blockedBy, RecordingBlockReason.partnerConsentMissing);
    });

    test('allows when both local and partner have consented', () async {
      await grantBoth();
      final RecordingEligibility result = await auth.evaluate(linkId);
      expect(result.allowed, isTrue);
      expect(result.blockedBy, isNull);
    });
  });

  group('resolveOptOut', () {
    test('blocks with jointlyDisabled after both agree to disable', () async {
      await grantBoth();

      final RecordingLinkAgreement agreement = await auth.resolveOptOut(
        linkId,
        localAgreesToDisable: true,
        partnerAgreesToDisable: true,
      );
      expect(agreement.recordingEnabled, isFalse);

      final RecordingEligibility result = await auth.evaluate(linkId);
      expect(result.allowed, isFalse);
      expect(result.blockedBy, RecordingBlockReason.jointlyDisabled);
    });

    test('one party agreeing keeps recording allowed', () async {
      await grantBoth();

      final RecordingLinkAgreement agreement = await auth.resolveOptOut(
        linkId,
        localAgreesToDisable: true,
        partnerAgreesToDisable: false,
      );
      expect(agreement.recordingEnabled, isTrue);

      final RecordingEligibility result = await auth.evaluate(linkId);
      expect(result.allowed, isTrue);
    });

    test('persists the resolved term across a fresh authorization', () async {
      await grantBoth();
      await auth.resolveOptOut(
        linkId,
        localAgreesToDisable: true,
        partnerAgreesToDisable: true,
      );

      final RecordingAuthorization reloaded = RecordingAuthorization(repo);
      final RecordingEligibility result = await reloaded.evaluate(linkId);
      expect(result.blockedBy, RecordingBlockReason.jointlyDisabled);
    });
  });

  group('isReaffirmationDue', () {
    const Duration interval = Duration(days: 90);

    test('is true when there is no local consent yet', () async {
      final bool due = await auth.isReaffirmationDue(
        interval: interval,
        now: DateTime.utc(2026, 7, 1),
      );
      expect(due, isTrue);
    });

    test('is true when acceptance is stale and never reaffirmed', () async {
      await auth.acceptTerms(
        termsVersion: 'v1',
        now: DateTime.utc(2026, 1, 1),
      );
      final bool due = await auth.isReaffirmationDue(
        interval: interval,
        now: DateTime.utc(2026, 7, 1),
      );
      expect(due, isTrue);
    });

    test('is false right after accepting', () async {
      await auth.acceptTerms(
        termsVersion: 'v1',
        now: DateTime.utc(2026, 6, 15),
      );
      final bool due = await auth.isReaffirmationDue(
        interval: interval,
        now: DateTime.utc(2026, 7, 1),
      );
      expect(due, isFalse);
    });

    test('is false after a fresh reaffirmation of stale acceptance', () async {
      await auth.acceptTerms(
        termsVersion: 'v1',
        now: DateTime.utc(2026, 1, 1),
      );
      await auth.reaffirm(DateTime.utc(2026, 6, 20));
      final bool due = await auth.isReaffirmationDue(
        interval: interval,
        now: DateTime.utc(2026, 7, 1),
      );
      expect(due, isFalse);
    });
  });
}
