// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The single authoritative predicate that decides whether conflict recording
/// may run at all (see `docs/sealed_recording_sync.md`).
///
/// Recording is **off by default and fail-closed**: NOTHING in the recording
/// pipeline — not the sealing ceremony, not even the ephemeral pre-roll ring
/// buffer — may start unless [RecordingConsentGate.evaluate] returns
/// [RecordingEligibility.allowed]. That requires, simultaneously:
///
///  1. an **active partnered link** (paired AND the couple-sync link
///     currently established) — so a clip can only ever be captured while the
///     partner's device is present to receive its equal copy; and
///  2. **every partner's recording consent** accepted in the ordinary course
///     of registration (the terms & conditions that require consent to
///     conflict recording).
///
/// Any one of these missing → recording is fully inert (no audio is buffered
/// or captured).
library;

/// Why recording is not permitted right now. Null reason ⇒ permitted.
enum RecordingBlockReason {
  /// Not paired, or the couple-sync link is not currently established.
  noActiveLink,

  /// This device's user has not accepted the conflict-recording terms.
  localConsentMissing,

  /// The partner's recording consent is not on file (not exchanged/accepted).
  partnerConsentMissing,
}

/// A partner's acceptance of the conflict-recording terms, captured in the
/// ordinary course of registration. The partner's copy is exchanged (signed)
/// when the link is established.
class RecordingConsent {
  const RecordingConsent({
    required this.accepted,
    required this.termsVersion,
    this.acceptedAt,
  });

  /// Whether the conflict-recording terms were affirmatively accepted.
  final bool accepted;

  /// The terms version accepted — lets a later required-version bump
  /// re-gate recording until re-consented.
  final String termsVersion;

  final DateTime? acceptedAt;

  /// Granted when accepted against at least [requiredVersion] (when supplied).
  bool isGrantedFor([final String? requiredVersion]) =>
      accepted && (requiredVersion == null || termsVersion == requiredVersion);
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

  /// Returns [RecordingEligibility.allowed] only when the link is active AND
  /// both this user and the partner have granted recording consent. Checked in
  /// a fixed order so the surfaced reason is stable and actionable.
  RecordingEligibility evaluate({
    required final bool linkActive,
    required final RecordingConsent? localConsent,
    required final RecordingConsent? partnerConsent,
  }) {
    if (!linkActive) {
      return const RecordingEligibility.blocked(
        RecordingBlockReason.noActiveLink,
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
