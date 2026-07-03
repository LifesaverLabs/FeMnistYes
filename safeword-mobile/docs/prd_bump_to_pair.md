# PRD: Bump to Pair & Cheating-Aware Disconnection

**Status:** Draft for review
**Author:** David Clayman (with Claude)
**Date:** 2026-07-01
**Build flag:** `BUMP_TO_PAIR` (compile-time dart-define, **off by default**)

---

## 1. Executive Summary

Pairing two lovers' phones today requires the QR ceremony — accurate and
secure, but fiddly. **Bump to pair** lets a couple pair by literally bumping
their phones together: a physical, mutual, playful gesture that matches the
spirit of the app.

Alongside it, this feature makes disconnection **cheating-aware**: unpairing
is no longer silent. The former partner is told, plainly and kindly, that the
pairing ended — and anyone who pairs with that person within the following
week is told a previous pairing recently ended. Safeword's whole premise is
honest signals between partners; a silent unpair is a dishonest signal.

### Goals

1. Pair two phones with a bump + one shared confirmation code, in under
   30 seconds, with no QR scanning.
2. No silent unpairs: the former partner always learns the pairing ended
   (immediately if reachable, on next app open otherwise).
3. Recent-disconnection transparency: a new partner pairing within 7 days of
   the user's last unpair sees that fact during pairing.
4. Ship dark: the entire feature is compiled out of entry points unless the
   build sets `--dart-define=BUMP_TO_PAIR=true`.

### Success metrics

- Bump pairing success rate ≥ 90% within two attempts (two-phone QA).
- SAS confirmation mismatch (MITM or cross-couple collision) rejects the
  session 100% of the time in tests.
- Unpair notice delivered in 100% of connected unpairs; tombstone written in
  100% of offline unpairs (verified by tests + QA).
- Zero behavior change in builds without the flag.

---

## 2. User Stories

- **US-1 (Pair):** As a couple, we open Safeword, both tap "Bump to pair,"
  tap our phones together, see the same 6-digit code on both screens,
  confirm, and we're paired.
- **US-2 (Honest goodbye):** As someone whose partner unpaired from me, I see
  a notification — "Your Safeword pairing with Alex ended" — rather than
  discovering a dead connection weeks later.
- **US-3 (Informed start):** As someone pairing with a new partner, if they
  unpaired from someone else within the last week, I see that during pairing
  ("Heads up — a previous pairing ended N days ago") before I finish.
- **US-4 (No surprises):** As a user of a store build without the flag, none
  of this exists: no bump UI, no changed unpair behavior.

---

## 3. Functional Requirements

### FR-1: Build gating

- `SecureConfig.bumpToPairEnabled` = `bool.fromEnvironment('BUMP_TO_PAIR')`
  (default **false**). Compile-time constant → dead-code elimination removes
  gated UI from release builds without the define.
- Gates: the "Bump to pair" entry point/mode, the unpair-notice send/receive
  paths, the tombstone write/read, and the 7-day disclosure exchange.
  Un-flagged builds keep today's exact pairing and (silent) forget behavior.
- Run with: `flutter run --dart-define=BUMP_TO_PAIR=true` (add to
  `mise run ios-dev`/`android` docs once stable).

### FR-2: Bump detection

- New `BumpDetector` service over `sensors_plus` user-accelerometer stream
  (gravity-excluded).
- A **bump** = acceleration magnitude ≥ 18 m/s² (tunable), followed by a
  600 ms refractory period. Emits `BumpEvent(at: DateTime)`.
- Detector runs only while the bump-pairing screen is armed; never in
  background; stream subscription torn down on leave.
- Injectable accelerometer stream + clock for tests.

### FR-3: Bump pairing ceremony

Both users open the bump screen (both phones armed):

1. **Local bump** starts a 10 s **rendezvous window**.
2. **Role assignment (as implemented):** symmetric across platforms — the
   ceremony is always foreground and screen-on, where every platform can
   both advertise and scan. Both phones advertise immediately and flip to
   scanner after random jitter (0.7–1.7 s) unless a central subscribed to
   their advertisement first; a jitter collision simply fails the round
   and the couple bumps again. (Earlier drafts platform-assigned the roles
   per the ambient rule; that asymmetry only matters for *background*
   advertising, which the bump ceremony never uses.)
3. **In-band credential:** on connect, the advertiser sends its pairing
   payload (today's QR JSON) over the link as a `bump_hello` message, plus
   its bump timestamp. Scanner requires |their bump − my bump| ≤ 3 s
   (intent gate, not a security gate) and feeds the payload into the
   existing `handleQrPayload()` handshake path.
4. **Handshake:** unchanged X25519/HKDF ceremony from the QR flow.
5. **SAS confirmation (the security gate):** because the credential traveled
   in-band, both devices derive a 6-digit code =
   `HKDF(sessionKey, info='safeword/bump-sas') mod 10^6`, display it, and
   each user confirms the codes match. Only after **both** confirm does the
   session persist (`registerPairedDevice`, verification upgrade, reference
   RSSI, division sync — identical to QR post-pairing). Decline or 45 s
   timeout → session keys discarded, state reset.
6. Verification method recorded as `bluetooth_bump` (parallel to
   `bluetooth_qr`) so the revert-on-forget logic keeps working.

**Threat model note:** QR pairing authenticates via the out-of-band QR. Bump
pairing replaces that with numeric comparison (SAS), the same class of
protection as Bluetooth Numeric Comparison. The bump-time correlation only
prevents accidental rendezvous with a nearby stranger also in bump mode.

### FR-4: Cheating-aware unpair — telling the former partner

**Applies to every pairing regardless of how it was created (QR or bump).**
On forget/unpair (screen forget button, or any future path), in order:

1. **Connected path:** if the sealed channel is live, send typed message
   `unpair_notice` `{at: iso8601}` before teardown (best-effort, 3 s budget).
2. **Offline path:** write a sealed **tombstone** blob
   (`{type: 'unpaired', at}`) to our side of the cloud-relay document
   *instead of* deleting the document. The former partner's watcher (or next
   app open) decrypts it, shows the notification, cleans up their local
   pairing state, and then deletes the relay document. An unacknowledged
   tombstone is opaque ciphertext and lingers harmlessly.
3. Record `users.last_unpaired_at = now` locally.
4. Proceed with today's teardown (deactivate device row, wipe session keys,
   revert verification).

Receiving `unpair_notice` (live) or tombstone (relay):
- Local notification — warm and honest, e.g. **"Your Safeword pairing
  ended"** / "Alex disconnected your paired devices. Take care of
  yourself. 💙"
- The receiver's app also releases its side (forget keys, deactivate row) so
  neither side holds a phantom pairing.

### FR-5: Recent-disconnection disclosure to the new partner

- After any successful pairing — **QR and bump equally**, in flagged
  builds — each side sends `pair_disclosure`
  `{lastUnpairAt: iso8601 | null}` over the sealed channel (alongside the
  existing `division_sync`). Cheating-awareness is a property of pairing
  itself, not of the bump modality.
- If the received `lastUnpairAt` is within **7 days**, store it on the
  partner row (`partners.disclosed_last_unpair_at`) and show a disclosure
  card on the pairing screen: honest, non-judgmental copy — e.g. **"Something
  to know"** / "Alex ended a previous Safeword pairing N day(s) ago. Every
  fresh start deserves an honest one."
- Older than 7 days or null → nothing shown, nothing stored.
- The window is evaluated by the **receiver** against the disclosed
  timestamp (sender sends the raw timestamp or null; sender omits nothing
  it has — honesty lives in the protocol, presentation lives in the UI).

### FR-6: Honesty boundaries (privacy section)

- All disclosure data flows only over the E2EE sealed channel or the E2EE
  cloud relay — never plaintext to any server. The server sees only that a
  pairing document's ciphertext changed.
- `last_unpaired_at` is self-reported by the app. A user with a modified
  client could suppress it; this feature raises the honesty baseline, it is
  not a forensic guarantee. Documented plainly here and in code comments.
- No identity of the *former* partner is ever disclosed to the new partner —
  only the fact and recency of a disconnection.
- The former partner's notification names the unpairing user only by the
  display name they already had for them.

---

## 4. Technical Design

### 4.1 New/changed database schema — Migration 021

- `users.last_unpaired_at TEXT` (nullable) — when this user last unpaired.
- `partners.disclosed_last_unpair_at TEXT` (nullable) — what this partner
  disclosed at pairing time.
- `partner_devices.unpaired_at TEXT` (nullable) — set on deactivation
  (explicit, replacing "infer from is_active flip time").
- Idempotent via PRAGMA table_info guards (pattern of migration 020);
  `DatabaseConfig.currentSchemaVersion` 20 → 21; build_runner regen.

### 4.2 New message types (`PartnerMessageType`)

- `bumpHello('bump_hello')` — advertiser → scanner: pairing payload + bump
  timestamp (pre-handshake, plaintext by necessity — carries the same data
  the QR displays publicly on a screen).
- `unpairNotice('unpair_notice')` — either side, sealed.
- `pairDisclosure('pair_disclosure')` — both sides post-pairing, sealed.

### 4.3 New services

- `lib/service/bump_detector.dart` — pure detection (stream in → bumps out).
- `lib/service/bump_pairing_coordinator.dart` — arms detector, runs
  rendezvous/role logic, drives `PairingSessionController` bump mode,
  surfaces SAS code + confirm/reject, exposes a small state machine
  (`armed → bumped → connecting → confirming → paired/failed`).
- `lib/service/unpair_notice_service.dart` — send-side (live + tombstone) and
  receive-side (router subscription + relay watcher + notification + local
  cleanup); owns the 7-day disclosure send/receive too.

### 4.4 Touched services

- `PairingProtocolService`: accept in-band payload (already has
  `handleQrPayload`); expose SAS derivation from session key.
- `PairingSessionController`: `startBumpAdvertising()` (advertise + send
  `bump_hello` on subscribe), `bumpPair()` (scan-side), gate persist on SAS
  confirmation callback.
- `PairingCloudRelay`: `putTombstone()` / tombstone-aware watcher;
  `deletePairingData()` called by the *receiver* after acknowledging.
- `partner_device_pairing_screen`: bump mode entry (flag-gated), SAS dialog,
  disclosure card.

### 4.5 Dependency

- `sensors_plus` (dry-run verified: resolves with 2 dependency changes, no
  win32/plus-family conflict). KGP impact checked at build time.

---

## 5. Non-Functional Requirements

- **Security:** SAS confirmation mandatory in bump mode; no persist without
  double confirmation. Session-key material never leaves secure storage.
- **Battery:** accelerometer subscribed only while the bump screen is armed.
- **Accessibility:** SAS code readable by screen readers; bump has a
  fallback hint pointing to QR pairing.
- **Copy:** warm, honest, non-clinical (per project voice); disclosure copy
  must not shame either partner.
- **Compatibility:** un-flagged builds bit-identical in behavior; flagged ↔
  un-flagged pairing degrades gracefully (unknown message types are already
  ignored by the codec's forward-compat path).

---

## 6. Implementation Plan

- **Phase 1 — Foundations:** migration 021, message types, `BumpDetector`,
  SAS derivation, build flag. *(tests first)*
- **Phase 2 — Cheating-aware unpair:** `UnpairNoticeService`, tombstones,
  disclosure exchange, notification + disclosure UI. *(tests first)*
- **Phase 3 — Bump ceremony:** coordinator, controller bump mode, bump
  screen UI + SAS dialog. *(tests first)*
- **Phase 4 — QA:** two-phone matrix (bump success, SAS mismatch reject,
  connected unpair, offline unpair → next-open notice, 7-day disclosure
  shown/expired), appended to `docs/qa_partner_device_pairing_matrix.md`.

## 7. Open Questions

1. Jira ticket for this work (new ticket vs existing).
2. Should the 7-day disclosure window be configurable later (per-couple)?
   V1: fixed 7 days.
3. Same-platform role tie-break uses random jitter — acceptable failure mode
   is "retry the bump," surfaced with friendly copy. OK for v1?
