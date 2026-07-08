# Sealed conflict recordings — design & threat model

**Status:** signed off; capture is **built and unit-tested** — the rolling
buffer, clip cipher, replicator, consent gate/authorization/repository, the
`SessionRecordingService` orchestrator, the `SessionRecordingBinder` (drives it
from `SessionCubit` state, so either partner's safeword seals here), the device
`MicPcmSource`, and the persistent SQLCipher `DriftRecordingStore` (schema v2).
Consent is captured at onboarding (accepting the T&C). The only remaining work
is the **device composition root** — constructing the service + binder with a
live pairing's clip key + linkId and the live-BLE replicator (entangled with the
BLE-live wiring) — plus the legal §9 items (terms text, jurisdiction, retention).
Decisions recorded here: **capture is sealed only around
a yellow/red safeword** (a short rolling buffer, not the whole session), and the
guiding principle is **equal, mutual ownership** — a sealed recording belongs to
*both* partners identically. Neither can withhold, alter, or destroy **the
other's** copy; but each partner independently controls **their own** copy and
may always delete it — including by deleting the journal entry it belongs to or
wiping the whole relationship history from their phone (§7). Equal ownership is
about no one controlling *your* copy, never about being forced to keep evidence.

> **Hard invariant.** By policy, conflict recording is **on** for every link —
> all users agree to it at registration. By engineering, the pipeline is
> **fail-closed**: nothing — not the sealing ceremony, not even the ephemeral
> ~10s pre-roll buffer — runs unless the single `RecordingConsentGate` predicate
> (§3.0) returns *allowed*, which needs **every partner's recording consent** on
> file. That consent is **durable** (captured once, stored; the partner's
> exchanged and signed when the pairing was established), so authorization does
> **not** depend on the partner's device being present or connected — requiring
> their live presence would let them disable recording just by leaving.
> A couple may **jointly** disable recording for their own link, but only when
> **both freely agree** (§3.0); neither can do it alone, and the app should
> encourage keeping it on. Presence/connectivity affects only *when a sealed
> clip replicates* to the partner (§5) — never whether it can be captured.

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

We do **not** primarily defend against a remote network attacker. NOTE
(2026-07-08, supersedes this section's original "recordings never touch a
network — sync is phone-to-phone BLE" claim): as shipped, clip replication
rides the composite transport — BLE when the partners are near, the Firestore
cloud relay when apart. Every frame is AES-256-GCM ciphertext sealed with the
pairing key *before* it reaches any transport, so a network/server attacker
sees only ciphertext plus pairing metadata (linkId, author device id,
timestamp), never audio. Whether clips should instead be pinned BLE-only
(`directOnlyTypes`) is an OPEN product decision — tracked in
COMPLETION_BACKLOG §8; until it is made, this document describes the
relay-permitted behavior the code actually has. We also do not defend against
both partners colluding (if both agree to destroy a recording, that is the
two-party delete working as designed).

### Threats and required mitigations

| # | Threat (by the adversary partner) | Mitigation |
|---|-----------------------------------|------------|
| T1 | **Withholding** — keep the only copy, refuse to share | Replication is automatic and **resumes on every reconnect**, so a clip mirrors to the partner as soon as the link is next up; the sealing device's ledger proves the clip's existence meanwhile. (Residual: a party who captures then stays permanently offline/unpaired keeps a sole copy — accepted trade-off for not gating capture on presence; see §3.0.) |
| T2 | **Erasing the OTHER party's copy** — reach across and destroy their evidence | Impossible by construction: there is no cross-phone forced delete; each copy lives only on its own device. Destroying the shared clip from *both* phones takes a coordinated two-party delete (both agree). Deleting your *own* copy is always your right (§7) and never touches the partner's. |
| T3 | **Silent vanish** — make it look like it never existed | Each phone keeps an **independent** `AuditLedger` entry (`clipSealed`) hash-chained + device-signed; a clip that was ever sealed leaves a permanent, tamper-evident mark even after a legitimate two-party delete (`clipDeleted`), so "gone" is provable and distinguishable from "never existed". |
| T4 | **Tamper** — edit the audio, then re-share | The clip's SHA-256 is fixed at seal time and written into the ledger + the replication manifest, signed with the sealing device's Ed25519 key; the receiving phone recomputes the hash and rejects a mismatch. |
| T5 | **Covert replay** — listen repeatedly without the other knowing | Every open runs under the access covenant, is counted, ledgered (`clipAccessed`), and **notified to the partner** (existing design). |
| T6 | **Exfiltration** — copy the raw file off-device | Audio is stored **only** inside the SQLCipher-encrypted database (blob), never as a loose file; the passphrase lives in the platform keychain (`DatabasePasswordProvider`). Raw disk access yields ciphertext. |
| T7 | **Forgery** — fabricate a clip "from" the partner | Manifest + chunks are signed with the author device's Ed25519 key and travel AES-256-GCM-sealed with the pairing session key; an unsigned/unverifiable clip is dropped (same posture as `CoupleSyncService`). |

## 3. What is captured (policy)

### 3.0 Authorization gate (recording is off by default)

`RecordingConsentGate.evaluate(...)` is the one predicate that authorizes
recording, and it must be checked before the pre-roll buffer is even started.
It returns *allowed* only when **both partners have granted conflict-recording
consent**. Consent is **not a separate opt-in**: conflict-recording consent is a
**strict, always-present requirement of both the general Terms & Conditions and
the Privacy Policy** — every user must accept them to use the app, so accepting
the terms at registration *is* the consent (the app carries that document
version as `RecordingConsent.termsVersion`; the partner's acceptance is
exchanged, signed, when the pairing is established). A terms/privacy-policy
version bump can re-gate stale consent until re-accepted. Fail-closed: either
consent missing ⇒ no audio is buffered or captured.

The only way recording is *not* in force is the couple's mutual per-link opt-out
below — the T&C and Privacy Policy both carry the recording requirement "always,
except where the two parties mutually agree to disable it."

The gate does **not** require the partner to be present or connected. Consent is
durable — persisted from registration — so a party can record even when the
other's app is closed or out of range.

#### Why presence is NOT a precondition (a deliberate change)

An earlier draft gated recording on a live BLE link ("both present"). That is
**wrong for the protective use case**: a conflict is precisely when the other
party's app may be closed or absent, and requiring their live presence would let
an abusive partner **disable recording simply by closing the app or walking
away.** The person who needs the record must not depend on the other's device
state. So capture is gated on *durable mutual consent*, not presence.

Presence/connectivity still matters, but only for **replication timing**, never
for capture:

- **Partner app closed / out of range at capture time** → the clip is sealed
  locally now (consent is already on file) and marked `localOnly` /
  `replicating`; it replicates to the partner **when the link is next available**
  (§5), reaching `mirrored` then.
- **BLE for replication** is still two-app, live-connection work: a fully-closed
  partner app advertises nothing, and iOS background BLE is too degraded for
  large-clip transfer — so over BLE alone the mirrored copy may lag until both
  apps are next connected. As shipped, the sealed cloud relay (see the §2 NOTE)
  narrows that lag when the partners are apart — the content-free FCM wake
  prompts the partner's app to drain pending frames — but delivery still
  requires the partner's app to run, so the lag is reduced, not eliminated.
  That lag is acceptable; blocking capture on it is not.

Residual asymmetry (accepted trade-off): a clip captured while offline lives on
one phone until it syncs, so "equal ownership" is *eventually* consistent, not
instantaneous. We prioritize the protective party's ability to capture over
guaranteed-immediate mirroring. The local `AuditLedger` still records the seal,
so the clip's existence is provable on the capturing device from the moment it
is sealed.

#### Deleted-app revocation & the re-confirmation obligation

Authorization rests on the two partners having **linked in the past** — which
required both to complete registration and consent to paired yellow/red
recording; the partner's signed consent was exchanged at pairing and stored. It
does not require them to be linked *now*.

That creates one gap the app cannot close technically: **if a partner deletes
the app, their consent is effectively revoked, but there is no signal** — the
device is simply gone, so nothing tells the remaining user's app that consent
lapsed, and the gate would still authorize a recording. There is no reliable
"they uninstalled" event to detect.

Because it can't be solved in code, it is solved in the **terms & conditions**:
each partner accepts an **ongoing obligation to periodically re-confirm** with
the other that mutual yellow/red-recording consent still stands. The app
operationalizes that duty with a **reminder**, not a block:
`RecordingConsent.isReaffirmationDue(interval, now)` marks when a re-confirmation
prompt is due (using `lastReaffirmedAt`, falling back to `acceptedAt`). Staleness
**never** blocks the gate — that would smuggle a presence-style dependency back
in — it simply nudges the user to meet their obligation. The re-confirmation
cadence and the exact clause wording are §9 items for legal.

#### Joint opt-out (both must freely agree — and we encourage keeping it on)

The standing term for every link is that recording is **on** — all users agree
to it at registration. A couple may nonetheless **modify their own agreement**
and disable yellow/red recording for their particular link — but only by a
**mutual, mutually-confirmed** decision: *both* partners must independently and
freely agree to drop it. One partner wanting it off is never enough; they can
only drop it if they can get the other to freely agree
(`RecordingLinkAgreement.resolve` returns *disabled* only when both agree, and
the gate then blocks with `jointlyDisabled`). Re-enabling likewise takes both.

- **Free & independent confirmation.** Each partner confirms on their **own**
  device (the two-party ceremony over the link, like the coordinated delete),
  so the choice can't be made by one person tapping through both phones. This is
  a genuine mutual agreement, not a setting one party flips.
- **Encourage keeping it on — never nudge it off.** Recording is a safety
  feature; the opt-out flow must *discourage* disabling it (warm, honest copy in
  the app's voice — supportive, not clinical or alarmist), make clear what
  protection is being given up, and never dark-pattern toward "off." The
  default, the reminders, and the messaging all lean toward keeping conflict
  recording enabled.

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

## 5. Sealing ceremony (seal now, mirror when able)

1. Yellow/red fires → the rolling buffer's lead + tail are spliced (§3.1).
2. Sealing device: encrypt bytes → SQLCipher blob store (`cipherRef`); compute
   `sha256`; build the `SealedRecording`; sign it; append `clipSealed` to the
   **local** ledger. **The clip is now fully sealed on this phone** —
   independent of any connectivity. `replication = localOnly`.
3. Replicate to the partner (§6) whenever the link is available — immediately if
   connected now, otherwise on next reconnect. `replication = replicating`
   while in flight. The partner verifies signature + rehashes the received
   bytes against `sha256`, stores the blob, appends its **own** `clipSealed`
   ledger entry, and acks.
4. On ack, both devices mark the clip `mirrored` ("Sealed & held by both").
5. Until then the UI is honest per copy: this phone shows the clip is sealed
   and whether the partner has it yet (`localOnly` → "not yet on your partner's
   phone"). Replication is automatic and resumes on reconnect (§6); capture
   never waited on it.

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

There are two distinct things a "delete" could mean, and they are governed
differently:

- **Delete *my own* copy — always unilateral.** A user may remove their own
  device's copy at any time. This is a fundamental data-ownership / right-to-
  erasure property, and it happens in three ways that must all work: deleting
  the **single clip**, deleting the **journal entry** the clip belongs to (the
  clip goes with it), or deleting the **entire relationship history of that
  partnered link** from the phone (every clip for that link goes). Each is a
  local `RecordingStore.delete(...)` (the relationship-history case cascades
  over every clip for the link) and appends `clipDeleted` to **this** device's
  ledger. It does **not** reach or affect the partner's copy or their ledger —
  the partner still holds an equal, independent copy. No confirmation from the
  partner is required to delete *your own* data.
- **Destroy the shared clip from *both* phones — two-party.** Since neither
  device can reach the other, making a clip disappear everywhere is simply both
  parties each deleting their own copy. The coordinated flow (`ClipCubit`'s
  `clipDeleteRequested` → the partner's `partnerConfirm`) is the *assisted* path
  for that mutual agreement; it never lets one party delete the other's copy,
  and a partner who declines simply keeps theirs.
- **Ledger:** every deletion — unilateral or coordinated — leaves the
  `clipSealed`→`clipDeleted` chain intact in the deleting device's ledger, so
  "this clip existed and this phone deleted its copy" stays permanent and
  tamper-evident (T3). Deleting your copy erases the *audio*, not the *fact*.
- **Expiry:** auto-delete at the retention horizon behaves like each device
  independently deleting its own copy at the same time (same ledger trail), so
  an expired clip is provably expired, not silently dropped.

## 8. Stubs landed with this doc

Under `lib/features/recordings/` (pure contracts + model; **no** audio I/O, BLE,
or capture — analyzer-clean, unit-tested for the model):

- `consent/recording_consent_gate.dart` — `RecordingConsentGate` (the §3.0
  fail-closed authorization predicate) + `RecordingConsent` (with
  `isReaffirmationDue` for the periodic re-confirmation reminder) +
  `RecordingLinkAgreement` (default enabled; `resolve` disables only on mutual
  agreement) + block reasons (incl. `jointlyDisabled`). Fully unit-tested.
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

*Decided:* recording is hard-gated (§3.0) — off unless every partner has
accepted the conflict-recording terms at registration (durable consent; **no**
live-presence requirement, so a party can record when the other is absent).
What remains:

1. **Terms wording & capture point** — the conflict-recording clause must appear
   in **both** the general Terms & Conditions **and** the Privacy Policy as a
   strict, always-present requirement (except the mutual opt-out). Consent is
   captured by accepting those documents at registration — **not** a separate
   opt-in checkbox. (Done: onboarding's `recordingAcknowledged` "How"-step gate
   is now an informational acknowledgement, and `toggleTerms` fires
   `onTermsAccepted` → `RecordingAuthorization.acceptTerms(kRecordingTermsVersion)`.)
   Legal still owns the clause wording and the required document version, and
   the partner's signed acceptance must be exchanged at link time.
2. **Re-confirmation obligation & cadence** — the T&C clause obliging each
   partner to periodically re-confirm mutual yellow/red-recording consent (the
   deleted-app-revocation mitigation), and the interval that drives
   `isReaffirmationDue` (e.g. every N days). Confirm reminder-not-block is the
   right posture.
3. **Joint opt-out flow & copy** — the two-party ceremony to disable recording
   for a link (each confirms freely on their own device), and the *encouraging*
   copy that discourages turning it off without dark-patterning. Confirm the
   agreement is per-link and reversible only by mutual consent.
4. **Jurisdiction gating** — does the legality engine block or merely disclose in
   one-party vs two-party-consent states?
5. **Retention window** — default length and whether it's user-adjustable.
6. **Buffer length** — defaults set (~10s pre-roll ring + ~30s tail); exact
   seconds are tunable and worth validating against real detection latency.
7. **Playback outside the pair** — export for a lawyer/advocate? (Out of scope
   here; would need its own ceremony and ledger event.)
