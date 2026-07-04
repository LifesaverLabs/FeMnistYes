// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The single authoritative predicate that decides whether conflict recording
/// may run at all (see `docs/sealed_recording_sync.md`).
///
/// Recording is **fail-closed**: NOTHING in the recording pipeline — not the
/// sealing ceremony, not even the ephemeral pre-roll ring buffer — may start
/// unless [RecordingConsentGate.evaluate] returns
/// [RecordingEligibility.allowed]. That requires **every partner's recording
/// consent**. Consent is not a separate opt-in: it is a **strict, always-
/// present requirement of both the general Terms & Conditions and the Privacy
/// Policy**, which every user must accept to use the app — so accepting the
/// terms at registration *is* the recording consent (carry that document
/// version as [RecordingConsent.termsVersion]).
///
/// The standing term for every link is therefore that recording is **on**. The
/// *only* exception is a couple, by mutual and freely given agreement,
/// disabling it for *their* link ([RecordingLinkAgreement]) — neither party can
/// do that alone, and the app should gently **encourage keeping it on** (it is
/// a safety feature) rather than nudge people to drop it.
///
/// Consent is **durable** — captured once and stored (the partner's copy
/// exchanged and signed when the pairing was established, which required both
/// to register and consent to paired recording) — so authorization does **not**
/// depend on the partner's device being present or connected at recording time.
/// A conflict is exactly when the other party's app may be closed or out of
/// range; conditioning recording on their live presence would let them disable
/// it simply by leaving. Presence/connectivity matters only for *replicating* a
/// sealed clip to the partner, which happens whenever the link is next
/// available (§5) — it never blocks capture.
///
/// **Deleted-app revocation gap.** If a partner deletes the app, their consent
/// is effectively revoked but there is **no signal** — they are simply gone —
/// so this gate cannot detect it and would still authorize the remaining user.
/// Because it cannot be closed technically, the mitigation is contractual: the
/// terms oblige each partner to **periodically re-confirm** with the other that
/// mutual yellow/red-recording consent still stands. [RecordingConsent.
/// isReaffirmationDue] drives the app-side reminder for that obligation. It is a
/// reminder only — staleness never blocks the gate (that would re-introduce a
/// presence-style dependency), it prompts the user to meet their T&C duty.
library;

/// Why recording is not permitted right now. Null reason ⇒ permitted.
enum RecordingBlockReason {
  /// This device's user has not accepted the conflict-recording terms.
  localConsentMissing,

  /// The partner's recording consent is not on file (not exchanged/accepted).
  partnerConsentMissing,

  /// The couple has, by mutual freely-given agreement, disabled conflict
  /// recording for this particular link (§3.0 opt-out).
  jointlyDisabled,
}

/// The per-link recording term. The default in every link is **enabled** — all
/// users agree to conflict recording at registration. A couple may, by mutual
/// and freely given agreement, disable it for *their* link; neither party can
/// change it alone. Re-enabling likewise takes both.
class RecordingLinkAgreement {
  const RecordingLinkAgreement.enabled() : recordingEnabled = true;
  const RecordingLinkAgreement.disabled() : recordingEnabled = false;

  /// Resolves a proposed change to the recording term. Recording is disabled
  /// ONLY when **both** parties have freely agreed to drop it; every other
  /// combination keeps the default (enabled). One partner wanting to opt out is
  /// never enough — they must get the other to freely agree.
  factory RecordingLinkAgreement.resolve({
    required final bool localAgreesToDisable,
    required final bool partnerAgreesToDisable,
  }) => (localAgreesToDisable && partnerAgreesToDisable)
      ? const RecordingLinkAgreement.disabled()
      : const RecordingLinkAgreement.enabled();

  final bool recordingEnabled;
}

/// A partner's acceptance of the conflict-recording terms, captured in the
/// ordinary course of registration. The partner's copy is exchanged (signed)
/// when the link is established.
class RecordingConsent {
  const RecordingConsent({
    required this.accepted,
    required this.termsVersion,
    this.acceptedAt,
    this.lastReaffirmedAt,
  });

  /// Whether the conflict-recording terms were affirmatively accepted.
  final bool accepted;

  /// The terms version accepted — lets a later required-version bump
  /// re-gate recording until re-consented.
  final String termsVersion;

  final DateTime? acceptedAt;

  /// When the user last re-confirmed with their partner that mutual yellow/red
  /// recording consent still stands (the T&C obligation). Null ⇒ not reaffirmed
  /// since [acceptedAt].
  final DateTime? lastReaffirmedAt;

  /// Granted when accepted against at least [requiredVersion] (when supplied).
  bool isGrantedFor([final String? requiredVersion]) =>
      accepted && (requiredVersion == null || termsVersion == requiredVersion);

  /// Whether a periodic re-confirmation prompt is due — the app-side nudge for
  /// the T&C obligation to check the partner still accepts mutual recording,
  /// compensating for the app's inability to detect a deleted-app "revoke".
  /// Reminder only: this never blocks [RecordingConsentGate.evaluate].
  bool isReaffirmationDue({
    required final Duration interval,
    required final DateTime now,
  }) {
    final DateTime? since = lastReaffirmedAt ?? acceptedAt;
    return since == null || now.difference(since) >= interval;
  }
}

/// The result of a gate check.
class RecordingEligibility {
  const RecordingEligibility.allowed() : blockedBy = null;
  const RecordingEligibility.blocked(final RecordingBlockReason reason)
    : blockedBy = reason;

  /// Null when recording is permitted; otherwise the first failing condition.
  final RecordingBlockReason? blockedBy;

  bool get allowed => blockedBy == null;
}

/// Evaluates whether conflict recording may run. Pure and side-effect-free so
/// it can gate every entry point identically.
class RecordingConsentGate {
  const RecordingConsentGate({this.requiredTermsVersion});

  /// When set, a partner's consent must match this exact terms version.
  final String? requiredTermsVersion;

  /// Returns [RecordingEligibility.allowed] only when the link's recording term
  /// is still enabled (not jointly opted out) AND both this user and the
  /// partner have granted recording consent. Does NOT depend on the partner
  /// being present or connected — consent is durable from registration.
  /// [agreement] defaults to enabled (the standing term for every link).
  /// Checked in a fixed order so the surfaced reason is stable and actionable.
  RecordingEligibility evaluate({
    required final RecordingConsent? localConsent,
    required final RecordingConsent? partnerConsent,
    final RecordingLinkAgreement agreement =
        const RecordingLinkAgreement.enabled(),
  }) {
    if (!agreement.recordingEnabled) {
      return const RecordingEligibility.blocked(
        RecordingBlockReason.jointlyDisabled,
      );
    }
    if (localConsent == null ||
        !localConsent.isGrantedFor(requiredTermsVersion)) {
      return const RecordingEligibility.blocked(
        RecordingBlockReason.localConsentMissing,
      );
    }
    if (partnerConsent == null ||
        !partnerConsent.isGrantedFor(requiredTermsVersion)) {
      return const RecordingEligibility.blocked(
        RecordingBlockReason.partnerConsentMissing,
      );
    }
    return const RecordingEligibility.allowed();
  }
}
