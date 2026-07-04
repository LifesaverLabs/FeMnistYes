// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';

void main() {
  const gate = RecordingConsentGate();

  RecordingConsent granted([final String v = 'v1']) =>
      RecordingConsent(accepted: true, termsVersion: v);
  const declined = RecordingConsent(accepted: false, termsVersion: 'v1');

  test('permitted only when link is active AND both partners consent', () {
    final e = gate.evaluate(
      linkActive: true,
      localConsent: granted(),
      partnerConsent: granted(),
    );
    expect(e.allowed, isTrue);
    expect(e.blockedBy, isNull);
  });

  test('no active link (partner not present) blocks — fail closed', () {
    // Even with both consents on file, an inactive link blocks recording.
    final e = gate.evaluate(
      linkActive: false,
      localConsent: granted(),
      partnerConsent: granted(),
    );
    expect(e.allowed, isFalse);
    expect(e.blockedBy, RecordingBlockReason.noActiveLink);
  });

  test('missing local consent blocks', () {
    expect(
      gate
          .evaluate(
            linkActive: true,
            localConsent: null,
            partnerConsent: granted(),
          )
          .blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
    expect(
      gate
          .evaluate(
            linkActive: true,
            localConsent: declined,
            partnerConsent: granted(),
          )
          .blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
  });

  test('missing partner consent blocks', () {
    expect(
      gate
          .evaluate(
            linkActive: true,
            localConsent: granted(),
            partnerConsent: null,
          )
          .blockedBy,
      RecordingBlockReason.partnerConsentMissing,
    );
  });

  test('link checked before consent — surfaced reason is stable', () {
    // Nothing on file at all: the actionable first failure is the link.
    final e = gate.evaluate(
      linkActive: false,
      localConsent: null,
      partnerConsent: null,
    );
    expect(e.blockedBy, RecordingBlockReason.noActiveLink);
  });

  test('a required terms-version bump re-gates stale consent', () {
    const strict = RecordingConsentGate(requiredTermsVersion: 'v2');
    // Both accepted only v1 → blocked until re-consent to v2.
    expect(
      strict
          .evaluate(
            linkActive: true,
            localConsent: granted(),
            partnerConsent: granted(),
          )
          .blockedBy,
      RecordingBlockReason.localConsentMissing,
    );
    // Both on v2 → allowed.
    expect(
      strict
          .evaluate(
            linkActive: true,
            localConsent: granted('v2'),
            partnerConsent: granted('v2'),
          )
          .allowed,
      isTrue,
    );
  });
}
