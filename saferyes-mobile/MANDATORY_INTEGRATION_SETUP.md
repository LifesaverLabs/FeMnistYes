# MANDATORY_INTEGRATION_SETUP

Things you (the developer) must set up once before certain features work.
Everything else in Safer Yes is on-device by design — this list is deliberately
short, and nothing here syncs consent/journal/session data to any cloud.

## 1. ML models (required for real listening)

The sherpa-onnx models (~96 MB) are **not** committed twice in this monorepo —
they are synced from `safeword-mobile` at build time:

```zsh
cd saferyes-mobile
mise run models          # runs scripts/sync_models.sh (rsync from ../safeword-mobile)
```

Run this once after cloning (and again if safeword-mobile's models update).
Without it the app builds, but listening falls back to the simulated service.

## 2. Firebase Auth (identity only — no data sync)

Decision (per project owner): Firebase is used **only** for authentication
(account continuity). Firestore/Analytics/Crashlytics are NOT used; no consent,
journal, or session data ever leaves the phone.

1. Create a Firebase project (or add to the existing Lifesaver Labs project).
2. Add an iOS app with bundle id `app.saferyes.mobile` → download
   `GoogleService-Info.plist` → place at `saferyes-mobile/ios/Runner/GoogleService-Info.plist`
   and add it to Xcode's Runner target (Copy Bundle Resources).
3. Add an Android app with package `app.saferyes.mobile` → download
   `google-services.json` → place at `saferyes-mobile/android/app/google-services.json`.
4. In Firebase console → Authentication, enable **Apple** and **Google** sign-in
   providers (the onboarding "Continue with Apple / Google" buttons) and
   **Email/Password** if you want the email path to be real.
5. Run `flutterfire configure` (or copy the generated `firebase_options.dart`)
   for the `app.saferyes.mobile` apps.

Auth is behind the `AuthService` seam (`lib/data/services/auth/auth_service.dart`).
`FirebaseAuthService` (`firebase_auth_service.dart`) is implemented and wired:
`main()` runs `Firebase.initializeApp()` and injects it, falling back to
`LocalAuthService` (on-device profile) if Firebase isn't configured. Status:

- **Google** — live (`google_sign_in` 7.x → id-token credential →
  `signInWithCredential`), mirroring `../safeword-mobile`.
- **Email/password** — live (sign-in, auto sign-up on first use, display-name
  update). The onboarding email UI must collect a password when it's built.
- **Apple** — **still TODO**: add the `sign_in_with_apple` package, build an
  OAuth credential, and call `signInWithCredential`; `signInWithApple()` throws
  `UnsupportedError` until then.

`Firebase.initializeApp()` reads the native `google-services.json` /
`GoogleService-Info.plist` (already added). Verify sign-in on device.

## 3. Apple / Google sign-in native config

- iOS: add the `Sign In with Apple` capability to the Runner target in Xcode
  (Signing & Capabilities). Requires the paid Apple Developer account team.
- Android (Google sign-in): add your debug + release SHA-1/SHA-256 fingerprints
  to the Firebase Android app settings.

## 4. Emergency dispatch (Neighbor 911) — swap the stub for a real provider

The design references "Neighbor 911" dispatch. There is **no contracted
provider** in this build, but the SOS flow is no longer a hard-coded
placeholder — it runs against a clean, injected seam:

- **`DispatchService`** (`lib/data/services/dispatch/dispatch_service.dart`) —
  the interface `SafetyCubit` talks to. Methods:
  - `raiseAlert({required bool quiet, DispatchLocation? location})` — silent
    "Alert Neighbor 911 quietly" vs. overt "Call 911" (the `quiet` flag).
  - `sendText911(DispatchLocation? location)` — deliver the text-to-911 the
    user explicitly tapped Send on (spec 06 §2.2).
  - `standDown()` — false-alarm / all-safe to responders + the 911 dispatcher.
  - `notifyTrustedContact({required String event, DispatchLocation? location})`
    and `allClearTrustedContact()` — the linked trusted-contact critical alert
    and its all-clear (spec 07 §4.22).
  - Every call returns a `DispatchResult` (`ok` + optional `detail`) so the
    cubit can ledger success/failure. `DispatchLocation` is the value type that
    carries the active place / GPS fix to the provider.
- **`StubDispatchService`** (`stub_dispatch_service.dart`) — the default,
  no-vendor implementation. It records every call in memory (`calls`) so the
  full SOS flow stays exercisable and testable with no contract, and performs
  **no** platform I/O (it is injected into every `SafetyCubit`, including those
  built headless in tests). The app already depends on `url_launcher` and
  `share_plus`, so a developer swap can precompose the text-to-911 via the share
  sheet or launch `tel:` / `sms:` **without adding a package**.

`SafetyCubit` routes `sosQuiet` / `sosCall911` / `sosSend` / `standConfirm` (and
the trusted-contact fan-out) through the service, and appends `sosRaised` /
`sosStoodDown` entries to the `AuditLedger` — the biometric gate on stand-down is
unchanged.

**To wire a real provider (e.g. Noonlight / RapidSOS, as tried experimentally in
safeword-mobile):**

1. Implement `DispatchService` against the provider's SDK/REST API in
   `lib/data/services/dispatch/` (e.g. `NoonlightDispatchService`). Add its
   secret to `android/local.properties` / iOS config, not to source.
2. Inject it (and a real `AuditLedger`) where `SafetyCubit` is constructed in
   `lib/app.dart` — today it is `SafetyCubit(store: settingsStore)`; add the two
   optional args:
   ```dart
   SafetyCubit(
     store: settingsStore,
     dispatch: NoonlightDispatchService(/* … */),
     ledger: auditLedger, // the app-wide AuditLedger
   )
   ```
   Both params are optional and default to the stub / no-ledger, so nothing else
   changes. Verify the flows on device (MANUAL_TESTING_REQUIRED).

## 5. App Store / Play billing — the `BillingService` seam

Plan/billing (onboarding trial gate, Plan & billing screen: $18/yr, $3/mo,
partner coverage) is fully built against an injected `BillingService`
abstraction, exactly like the `DispatchService` seam in §4. Nothing in the app
talks to a store SDK directly — `PartnershipCubit` talks only to the interface.

**The seam** (`lib/data/services/billing/billing_service.dart`):

- `BillingProductIds` — the store product-id contract:
  `saferyes_plus_annual` and `saferyes_plus_monthly`. These MUST match the
  product ids configured in App Store Connect / Google Play Console. Helpers map
  a product id ↔ `BillCycle`.
- `Future<BillingPurchase> purchase(String productId)` — present the store
  sheet. `BillingPurchase` is `success(entitlement)` / `cancelled()` /
  `error()`; only `isSuccess` (a granted, active entitlement) should change the
  plan.
- `Future<BillingPurchase?> restore()` — restore on reinstall / new device
  (null when the account has nothing to restore).
- `Future<BillingEntitlement> currentEntitlement()` — the couple's active
  subscription as the store sees it (`active` + which product/cycle).
- `Future<void> cancel()` — relinquish the local entitlement (used when the
  partner takes over as the paying primary).

**Default (no service injected)** — a local `StubBillingService`
(`stub_billing_service.dart`) grants entitlement in-memory the instant
`purchase` is called and does **no** platform I/O, so demo/simulator builds and
every widget/unit test run the full trial→plan flow with no store account.

**Purchase gating** — `PartnershipCubit.startTrialAsPrimary`,
`planStartOwn`, and the cadence switches (`billSetAnnual`/`billSetMonthly`) now
`await` a real `purchase(...)` and apply `plan` / `trialActive` / `billCycle`
**only from a granted entitlement** — a cancelled or failed purchase leaves the
plan untouched. `becomeSecondary` (the partner pays) buys nothing; it calls
`cancel()` and marks this device as covered. The onboarding trial gate now
carries the user's `TrialChoice` through `OnboardingState.pendingTrialChoice`,
which `OnboardingHost` applies to the ambient `PartnershipCubit` (subscribe →
`startTrialAsPrimary`, partner → `becomeSecondary`) — previously that choice was
computed and dropped, so the trial never actually started a plan.

**To charge real money** — implement `BillingService` over StoreKit 2 /
Play Billing (add the `in_app_purchase` pub dependency and back it with
`in_app_purchase_storekit` / `in_app_purchase_android`), resolve the two product
ids to `ProductDetails`, drive the purchase/restore streams, and verify receipts
server-side before reporting `success`. Then inject it at the composition root:

```dart
// lib/app.dart — PartnershipCubit provider
create: (final ctx) => PartnershipCubit(
  scenario: scenario,
  clock: clock,
  store: settingsStore,
  // …existing args…
  billing: InAppPurchaseBillingService(), // real StoreKit2 / Play impl
),
```

No cubit, screen, or test change is needed for the swap — only that one
constructor argument (mirrors how a real `DispatchService` / `LocalAuthService`
would be injected). **Prices** ($18/yr, $3/mo) are still hard-coded copy today;
a real integration should source the displayed price from the store
`ProductDetails` metadata (localized/currency-correct) rather than the current
string constants.

## 5b. Real biometrics (local_auth)

The biometric gate (`BiometricGateCubit`) confirms sensitive actions through an
injected `BiometricAuthenticator` seam:

- Default (no authenticator injected) — a **simulated** scan, so the gate works
  in any demo/simulator without enrolled biometrics.
- Production — inject `LocalAuthAuthenticator()` at the composition root
  (`BiometricGateCubit(authenticator: LocalAuthAuthenticator())`) to use the real
  OS Face ID / fingerprint (PIN-fallback) prompt.

iOS needs `NSFaceIDUsageDescription` in `Info.plist`; Android needs
`USE_BIOMETRIC`. Verify the flows in MANUAL_TESTING_REQUIRED §2 on device once
the real authenticator is wired.

## 5c. BLE pairing & couple sync

The pairing/sync stack lives in `lib/data/services/pairing/`: QR + bump pairing,
ECDH key exchange, AES-GCM message framing, and `CoupleSyncService` (moves
signed, encrypted `SyncEnvelope`s over a `SyncTransport` seam; an in-memory fake
backs the unit tests). Two integration points remain, both device-only:

1. **Pairing UX** — swap the pairing screen's simulate-scan / simulate-bump for
   the real `qr_pairing_service` / `bump_detector` + `ble_pairing_transport`
   handshake, feeding the exchanged profile card into `PartnershipCubit`.
   **Bump-to-pair is behind a compile-time flag** (`FeatureFlags.bumpPairing`):
   it is hidden from the pairing menu in every build unless you build with
   `--dart-define=SAFERYES_BUMP_PAIRING=true`. QR pairing is always available.
2. **Cross-phone sync** — the per-feature sync layer is built in
   `lib/data/services/sync/`: `FeatureSyncHandler` (one envelope type per
   feature), `StateSyncHandler` (last-writer-wins state mirror with an
   echo-suppression guard), and `CoupleSyncCoordinator` (routes verified
   inbound envelopes to handlers by type and binds them). Shipped handlers:
   ground rules (`ground_rules`), bond greens (`bond_greens`), and session
   safewords (`session_safeword`, event-based — a local safeword alerts both
   phones). The BLE↔sync bridge is built too: `ble_sync_transport.dart` adapts a
   central `PairingChannel` (`PairingChannelSyncTransport`) or the advertiser
   (`PeripheralSyncTransport`) to `SyncTransport`, and `LiveCoupleSync.connect`
   assembles the `CoupleSyncService` + `CoupleSyncCoordinator` with all three
   handlers for one live link. **Wiring that remains (device-only):** when the
   pairing handshake completes, wrap the resulting channel in the adapter,
   derive the session key, call `LiveCoupleSync.connect(...)` with the app's
   ground-rules/bond/session cubits, and `dispose()` it on disconnect. Add a
   handler per new synced feature the same way (see the `sync/` tests).

Verify with two physical phones (MANUAL_TESTING_REQUIRED §3–4).

## 5d. Conflict-recording + couple-sync activation (composition root)

The conflict-recording pipeline and the couple-BLE-sync link are now **assembled
and started on device** from the composition root, not just built in isolation:

- `main()` (`lib/main.dart`) hoists the `SecureStore` + `EcdhKeyService`, resolves
  the stable per-install `deviceId` (`QrPairingService.deviceId()`), loads/creates
  this phone's 32-byte at-rest clip key (`loadOrCreateRecordingClipKey`,
  `lib/data/recordings/recording_clip_key.dart`, keychain-backed), and passes them
  into `SaferYesApp`. All are null in widget tests (which build `SaferYesApp`
  directly), so **nothing below activates in tests**.
- `SaferYesApp.build` (`lib/app.dart`) constructs **one durable `AuditLedger`**
  (`SettingsBackedLedgerStore` over the encrypted settings DB — hash-chained,
  survives restarts), threads it into `SafetyCubit` (SOS raise/stand-down now
  actually recorded) and the coordinator, injects `RecordingAuthorization` into
  `PartnershipCubit` (so partner consent is captured live at pairing), and passes
  `myDeviceId` so the linkId is **symmetric** (both phones sort `{myId, partnerId}`
  → identical scope for mirroring + `deleteAllForLink`).
- `CoupleLinkHost` (`lib/app.dart`, wrapping the app shell) builds the
  `CoupleLinkCoordinator` **only when the full device set is present** (store +
  secureStore + deviceId + clipKey) and `..start()`s it in `initState`, awaiting
  `dispose()` on teardown. It supplies `DriftRecordingStore(store.db)`, the mic
  buffer (`buildMicRollingBuffer`), the persisted session key, and the BLE
  transport seam (`openBleTransport(role: pairingRoleFor(...))`).

**Two remaining device-only gaps** (fail-closed today; wire before shipping):

1. **AuditLedger device signer.** The ledger uses the default `NullSigner`, so
   records are durable and hash-chained but **not yet device-key-signed** (the
   `signature` field is empty). Implement a Secure-Enclave / StrongBox
   `LedgerSigner` (the design references `biometric_signature`) and pass it as
   `AuditLedger(store: …, signer: SecureEnclaveSigner(), clock: …)` in
   `lib/app.dart`. Until then `AuditLedger.verify()` still validates the chain;
   only the exported public-key signature check is unavailable.

2. **Partner identity + signing key are not persisted across restarts.**
   `QrPairingService.derivePairing` persists the *session key*
   (`saferyes_session_key_<partnerId>`) but the returned `PairedPartner` (partner
   device id + Ed25519 signing key) is **discarded** at
   `pairing_screen.dart` — nothing writes it durably, and `scannedPartnerId` is
   transient cubit state. Consequences the coordinator degrades to **safely**:
   - The live BLE recording link can only stand up **within the same app session
     as the scan-pairing** (while `scannedPartnerId` is in memory). After a
     restart, a returning paired user's `openTransport`/`sessionKey` seams throw
     (no partner id ⇒ no session-key lookup ⇒ no radio ⇒ no recording) rather
     than fabricate crypto — no crash, just a logged fail-closed skip until the
     couple re-pairs in-session.
   - `partnerSigningKeyBase64` is passed as `null`, so inbound couple-sync
     envelope **author-verification is disabled**; the AES-GCM session-key sealing
     remains the enforced security boundary (a stranger's frames simply fail to
     decrypt).
   **To close it:** add a small durable `PairedPartner` repository (keyed by
   linkId, in secure storage or the settings DB), persist the `derivePairing`
   result in `pairing_screen.dart`, and have `CoupleLinkHost` resolve the partner
   id + signing key from it instead of transient state. Then the link stands up
   automatically on every launch and inbound envelopes are author-verified.

Verify on two physical phones (MANUAL_TESTING_REQUIRED §4, §7, §8b).

## 6. On-device encrypted database (SQLCipher)

The persistence layer (`lib/data/db/app_database.dart`) is a drift database with
an **injected** `QueryExecutor`. **Built and wired:** `main` opens the
SQLCipher-encrypted database via `openEncryptedAppDatabase()`
(`lib/data/db/connection.dart`) and injects the resulting `SettingsStore` into
`SaferYesApp`, which hands it to the persistence-capable cubits — Identity,
Profile, Safety, BirthControl, ConsentPulse, Journal, GroundRules, Partnership,
Bond, CheckIn, Closeness, Session (settings only), and STI. Tests and the demo
construct `SaferYesApp` with no store and run entirely in memory.

How it works:

1. **Codegen** — generated code is not committed. Run `mise run gen` after
   cloning (and after changing any drift table) to produce `app_database.g.dart`.
2. **Passphrase** — `DatabasePasswordProvider` mints a random 256-bit passphrase
   on first launch and stores it in the Keychain / Keystore via
   `flutter_secure_storage`. It never lives in source or in the database file.
3. **Executor** — `connection.dart` opens the database with
   `sqflite_sqlcipher` (creating the `settings` schema on first open) and wraps
   it in `SqlCipherExecutor` (`lib/data/db/sqlcipher_executor.dart`), a drift
   `QueryExecutor`.
4. **On-device only** — nothing in this database syncs anywhere.

If the encrypted database fails to open, `main` falls back to a null store and
the app runs without persistence rather than blocking launch. This path is
device-only (needs the platform Keychain + SQLite), so it is exercised through
`MANUAL_TESTING_REQUIRED.md`, not `flutter test`.

## 7. Signing & release

- Android: replace the debug signing config in
  `android/app/build.gradle.kts` with the Lifesaver Labs release keystore.
- iOS: select the Lifesaver Labs team in Xcode for the Runner target.

---
*This file is maintained by the build agent; entries are added as integrations
are introduced.*
