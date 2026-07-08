# Safer Yes — Architecture

## Layering

```
lib/
  main.dart / app.dart          — bootstrap, DI (MultiBlocProvider), routing
  core/
    theme/                      — SyColors, SyType, SyTheme (design tokens; single source)
    widgets/                    — shared design-system widgets (SyCard, SyPrimaryButton,
                                  SyChip, SyIconWell, SyBackRow, SyAdvisoryPanel,
                                  SyPrivacyPanel, SySheet, SyToggle, BiometricGateSheet)
    util/                       — Clock, formatters (fmtDate/fmtTs/fmtCountdown)
  domain/
    common.dart                 — Speaker, PersonRef, shared enums
    logic/                      — PURE functions (no Flutter imports): legality engine,
                                  five-nines math, grade maps, live-score rules,
                                  gps capture schedule, trend summary
  features/<area>/
    cubit/                      — <Area>Cubit + <Area>State (equatable, immutable)
    screens/                    — full-screen routes
    widgets/                    — feature widgets/sheets
  data/
    demo/                       — demo_partner.dart: the SINGLE home for the fabricated
                                  demo partner (generic identity + seed inventory).
                                  Delete for pairing-only testing against a real device.
    db/                         — drift database, tables, migrations
    repositories/               — persistence for cubits (interfaces + drift impls)
    ledger/                     — AuditLedgerService (hash-chained, device-key-signed
                                  records of all important steps)
    services/                   — platform services (listening, BLE sync, biometrics,
                                  pairing crypto) behind abstract interfaces
```

## Rules

1. **Design fidelity**: `docs/design_specs/*.md` are the contract — exact copy strings,
   hex colors, state semantics. The prototype's *state effects* are normative even where
   its demo affordances (speaker selector, connCycle, …) are replaced by real systems.
2. **Cubits are pure & synchronous** where possible; platform effects live behind
   injected service interfaces so tests run without devices. Time comes from an injected
   `Clock` (never `DateTime.now()` inline).
3. **Navigation is Navigator-based.** The prototype's boolean overlay flags become
   routes/sheets; cubit state holds *data + flow position*, not "is this screen open".
   Exception: in-session sub-state (caution/stopped/blocked) stays in SessionCubit.
4. **Biometric gate**: `end session, I'm-safe, SOS stand-down, unlink, sign out,
   delete account, journal bulk delete` are ONLY reachable through `BiometricGateSheet`
   (spec 07 §4.24). The gate takes a callback and arms it after local_auth success
   (PIN fallback).
5. **Privacy**: no data leaves the device except Firebase auth (identity only) and
   couple sync — over BLE when the partners are near, falling back when apart to
   the Firestore cloud relay, which carries ONLY AES-256-GCM ciphertext sealed
   with the pairing ECDH key (the same seal as BLE; frames are deleted on read
   and the FCM wake is content-free, so the server sees pairing metadata —
   linkId, author device id, timestamp — never payload content). Safewords and
   voiceprints are `directOnlyTypes`: BLE only, NEVER the relay. No analytics.
   Fonts/models bundled. Anything cloud-shaped must be listed in
   MANDATORY_INTEGRATION_SETUP.md.
6. **Verifiable records**: every important step (consent signatures, session start/end,
   safeword events, red stop, morning-after answers, bond certify/sever, STI seal,
   pairing/unlink, note edits, clip access) is appended to the hash-chained signed
   ledger via `AuditLedgerService.record(...)`. Cubits receive the ledger as an
   optional dependency (no-op default in tests).
7. **Naming collision fix** (spec 07 §4.9): consent-pulse and Change-PIN are separate
   cubits/events (`ConsentPulseCubit` vs `SecurityCubit.changePin*`).
8. **Copy**: all user-facing strings live in the feature's `*_copy.dart` file as
   `const` — verbatim from the specs (curly quotes, middots, em-dashes included).
9. **Tests**: bloc_test for every cubit; pure logic gets exhaustive unit tests;
   widget tests for each screen's key states. `flutter test` must pass before commit.
10. **Style**: package: imports, copyright header on every new file, dart format.
```dart
// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
```
11. **No fabricated partner identity in code.** The prototype/specs use "Sam" as a
    placeholder for the assigned partner. In the app the partner is referenced
    abstractly (`Speaker.partner`, `People.partner`, a partner name/parameter); a real
    pairing supplies the partner's name from their exchanged card. The one generic
    stand-in and all fabricated partner seed content live behind
    `data/demo/demo_partner.dart` (grep `DEMO SEED`) — never hard-code a partner name
    (or the prototype's short field names like `samSex`/`sobSam`) in feature code.
    Identifiers are spelled out (`partnerSex`, `soberPartner`, `pairingScreen`,
    `gradeIndex`) rather than abbreviated.
