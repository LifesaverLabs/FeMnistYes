// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';

void main() {
  late AppDatabase db;
  late RecordingConsentRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = RecordingConsentRepository(SettingsStore(db));
    addTearDown(db.close);
  });

  group('local consent', () {
    test('is null before any terms are accepted', () async {
      expect(await repo.localConsent(), isNull);
    });

    test('round-trips through accept → reload', () async {
      final DateTime now = DateTime.utc(2026, 7, 3, 9, 30);
      await repo.acceptTerms(termsVersion: 'v3', now: now);

      final RecordingConsent? consent = await repo.localConsent();
      expect(consent, isNotNull);
      expect(consent!.accepted, isTrue);
      expect(consent.termsVersion, 'v3');
      expect(consent.acceptedAt, now);
      expect(consent.lastReaffirmedAt, isNull);
    });

    test('reaffirm updates lastReaffirmedAt without touching acceptance',
        () async {
      final DateTime accepted = DateTime.utc(2026, 1, 1);
      final DateTime reaffirmed = DateTime.utc(2026, 7, 1);
      await repo.acceptTerms(termsVersion: 'v3', now: accepted);
      await repo.reaffirm(reaffirmed);

      final RecordingConsent? consent = await repo.localConsent();
      expect(consent!.acceptedAt, accepted);
      expect(consent.lastReaffirmedAt, reaffirmed);
      expect(consent.termsVersion, 'v3');
    });

    test('acceptTerms clears a stale reaffirmation timestamp', () async {
      await repo.acceptTerms(
        termsVersion: 'v3',
        now: DateTime.utc(2026, 1, 1),
      );
      await repo.reaffirm(DateTime.utc(2026, 3, 1));

      // Re-accepting (e.g. a version bump) resets the reaffirmation clock.
      await repo.acceptTerms(
        termsVersion: 'v4',
        now: DateTime.utc(2026, 6, 2),
      );

      final RecordingConsent? consent = await repo.localConsent();
      expect(consent!.termsVersion, 'v4');
      expect(consent.lastReaffirmedAt, isNull);
    });
  });

  group('partner consent', () {
    test('is null when none exchanged for the link', () async {
      expect(await repo.partnerConsent('link-a'), isNull);
    });

    test('round-trips per link', () async {
      final DateTime acceptedAt = DateTime.utc(2026, 5, 5, 12);
      await repo.recordPartnerConsent(
        'link-a',
        RecordingConsent(
          accepted: true,
          termsVersion: 'v2',
          acceptedAt: acceptedAt,
        ),
      );

      final RecordingConsent? a = await repo.partnerConsent('link-a');
      expect(a, isNotNull);
      expect(a!.accepted, isTrue);
      expect(a.termsVersion, 'v2');
      expect(a.acceptedAt, acceptedAt);

      // Isolated per link.
      expect(await repo.partnerConsent('link-b'), isNull);
    });
  });

  group('link agreement', () {
    test('defaults to enabled when unset', () async {
      final RecordingLinkAgreement agreement = await repo.linkAgreement(
        'link-a',
      );
      expect(agreement.recordingEnabled, isTrue);
    });

    test('reflects an explicit disable, isolated per link', () async {
      await repo.setLinkRecordingEnabled('link-a', enabled: false);

      expect((await repo.linkAgreement('link-a')).recordingEnabled, isFalse);
      expect((await repo.linkAgreement('link-b')).recordingEnabled, isTrue);
    });

    test('can be re-enabled', () async {
      await repo.setLinkRecordingEnabled('link-a', enabled: false);
      await repo.setLinkRecordingEnabled('link-a', enabled: true);
      expect((await repo.linkAgreement('link-a')).recordingEnabled, isTrue);
    });
  });
}
