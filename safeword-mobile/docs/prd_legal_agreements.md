# PRD: Legal Agreements — Wiring the User-Consents Module

**Status:** Draft for review
**Author:** David Clayman (with Claude)
**Date:** 2026-07-02
**Depends on:** existing `lib/features/user_consents/` module (built, currently unwired)

---

## 1. Executive Summary

Safeword ships a complete legal-consent module — age verification, terms
& conditions, privacy policy, optional consents (marketing, data
sharing, research), versioned documents, audit logs — that is **doubly
orphaned**: no screen ever invokes it, and nothing checks whether
consents were given. Meanwhile onboarding collects DOB, gender, email,
and an emergency contact with **no recorded privacy-policy acceptance
preceding the collection**.

This feature wires the module in, split by consequence:

1. **Blocking minimums** (age, ToS, privacy) at the *start* of
   onboarding — before any profile data is collected.
2. **Re-consent** at the splash gatekeeper when a document version
   changes (also catches existing installs that onboarded before this
   feature).
3. **Optional consents** as honest Settings toggles plus a just-in-time
   data-sharing record when the cloud relay is enabled.
4. **Review & withdraw** in a real Settings "Privacy & Legal" section
   (which also honestly fills the slot left by the removed dead
   "Privacy & Security" tile).

### Goals

- No PII collected before privacy-policy acceptance is recorded.
- Under-18 users are stopped at the door (the bloc's existing hard
  block), before any data exists to delete.
- A new mandatory-document version triggers re-consent on next launch.
- Every consent is recorded with the module's audit trail; optional
  consents are withdrawable any time.
- The gate **fails open** on repository errors: a database hiccup must
  never brick app entry. (Fail-open is a legal-risk tradeoff — flagged
  for counsel review.)

### Success metrics

- Fresh install: cannot reach profile creation without accepting terms
  + privacy; under-18 birth date dead-ends politely. (Widget tests.)
- Bumping a document version forces exactly one re-consent. (Unit +
  widget tests.)
- Withdrawing an optional consent records a declined action with audit
  log. (Unit tests.)
- Zero behavior change for a user whose consents are current.

---

## 2. User Stories

- **US-1:** As a new user, I confirm my age and accept the terms and
  privacy policy *before* Safeword asks me anything about myself.
- **US-2:** As a 16-year-old, I cannot get past the age screen, and
  Safeword never learns anything else about me.
- **US-3:** As an existing user, when Safeword updates its privacy
  policy, I'm asked to read and accept the new version on next launch —
  once.
- **US-4:** As a user, I can re-read the documents I accepted and turn
  optional consents (marketing, data sharing, research) on or off in
  Settings.
- **US-5:** As a user enabling the cloud status relay, my data-sharing
  consent is recorded at that moment — consent at the moment it matters.

---

## 3. Functional Requirements

### FR-1: Consent gate (new domain service)

- `ConsentGateService(repository)` with
  `Future<bool> mandatoryConsentsCurrent(String userId)`: true iff for
  **each** mandatory type (terms_and_conditions, privacy_policy) the
  user's latest consent exists, was granted, and points at the *current*
  document (`consent.documentId == currentDocument.documentId`) — so a
  version bump automatically invalidates.
- Note: the repository's `getPendingConsents()` is sync plumbing, not
  acceptance state; the gate composes from `getUserConsent` +
  `getCurrentDocument`.
- Ensures default documents exist before evaluating (the bloc's
  initializer pattern), so pre-existing installs evaluate against real
  documents rather than nulls.
- **Fail-open**: any repository exception logs and returns true.

### FR-2: Onboarding — blocking minimums before PII

- Welcome screen CTA routes to `/onboardingConsents` **before**
  `/onboardingCreateProfile`.
- Pre-profile there is no user id, so consents are recorded under a
  **provisional subject id** (UUID, persisted in SharedPreferences) and
  **re-keyed to the real user id** when the profile row is created
  (`ConsentRepository.reassignUser(from, to)` — one SQL UPDATE over
  user_consents + audit rows).
- The module's flow handles the rest unchanged: age hard-block (<18 →
  `ConsentAgeVerificationFailed`, no way forward), scroll-to-bottom
  acceptance for terms and privacy, decline-confirmation, optional
  consents offered once (skippable — they remain settable in Settings).
- If the user kills the app mid-flow, next launch lands back at
  onboarding start (existing first-time behavior); consents already
  granted under the provisional id are found and skipped by the gate.

### FR-3: Re-consent at the splash gatekeeper

- After successful auth and before navigating to the app, the
  gatekeeper resolves the current user id and asks the gate. When
  mandatory consents are missing/stale, it pushes
  `ConsentOnboardingScreen(userId)` (with the profile's birth date so
  age re-entry is skipped) and proceeds only on completion.
- Covers both **document version bumps** and **existing installs** that
  onboarded before this feature (their first launch after update asks
  once).
- Fail-open per FR-1.

### FR-4: Settings — "Privacy & Legal"

- New tile + screen under Settings:
  - **Documents**: view current Terms & Conditions and Privacy Policy
    (read-only render of the stored document body + version).
  - **Optional consents**: switches for marketing communications, data
    sharing, research participation. Toggling records a granted/
    declined `UserConsent` (method: settings) with audit log — withdraw
    is a first-class action, not a deletion.
- Replaces (honestly, this time) part of the dead "Privacy & Security"
  tile removed in the APP-309 cleanup.

### FR-5: Just-in-time data sharing

- Enabling the cloud status relay records a granted data-sharing
  consent at that moment (method: settings); disabling records a
  declined one. The relay toggle continues to work regardless — the
  consent record is the paper trail, not a second gate.

### FR-6: Honesty boundaries

- All consent rows stay in the local encrypted database (the module's
  sync fields remain unused in v1 — no server upload).
- The gate never blocks on network; documents are local defaults from
  `ConsentDefaultDocuments`.
- ⚠️ **For counsel**: fail-open behavior, the retroactive prompt for
  existing users, and the default document texts themselves need legal
  review before a store release.

---

## 4. Technical Design

- **New**: `lib/features/user_consents/domain/consent_gate_service.dart`;
  `reassignUser` on `ConsentRepository` (+ impl);
  `lib/presentation/screens/settings/privacy_legal_screen.dart`
  (+ `/privacyLegal` route + Settings tile).
- **Touched**: onboarding welcome CTA (route to consents first, carry
  provisional id); profile-creation completion (re-key call); splash
  gatekeeper (gate check + push); cloud-relay toggle call site (JIT
  record); main.dart route for `/privacyLegal`.
- **Unchanged**: ConsentBloc, ConsentOnboardingScreen, document widgets,
  schema (tables already exist — no migration).
- No feature flag: this is correctness/compliance UI with deterministic
  flow; safety valve is the fail-open gate.

## 5. Implementation Plan (test-first per CLAUDE.md)

- **Phase 1**: gate service + reassignUser (unit tests on in-memory
  drift: current/stale/missing/declined/fail-open; re-key moves rows).
- **Phase 2**: onboarding wiring (widget tests: welcome routes to
  consents before profile; provisional id recorded; re-key on profile
  create).
- **Phase 3**: splash re-consent (widget test with injected gate:
  stale → pushes consent screen, current → straight through, error →
  straight through).
- **Phase 4**: Privacy & Legal screen + JIT relay record (widget +
  unit tests); a11y guideline test added for the new screen.

## 6. Open Questions

1. Jira ticket for this work.
2. Should optional-consent *withdrawal* also disable the corresponding
   feature (e.g. withdrawing data sharing turns the relay off)? V1: yes
   for the relay (symmetry), no other feature is bound yet.
3. Default document texts are engineering placeholders — counsel review
   before store release.
