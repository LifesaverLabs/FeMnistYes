// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent_terms.dart';

/// The current consumer-health-data consent version — **derived** from the
/// disclosed categories + disclosure ([ConsumerHealthConsentTerms.version]), so
/// it changes automatically whenever the substance changes. No manual bump; it
/// can't drift out of sync with what the consumer is shown (see COMPLIANCE.md).
String get kConsumerHealthConsentVersion => ConsumerHealthConsentTerms.version;

/// A recorded consumer-health-data consent: whether it was granted, the policy
/// version consented to, and when. [isCurrent] is the gate the app checks —
/// consent must be granted AND for the current version.
class ConsumerHealthConsent {
  const ConsumerHealthConsent({required this.granted, this.version, this.at});

  const ConsumerHealthConsent.none()
    : granted = false,
      version = null,
      at = null;

  final bool granted;
  final String? version;
  final DateTime? at;

  bool get isCurrent =>
      granted && version == kConsumerHealthConsentVersion;
}

/// Records the two **distinct** MHMDA consents — one to **collect** consumer
/// health data (read STI/STD test results from Apple Health / Health Connect),
/// and a separate one to **share** it (disclose status to a partner) — each
/// versioned, timestamped, and independently withdrawable, in the encrypted
/// on-device store. This persisted record is the app's proof of consent.
///
/// MHMDA requires the share consent to be "separate and distinct" from the
/// collect consent, and both to be a "freely given, specific, informed, opt-in"
/// affirmative act — so the UI must present each as its own explicit step, never
/// bundled into the general Terms.
class ConsumerHealthConsentRepository {
  ConsumerHealthConsentRepository(
    this._store, {
    final Clock clock = const SystemClock(),
  }) : _clock = clock;

  final SettingsStore _store;
  final Clock _clock;

  static const String _collect = 'health.consent.collect';
  static const String _share = 'health.consent.share';

  /// Consent to COLLECT (read) consumer health data.
  Future<ConsumerHealthConsent> collectConsent() => _read(_collect);
  Future<void> grantCollect() => _grant(_collect);
  Future<void> withdrawCollect() => _withdraw(_collect);

  /// Consent to SHARE consumer health data (separate and distinct per MHMDA).
  Future<ConsumerHealthConsent> shareConsent() => _read(_share);
  Future<void> grantShare() => _grant(_share);
  Future<void> withdrawShare() => _withdraw(_share);

  Future<ConsumerHealthConsent> _read(final String key) async {
    final bool granted = await _store.getBool('$key.granted');
    if (!granted) {
      return const ConsumerHealthConsent.none();
    }
    final String? version = await _store.getString('$key.version');
    final String? atIso = await _store.getString('$key.at');
    return ConsumerHealthConsent(
      granted: true,
      version: version,
      at: atIso == null ? null : DateTime.tryParse(atIso),
    );
  }

  Future<void> _grant(final String key) async {
    await _store.setBool('$key.granted', value: true);
    await _store.setString('$key.version', kConsumerHealthConsentVersion);
    await _store.setString('$key.at', _clock.now().toUtc().toIso8601String());
  }

  Future<void> _withdraw(final String key) async {
    await _store.setBool('$key.granted', value: false);
    // Keep the version/timestamp of the prior grant for the audit trail, but
    // stamp the withdrawal time.
    await _store.setString(
      '$key.withdrawnAt',
      _clock.now().toUtc().toIso8601String(),
    );
  }
}
