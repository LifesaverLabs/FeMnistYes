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

## 4. Emergency dispatch (Neighbor 911) — placeholder

The design references "Neighbor 911" dispatch. No dispatch API is wired in this
build; the SOS flow performs everything locally (alerts UI, trusted-contact SMS
composition via the OS share sheet). When a dispatch provider is contracted
(e.g. Noonlight, as used experimentally in safeword-mobile), add its secret to
`android/local.properties` / iOS config and implement `DispatchService`.

## 5. App Store / Play billing — placeholder

Plan/billing screens ($18/yr, $3/mo, partner coverage) are fully built against
a local `BillingService` stub. To charge real money, wire StoreKit 2 /
Play Billing and product ids `saferyes_plus_annual`, `saferyes_plus_monthly`.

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
