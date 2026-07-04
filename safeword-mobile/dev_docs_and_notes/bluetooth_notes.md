# Bluetooth Pairing Design Notes

Goal: Pair two phones (any combination of Android or iOS) over Bluetooth, perform an
authenticated key exchange, then communicate over an encrypted channel.

## History (why the old design failed)

The original implementation tried to broadcast a pairing token in the BLE
advertisement's *service data* and match on it from the scanner. That design
could never work cross-platform:

- iOS peripherals **cannot advertise service data** (`CBAdvertisementDataServiceDataKey`
  is not supported by `CBPeripheralManager.startAdvertising`), which is why the
  advertise step failed on iOS.
- On Android the 24-byte base64 token plus the 128-bit service UUID exceeded the
  31-byte legacy advertisement budget.
- It also advertised a changed local name ("Safeword Partner"), which is not allowed —
  the device name must never be changed.
- The key exchange deadlocked: the scanner sent its public key *encrypted* with an
  ECDH secret the advertiser could not have derived yet.
- The peripheral side never forwarded incoming GATT writes to Dart, so the
  advertiser could not participate in any handshake at all.

## Current design (implemented)

Industry-standard **out-of-band (OOB) pairing**: the QR code is the trusted
out-of-band channel carrying a secret; the BLE link is authenticated against it
(same philosophy as BLE OOB pairing, Signal device linking, Wi-Fi DPP).

### Discovery
- The advertiser broadcasts **only** the fixed service UUID
  `0000FEED-0000-1000-8000-00805F9B34FB` — no device name, no manufacturer data,
  no service data. This fits the 31-byte budget and works identically on both
  platforms.
- The scanner scans with a `withServices` filter (required to discover iOS
  peripherals whose advertisement moved to the overflow area).
- With several Safeword advertisers nearby, the right device is identified
  **after connecting**: a device that cannot prove possession of the scanned QR
  secret fails the handshake immediately and the scanner tries the next candidate.

### Handshake (see `lib/service/pairing_protocol_service.dart`)
- QR payload: `{v, t: base64url 16-byte random token, pk: advertiser X25519 public key, ts}`.
  The QR expires after 2 minutes and the token is single-use.
- `pair_request` (scanner → advertiser, GATT write): scanner's X25519 public key +
  `HMAC-SHA256(key=token, 'pair_request' || scannerPub || advertiserPub || ts)`.
  Proves QR possession and binds both public keys (MITM protection).
- Both sides derive `HKDF-SHA256(ikm=X25519 shared secret, salt=token,
  info='safeword-pairing-v1' || SHA256(transcript), 64 bytes)` →
  32-byte session key + 32-byte confirmation key. The transcript is the exact
  QR JSON plus the exact `pair_request` JSON.
- `pair_confirm` (advertiser → scanner, notify) and `pair_complete`
  (scanner → advertiser, write) carry confirmation MACs keyed by the
  confirmation key, so both sides prove they derived the same keys before the
  session is trusted.
- Application data then flows as AES-256-GCM with a random 12-byte nonce per
  message.

### Transport (see `lib/service/ble_pairing_transport.dart`)
- Both BLE roles run through the `bluetooth_low_energy` package (MIT licensed):
  `CentralManager` for the scanner and `PeripheralManager` for the advertiser.
  There is **no custom BLE code in AppDelegate.swift or MainActivity.kt** —
  advertising, the GATT server, write forwarding, MTU negotiation, and the iOS
  notification queue are all handled by the package.
  (History: an earlier revision used flutter_blue_plus plus hand-written
  native peripheral code; flutter_blue_plus v2 requires a paid commercial
  license for for-profit use, which a PBC is, so it was replaced.)
- Pairing characteristic `0000FEED-0001-1000-8000-00805F9B34FB` (write + notify).
- Logical messages are framed with a 4-byte big-endian length prefix and chunked
  to the negotiated MTU (default 20 bytes until the link reports more; capped at
  180). See `lib/service/ble_message_framing.dart`.
- No OS-level bonding: the app-layer authenticated encryption is end-to-end and
  avoids cross-platform bonding flakiness. The old Android receiver that
  auto-confirmed system pairing requests was removed (it was a security hole).

### Session lifecycle (see `lib/service/pairing_session_controller.dart`)
- On success the session key, peer public key, and remote device id are persisted
  in `flutter_secure_storage`; `reconnectToPairedDevice()` restores the encrypted
  channel without a new QR ceremony.
- `forgetPairedDevice()` wipes current and legacy storage keys.

### Notes / limits
- The advertiser must be foregrounded while pairing (it is showing the QR anyway);
  backgrounded iOS advertisers move the UUID to the overflow area.
- If MTU negotiation fails the handshake still completes with 20-byte chunks
  (~1–2 s).
- Follow-ups: register paired devices in the `partner_devices` table
  (migration 012), long-term identity keys, session-key rotation.
