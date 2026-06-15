# Product Requirements Document: Partner Proximity, Green Mode & Cloud Status Relay

- **Date**: 2026-06-10
- **Status**: Approved for implementation (Phase 1 in progress)
- **Builds on**: `prd_partner_device_pairing_integration.md` (QR-authenticated
  Bluetooth pairing, APP-304/APP-305), `decision_native_asr_for_listening.md`

## 1. Executive Summary

### 1.1 Overview
Paired partners' phones automatically reconnect their encrypted Bluetooth
channel whenever both apps are alive and the phones are in range, showing an
honest, zone-based closeness indicator derived from signal strength. On top of
presence, partners can each set a **proceptivity status** ("Green mode" —
Dark Green / Light Green / Yellow / Red with a manual selector and a weekly
schedule, where Dark Green signals strong interest in consent and Light Green
a lighter openness) that syncs
through an end-to-end-encrypted cloud relay, so each partner sees the other's
status even when one or both apps are closed. When both partners are Green,
the app suggests starting a consent session — immediately and in person when
the phones sense each other nearby, or via push notification otherwise.

### 1.2 Goals
- Make the paired channel ambient: no manual Reconnect when the couple is
  together with their apps alive.
- Communicate closeness honestly: zones and signal bars, never fake meters.
- Let partners signal receptivity to intimacy on their own schedule, privately.
- Convert "both Green" into a gentle, rate-limited session suggestion that
  works when at most one app is open (the common case).

### 1.3 Success Metrics
- Ambient reconnect within 15s of both apps foregrounded in range (same-room).
- Zone indicator stable (no flapping) when devices are stationary.
- Suggestion notification delivered within 60s of the second partner turning
  Green (network permitting), never more than once per 6 hours.
- Zero plaintext proceptivity or proximity data on the server (verified by
  design review of the relay schema).

## 2. Background & Constraints

- BLE proximity requires **both apps alive** (foreground or background). A
  phone whose Safeword app is off emits only OS-level radio traffic with
  rotating anonymized identifiers — deliberate anti-tracking design we will
  not attempt to defeat. UI copy must say "not nearby — or app closed".
- iOS apps advertising in background move their service UUID to the overflow
  area, which Android scanners cannot see. Ambient roles are therefore
  **platform-assigned**: Android advertises, iOS scans; Android↔Android keeps
  pairing-time roles; iOS↔iOS works either way.
- Only the scanning side can measure RSSI; it shares computed zones over the
  AES-GCM channel so both phones display the same closeness.
- RSSI→distance is physically coarse (body attenuation, multipath, pockets).
  Zones with hysteresis + a per-couple calibration sample captured during the
  QR ceremony (phones inches apart) are the honest presentation.
- Proceptivity must work app-closed → **cloud relay**: Firestore document per
  pairing holding only ciphertext (AES-GCM under a key HKDF-derived from the
  pairing session key), addressed by a pairing ID derived from the pairing
  public keys. The server can never read status; it learns only the pairing
  ID, ciphertext sizes, and update timing. FCM data pushes wake the partner's
  device, which decrypts and evaluates locally.

## 3. User Stories

- As a partner, when we're both home with our apps open, our phones find each
  other without me touching anything, and I can see we're "in the same room".
- As a partner, I set myself Green for the evening (or on my recurring Friday
  window) and my partner can see that — even if their app was closed when I
  set it.
- As a partner, when we're both Green, I get one gentle nudge to start a
  consent session — not a barrage.
- As a privacy-conscious user, nothing senses or shares anything until *I*
  turn it on, my partner has to turn theirs on too, and the server can't read
  any of it.

## 4. Functional Requirements

### 4.1 Ambient proximity (Phase 1)
- **FR-1.1** Double opt-in, off by default: a local toggle gates all ambient
  advertising/scanning; an ambient connection therefore requires both
  partners opted in. Partner's opt-in state is exchanged on connect
  (`status_sync`) and shown honestly.
- **FR-1.2** Ambient monitor runs while the app is alive (foreground or
  background): Android via a foreground service (connectedDevice type), iOS
  via the declared bluetooth background modes. Suspends fully when the app
  process ends.
- **FR-1.3** Platform-assigned ambient roles with `role_select` negotiation;
  scanner duty cycle 10s scan / 20s idle, ×1.5 backoff (cap 60s foreground,
  180s background); connected RSSI poll 2s foreground / 10s background.
- **FR-1.4** Zones relative to pairing-time reference RSSI: Touching/Very
  close, Same room, Far, Out of range; 0–4 signal bars; EMA smoothing,
  outlier rejection, 4dB hysteresis, 2-poll debounce. Scanner sends zones to
  the peer on change + 10s heartbeat; 30s staleness → Out of range.
- **FR-1.5** Each ambient connect updates `partner_devices.last_seen`
  (existing `touchLastSeen`). Zones and raw RSSI are never persisted.
- **FR-1.6** UI: proximity card (zone label + bars + partner opt-in state +
  honest empty states) on the Account screen; opt-in toggle with copy that
  sets the both-apps-alive expectation; pairing screen keeps priority via an
  interactive lease (ambient monitor pauses while it's open).

### 4.2 Green mode / proceptivity (Phase 2)
- **FR-2.1** Per-partner status on a four-step scale, default red:
  - **Dark Green** — strong interest in consent now / during this window;
  - **Light Green** — open to consent, lighter interest;
  - **Yellow** — maybe, ask first;
  - **Red** — not now.
  Manual selection via modal sheet with duration (1h / 4h / rest of today /
  until changed); optional weekly schedule windows each carrying their own
  green intensity (Dark or Light); manual selection overrides schedule until
  expiry.
- **FR-2.2** Effective status re-evaluated continuously (1-min timer while
  alive; on push receipt otherwise); exchanged over BLE when connected and
  through the cloud relay always (when cloud opt-in enabled).
- **FR-2.3** Cloud relay (separate opt-in from BLE proximity): Firestore doc
  `pairings/{pairingId}` with per-side ciphertext blobs; deleted on
  forget-device; pairing ID + cloud key rotate on re-pair.
- **FR-2.4** UI: status tile on Account screen; modal selector sheet; weekly
  schedule editor (`/proceptivitySchedule`).

### 4.3 Session suggestion (Phase 3)
- **FR-3.1** Cloud-first: on a partner's status change, an opaque FCM data
  push wakes this device; it decrypts, evaluates "both effective statuses
  in a Green band (Dark or Light)" locally, checks the rate limit, and posts
  a notification deep-linking to the consent home. Works with zero or one
  app open. Copy reflects intensity: both Dark Green earns the warmest
  wording; mixed Dark/Light or both Light stays gentler.
- **FR-3.2** BLE enhancement: when both apps are alive, both in a Green
  band, and zone ∈ {Touching, Same room}, show the immediate in-app
  suggestion card.
- **FR-3.3** Shared rate limit across both paths: at most one suggestion per
  6 hours (`proceptivity_states.last_suggestion_at`), dismissible, never
  during an active session.

## 5. Technical Requirements

See the approved implementation plan for component-level detail. Summary:

| Component | File | Nature |
|---|---|---|
| Connection manager (single controller + lease) | `lib/service/pairing_connection_manager.dart` | New |
| Ambient monitor | `lib/service/proximity_service.dart` | New |
| RSSI→zone estimator (pure) | `lib/service/proximity_estimator.dart` | New |
| Typed message codec/router | `lib/service/partner_message_codec.dart`, `partner_message_router.dart` | New |
| Proceptivity models/repo/service | `lib/models/proceptivity.dart`, `lib/service/proceptivity_*.dart` | New (Phase 2) |
| Cloud relay | `lib/service/pairing_cloud_relay.dart` + Firestore rules + FCM trigger | New (Phase 2) |
| Suggestion service + card | `lib/service/session_suggestion_service.dart`, `lib/presentation/screens/consent/widgets/session_suggestion_card.dart` | New (Phase 3) |
| Transport RSSI threading | `lib/service/ble_pairing_transport.dart`, `pairing_session_controller.dart` | Edit |
| Pairing UI rewire (manager + calibration) | `lib/presentation/widgets/bluetooth_pairing.dart`, `.../partner_device_pairing_screen.dart` | Edit |
| Migration 019 | `lib/database/migrations/migration_019_add_partner_proximity.dart` + config/registry/Drift regen | New |
| Account surfaces | `account_home_screen.dart` + new tiles/cards | Edit/New |

Message envelope: JSON `{env:1, type, ts, seq, payload}` over the existing
sealed channel; non-JSON treated as legacy free text; unknown types ignored;
per-type staleness drop. Types: `status_sync`, `proximity_zone`,
`green_status`, `opt_in_state`, `role_select`.

## 6. Non-Functional Requirements

### 6.1 Privacy & Security
- Double opt-in for BLE proximity; separate opt-in for cloud relay; all off
  by default; one-tap disable; disabling notifies the partner honestly.
- Server stores ciphertext only; keys never leave secure storage; pairing ID
  is derived (SHA-256 of sorted pairing public keys), not a user identifier.
- No persistence of zones, RSSI samples, or any location-like history —
  current-state only, in the encrypted local DB.
- Forget-device revokes everything: BLE session, relay document, derived keys.
- Threat model documented: the server (and a Firestore breach) learns pairing
  IDs, blob sizes, and update timing — never status, identity linkage beyond
  Firebase auth, or proximity.

### 6.2 Performance & Battery
- Foreground duty cycle ≤ 33% scan time; background cadence relaxed (≥3×
  slower); advertising is low-power by nature. Measure with Battery
  Historian / Xcode Energy before tuning constants.
- Zone updates ≤ 1 per ~4s (debounce); UI updates coalesced.

### 6.3 Usability & Accessibility
- Zones expressed in words + bars (not color alone); screen-reader-friendly
  labels ("Very close", "Same room", "Not nearby — or their app is closed").
- Copy never promises distance in meters; opt-in copy states the
  both-apps-alive requirement and the Android persistent notification.

## 7. Implementation Plan

- **Phase 1 — Proximity engine + zones UI + opt-in** ✅ DONE (commits
  6b20ccd, fd2da2b, c67684d, 4499a9c, 066bb1b).
- **Phase 2 — Green mode + cloud relay** ✅ DONE (commits 9cf8ebe, 7482ae3,
  400e5d3; Firestore rules 68092f9, released to saferyes-mobile 2026-06-10).
- **Phase 3 — Session suggestions** ✅ DONE: cloud-first trigger
  evaluated on-device, BLE-enhanced in-person card on the consent home,
  6-hour rate limiting, content-free FCM wake-up (background handler +
  `functions/index.js` topic fan-out). `onPairingStatusUpdate` deployed to
  us-central1 (Node 22, 2nd gen) 2026-06-10; project pinned via
  `.firebaserc` (commit 722a474). Remaining for iOS push delivery only:
  APNs auth key uploaded to Firebase Cloud Messaging settings + Push
  Notifications capability on the Runner target.

Tests-first throughout; two-phone manual matrix extended per phase.

## 8. Open Questions

- **8.1** Yellow status semantics: copy proposal "open to connection, ask
  first" — needs product wording review.
- **8.2** Should the suggestion notification fire during quiet hours
  (respect OS notification settings only, or in-app quiet hours)?
- **8.3** Android foreground-service notification copy (user-visible,
  persistent while ambient sensing runs in background).
- **8.4** Cloud Function vs Firestore-triggered FCM for the push (decide in
  Phase 2; function preferred for rate-limit enforcement server-side on
  delivery frequency, not content).
