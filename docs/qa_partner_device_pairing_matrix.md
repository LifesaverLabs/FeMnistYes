# QA Checklist: Partner Device Pairing — Two-Phone Verification Matrix

Phase 4 of `prd_partner_device_pairing_integration.md`. Requires two physical
phones (BLE does not work in simulators). Run every cell of the role matrix;
the side-effect checks below apply to each run.

## Prerequisites (both phones)

- [ ] Build from `develop` at or after commit `e17e8b8` (Phase 3 complete).
- [ ] Bluetooth ON, app granted Bluetooth/Nearby Devices permissions.
- [ ] Onboarding complete; a partner profile exists (note: deliberately test
      the no-partner block on one run — see "Empty-partner flow" below).
- [ ] Start from a clean pairing state (Account → Partner device →
      Forget Paired Device if a previous pairing exists).

## Role matrix

The advertiser taps **Show Pairing QR Code**; the scanner taps **Scan
Partner's QR Code** and scans it.

| # | Advertiser | Scanner | Pair | Reconnect after app restart | Notes |
|---|-----------|---------|------|------------------------------|-------|
| 1 | iOS       | iOS     | ☐    | ☐                            |       |
| 2 | iOS       | Android | ☐    | ☐                            |       |
| 3 | Android   | iOS     | ☐    | ☐                            | iOS BLE address rotation may break silent reconnect (PRD 8.5) — re-pair is the accepted fallback; note whether it occurred |
| 4 | Android   | Android | ☐    | ☐                            |       |

## Per-run checks

### Handshake & messaging
- [ ] QR renders within ~1 s; scanner completes the handshake in ≤ 2 s.
- [ ] Both sides show "✅ Paired! Secure channel established."
- [ ] An encrypted test message sent from each side arrives on the other.
- [ ] A re-scanned (already used) QR fails with the expired-QR message.

### Reconnect (both phones must have the pairing screen open)
- [ ] Back out of the pairing screen on both phones, then re-open it on
      both: the advertiser side resumes advertising automatically; the
      scanner side reconnects (use **Reconnect** if its first scan expired
      before the partner's screen was open).
- [ ] After reconnecting, encrypted messages flow both ways again.

### Database & verification side effects (Account screen)
- [ ] Partner device row shows `bluetooth_connected` icon, device label,
      and "Last seen today".
- [ ] Partner verification icon reflects **standard** level after pairing.
- [ ] Debug Database Tool: `partner_devices` has one active `bluetooth` row
      for the partner (trust level 4); re-pairing did not duplicate it.

### Consent topic & score (Complete or Healthy Consent)
- [ ] Set-up Consent shows the **Pair Partner Device** card; completing
      pairing from the card returns to settings with the topic completed
      and the score +10 (maxima 120 / 95).
- [ ] The topic card does **not** appear in Blitz Start setup.

### Blitz Start suggestion
- [ ] With no pairing: ending a Blitz Start session shows the dismissible
      "Make next time safer" card; **Pair Now** opens pairing with the
      current partner; the X dismisses it.
- [ ] With an active pairing: the suggestion does not appear.

### Forget flow
- [ ] Forget Paired Device clears the paired UI on the forgetting phone.
- [ ] Account row returns to "Not paired — tap to pair".
- [ ] Verification reverts to unverified **only if** it came from pairing
      (`bluetooth_qr`); a stronger verification (e.g. ID) is untouched.
- [ ] `partner_devices` row remains but `is_active = 0` (audit trail).

### Empty-partner flow (run once)
- [ ] With no partner profile: the Account row reads "Add a partner to pair
      devices" and opens the partner screen; the pairing screen itself
      shows "Add a partner first" with a working **Add Partner** button.

## Sign-off

| Run | Date | Tester | Build | Result |
|-----|------|--------|-------|--------|
| 1   |      |        |       |        |
| 2   |      |        |       |        |
| 3   |      |        |       |        |
| 4   |      |        |       |        |
