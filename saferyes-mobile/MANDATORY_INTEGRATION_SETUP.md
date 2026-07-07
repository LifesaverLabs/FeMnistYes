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

## 1b. Background listening + safeword-to-front (implemented — verify on device)

So a session keeps hearing safewords when the phone is backgrounded/locked, and
a safeword surfaces to the user, `SessionCubit` drives a `SessionForegroundService`
(`lib/data/services/session/`) across the session lifecycle. `main` injects the
real `PlatformSessionForegroundService`; demo/tests use the no-op default.

- **Android** — a foreground **microphone** service
  (`SessionForegroundService.kt`, started from `MainActivity` over the
  `com.saferyes/session_service` channel) keeps the process alive so mic capture
  isn't suspended; a wakelock is held (`wakelock_plus`). On a yellow/red heard
  while backgrounded, a **full-screen-intent** notification launches the app over
  the lock screen (`MainActivity` is `showWhenLocked` + `turnScreenOn`) and the
  in-app reaction runs. Manifest carries `FOREGROUND_SERVICE[_MICROPHONE]`,
  `WAKE_LOCK`, `POST_NOTIFICATIONS`, `USE_FULL_SCREEN_INTENT`.
  **Android 14+ caveat**: `USE_FULL_SCREEN_INTENT` is restricted to alarm/calling
  apps; on other apps the user may need to grant it in Settings for the
  come-to-front behaviour (listening + the notification still work regardless).
- **iOS** — the `audio` background mode is declared (Info.plist) and
  `SessionAudioPlugin.swift` keeps the audio session background-friendly
  (`playAndRecord` + `.mixWithOthers`). **iOS cannot foreground an app itself**,
  so a backgrounded safeword fires a **time-sensitive** local notification
  (breaks through Focus) that opens the reaction when tapped — the closest the OS
  permits. Requesting a **Critical Alert** entitlement from Apple would let it
  bypass silent/DND entirely; that's an optional future upgrade requiring Apple
  approval.

Verify the full flow on device (MANUAL_TESTING_REQUIRED §1b). Notification copy
lives in the ARB (`sessionAlert*` / `sessionListening*`) and is resolved for the
device locale without a `BuildContext`; the Android foreground-service strings are
passed down to the native service so they stay localised.

## 1c. STI health-records integration (Apple Health / CommonHealth)

The STI "verify from records" flow reads the user's clinical **lab records** to
identify their STD testing (HIV, chlamydia, gonorrhea, syphilis, Hep B/C, HSV,
trichomoniasis). Everything is processed on-device and never uploaded.

**Architecture** (`lib/features/sti/health/`):
- `FhirStiParser` (tested) reads FHIR `Observation`/`DiagnosticReport` resources,
  identifies the eight panels by **LOINC code first, then result name**, reads the
  date, and classifies negative/positive/indeterminate. Unrelated labs are ignored.
- `PlatformHealthRecordsService` fetches the raw FHIR over the
  `com.saferyes/health_records` channel and runs the parser. `main` injects it;
  `StiCubit.connectHealthRecords()` fills the verified panels from the results (and
  falls back to the illustrative demo panels only when no records platform exists).

**iOS — implemented (verify on device):** `HealthRecordsPlugin.swift` reads
HealthKit **clinical records** (`HKClinicalType.labResultRecord` → each
`HKClinicalRecord.fhirResource.data`). The `com.apple.developer.healthkit` +
`health-records` entitlement and the `NSHealthShareUsageDescription` /
`NSHealthClinicalHealthRecordsShareUsageDescription` strings are committed. Remaining
developer step: add the **HealthKit** capability (with *Clinical Health Records*) to
the Runner target in Xcode, then test on a device whose Health app has a connected
provider with lab results. (HealthKit clinical records are read-only and need no
special Apple approval, unlike Critical Alerts.)

**Android — implemented via Health Connect Medical Records (beta):**
`HealthConnectMedicalReader.kt` reads clinical **laboratory-result** records
(`MEDICAL_RESOURCE_TYPE_LABORATORY_RESULTS` → each `MedicalResource.fhirResource.data`)
via `androidx.health.connect:connect-client:1.1.0-beta02`, and `MainActivity`
(now a `FlutterFragmentActivity`) launches the Health Connect permission UI. The
manifest declares `READ_MEDICAL_DATA_LABORATORY_RESULTS`, the rationale
intent-filter, and the Health Connect package query. Requirements/caveats a
developer must be aware of:
- **minSdk is now 26** (Health Connect needs it) and the app compiles against
  **SDK 36** (the medical-records API is `@ExperimentalPersonalHealthRecordApi`,
  subject to change).
- The **Google Play policy for medical-records access is still being finalized** —
  the app may need to meet extra requirements / a declaration before release.
- On device it works when Health Connect is installed and the user has a provider
  syncing lab results into it. `getSdkStatus` gates everything, so it degrades
  cleanly where Health Connect isn't present.

**CommonHealth (optional fallback, not wired):** for records Health Connect doesn't
cover you could additionally integrate **CommonHealth** (commonhealth.org/developers).
It's an invite/whitelist process, NOT a self-serve portal: install the CommonHealth
**Developer Edition** (closed Google Play track), and email **developers@commonhealth.org**
for a production whitelist + sign the **CARIN Alliance code of conduct**. See their
sample at github.com/the-commons-project/CommonHealthClientSample for the exact SDK
dependency. It also returns FHIR, so it would feed the same Dart parser.

**⚠️ Clinical review required:** the LOINC code sets in `sti_loinc.dart` are a curated
starting point, NOT an exhaustive/validated list. Have someone with LOINC/clinical
expertise validate and extend them (the result-name keyword fallback covers gaps but
is looser). Verify the end-to-end flow on device (MANUAL_TESTING_REQUIRED §5b).

## 2. Firebase Auth (identity + cross-distance push)

Decision (per project owner): Firebase is used for **authentication** (account
continuity) and, since APP-316, for **cross-distance push** (FCM + a Firestore
relay — see §2b). Analytics/Crashlytics are still NOT used. The relay only ever
stores **AES-256-GCM ciphertext the server cannot read**, and the FCM payload is
content-free — no consent, journal, or session plaintext ever leaves the phone.

1. Create a Firebase project (or add to the existing Lifesaver Labs project).
2. Add an iOS app with bundle id `com.saferyes.mobile` → download
   `GoogleService-Info.plist` → place at `saferyes-mobile/ios/Runner/GoogleService-Info.plist`
   and add it to Xcode's Runner target (Copy Bundle Resources).
3. Add an Android app with package `com.saferyes.mobile` → download
   `google-services.json` → place at `saferyes-mobile/android/app/google-services.json`.
4. In Firebase console → Authentication, enable **Apple** and **Google** sign-in
   providers (the onboarding "Continue with Apple / Google" buttons) and
   **Email/Password** if you want the email path to be real.
5. Run `flutterfire configure` (or copy the generated `firebase_options.dart`)
   for the `com.saferyes.mobile` apps.

Auth is behind the `AuthService` seam (`lib/data/services/auth/auth_service.dart`).
`FirebaseAuthService` (`firebase_auth_service.dart`) is implemented and wired:
`main()` runs `Firebase.initializeApp()` and injects it, falling back to
`LocalAuthService` (on-device profile) if Firebase isn't configured. Status:

- **Google** — live (`google_sign_in` 7.x → id-token credential →
  `signInWithCredential`), mirroring `../safeword-mobile`.
- **Email/password** — live (sign-in, auto sign-up on first use, display-name
  update). The onboarding email UI must collect a password when it's built.
- **Apple** — live (`sign_in_with_apple` → nonce'd OAuth credential →
  `signInWithCredential`). The flow generates a random raw nonce, sends its
  SHA-256 as the Apple `nonce`, requests the `email` + `fullName` scopes, and
  builds `OAuthProvider('apple.com').credential(idToken:…, rawNonce:…)`. Apple
  returns the user's name **only on the first authorization**, so we persist it
  to the Firebase profile then (`updateDisplayName`) and fall back to the
  Firebase `displayName`/`email` on later sign-ins. A cancelled sheet
  (`AuthorizationErrorCode.canceled`) resolves to `null` (no-op), matching the
  Google flow. **Developer-side steps remain — see the checklist below.**

`Firebase.initializeApp()` reads the native `google-services.json` /
`GoogleService-Info.plist` (already added). Verify sign-in on device.

### Sign in with Apple — one-time developer setup

The Dart flow, the `sign_in_with_apple` dependency, and the iOS
`com.apple.developer.applesignin` entitlement (`ios/Runner/Runner.entitlements`,
wired into all three Runner build configs via `CODE_SIGN_ENTITLEMENTS`) are done.
Finish the account/portal side on hardware:

1. **Xcode capability** — open `ios/Runner.xcodeproj`, select the **Runner**
   target → *Signing & Capabilities* → **+ Capability** → *Sign in with Apple*.
   Xcode reconciles this with the committed `Runner.entitlements` (do not remove
   the `Default` group). Requires the paid Apple Developer team already set on the
   target (`DEVELOPMENT_TEAM`).
2. **Apple Developer portal** — in *Certificates, Identifiers & Profiles*:
   - Enable the **Sign in with Apple** capability on the App ID
     `com.saferyes.mobile`.
   - Create a **Services ID** (used as the Firebase OAuth "Service ID") and a
     **Sign in with Apple key** (`.p8`); note the Key ID and your Team ID.
   - Regenerate/download the provisioning profile so it carries the capability.
3. **Firebase console** — *Authentication → Sign-in method → Apple*: enable the
   provider and fill in the **Services ID**, **Apple Team ID**, **Key ID**, and
   the **private key** (`.p8`) from step 2. (These are only needed for Apple's
   web/relay + Android support; native iOS still works with just the entitlement,
   but fill them in for a complete setup.)
4. **Verify on an iOS device** (not the simulator for the first authorization):
   tap *Continue with Apple* → the name is captured once and signs the account;
   sign out and back in → the name resolves from the Firebase profile.

## 2b. Cross-distance push notifications (FCM + encrypted Firestore relay)

The client is fully implemented (APP-316) but **dormant until the Firebase
project is set up**. Architecture: partner A appends the couple's AES-256-GCM
sealed sync frame to Firestore `pairings/<linkId>/relay/<frameId>` → the
`onCoupleRelayFrame` Cloud Function fans out a **content-free** FCM wake to
topic `pairing_<linkId>` → partner B's phone wakes, reads + decrypts the frame,
and shows a generic "Your partner shared an update" notification. BLE is still
tried first (near); the cloud is the fallback (apart). The server only ever sees
ciphertext.

Developer steps (only you can do these):

1. **Enable Cloud Messaging** (Firebase console → Cloud Messaging).
2. **Enable Firestore** (Native mode), then deploy the committed rules:
   `firebase deploy --only firestore:rules` (uses `firestore.rules` +
   `firebase.json`). They lock `pairings/<linkId>/relay/**` to the pairing's two
   members: each phone claims a slot on `pairings/<linkId>.members` (auto, on
   link-up — trust-on-first-use, since only the two paired phones know the
   securely-exchanged linkId), and only those two uids may read/write the relay.
3. **iOS APNs** — in Apple Developer, create an **APNs Auth Key** (`.p8`) and
   upload it in Firebase console → Cloud Messaging → *Apple app configuration*.
   Add the **Push Notifications** capability + Background Modes (Remote
   notifications) to the Runner target in Xcode. (Android needs nothing extra —
   `POST_NOTIFICATIONS` is already in the manifest and requested at runtime.)
4. **Deploy the Cloud Function**: `cd saferyes-mobile/functions && npm install`
   then `firebase deploy --only functions` (needs the Firebase CLI + Blaze plan
   for outbound FCM). The function + its npm overrides (form-data 2.5.6, uuid
   11.1.1) are in `functions/`.
5. Make sure the `google-services.json` / `GoogleService-Info.plist` from §2
   include the Messaging config (re-download after enabling FCM if needed).

Client status (implemented, `lib/data/services/push/`):
`FirebasePushNotificationService` requests permission, subscribes to
`pairing_<linkId>` while the couple link is up, and shows the wake notification
(foreground + background isolate handler). `CloudRelaySyncTransport` +
`FirestoreCloudRelayGateway` carry the sealed frames; `CompositeSyncTransport`
runs BLE + cloud together. Until the above is done, the app degrades to
BLE-only sync with local notifications (no crash).

## 3. Apple / Google sign-in native config

- iOS (Apple sign-in): the `com.apple.developer.applesignin` entitlement is
  already committed (`ios/Runner/Runner.entitlements`) and referenced by every
  Runner build config. The remaining developer-side steps (Xcode capability,
  Apple Developer Service ID / key, Firebase Apple provider) are in the
  "Sign in with Apple — one-time developer setup" checklist under §2. Requires
  the paid Apple Developer account team.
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

**Real billing is implemented and wired.** `InAppPurchaseBillingService`
(`lib/data/services/billing/in_app_purchase_billing_service.dart`) backs the seam
with the `in_app_purchase` plugin (StoreKit 2 / Play Billing): it queries the two
product ids, drives the purchase/restore streams, keeps the `BillingEntitlement`
in sync, and finishes every transaction with `completePurchase`. `main.dart`
injects it into `SaferYesApp` (`billing: InAppPurchaseBillingService()`); widget
tests build `SaferYesApp` directly with no `billing`, so they keep the
`StubBillingService`. The stream-bridging + entitlement logic is unit-tested in
`test/data/services/billing/in_app_purchase_billing_service_test.dart`.

**What you must still do to charge real money:**

1. **Create the products** `saferyes_plus_annual` and `saferyes_plus_monthly` as
   auto-renewing subscriptions in **App Store Connect** and **Google Play
   Console** (matching `BillingProductIds`). Until they exist, a purchase fails
   closed (`product not configured in store`) and the plan stays put — nothing
   crashes.
2. **iOS**: add the In-App Purchase capability to the Runner target; **Android**:
   the `com.android.vending.BILLING` permission is added by the plugin, but you
   must upload a signed build to a Play testing track and add license testers.
3. **Verify receipts server-side** before trusting a `purchased`/`restored`
   event — the hook is `InAppPurchaseBillingService._isEntitling` (today it trusts
   the store status). Wire your backend validation there.
4. **Prices** ($18/yr, $3/mo) are still hard-coded copy; source the displayed
   price from the store `ProductDetails` metadata (localized/currency-correct)
   once products exist. Verify the full flow on device
   (MANUAL_TESTING_REQUIRED §5c-billing).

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
- **Partner identity now persists across restarts.** At scan-pairing time
  `pairing_screen.dart` captures the `PairedPartner` that `derivePairing` returns
  (plus the partner's Ed25519 signing key from the authenticated payload) and the
  `PartnershipCubit` saves it via the durable **`PairedPartnerRepository`**
  (`lib/data/repositories/paired_partner_repository.dart`, JSON in the encrypted
  settings DB — no secret material, only the `saferyes_session_key_<partnerId>`
  *reference*). `CoupleLinkHost` loads that record on launch, so an already-`paired`
  user's `openTransport` (partner device id → `pairingRoleFor`), `sessionKey`
  (persisted `sharedSecretRef`), and `partnerSigningKeyBase64` are all available
  **across restart** — the live link and clip mirroring re-establish automatically,
  and inbound couple-sync envelopes are **author-verified**. Unlink clears the
  record (cubit) and forgets the session key (host), so a severed link drops the
  partner + key material.

**AuditLedger device signer — implemented (hardware-backed, verify on device).**
The ledger is now signed by a hardware-held key via `SecureLedgerSigner`
(`lib/data/ledger/secure_ledger_signer.dart`), wired at `lib/app.dart` as
`AuditLedger(store: …, signer: const SecureLedgerSigner(), clock: …)`:

- **Key** — a non-exportable **EC P-256** private key generated once in the iOS
  **Secure Enclave** (`ios/Runner/LedgerSignerPlugin.swift`) or the Android
  **Keystore** — **StrongBox** when the device has it, otherwise the TEE
  (`android/.../LedgerSigner.kt`). Both are available on every iOS and Android
  phone in use today (Secure Enclave = A7+/iOS 9+; Keystore EC = API 23+, and
  StrongBox is used only when present). Signing is **silent** (no biometric
  prompt) so it can sign every SOS / sealed-clip event.
- **Format** — DER ECDSA over `SHA-256(hash-hex)` with an X9.62 uncompressed
  public key: the standard output of both platforms, verifiable offline by the
  pure-Dart `LedgerSignatureVerifier` (`AuditLedger.verifySignatures()` /
  `export()`) **and** any standard tool (`openssl dgst -sha256 -verify`). The
  verifier is proven against an OpenSSL known-answer vector in
  `test/data/ledger/ledger_signature_test.dart`.
- **Fail-soft** — if the platform channel is ever absent, signing returns an
  empty signature (the hash chain stays tamper-evident) rather than crashing.
  The simulator (no Secure Enclave) falls back to a software keychain key so the
  flow works in development.

No developer action is required beyond verifying on hardware
(MANUAL_TESTING_REQUIRED §7): the signer is wired and active on device.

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

## 6b. Partner invite links (Firebase Hosting)

The onboarding pair step shares a REAL personalized invite link
(`https://saferyes-mobile.web.app/j/<CODE>`, e.g. `JESS-7K2P` — minted once
per install, persisted in the encrypted settings store). The link lands on a
hosted redirect page that sends Android to Google Play and iPhone to the
App Store. One-time setup:

1. **Deploy hosting** (the page + well-known files live in `hosting/`):
   ```zsh
   firebase deploy --only hosting
   ```
2. **Fill the App Store link**: `hosting/invite.html` has
   `https://apps.apple.com/app/idAPPSTORE_ID_TODO` — replace with the real
   App Store id once the app is listed. The Play link
   (`...details?id=com.saferyes.mobile`) works as soon as the Play listing
   exists.
3. **Release fingerprints**: `hosting/.well-known/assetlinks.json` currently
   carries the DEBUG keystore's SHA-256. Add the release keystore's SHA-256
   (and the Play App Signing key's, from Play Console → App integrity)
   before shipping, or Android App Links won't verify for store installs.
   The `apple-app-site-association` uses team `K2YT7KXN9N` +
   `com.saferyes.mobile`.
4. **Custom domain (optional)**: connect `get.saferyes.app` in Firebase
   console → Hosting, then change `kInviteLinkBase`
   (lib/data/services/pairing/invite_service.dart) — the only place the base
   URL lives.

**Receive side (implemented):** with the app installed, opening or scanning
a `/j/<CODE>` link opens Safer Yes directly (verified App Link on Android,
Universal Link on iOS — `app_links` + the manifest intent filter + the
associated-domains entitlement) and the code lands on the onboarding pair
step ("Invite <CODE> landed — get face to face and pair"). Verification
depends on the deployed `.well-known` files (step 1) and, on Android, on the
fingerprints in step 3; pairing itself stays face-to-face (QR/bump) by
design. iOS note: add the **Associated Domains** capability to the Runner
target in Xcode (the entitlement is committed).

## 7. Signing & release

- Android: replace the debug signing config in
  `android/app/build.gradle.kts` with the Lifesaver Labs release keystore.
- iOS: select the Lifesaver Labs team in Xcode for the Runner target.

---
*This file is maintained by the build agent; entries are added as integrations
are introduced.*
