<!-- Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved. -->

# Product Requirements Document: Partner Device Pairing — UX Integration & Safety Score

## 1. Executive Summary

### 1.1 Overview
The QR-authenticated Bluetooth pairing protocol (APP-304, commit `fe3de6c`) is implemented, tested, and secure — but unreachable: no screen in the app links to it. This feature integrates pairing into the product in two places: as a **scored setup topic in the Set-up Consent interface** (contributing to the safety score total) and as a **partner-device entry in the Partner & Account interface**, where successful pairing also raises the partner's verification level. Successful pairings are registered in the encrypted `partner_devices` database table (created in migration 012, currently unused) so devices are linked to partner records.

### 1.2 Goals
- **Primary**: Make Bluetooth partner pairing reachable and meaningful — completing it improves the user's safety score and partner verification status.
- **Secondary**: Link paired devices to partner records in the encrypted database, replacing pairing state that lives only in secure storage.
- **Tertiary**: Establish the device-pairing topic as a refreshable safety practice (periodic re-confirmation, like other consent topics).

### 1.3 Success Metrics
- Pairing is reachable from both the Set-up Consent and Partner & Account tabs in ≤2 taps.
- Completing a pairing updates the safety score total and letter grade without app restart.
- 100% of successful pairings produce a `partner_devices` row linked to the active partner.
- Partner verification icon on the Account screen reflects pairing immediately after completion.
- No regression in existing topic scoring (existing grades unchanged when the new topic is not completed — see Open Question 8.1).

## 2. Background & Context

### 2.1 Current State
- The pairing stack is complete and unit-tested (52 tests): `PairingProtocolService` (QR-authenticated handshake, X25519 + HKDF, AES-256-GCM), `PairingSessionController` (orchestration + secure-storage persistence), `BleCentralPairingTransport`/`BlePeripheralPairingTransport` (bluetooth_low_energy package, both roles in Dart), and `BluetoothPairingWidget` (self-contained UI with QR display/scan).
- **No entry point exists**: nothing references `BluetoothPairingWidget` or `showBluetoothPairingDialog`; `lib/presentation/screens/account/pairing/qr_scanner.dart` is an empty stub.
- Pairing state persists only in `flutter_secure_storage` (session key, partner public key, remote device id) — not linked to any partner record.

### 2.2 Existing Infrastructure to Reuse
- **Consent topic/score machinery**: `ConsentSettingsBloc.calculateScore()` sums `ConsentTopicConfig.scoreContribution` across topics (Birth Control, STD Talk, Recording, Safeword Practice); grades derive from mode-specific maxima (Complete: 110, Healthy: 85, Blitz: 50). Topics support `refreshIntervalDays` staleness.
- **Partner & Account screen** (`account_home_screen.dart`, bottom-nav index 3): Partner section with `_buildVerificationIcon()` rendering `VerificationLevel` (unverified → premium); navigates to `/partnerProfile`.
- **`PartnerProfile`**: `verificationLevel`, `verificationMethod`, `verificationTimestamp`, `verificationExpiry`, `trustScore`.
- **`PartnerDevice` model + `partner_devices` table** (migration 012): `partner_id`, `device_type`, `device_identifier`, `device_name`, `trust_level` (1–5), `last_seen`, `is_active`. Never populated.
- **Routing**: named routes in `main.dart` (`/consentBirthControl`, `/partnerProfile`, …); topics return a `ConsentTopicConfig` via `Navigator.pop(config)`.

### 2.3 User Needs
- A discoverable way to pair with a partner's phone during consent setup.
- Visible credit for the safety practice (score + verification badge).
- Confidence the paired device belongs to the verified partner, and a way to revoke it.

## 3. User Stories & Use Cases

### 3.1 Primary User Stories
1. As a user setting up consent, I want to pair with my partner's device so my safety score reflects that we have an authenticated channel.
2. As a user on the Partner & Account screen, I want to see whether my partner's device is paired and pair/re-pair from there.
3. As a user whose partner verification matters to me, I want a completed cryptographic pairing to raise my partner's verification level.
4. As a user ending a relationship, I want "Forget Paired Device" to remove the device link, lower the topic score, and revert pairing-derived verification.
5. As a returning user, I want a stale pairing (older than the refresh interval) to be flagged for re-confirmation like other consent topics.

### 3.2 Use Cases
- **UC1 — Pair during setup**: Set-up Consent → "Pair Partner Device" card → pairing screen → advertise QR / scan partner QR → handshake completes → card shows paired summary; score total and grade update.
- **UC2 — Pair from account**: Partner & Account → Partner section → "Partner device: Not paired" row → same pairing screen → on success, row shows device + verification icon upgrades.
- **UC3 — Foreign device nearby**: scanning connects to a stranger's Safeword → MAC verification fails fast → next candidate; no pairing with the wrong device.
- **UC4 — Revoke**: pairing screen → "Forget Paired Device" → secure storage wiped, `partner_devices` row deactivated, topic config reset, verification reverted if pairing-derived.

## 4. Functional Requirements

### 4.1 Pairing Screen & Route
- **FR-1.1**: New `PartnerDevicePairingScreen` (full screen, AppBar titled "Pair Partner Device") wrapping the existing `BluetoothPairingWidget`; registered as named route `/pairPartnerDevice` in `main.dart`.
- **FR-1.2**: The screen accepts optional arguments `{int? partnerId, ConsentTopicConfig? existingConfig}`. When opened from consent setup it pops a `ConsentTopicConfig` on completion (mirroring `std_talk_discussion_screen.dart`); when opened from the Account screen it pops nothing.
- **FR-1.3**: On successful pairing the screen triggers: (a) `partner_devices` registration (FR-4), (b) partner verification update (FR-3.3), (c) topic config creation (FR-2).
- **FR-1.4**: "Forget Paired Device" remains available on the screen and performs UC4.

### 4.2 Set-up Consent Topic (safety score)
- **FR-2.1**: Add topic `partner_device_pairing` to the topic list in `consent_settings_screen.dart`: title "Pair Partner Device", icon `Icons.bluetooth`, route `/pairPartnerDevice`.
- **FR-2.2**: Score contribution (decided): **+10** for an active verified pairing; 0 otherwise. No partial credit in v1.
- **FR-2.3**: `refreshIntervalDays: 90`. A pairing older than 90 days surfaces in `topicsNeedingRefresh`; refreshing means reconnecting (session restore) or re-pairing.
- **FR-2.4**: Card states: *Not set up* ("Pair with your partner's phone"), *Completed* (summary: device name/ID + paired date), *Needs refresh*.
- **FR-2.5**: Mode maxima updated to absorb the new topic (decided: Complete 110→120, Healthy 85→95; Blitz Start unchanged — the pairing topic is **excluded** from Blitz Start).
- **FR-2.6**: **Blitz Start post-session suggestion**: at the end of a Blitz Start session (session summary), if no active pairing exists, strongly suggest pairing now — a prominent, dismissible prompt ("Make next time safer — pair with your partner's phone") that navigates to `/pairPartnerDevice`. Shown once per session end; never shown when a pairing already exists.

### 4.3 Partner & Account Entry
- **FR-3.1**: In the Partner section of `account_home_screen.dart`, add a "Partner device" row beneath the partner identity line: paired state shows `Icons.bluetooth_connected` + device label + last-seen; unpaired shows `Icons.bluetooth` + "Not paired — tap to pair".
- **FR-3.2**: Tapping the row navigates to `/pairPartnerDevice` with the active partner's `partnerId`.
- **FR-3.3**: On successful pairing, update the active `PartnerProfile`: `verificationMethod = 'bluetooth_qr'`, `verificationTimestamp = now`, and raise `verificationLevel` to `standard` (decided; never lowering an existing higher level). The existing `_buildVerificationIcon()` then reflects it with no further UI work.
- **FR-3.4**: Pairing is **blocked until a partner profile exists** (decided). With no partner, the row reads "Add a partner to pair devices" and navigates to the add-partner flow; the consent topic card likewise directs to add a partner first.

### 4.4 Database Registration
- **FR-4.1**: On success, insert/update a `partner_devices` row: `partner_id` (active partner), `device_type = 'bluetooth'`, `device_identifier` = remote device id from `PairingSessionController.pairedDeviceId`, `device_name` = optional user label, `trust_level = 4` (authenticated pairing), `last_seen = now`, `is_active = 1`.
- **FR-4.2**: Re-pairing the same partner updates the existing row (idempotent upsert on `partner_id` + `device_type`).
- **FR-4.3**: Forget (UC4) sets `is_active = 0` (audit-preserving) and clears secure-storage keys via `PairingSessionController.forgetPairedDevice()`.
- **FR-4.4**: Successful reconnects update `last_seen`.

## 5. Technical Requirements

### 5.1 Components
| Component | File | Nature |
|---|---|---|
| `PartnerDevicePairingScreen` | `lib/presentation/screens/account/pairing/partner_device_pairing_screen.dart` (replaces empty `qr_scanner.dart` stub) | New |
| Route `/pairPartnerDevice` | `lib/main.dart` | Edit |
| Topic card + bloc wiring | `consent_settings_screen.dart`, `consent_settings_bloc.dart` | Edit |
| Account row | `account_home_screen.dart` | Edit |
| `PartnerDeviceRepository` (CRUD for `partner_devices`) | `lib/service/partner_device_repository.dart` | New |
| Verification update | reuse partner profile persistence path | Edit |

### 5.2 Data Flow
1. Screen owns a `PairingSessionController` (existing) and listens to `statusStream`.
2. `status == paired` → repository upsert (FR-4.1) → partner verification update (FR-3.3) → if launched from consent setup, build `ConsentTopicConfig(topicId: 'partner_device_pairing', scoreContribution: 10, completedAt: now, refreshIntervalDays: 90, summary: ...)` and `Navigator.pop(config)`.
3. `ConsentSettingsBloc` receives the config via the existing `UpdateTopicConfiguration` event; score/grade recompute automatically; `ConsentProgressProvider` updates the FAB.

### 5.3 Database
- `partner_devices` table already exists (migration 012). **Verify** the Drift schema class and generated code expose it; if migration 012 predates Drift-side table definitions, add the table class to `drift_database.dart` and run build_runner (no schema version bump needed if the SQL table is unchanged — confirm idempotency per the migration golden rule).
- No new migrations expected for v1.

### 5.4 Dependencies
- None added. Reuses `bluetooth_low_energy`, existing bloc/provider machinery, encrypted Drift database.

## 6. Non-Functional Requirements

### 6.1 Security & Privacy
- No protocol changes: single-use QR tokens, MITM-bound handshake, AES-256-GCM, no device-name changes (per APP-304).
- Session keys remain only in `flutter_secure_storage`; the database stores identifiers/metadata, never key material.
- Verification upgrades must be revoked when pairing is forgotten if `verificationMethod == 'bluetooth_qr'`.
- `partner_devices` rows live in the SQLCipher-encrypted database.

### 6.2 Performance
- Pairing screen unchanged (~1–2 s handshake worst case at 20-byte MTU).
- Score recomputation is in-memory summation — no perceptible cost.
- Account-screen row reads one indexed DB row; no scan on build.

### 6.3 Usability & Accessibility
- Both entry points reachable in ≤2 taps from their tab roots.
- Card/row states use text + icon (not color alone); status strings are screen-reader-friendly (already prose in the widget).
- Pairing failure states already produce actionable messages (expired QR, no device found).

## 7. Implementation Plan

### 7.1 Phase 1 — Screen, route, and Account entry ✅ DONE (commits 6538acc, 06177b3)
- Replace the `qr_scanner.dart` stub with `PartnerDevicePairingScreen`; register `/pairPartnerDevice`.
- Add the Partner & Account row (FR-3.1/3.2) with paired/unpaired states from secure storage (DB wiring lands in Phase 2).
- Tests: widget test for screen scaffolding; navigation test for the account row.

### 7.2 Phase 2 — Database registration & verification ✅ DONE (commit ea66ad5)
- `PartnerDeviceRepository` + Drift verification (5.3); upsert on pair, deactivate on forget, `last_seen` on reconnect.
- Partner verification update + revocation (FR-3.3, 6.1).
- Tests: repository unit tests (in-memory DB), verification upgrade/revert tests.
- Note: `last_seen` on reconnect is satisfied via the reconnect → `onPaired` → upsert path; `touchLastSeen()` exists as a lighter primitive for future use.

### 7.3 Phase 3 — Consent topic & scoring ✅ DONE (commit e17e8b8)
- Topic card, bloc registration, score contribution, mode maxima update, refresh interval (FR-2.1–2.5).
- Blitz Start post-session pairing suggestion (FR-2.6) in the session summary flow.
- Tests: bloc tests for score totals/grades with and without the topic; refresh-staleness test; suggestion shown/suppressed logic.
- Note: the pairing screen pops its `ConsentTopicConfig` only when launched with `fromConsentSetup: true` (Account-launched sessions stay on screen). `ConsentSettingsScreen` gained an injectable `database` for widget tests.

### 7.4 Phase 4 — Polish & device matrix 🔶 CODE COMPLETE — manual matrix pending
- Empty-partner flow (FR-3.4): verified implemented and covered (account tile + pairing screen + topic card all direct to add a partner first).
- Polish: paired account tile now shows the registered device's name and last-seen from the database (FR-3.1), falling back to secure-storage state for legacy pairings.
- Copy review: "Advertise My Device for Pairing" → "Show Pairing QR Code"; "Send messages" → "Send an encrypted message". Remaining strings reviewed and kept.
- Two-phone verification matrix: **manual, requires physical devices** — runnable checklist in `docs/qa_partner_device_pairing_matrix.md`.

## 8. Open Questions & Decisions

### 8.1 Score weighting — DECIDED (2026-06-09)
- **+10 points**; maxima raised (Complete 110→120, Healthy 85→95). **Blitz Start excludes the topic** but strongly suggests pairing at session end when no pairing exists (FR-2.6).

### 8.2 Verification level mapping — DECIDED (2026-06-09)
- Pairing grants **`standard`** verification (never lowers a higher level). Open sub-question: should `verificationExpiry` track the 90-day refresh interval?

### 8.3 Pairing without a partner profile — DECIDED (2026-06-09)
- **Blocked until a partner profile exists**; both entry points direct the user to add a partner first (FR-3.4).

### 8.4 Multi-device / multi-partner
- v1 assumes one paired device for the active partner. Is one-device-per-partner (multiple partners each with a device) needed now or future?

### 8.5 Stale-pairing UX
- After 90 days, does "refresh" require a full re-pair (new QR ceremony) or does a successful encrypted reconnect count? Proposed: reconnect counts; re-pair only if reconnect fails. Note Android→iOS reconnects may be unreliable due to iOS address rotation — re-pair is the fallback.

## 9. Future Enhancements
- NFC tap-to-pair and ephemeral-code entry as alternate strategies (see `prd_phone_bump_linking_feature.md`).
- Flic button ownership linked to `partner_devices`.
- Real-time consent coordination over the established encrypted channel (session sync, emergency signal to partner device).
- Trust-level evolution from connection history (`last_seen` streaks).

## 10. Appendix

### 10.1 Related Documentation
- `dev_docs_and_notes/bluetooth_notes.md` — pairing protocol design (post-APP-304).
- `docs/prd_phone_bump_linking_feature.md` — broader linking-strategy vision this feature is a subset of.
- `docs/prd_partners_database_feature.md` — partner/`partner_devices` schema background.
- Commits: `fe3de6c` (APP-304 pairing rebuild).

### 10.2 Technical References
- `lib/service/pairing_session_controller.dart` — pairing orchestration API consumed by the new screen.
- `lib/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart` — score calculation (`calculateScore`, `calculateGrade`, mode maxima).
- `lib/models/partner_device.dart`, `lib/models/partner_profile.dart` — data models.
