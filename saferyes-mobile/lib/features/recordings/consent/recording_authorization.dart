// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';

/// Version of the Terms & Conditions + Privacy Policy whose conflict-recording
/// clause is in force. Accepting the terms records consent against this; a bump
/// re-gates recording until re-accepted.
const String kRecordingTermsVersion = '2026-07-01';

/// Composes durable, persisted consent ([RecordingConsentRepository]) with the
/// pure [RecordingConsentGate] to answer, per link, whether conflict recording
/// may run — and to record the consent decisions that feed it.
///
/// The gate is fail-closed: without both partners' consent, or after a mutual
/// opt-out, [evaluate] blocks. This service only reads and persists; it never
/// starts capture.
class RecordingAuthorization {
  const RecordingAuthorization(
    this._repository, {
    this.gate = const RecordingConsentGate(),
  });

  final RecordingConsentRepository _repository;
  final RecordingConsentGate gate;

  /// Loads local + partner consent and the link's recording term, then asks the
  /// gate whether recording is permitted for [linkId].
  Future<RecordingEligibility> evaluate(final String linkId) async {
    final RecordingConsent? local = await _repository.localConsent();
    final RecordingConsent? partner = await _repository.partnerConsent(linkId);
    final RecordingLinkAgreement agreement = await _repository.linkAgreement(
      linkId,
    );
    return gate.evaluate(
      localConsent: local,
      partnerConsent: partner,
      agreement: agreement,
    );
  }

  /// Whether the periodic re-confirmation prompt is due for the local user.
  /// Returns true when there is no local consent yet (nothing to reaffirm from).
  Future<bool> isReaffirmationDue({
    required final Duration interval,
    required final DateTime now,
  }) async {
    final RecordingConsent? local = await _repository.localConsent();
    if (local == null) {
      return true;
    }
    return local.isReaffirmationDue(interval: interval, now: now);
  }

  /// Records the local user's acceptance of the recording terms.
  Future<void> acceptTerms({
    required final String termsVersion,
    required final DateTime now,
  }) => _repository.acceptTerms(termsVersion: termsVersion, now: now);

  /// Records that the local user re-confirmed mutual recording consent at [now].
  Future<void> reaffirm(final DateTime now) => _repository.reaffirm(now);

  /// Persists the partner's exchanged recording [consent] for [linkId].
  Future<void> recordPartnerConsent(
    final String linkId,
    final RecordingConsent consent,
  ) => _repository.recordPartnerConsent(linkId, consent);

  /// Resolves a proposed mutual opt-out for [linkId], persists the resulting
  /// recording term, and returns it. Recording is disabled only when both
  /// parties freely agree; every other combination keeps it enabled.
  Future<RecordingLinkAgreement> resolveOptOut(
    final String linkId, {
    required final bool localAgreesToDisable,
    required final bool partnerAgreesToDisable,
  }) async {
    final RecordingLinkAgreement agreement = RecordingLinkAgreement.resolve(
      localAgreesToDisable: localAgreesToDisable,
      partnerAgreesToDisable: partnerAgreesToDisable,
    );
    await _repository.setLinkRecordingEnabled(
      linkId,
      enabled: agreement.recordingEnabled,
    );
    return agreement;
  }
}
