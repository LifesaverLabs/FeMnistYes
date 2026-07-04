// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';

void main() {
  const gate = RecordingConsentGate();

  RecordingConsent granted([final String v = 'v1']) =>
      RecordingConsent(accepted: true, termsVersion: v);
  const declined = RecordingConsent(accepted: false, termsVersion: 'v1');

  test('permitted when both partners consent — no presence required', () {
    final e = gate.evaluate(localConsent: granted(), partnerConsent: granted());
    expect(e.allowed, isTrue);
    expect(e.blockedBy, isNull);
  });

  test('missing local consent blocks', () {
    expect(
      gate.evaluate(localConsent: null, partnerConsent: granted()).blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
    expect(
      gate
          .evaluate(localConsent: declined, partnerConsent: granted())
          .blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
  });

  test('missing partner consent blocks', () {
    expect(
      gate.evaluate(localConsent: granted(), partnerConsent: null).blockedBy,
      RecordingBlockReason.partnerConsentMissing,
    );
  });

  group('joint opt-out (default on; both must freely agree to disable)', () {
    test('default agreement is enabled — recording on', () {
      expect(const RecordingLinkAgreement.enabled().recordingEnabled, isTrue);
      // Gate omitting the agreement uses the enabled default.
      expect(
        gate
            .evaluate(localConsent: granted(), partnerConsent: granted())
            .allowed,
        isTrue,
      );
    });

    test('a mutually-disabled link blocks recording, over any consent', () {
      final e = gate.evaluate(
        localConsent: granted(),
        partnerConsent: granted(),
        agreement: const RecordingLinkAgreement.disabled(),
      );
      expect(e.allowed, isFalse);
      expect(e.blockedBy, RecordingBlockReason.jointlyDisabled);
    });

    test('opt-out resolves to disabled ONLY when both agree', () {
      RecordingLinkAgreement r({
        required final bool a,
        required final bool b,
      }) => RecordingLinkAgreement.resolve(
        localAgreesToDisable: a,
        partnerAgreesToDisable: b,
      );
      expect(r(a: true, b: true).recordingEnabled, isFalse); // both → disabled
      expect(
        r(a: true, b: false).recordingEnabled,
        isTrue,
      ); // one alone → stays on
      expect(
        r(a: false, b: true).recordingEnabled,
        isTrue,
      ); // one alone → stays on
      expect(r(a: false, b: false).recordingEnabled, isTrue); // default on
    });
  });

  group('reaffirmation reminder (T&C periodic re-confirm obligation)', () {
    final now = DateTime(2026, 7, 3);
    const interval = Duration(days: 30);

    test(
      'due when never reaffirmed and acceptance is older than the interval',
      () {
        final consent = RecordingConsent(
          accepted: true,
          termsVersion: 'v1',
          acceptedAt: now.subtract(const Duration(days: 31)),
        );
        expect(
          consent.isReaffirmationDue(interval: interval, now: now),
          isTrue,
        );
      },
    );

    test('not due when reaffirmed within the interval', () {
      final consent = RecordingConsent(
        accepted: true,
        termsVersion: 'v1',
        acceptedAt: now.subtract(const Duration(days: 400)),
        lastReaffirmedAt: now.subtract(const Duration(days: 5)),
      );
      expect(consent.isReaffirmationDue(interval: interval, now: now), isFalse);
    });

    test('due status NEVER blocks the gate (reminder only)', () {
      // Stale-but-accepted consent on both sides still permits recording.
      final stale = RecordingConsent(
        accepted: true,
        termsVersion: 'v1',
        acceptedAt: now.subtract(const Duration(days: 999)),
      );
      expect(stale.isReaffirmationDue(interval: interval, now: now), isTrue);
      expect(
        gate.evaluate(localConsent: stale, partnerConsent: stale).allowed,
        isTrue,
      );
    });
  });

  test('a required terms-version bump re-gates stale consent', () {
    const strict = RecordingConsentGate(requiredTermsVersion: 'v2');
    // Both accepted only v1 → blocked until re-consent to v2.
    expect(
      strict
          .evaluate(localConsent: granted(), partnerConsent: granted())
          .blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
    // Both on v2 → allowed.
    expect(
      strict
          .evaluate(localConsent: granted('v2'), partnerConsent: granted('v2'))
          .allowed,
      isTrue,
    );
  });
}
