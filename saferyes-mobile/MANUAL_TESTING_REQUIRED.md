# MANUAL_TESTING_REQUIRED

Automated tests cover the domain logic, state machines, and widget states, but
the following need a human with real devices. Ordered roughly by importance.

Test devices on hand (per project notes): MediaTek Android phone + iPhone 13.

## 1. Listening (real microphone, both platforms)
- [ ] Run `mise run models`, build to a real device, start a Quick session.
- [ ] Say the yellow word ("Yellow") — expect: yellow flash, grade drops 2
      steps, caution card appears attributed to the right speaker.
- [ ] Say "Yes, yes" as the person who called yellow — expect caution lifts.
- [ ] Say "Yes, yes" as the OTHER person — expect blocked-lift card (only the
      caller can lift it).
- [ ] Say the red word ("Red light") — expect red flash + red stop screen.
- [ ] Verify detection works with music/background noise at realistic volume.
- [ ] Voice enrollment (onboarding + re-record): enroll two different people,
      verify speaker attribution margin actually discriminates them.
- [ ] Background mode: lock the phone mid-session — listening should continue
      (iOS background audio mode / Android foreground service).

## 1a. Safeword speak-check gate + speaker identification (real mic, ideally two people)
- [ ] **Onboarding check step (new, mandatory):** after voice enrollment,
      onboarding lands on "Prove they land". Tap, say the yellow word — expect
      the bar to fill (ASR heard it AND the voiceprint matched you). Repeat for
      the red word. Only then does "Safewords confirmed — continue" unlock.
- [ ] **A word ASR can't hear is rejected:** pick a made-up word (e.g. "xyzzq")
      at the words step, enroll, and run the check. Expect the honest
      "We didn't catch it" failure and the "Pick different words" escape (which
      also resets voice enrollment — the prompts speak the words).
- [ ] **Someone else's voice is rejected:** have your partner (or any other
      person) speak your safeword during the check. Expect "it didn't sound
      like you" — never a pass.
- [ ] **Custom words reach the session:** confirm custom words at onboarding,
      start a session, and say them. The session must react to YOUR words (the
      old build hardcoded "Yellow"/"Red light").
- [ ] **Change words is gated the same way:** Profile → change safewords →
      save → the speak-check runs before "Sent to partner" shows; a failed word
      never takes effect (restart the app and check the session still uses the
      old words).
- [ ] **Voiceprint mirrors to the partner (two phones):** enroll on phone A,
      pair over BLE, then on phone B start a session and have partner A speak a
      safeword near phone B. Expect the caution card attributed to A (their
      print synced over; check `[SherpaListening] Speaker matched` in logs with
      a similarity + margin). Attribution must engage the two-voice margin rule:
      similar-sounding couples should see `uncertain` (unattributed) rather
      than a wrong name.
- [ ] **Unlink forgets the partner's voiceprint:** unlink, restart, and verify
      the partner's voice no longer attributes (their biometric print was
      dropped with their key material).
- [ ] **Voice check runs a real probe:** Profile → Voice check → "Run a
      20-second check" → "Start the check", read the words aloud. Expect a real
      pass/fail (normal voice AND a whisper — run it twice). A fail should read
      honestly and offer re-record.
- [ ] **Re-record actually re-enrolls:** run "Re-record my voiceprint from
      scratch", then re-run the voice check; also verify the partner phone
      re-receives the fresh print (watch for the `voiceprint` sync frame).

## 1b. Background listening + safeword-to-front
- [ ] Start a session, then **background the app / lock the phone**. On Android a
      persistent "Safer Yes is listening" notification appears (the mic
      foreground service). Say the **red** word — the phone should **turn on and
      Safer Yes should come to the front over the lock screen** (full-screen
      intent) showing the red stop screen. Repeat for yellow.
- [ ] **Android 14+**: if the app can't come to the front, grant it "Full-screen
      notifications" / "Alarms & reminders" style access in Settings (the
      `USE_FULL_SCREEN_INTENT` permission is restricted for non-alarm apps on
      API 34+). Confirm it then launches.
- [ ] **iOS**: iOS cannot foreground an app itself. Instead expect a
      **time-sensitive notification** (breaks through Focus/Do-Not-Disturb) that
      opens the red/yellow reaction when tapped. Verify listening keeps running
      while backgrounded (background `audio` mode) and the notification fires.
- [ ] End the session and confirm the foreground-service notification clears and
      the wakelock releases (screen can sleep normally again).

## 2. Biometrics (Face ID / fingerprint)
- [ ] Journal unlock via Face ID (iPhone) and fingerprint (Android).
- [ ] Journal auto-relocks after 2 minutes in background.
- [ ] Biometric gate on: end session, I'm-safe, SOS stand-down, unlink,
      sign out, delete account, journal bulk delete. PIN fallback path too.
- [ ] Cancel the biometric prompt — the gated action must NOT run.

## 3. Pairing (two physical phones)
- [ ] QR pair: iPhone shows its signed QR, Android taps "Scan their code" and
      scans it (and reverse). The scanning phone must request camera permission
      the first time (NSCameraUsageDescription copy appears); denying it shows
      the "Camera access is off" screen with Open Settings.
- [ ] Confirm the received card shows the **scanned** partner's real name and
      that the legality note reflects the scanned attested date of birth (not a
      demo value).
- [ ] Scan a stale/foreign code: expect the friendly SnackBar ("expired" /
      "different app version" / "couldn't be read"), no crash, no pairing.
- [ ] Scan this phone's own code: expect the "own code" SnackBar (self-pair
      guard), no pairing.
- [ ] Bump pair: physically bump the two phones; verify key exchange completes
      offline (airplane mode + Bluetooth on). (Bump is behind
      `--dart-define=SAFERYES_BUMP_PAIRING=true`.)
- [ ] Verify the received-card confirmation screen shows the partner identity
      BEFORE committing, and Reject returns to menu.
- [ ] Unlink from one phone; verify the other phone reflects it on next sync
      and the bond severs silently.

## 4. BLE couple sync
- [ ] With both phones paired and near each other, complete a check-in on one;
      verify the other shows the synced state (consent status, bond greens).
- [ ] Kill Bluetooth mid-session: expect the "Reconnecting…"/"offline" banner
      states and no data loss.

## 5. Safety timer & trusted contact
- [ ] Arm a 1-hour timer, start a session, let it run out (or shorten in a
      debug build): expect grace banner at T-0, then "alerted" after 2 min.
- [ ] "I'm safe" requires biometric; "Extend 30 min" works from run AND grace.

## 5b. STI health-records import (Apple Health / CommonHealth)
- [ ] **iOS**: on a device whose Health app has a connected provider with lab
      results, open STI → "verify from records" → connect Apple Health. Approve the
      Health access sheet. Verify the correct panels light up (HIV / chlamydia /
      gonorrhea / syphilis / Hep B/C / HSV / trich) with the right dates, and that
      **unrelated labs (cholesterol, CBC, etc.) do NOT appear.**
- [ ] Deny the Health sheet → confirm nothing fabricated shows (stays on connect).
- [ ] **LOINC coverage**: spot-check that your test provider's actual STD result
      codes are recognised; if any are missed, add them to `sti_loinc.dart` (this
      needs clinical/LOINC validation before release).
- [ ] **Android**: on a device with **Health Connect** installed and a provider
      syncing lab results into it, "connect" launches the Health Connect
      medical-records permission screen; approve READ_MEDICAL_DATA_LABORATORY_RESULTS
      and verify the correct panels appear (and unrelated labs don't). Where Health
      Connect isn't installed, it degrades to the illustrative panels.

## 6. SOS
- [ ] SOS pill → choice sheet → quiet alarm → alerted screen → crisis tips.
- [ ] Stand-down flow requires biometric and shows stood-down state.
- [ ] VPN warning appears when a VPN profile is active on the phone.

## 7. Sealed clips & ledger
- [ ] Trigger a yellow with recording consent on; verify a sealed clip exists,
      replay requires the covenant, play count increments, and the partner
      phone gets the replay notification.
- [ ] Export the audit ledger (Profile → Privacy) and verify the chain
      validates; tamper with the DB file on a rooted/jailbroken test device and
      verify validation fails.
- [ ] **Device signature (Secure Enclave / Keystore):** on a real device, confirm
      exported records carry a non-empty `signature` and a `publicKey`, and that
      `AuditLedger.verifySignatures()` returns true (and flips to false if a
      record's payload/signature is altered). Cross-check offline: feed the
      exported `publicKey` + a record's `signature` to `openssl dgst -sha256
      -verify` over that record's `hash` — it must validate. On a StrongBox
      device (Pixel 3+/flagship) confirm key generation still succeeds (it falls
      back to the TEE automatically where StrongBox is absent).

## 8. Firebase auth (after MANDATORY_INTEGRATION_SETUP §2)
- [ ] Apple sign-in on iOS; Google sign-in on Android; email path.
- [ ] Sign out → sign back in: local data still present and decryptable.

## 8b. Conflict recording capture (real mic, two devices)
- [ ] With recording authorized (both consented, link established at least once),
      start a session and speak a **red** safeword. Verify a clip is sealed whose
      audio includes the **safeword utterance and the ~10s before it** (the
      pre-roll), joined seamlessly to ~30s after — no gap or doubled audio at the
      splice.
- [ ] End a session cleanly (green): verify **nothing** is persisted (the rolling
      buffer is discarded).
- [ ] Revoke authorization (mutual opt-out): verify no buffer starts and no clip
      seals.
- [ ] Confirm the sealed clip blob is **ciphertext** at rest and that the partner
      receives a verified copy when the link is next connected.
- [ ] **Composition-root activation:** the `CoupleLinkCoordinator` is stood up by
      `CoupleLinkHost` and follows the pairing lifecycle — pairing in-session
      brings the couple link (and recording pipeline) up; unlinking tears it down.
- [ ] **Survives restart:** after pairing, **force-quit and relaunch** the app.
      Verify the returning *paired* user's couple link re-establishes
      automatically (no re-pair needed) — the `PairedPartnerRepository` supplies
      the partner device id, session-key reference, and Ed25519 signing key across
      restart, so recording capture and clip mirroring resume, and inbound partner
      clips are **author-verified** (a stranger's frames are rejected). Confirm
      recording never runs without a real persisted session key (no fabricated
      crypto), and that with **no** stored partner (never paired, or after unlink)
      the link stays fail-closed rather than crashing.
- [ ] **Unlink drops the partner:** unlink, then relaunch. Verify the durable
      partner record is gone (link stays closed) and the `saferyes_session_key_*`
      entry has been forgotten from the keychain.

## 9. Encrypted persistence (SQLCipher, real device)
- [ ] Change persisted settings — a Profile preference (language / drill nudge),
      a privacy toggle, the VPN toggle, your date of birth, a birth-control plan
      — then force-quit and relaunch. Verify each survives the restart.
- [ ] Confirm the on-device database file (`saferyes.db` in the app documents
      dir) is unreadable without the key: opening it as a plain SQLite DB should
      fail (it is SQLCipher-encrypted).

## 10. Visual parity spot-check
- [ ] Compare every screen against design/saferyes-mobile/screenshots/ on a
      390×844 device (iPhone 13 is exactly this logical size).
- [ ] Fonts: headings render in Lora, body in Albert Sans (no system-font
      fallbacks — would indicate a bundling problem).

*Items are checked off by the developer; the build agent adds entries as
features land.*
