// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';

/// Durable store for conflict-recording consent and per-link recording terms,
/// persisted through the on-device [SettingsStore] (see
/// `docs/sealed_recording_sync.md`).
///
/// Consent is not a separate opt-in: accepting the general Terms & Conditions
/// and Privacy Policy at registration *is* the local user's recording consent,
/// carrying the accepted document version. The partner's consent is captured
/// per link when the pairing is established. Recording is ON by default for
/// every link; a couple may disable it for *their* link only by mutual
/// agreement.
class RecordingConsentRepository {
  const RecordingConsentRepository(this._store);

  final SettingsStore _store;

  // --- Local consent (this device's user) -------------------------------

  static const String _localAccepted = 'recording.local.accepted';
  static const String _localTermsVersion = 'recording.local.termsVersion';
  static const String _localAcceptedAt = 'recording.local.acceptedAt';
  static const String _localReaffirmedAt = 'recording.local.reaffirmedAt';

  /// Records that the local user accepted the recording terms (by accepting the
  /// T&C + Privacy Policy) at [now], carrying [termsVersion]. Clears any stale
  /// reaffirmation timestamp — reaffirmation is measured from this acceptance.
  Future<void> acceptTerms({
    required final String termsVersion,
    required final DateTime now,
  }) async {
    await _store.setBool(_localAccepted, value: true);
    await _store.setString(_localTermsVersion, termsVersion);
    await _store.setString(_localAcceptedAt, now.toIso8601String());
    await _store.remove(_localReaffirmedAt);
  }

  /// Records that the local user re-confirmed with their partner (the T&C
  /// re-confirmation obligation) at [now].
  Future<void> reaffirm(final DateTime now) =>
      _store.setString(_localReaffirmedAt, now.toIso8601String());

  /// The local user's recording consent, or null if the terms were never
  /// accepted on this device.
  Future<RecordingConsent?> localConsent() async {
    final bool accepted = await _store.getBool(_localAccepted);
    if (!accepted) {
      return null;
    }
    final String? version = await _store.getString(_localTermsVersion);
    if (version == null) {
      return null;
    }
    return RecordingConsent(
      accepted: true,
      termsVersion: version,
      acceptedAt: _parseDate(await _store.getString(_localAcceptedAt)),
      lastReaffirmedAt: _parseDate(await _store.getString(_localReaffirmedAt)),
    );
  }

  // --- Partner consent (per link) ---------------------------------------

  String _partnerAccepted(final String linkId) =>
      'recording.link.$linkId.partner.accepted';
  String _partnerTermsVersion(final String linkId) =>
      'recording.link.$linkId.partner.termsVersion';
  String _partnerAcceptedAt(final String linkId) =>
      'recording.link.$linkId.partner.acceptedAt';

  /// Persists the partner's recording [consent] for the link [linkId] — the
  /// signed copy exchanged when the pairing was established.
  Future<void> recordPartnerConsent(
    final String linkId,
    final RecordingConsent consent,
  ) async {
    await _store.setBool(_partnerAccepted(linkId), value: consent.accepted);
    await _store.setString(_partnerTermsVersion(linkId), consent.termsVersion);
    final DateTime? acceptedAt = consent.acceptedAt;
    if (acceptedAt == null) {
      await _store.remove(_partnerAcceptedAt(linkId));
    } else {
      await _store.setString(
        _partnerAcceptedAt(linkId),
        acceptedAt.toIso8601String(),
      );
    }
  }

  /// The partner's recording consent on file for [linkId], or null if none has
  /// been exchanged/accepted.
  Future<RecordingConsent?> partnerConsent(final String linkId) async {
    final bool accepted = await _store.getBool(_partnerAccepted(linkId));
    if (!accepted) {
      return null;
    }
    final String? version = await _store.getString(
      _partnerTermsVersion(linkId),
    );
    if (version == null) {
      return null;
    }
    return RecordingConsent(
      accepted: true,
      termsVersion: version,
      acceptedAt: _parseDate(
        await _store.getString(_partnerAcceptedAt(linkId)),
      ),
    );
  }

  // --- Per-link recording term (opt-out) --------------------------------

  String _linkRecordingEnabled(final String linkId) =>
      'recording.link.$linkId.recordingEnabled';

  /// Sets whether conflict recording is enabled for [linkId]. The default when
  /// unset is enabled; this is written only after a mutual opt-out decision.
  Future<void> setLinkRecordingEnabled(
    final String linkId, {
    required final bool enabled,
  }) => _store.setBool(_linkRecordingEnabled(linkId), value: enabled);

  /// The recording term for [linkId] — [RecordingLinkAgreement.enabled] by
  /// default (the standing term for every link), [RecordingLinkAgreement.
  /// disabled] only when explicitly set to false by mutual agreement.
  Future<RecordingLinkAgreement> linkAgreement(final String linkId) async {
    final bool enabled = await _store.getBool(
      _linkRecordingEnabled(linkId),
      fallback: true,
    );
    return enabled
        ? const RecordingLinkAgreement.enabled()
        : const RecordingLinkAgreement.disabled();
  }

  static DateTime? _parseDate(final String? iso) =>
      iso == null ? null : DateTime.tryParse(iso);
}
