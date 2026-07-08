# CLAUDE.md — saferyes-mobile

Guidance for Claude Code when working on the Safer Yes app. Repo-wide rules
(zsh, Jira-prefixed commits, no AI attribution, copyright header) are in the
root CLAUDE.md and apply here.

## What this app is

Safer Yes — consent management and personal safety for couples. Built from the
design prototype in `design/saferyes-mobile/` (HTML + screenshots + README).
**The design specs distilled from that prototype live in `docs/design_specs/`
and are the source of truth for copy, colors, and behavior.** Architecture
conventions: `docs/ARCHITECTURE.md`.

## Commands

```zsh
mise run models   # sync sherpa-onnx models from ../safeword-mobile (run once)
mise build        # flutter pub get
mise lint         # flutter analyze --no-fatal-infos
mise test         # flutter test
mise gen          # build_runner (drift codegen)
mise run ios      # run on iOS
mise run android  # run on Android
```

`flutter test` MUST pass before any commit.

## Key decisions (do not silently reverse)

- **Privacy-first**: all consent/journal/session data stays on-device
  (SQLCipher-encrypted drift DB). Couple data syncs phone-to-phone over encrypted BLE.
  Firebase is auth-only. No analytics. Fonts + ML models bundled/local.
- **Verifiable records**: important steps append to the hash-chained,
  device-key-signed `AuditLedger` (lib/data/ledger/). Never bypass it.
- **Biometric gate**: end-session, I'm-safe, SOS stand-down, unlink, sign-out,
  delete-account, journal bulk delete are only reachable through the gate.
- **i18n**: display strings belong in `lib/l10n/app_en.arb`
  (AppLocalizations); feature `*_copy.dart` files are transitional and get
  swept into ARB.
- **Design fidelity**: match `docs/design_specs/` verbatim (copy strings,
  hex tokens via `SyColors`, Lora/Albert Sans via `SyType`). The prototype's
  demo affordances are replaced by real systems, but their state effects are
  the contract. **One deliberate divergence**: the specs' placeholder partner
  "Sam" is NOT reproduced in code — the partner is referenced generically and a
  real pairing supplies the name. Do not "restore" Sam/`samSex`/`sobSam` to
  match the specs; the fabricated demo stand-in lives only in
  `lib/data/demo/demo_partner.dart` (see ARCHITECTURE rule 11).
- **Survivor support**: refers users to Project Callisto
  (https://www.projectcallisto.org) rather than building anonymous reporting
  in this first version.
- **Conflict recording is hard-gated (fail-closed)**: audio recording of a
  session (sealed around a yellow/red safeword) is OFF unless **both partners
  have accepted the conflict-recording terms**. That consent is NOT a separate
  opt-in — it is a strict, always-present requirement of BOTH the general Terms &
  Conditions AND the Privacy Policy (the sole exception being the mutual opt-out
  below), so accepting the terms at registration IS the consent. It requires the
  partners to have linked over the app in the past.
  Consent is durable; recording does **NOT** require the partner to be present
  or connected at capture time (that would let an abuser disable it by leaving).
  No mutual consent ⇒ no recording, not even the ephemeral pre-roll buffer. A
  deleted app silently "revokes" consent with no detectable signal, so the T&C
  oblige each partner to periodically re-confirm (app reminder via
  `RecordingConsent.isReaffirmationDue`, never a gate block). Recording is ON by
  default for every link; a couple may disable it for their link ONLY by mutual,
  independently-confirmed agreement (`RecordingLinkAgreement.resolve` — both must
  freely agree; neither alone), and the app should ENCOURAGE keeping it on (never
  dark-pattern toward off). Clips are equally owned (seal locally now, mirror to
  the partner when next connected, per-phone ledger); each partner may delete
  their OWN copy at will — a single clip, or via deleting the journal entry, or
  wiping the whole relationship history for that link (`deleteAllForLink`) — but
  neither can delete the other's copy. Design + threat model:
  `docs/sealed_recording_sync.md`; enforced by `RecordingConsentGate`. Capture is
  built and signed off: `StreamingRollingAudioBuffer` (gapless pre-roll splice),
  `ClipCipher`, `SessionRecordingService` (gate → seal → encrypt → store → ledger
  → replicate), and `MicPcmSource`; consent is captured when the T&C is accepted
  at onboarding. The pipeline is fully wired: `SessionRecordingBinder` drives
  the service from `SessionCubit` state, `DriftRecordingStore` persists
  metadata + ciphertext in the SQLCipher DB, and
  `CoupleSyncRecordingReplicator` mirrors clips over the live couple link
  (all assembled in `CoupleLink._attachRecording`).

## Layout

- `lib/core/` design tokens, shared widgets, utils (Clock!)
- `lib/domain/` pure logic (legality, five-nines, grades) — no Flutter imports
- `lib/features/<area>/` cubit + screens + widgets per area
- `lib/data/` drift DB, repositories, ledger, platform services
- `test/` mirrors lib/; bloc_test for cubits, exhaustive unit tests for logic

## Deliverable docs

- `MANDATORY_INTEGRATION_SETUP.md` — one-time developer setup (Firebase, etc.)
- `MANUAL_TESTING_REQUIRED.md` — device testing the developer must do
