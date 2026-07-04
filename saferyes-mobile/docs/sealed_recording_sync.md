# Sealed conflict recordings — design & threat model

**Status:** design (pre-implementation). No audio capture or blob replication is
wired yet. This document + the stubs under `lib/features/recordings/` are for
review before building. Decisions recorded here: **capture is sealed only around
a yellow/red safeword** (a short rolling buffer, not the whole session), and the
guiding principle is **equal, mutual ownership** — a sealed recording belongs to
*both* partners identically, and neither can unilaterally withhold, alter, or
silently destroy it.

> **Hard invariant (fail-closed).** Conflict recording is **off by default**.
> Nothing in the pipeline — not the sealing ceremony, not even the ephemeral
> ~10s pre-roll buffer — may run unless *all* of the following hold at once:
> (1) an **active partnered link** — paired AND the couple-sync link currently
> established, which means **both partners' devices are present** and connected;
> and (2) **every partner has accepted the conflict-recording terms** in the
> ordinary course of registration. The moment any condition drops (a partner
> leaves or disconnects, the link fails, consent is absent or revoked),
> recording de-authorizes and buffering stops. Enforced by the single
> `RecordingConsentGate` predicate (§3.0); every entry point checks it.

## 1. Why this exists

Safer Yes is used by couples, and a subset of couples include an abusive
partner. A recording made around a boundary event ("the yellow", "the red") can
be the single most consequential artifact the app holds. If one partner controls
that artifact — can delete it, hide it, or keep the only copy — the app has
handed the more powerful person a weapon. So the recording is not "a file on the
phone that captured it." It is **shared evidence both people hold on equal
terms**. Every design choice below serves that.

This matches the existing design copy verbatim: *"This 30-second clip is sealed
evidence you both hold,"* keep is unilateral but *"deleting needs both
partners,"* and every replay is logged and the partner notified
(`clip_*` copy, spec 03 §§7–9 / spec 07 §4.14).

## 2. Adversary model

The primary adversary is **one of the two paired partners**, on their own
enrolled device, acting in bad faith. We assume they:

- have full physical control of *their* phone (can inspect storage, deny
  connectivity, uninstall);
- can lie in the UI (tap any button, at any time);
- may be technically capable (rooted/jailbroken device, can read app files).

We do **not** primarily defend against a remote network attacker (recordings
never touch a network — sync is phone-to-phone BLE), nor against both partners
colluding (if both agree to destroy a recording, that is the two-party delete
working as designed).

### Threats and required mitigations

| # | Threat (by the adversary partner) | Mitigation |
|---|-----------------------------------|------------|
| T1 | **Withholding** — keep the only copy, refuse to share | A clip is not "sealed" until it has **replicated to both phones**; capture-side shows "sealing…" until the partner acks (§5). |
| T2 | **Unilateral delete** — erase it from both | Delete is **two-party**: a delete request must be confirmed on the *other* device before either copy is destroyed (already modeled in `ClipCubit`). |
| T3 | **Silent vanish** — make it look like it never existed | Each phone keeps an **independent** `AuditLedger` entry (`clipSealed`) hash-chained + device-signed; a clip that was ever sealed leaves a permanent, tamper-evident mark even after a legitimate two-party delete (`clipDeleted`), so "gone" is provable and distinguishable from "never existed". |
| T4 | **Tamper** — edit the audio, then re-share | The clip's SHA-256 is fixed at seal time and written into the ledger + the replication manifest, signed with the sealing device's Ed25519 key; the receiving phone recomputes the hash and rejects a mismatch. |
| T5 | **Covert replay** — listen repeatedly without the other knowing | Every open runs under the access covenant, is counted, ledgered (`clipAccessed`), and **notified to the partner** (existing design). |
| T6 | **Exfiltration** — copy the raw file off-device | Audio is stored **only** inside the SQLCipher-encrypted database (blob), never as a loose file; the passphrase lives in the platform keychain (`DatabasePasswordProvider`). Raw disk access yields ciphertext. |
| T7 | **Forgery** — fabricate a clip "from" the partner | Manifest + chunks are signed with the author device's Ed25519 key and travel AES-256-GCM-sealed with the pairing session key; an unsigned/unverifiable clip is dropped (same posture as `CoupleSyncService`). |

## 3. What is captured (policy)

### 3.0 Authorization gate (recording is off by default)

`RecordingConsentGate.evaluate(...)` is the one predicate that authorizes
recording, and it must be checked before the pre-roll buffer is even started.
It returns *allowed* only when, simultaneously:

- **link active + both present** — the couple is paired AND the couple-sync link
  is currently established. A live BLE link *is* mutual presence: it exists only
  while both devices are in range and connected, so "both partners present" and
  "active link" are the same condition. If the partner's device isn't
  connected, the reason is `noActiveLink` and recording is inert.
- **both consented** — this user's and the partner's conflict-recording consent
  (accepted at registration; the partner's is exchanged, signed, when the link
  is established). A version bump can re-gate stale consent.

Fail-closed: any missing condition ⇒ no audio is buffered or captured.

#### Connectivity reality — can we authorize with only one app active?

**No.** BLE needs the peer to be advertising/connectable, and data sync needs a
live connection between the two apps:

- **Partner app fully closed/terminated** → it isn't advertising, so there is
  *nothing to detect*. The active phone cannot establish proximity, cannot sync
  the consent attestation, and cannot replicate a clip. The gate returns
  `noActiveLink` and recording stays off. (Correct: with the partner device
  absent, a clip couldn't be equally delivered anyway.)
- **Partner app backgrounded but running** → *degraded and platform-dependent.*
  Android can hold a BLE link via a foreground service (persistent
  notification). iOS background BLE is restricted — advertising is limited
  (name dropped, service UUID in the overflow area), scanning needs explicit
  service UUIDs, throughput is low and timing unreliable, and the app can be
  suspended. Good enough, at best, for coarse proximity — **not** for reliable
  large-clip replication.

Design consequence: because recording requires both apps live and connected
*and* replicate-before-seal (§5), **conflict recording is a foreground,
in-session capability** — authorized only while both partners have the app open
in an active, connected session (which is already the state during use). Outside
that — one app closed, backgrounded on iOS, or the link dropped — recording is
de-authorized. This is not a limitation to engineer around; it is the privacy
and equal-ownership posture working as intended.

### 3.1 When and what

- **Trigger:** a **yellow or red** safeword during an active session. Green never
  seals. (Chosen to minimize intimate-audio retention while still capturing the
  moments that matter for a dispute.)
- **Pre-roll ring buffer (~10s):** a session runs **one continuous PCM capture**.
  An ephemeral ring buffer (`RollingAudioBuffer`, ~10s window) keeps only the
  most recent ~10 seconds; older audio is continuously dropped and **nothing is
  persisted** unless a safeword seals it. On a clean/green end the buffer is
  discarded. This exists because **safeword detection lands a beat *after* the
  word is spoken** — a post-trigger-only recording would miss the safeword
  utterance and its lead-up context. The ~10s pre-roll already contains them.
- **Composition (~10s lead + ~30s tail, gapless & overlap-free):** on yellow/red,
  the clip is sealed as the buffered lead **joined to ~30s of continued capture**
  after the trigger. Both halves are slices of the *same* continuous stream, cut
  at **one sample boundary** (the seal instant): **no sample is in both halves
  (no duplicated audio) and none between them is dropped (no gap).** This is
  explicitly *not* "freeze the ring buffer AND start a second recorder" — two
  captures would double-count or gap the audio around the trigger. The
  `SealedRecording.leadMs` field records how much of the clip precedes the
  safeword, as provenance that the utterance itself is included.
- **Retention:** clips auto-expire (the current copy shows *"auto-deletes …"*).
  The retention window is a product/legal setting, not a silent default; expiry
  is itself a two-party-independent ledger event.
- **Consent & legality:** capturing intimate audio implicates **two-party-consent
  recording law, which varies by state.** The app already has a legality engine
  (`lib/domain/logic`) and both partners are disclosed as "listening" at session
  start (mic + on-device processing). Before this ships, product/legal must
  confirm: (a) both partners affirmatively consent to *recording* (distinct from
  *listening for safewords*), (b) per-jurisdiction gating or disclosure, and
  (c) the retention window. **This document does not settle those; it flags them
  as blockers.**

## 4. Data model (stub: `sealed_recording.dart`)

```
SealedRecording {
  id            // uuid, minted on the sealing device
  sessionId     // the session it belongs to
  trigger       // yellow | red
  createdAt     // seal time (from the injected Clock)
  durationMs    // total: contiguous lead + tail
  leadMs        // how much precedes the safeword (pre-roll) — provenance
  sha256        // hash of the plaintext audio — the tamper anchor
  cipherRef     // key into the encrypted blob store (never a filesystem path)
  authorDeviceId
  signature     // Ed25519 over the manifest fields, by the author device
  replication   // localOnly | replicating | mirrored  (per-copy view)
}
```

The audio bytes are **not** a field on the model — they live in the encrypted
blob store keyed by `cipherRef`, so the metadata can be listed, ledgered, and
reasoned about without decrypting the media.

## 5. Sealing ceremony (both phones end up equal)

1. Yellow/red fires → the in-memory rolling buffer is frozen.
2. Sealing device: encrypt bytes → SQLCipher blob store (`cipherRef`); compute
   `sha256`; build the `SealedRecording`; sign it; append `clipSealed` to the
   **local** ledger. State = `replicating` ("Sealing…").
3. Replicate to the partner (§6). The partner: verifies signature + rehashes the
   received bytes against `sha256`, stores the blob, appends its **own**
   `clipSealed` ledger entry, and acks.
4. On ack, both devices mark the clip `mirrored` ("Sealed & held by both").
5. If the partner is out of range, the clip stays `replicating` and the transfer
   resumes on reconnect — the sealing phone holds it meanwhile, and the UI is
   honest that the partner does **not** yet have a copy (T1).

## 6. Replication transport (stub: `RecordingReplicator`)

The couple-sync channel (`CoupleSyncService`) moves small JSON envelopes; a clip
is a large binary. Replication therefore rides a **chunked, resumable** protocol
*on the same sealed, signed transport*:

- `recording_manifest` envelope — the `SealedRecording` metadata (id, sha256,
  size, chunk count, signature).
- `recording_chunk` envelopes — `{id, index, bytes(base64)}`, each individually
  sealed (AES-256-GCM) and ordered.
- `recording_ack` / `recording_resume` — the receiver acks contiguous progress
  and can request missing indices, so a dropped BLE link resumes rather than
  restarts.

Every frame still goes through `SessionCipher.seal` (nothing crosses the pairing
channel in the clear) and carries the author signature (defense in depth per
§2/T7). Backpressure: chunks are paced to BLE MTU; large clips transfer over
seconds, which is why the UI has an explicit "sealing…" state.

This is a **new** capability alongside the JSON envelope path, not a
`StateSyncHandler`. A thin `RecordingSyncHandler` (a `FeatureSyncHandler` owning
the `recording_*` types) routes these envelopes into the `RecordingReplicator`.

## 7. Deletion & expiry

- **Delete:** two-party. A `clipDeleteRequested` on one phone must be confirmed
  by `partnerConfirm` on the other; only then does each device destroy its blob
  and append `clipDeleted`. The pre-existing `clipSealed`→`clipDeleted` chain
  stays in both ledgers, so the record *of the recording having existed and been
  jointly deleted* is permanent and tamper-evident (T3).
- **Expiry:** auto-delete at the retention horizon behaves like a two-party
  delete that both devices reach independently (same ledger trail), so an
  expired clip is provably expired, not silently dropped.

## 8. Stubs landed with this doc

Under `lib/features/recordings/` (pure contracts + model; **no** audio I/O, BLE,
or capture — analyzer-clean, unit-tested for the model):

- `consent/recording_consent_gate.dart` — `RecordingConsentGate` (the §3.0
  fail-closed authorization predicate) + `RecordingConsent` + block reasons.
  Fully unit-tested truth table.
- `models/sealed_recording.dart` — the immutable model + `RecordingTrigger` /
  `ReplicationState` enums + `leadMs` provenance + JSON round-trip.
- `capture/rolling_audio_buffer.dart` — `RollingAudioBuffer` interface (the ~10s
  ephemeral pre-roll ring + the gapless, overlap-free `sealFrom(tail:)` splice
  contract) and its `PreRolledCapture` result.
- `sync/recording_store.dart` — `RecordingStore` interface (encrypted blob +
  metadata persistence) with an in-memory fake for tests.
- `sync/recording_replicator.dart` — `RecordingReplicator` interface (the
  chunked send/receive contract) — the seam a real BLE implementation fills.

## 9. Open decisions (need product/legal sign-off before build)

*Decided:* recording is hard-gated (§3.0) — off unless an active partnered link
(both present + connected) AND every partner has accepted the conflict-recording
terms at registration. What remains:

1. **Terms wording & capture point** — the exact conflict-recording clause in the
   registration T&C, the required terms version, and confirming consent is
   captured/exchanged/revoked as §3.0 assumes (partner's signed attestation at
   link time).
2. **Jurisdiction gating** — does the legality engine block or merely disclose in
   one-party vs two-party-consent states?
3. **Retention window** — default length and whether it's user-adjustable.
4. **Buffer length** — defaults set (~10s pre-roll ring + ~30s tail); exact
   seconds are tunable and worth validating against real detection latency.
5. **Playback outside the pair** — export for a lawyer/advocate? (Out of scope
   here; would need its own ceremony and ledger event.)
