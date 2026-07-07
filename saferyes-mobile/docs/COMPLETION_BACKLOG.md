# Completion backlog — everything between here and a fully working app

Compiled 2026-07-07 from a three-way survey of the codebase: service-layer
stubs, prototype UI affordances, and every gap declared in the docs checked
against the code. Items name `file:line` anchors. Priorities: **P0** =
safety-critical fake (the UI claims something protective happened and it
didn't), **P1** = core feature not actually functioning, **P2** = real but
incomplete, **EXT** = developer/portal/legal action outside the code.

A finding worth celebrating first: the conflict-recording pipeline
(capture → seal → encrypt → store → ledger → BLE replication), pairing
crypto, couple sync, listening/speaker-ID, health records, auth (incl.
email), push relay, and the invite system are REAL and wired. Several
"not yet wired" comments are stale (see §10). The gaps below are mostly
edges, deliveries, and demo residue — but some of the edges are sharp.

## 1. P0 — Safety-critical fakes (UI claims protection that doesn't exist)

- [x] **Delete account deletes nothing** — `profile_cubit.dart:295`
      `confirmDelete()` sets `deleteDone: true` only. Must: wipe the
      encrypted DB + secure storage + voiceprints + recordings, revoke the
      Firebase account, sever the couple link, unsubscribe push.
- [x] **Sign-out doesn't sign out** — `onboarding_cubit.dart` `restartAfterSignOut()`
      clears the completed flag only; never calls `AuthService.signOut()`
      or clears identity/partnership/secure state.
- [x] **PIN is theater** — onboarding lock step and Security's change-PIN
      count 4 digits and store nothing (`security_cubit.dart:33-40`); the
      biometric gate's PIN fallback (`biometric_gate_cubit.dart:124`)
      accepts ANY 4 digits. Must: store a salted hash (secure storage),
      verify on fallback.
- [x] **Duress PIN triggers nothing** — `security_cubit.dart:58-69` sets a
      flag; no decoy PIN stored, no silent alert wired to dispatch.
- [ ] **SOS default path is inert** — `SafetyCubit` ships with
      `StubDispatchService` + `NoopTrustedContactInviteService`
      (`safety_cubit.dart:41-43`); `PlatformDispatchService` is real for
      call-911/text-911 but the quiet crowd-raise / stand-down /
      trusted-contact channels return fabricated success
      (`platform_dispatch_service.dart:52-88`) pending the Neighbor 911
      vendor contract (MANDATORY §4).
- [ ] **Trusted contact is fictional** — "Maya Chen · sister" is hardcoded
      copy (`safety_copy.dart:13-26`); `trustedContactLinkAccepted()` is a
      demo transition with no counterparty; the invite message has a
      placeholder link (`safety_cubit.dart:57` TODO(product)).
- [x] **"On-site GPS capture" reads no GPS** — `places_cubit.dart:77-101`
      fakes an accuracy schedule (11→7→5→…); no `LocationProvider` wired.
      Also: "Floor confirmed from nearby Wi-Fi" is copy over a non-empty
      text field — no Wi-Fi fingerprinting (`place.dart:52-53`).
- [x] **Sealed-clip playback/delete are simulated** — done: covenant-gated
      decrypt + real playback (transient WAV, plays ledgered + delivered to
      the partner), own-copy durable delete with a partner request/agree
      round trip over the link per the threat model. (Original:) — `clip_cubit.dart:35-66`:
      partner-confirm of a two-signature delete is a local flip, "playback"
      increments a counter over a `sin()` waveform. Must: decrypt + play the
      real clip (ClipCipher), partner co-signature over couple-sync,
      durable delete in the RecordingStore.
- [x] **Bond certification pre-passes 3 of 5 checks** — `bond_cubit.dart:199-205`
      hardcodes "learned the words / honored a pause / came back" `true`.
      Must derive from real session/safeword history.

## 2. P1 — Says "sent," sends nothing (cross-partner deliveries)

- [ ] Ground rules — CORRECTION: the outbound IS real (the state-watching
      `GroundRulesSyncHandler` broadcasts on every rules/stamp change).
      What remains fake: `partnerConfirm()` plays the counterparty locally
      and stamps the literal `'today'` — needs a real partner-side confirm
      ceremony over the link (`ground_rules_cubit.dart:136-148`).
- [ ] Closeness `send()` persists locally, never reaches the partner
      (`closeness_cubit.dart:113-119`).
- [x] STI `appointmentTellPartner()` — CORRECTION: already real. The
      state-watching `StiAppointmentSyncHandler` broadcasts once `told`
      flips (booked + told gates the snapshot); nothing to wire.
- [ ] Journal "your partner has been notified" is copy with no delivery
      (`journal_copy.dart:141`).
- [x] Feedback `feedbackSend()` goes nowhere (`profile_cubit.dart:167-172`) —
      needs a support channel (email composer at minimum).
- [x] Morning-after: nothing persists (no store), `submit()` discards the
      rating, `recordSave()` "seals" nothing, `policeRequest()` composes no
      text (`morning_after_cubit.dart:36-73`). The 911-text path should
      reuse `DispatchService.sendText911`-style composition.
- [x] Check-in sobriety/feeling attestations are never recorded
      (`check_in_cubit.dart`) — a consent-relevant record that should land
      in the drift store (and arguably the ledger).
- [ ] Consent pulse is a simulated nudge — no scheduler/haptics ever fires
      at `intervalMin` (`consent_pulse_cubit.dart:9,62`;
      duplicate in `session_cubit.dart:369`).

## 3. P1 — Demo residue leaking into the DEVICE build

- [x] **`Scenario.subscriber` is the production default** —
      `app.dart:129` + `partnership_cubit.dart` boot the real device as a
      *paired primary subscriber* (this is why the couple link tried to
      connect while unpaired). Device builds need `Scenario.newUser` or,
      better, PartnershipCubit hydrating real paired/plan state and
      scenarios confined to demo/tests.
- [x] **Demo partner renders in real paths** — done: screens render the
      REAL paired name (restored across restart); unpaired falls back to
      the generic 'Partner' label, never a fabricated person. (Original:) — `People.partner` /
      `kDemoPartnerName` appear in bond certificate, partner screen,
      session speaker labels, check-in, STI, journal seeds, places seed
      (`bond_screen.dart:299`, `partner_screen.dart:43/152/158/829`,
      `session_screen.dart:328/371`, …). Each should render the REAL
      paired partner (from `PairedPartnerRepository`) or a generic label.
- [ ] **Seed data ships as user data**: journal `defaultJournalEntries` +
      note seed + `demoScoreTrend` (`journal_entry.dart:86-143`,
      `score_trend.dart:31-38`); places `defaultPlaces` with fabricated
      addresses/door codes (`place.dart:107-159`, marked "delete for
      pairing-only"); bond `initialGreens = 4`.
- [ ] **Hardcoded identities/dates/numbers**: 'Jess Chen' account default +
      'jess@example.com' (`profile_copy.dart:49`, `profile_screen.dart:41`);
      'Verified 3 days ago' voice-check staleness (should be a real
      timestamp — persist last-passed-check time); bystander '92% battery /
      arrives Mon, Jul 8'; billing history receipts (`partnership_copy.dart:71-90`);
      'keys exchanged May 3'; trial 'Jul 9'; clip 'auto-deletes Jul 22';
      journal 'Last reconciled just now'; About 'Version 2.0 (128)' (use
      package_info); security 'enclave 4F2A…9C1D · created May 1'.
- [ ] **Journal partner-scoped delete** deletes only from an in-memory list
      (`journal_cubit.dart:133-146`) — must remove durable entries + clips
      (`deleteAllForLink`) once journal persistence is real.

## 4. P2 — Real services with unfinished edges

- [ ] Billing: **no server-side receipt verification** (`_isEntitling`
      trusts store status, `in_app_purchase_billing_service.dart:172`);
      prices $18/$3 hardcoded instead of `ProductDetails`; store products
      must be created (EXT, MANDATORY §5).
- [ ] Bundle-code redemption always fails by design
      (`partnership_cubit.dart:530-535`) — needs the partner-app backend.
- [ ] Invite: link base is the default hosting domain until
      `get.saferyes.app` is connected (`invite_service.dart:13`);
      `APPSTORE_ID_TODO` in `hosting/invite.html`; assetlinks carries the
      DEBUG SHA-256 only; invite code doesn't survive a store install
      (Play Install Referrer / iOS clipboard attribution would carry it
      through — enhancement).
- [ ] Listening: Silero **VAD wired but disabled** pending tuning
      (`sherpa_listening_service.dart:38`); green lift phrase is not
      user-configurable (always 'Yes, yes').
- [ ] Speaker ID: **real-couple calibration corpus is the open, decisive
      step** (docs/speaker_id_verification.md §"real-couple") — thresholds
      stay provisional until it runs; whisper robustness only testable
      there.
- [ ] STI demo fallbacks fabricate data when no platform source exists:
      `healthImport()` illustrative panels, 1600 ms fake parse + fake
      filenames (`sti_cubit.dart:303-420`, `sti_copy.dart:20-41`) — fine
      for demo, must never run on device (gate on store presence).
- [ ] Session screen's connectivity/battery cyclers and manual speaker
      selector are demo affordances (`session_cubit.dart:266,348-364`) —
      real battery (battery_plus), real link state from the couple link,
      attribution already real.
- [ ] Practice-safewords flow steps an enum without listening
      (`profile_cubit.dart:301-309`) — could reuse `SafewordTrialService`
      for a real practice (nice win, the plumbing exists).
- [ ] Preferences that change nothing: **language** (cycles labels, never
      sets locale — the ARB has only `en` today), coach voice,
      morning-after time (no scheduled prompt), drill reminder (no
      scheduling), notification style (not enforced on the Android
      channels / iOS presentation).
- [ ] Bystander button "order for $30" fakes payment + delivery
      (`profile_cubit.dart:645-653`) — needs real commerce or removal.
- [ ] Domain stand-ins flagged in their own headers: `legality.dart` local
      table (~24 states, illustrative — needs the authoritative
      jurisdiction engine + legal review) and `five_nines.dart` ("swap to
      domain/logic/five_nines.dart which does not exist yet").
- [ ] `wakelock_plus` pinned at 1.3.3 pending AGP 9 re-verification
      (`pubspec.yaml:69-71`).

## 5. Legal / clinical / product sign-offs (EXT, some are ship blockers)

- [ ] Recording terms: clause wording + capture point, re-confirmation
      cadence, joint opt-out ceremony copy, **jurisdiction gating for
      two-party-consent states (flagged as a blocker)**, retention window,
      pre-roll/tail buffer validation (`docs/sealed_recording_sync.md` §9,
      §3.1).
- [ ] STI consumer-health consent copy (WA MHMDA) — `TODO(legal)` at
      `sti_screen.dart:524`, `consumer_health_consent_terms.dart:31`.
- [ ] LOINC panel code sets need clinical review (`sti_loinc.dart`,
      MANDATORY §1c ⚠).
- [ ] Google Play medical-records policy declaration (still being
      finalized by Google — release risk, MANDATORY §1c).
- [ ] T&C / Privacy Policy documents themselves (legal_viewer renders
      placeholder-effective-dated docs).

## 6. External developer setup still pending (MANDATORY_INTEGRATION_SETUP)

- [ ] Firebase: enable auth providers incl. Apple; **add SHA-1/SHA-256 for
      `com.saferyes.mobile`** (the Google sign-in bug found on device);
      deploy firestore rules + the relay function (Blaze); APNs `.p8` +
      iOS Push/Background capabilities (§2, §2b, §3).
- [ ] `firebase deploy --only hosting` for invite links (§6b); custom
      domain optional.
- [ ] Xcode capabilities: HealthKit (Clinical Records), Associated
      Domains, Sign in with Apple, Push (§1c, §2, §6b).
- [ ] Store consoles: create billing products; App Store listing (fills
      `APPSTORE_ID_TODO`); Play listing.
- [ ] Release signing: real keystore in `build.gradle.kts`, release +
      Play-App-Signing SHA-256s into assetlinks (§7, §6b).
- [ ] Optional: Neighbor 911 vendor contract + `DispatchService` impl
      (§4); CommonHealth whitelist (§1c); Apple Critical Alerts
      entitlement (§1b).

## 7. Device verification debt

~63 unchecked boxes in `MANUAL_TESTING_REQUIRED.md` (§1–§10), including
the two-person speaker-ID protocol (§1a), pairing/BLE (§3–4), sealed
clips + ledger hardware signatures (§7–8b), and visual parity (§10).
iOS has had no on-device pass this cycle at all (and `Podfile.lock`
dropped the `sign_in_with_apple` pod while it's still in pubspec — next
`pod install` should reconcile; verify Apple sign-in after).

## 8. Spec / behavior questions to resolve (product decisions)

- [ ] Journal auto-relock: MANUAL §2 asserts a 2-minute relock; spec 07
      §1.1 says the prototype has none. Decide the contract.
- [ ] Consent-pulse nudge: define the real mechanism (local notification?
      haptic? only in-session?).
- [ ] Retention: clip auto-delete window (ties to legal §9.5).

## 9. i18n sweep

- [ ] Feature `*_copy.dart` files and inline screen strings are still
      transitional (CLAUDE.md rule): places, STI disclosure/appointment,
      check-in, and the newer speak-check/invite strings are in ARB but
      screens largely render the consts. Sweep usages to
      `AppLocalizations` and translate beyond `en` (blocked on the
      language preference actually setting a locale — §4).

## 10. Documentation hygiene (quick wins)

- [ ] Strike the stale "Remaining wiring" sentence in
      `saferyes-mobile/CLAUDE.md` (all three items are done and wired).
- [ ] Root `CLAUDE.md` still says saferyes-mobile is "(coming soon)".
- [ ] Five stale "Not yet wired" docstrings on recording files that ARE
      wired (`rolling_audio_buffer.dart:14`, `recording_store.dart:11`,
      `recording_replicator.dart:14`, `sealed_recording.dart:6`).

## Closed in the second pass (2026-07-07 PM)

Real PINs + duress alarm + verified gate fallback; real delete-account
(full wipe + cloud revoke) and gated sign-out (was a dead row); bond
verifications earn themselves from real session history (and fresh
installs start at zero greens); real GPS place capture (demo places no
longer seed devices); devices boot as `Scenario.newUser`; morning-after
feedback/sealed records persist and the police text opens the real 911
composer; check-in attestations are recorded; voice-check status shows a
real persisted timestamp; feedback opens a mail composer; About shows
the installed version. Checked items above.

## Recently closed (this cycle, for context)

Speaker-ID end-to-end (voiceprint couple-sync, confirmed-words store,
mandatory speak-check gate in onboarding + change-words, real re-record
and voice check, eval harness + fixtures, richer enrollment script);
`PhraseMatcher` word-split fix; real invite system (send + receive,
verified on device); pair-step blank-screen fix; couple-link fail-closed
catch; cold-launch notification-permission fix; `com.saferyes.mobile`
migration; Gradle 9.1/JDK 25 build repair.
