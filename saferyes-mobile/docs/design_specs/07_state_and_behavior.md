# 07 — State & Behavior Specification

**Source:** `design/saferyes-mobile/Safer Yes App.dc.html`, lines 4698–7165 —
`class Component extends DCLogic`. This document is a faithful transcription of the
prototype's flat state object, every handler, every derived value, and every timer.
It is the single source of truth for Flutter cubit/bloc logic. Anything not here is
not in the prototype.

> **Naming note — this doc is a prototype transcription, the code is not.**
> This spec preserves the prototype's original short variable names (`pv`, `pf`,
> `gi`, `satSam`, …) and its placeholder partner **"Sam"** verbatim, because it
> documents the source HTML. The Flutter implementation deliberately diverges on
> naming: **"Sam" is only a placeholder for the assigned partner**, so the code
> uses no fabricated partner identity (the partner is referenced abstractly and a
> real pairing supplies the name — see `data/demo/demo_partner.dart` and
> ARCHITECTURE rule 11), and the prototype's abbreviations are spelled out
> (e.g. `pv`→`pairingScreen`, `pf`→`profileScreen`, `gi`→`gradeIndex`,
> `satSam`→`satPartner`, `sobSam`→`soberPartner`, `samSex`→`partnerSex`). Read the
> short names here as the *contract*, not as identifiers to copy.

Conventions used below:

- `s.` = current state; "patch" = the object passed to `setState`.
- "Chip on/off" styling follows the shared palette (§3.1) unless colors are given.
- Handlers are named exactly as exposed to the template (`vals.xxx`).

---

## 0. Props (external configuration)

| Prop | Values | Default | Effect |
|---|---|---|---|
| `scenario` | `'new'` \| `'subscriber'` \| `'covered'` | `'subscriber'` | Drives plan/pairing defaults: `defaultPlan` = `'none'` (new) / `'secondary'` (covered) / `'primary'` (subscriber). `defaultPaired` = `scenario !== 'new'`. |
| `platform` | `'ios'` \| `'android'` | `'ios'` | Health app name (`Apple Health` vs `CommonHealth`), store name (`the App Store` vs `Google Play`), trial gate branding, connect copy. |

Derived account values (computed each render):

- `curPlan = s.plan || defaultPlan`
- `paired = s.pl == null ? defaultPaired : s.pl`
- `trialNeeded = curPlan === 'none' || curPlan === 'lapsed'` (exposed as `vals.trialNeeded`)

---

## 1. Complete State Field Inventory

### 1.1 Explicitly initialized fields (the `state = {…}` object, line 4699)

#### Nav / tabs / start sheet

| Field | Initial | Controls |
|---|---|---|
| `tab` | `'home'` | Active bottom tab: `home`, `partner`, `safety`, `journal`, `profile`. |
| `sheet` | `false` | "Start" bottom sheet visibility. |

#### Session

| Field | Initial | Controls |
|---|---|---|
| `session` | `false` | Live listening session active. |
| `sessionKind` | `''` | Label of how the session started (`'Quick start'`, `'Standard · check-in done in 1m 40s'`, `'Full check-in · everything green'`, `'Prepped earlier · re-signed just now'`). |
| `practice` | `false` | Practice mode toggle — a practice session never counts toward the bond streak. |

#### Bedroom Bond

| Field | Initial | Controls |
|---|---|---|
| `bondOpen` | `false` | Bond overview screen open. |
| `bondCert` | `false` | Bond certificate screen open. |
| `bondCertified` | `false` | Bond has been certified by the couple. |
| `bondJournaled` | `false` | Bond milestone saved to journal. |
| `bondGreens` | `4` | Consecutive green-ended session count (capped at 9). Demo starts at 4 so one more green completes the 5-streak. |
| `bondDrill` | `false` | Stop·Separate·Settle·Talk drill completed (bond verification #4). |

#### Journal lock

| Field | Initial | Controls |
|---|---|---|
| `unlocked` | `false` | Journal unlocked. `vals.locked = !s.unlocked`. **Note: there is no auto-relock timer in the prototype** — once `unlockJournal` sets it `true`, nothing resets it. |

#### Birth control (Five Nines)

| Field | Initial | Controls |
|---|---|---|
| `detailBC` | `false` | Birth-control detail screen open. |
| `bcSel` | `[]` | Selected method ids (see §4.4 method list). |
| `bcMode` | `'prevent'` | `'prevent'` \| `'ttc'` \| `'na'`. |
| `bcSummary` | `''` | Saved summary line shown on the topic card. |
| `bcDone` | `false` | Birth-control topic completed. |

#### SOS / safety

| Field | Initial | Controls |
|---|---|---|
| `sos` | `0` | SOS flow stage: 0 closed · 1 choice · 2 alerted · 3 tips · 4 stand-down ask · 5 stood down. |
| `vpnOn` | `false` | VPN detected (location-accuracy warning). |

#### Safe places

| Field | Initial | Controls |
|---|---|---|
| `places` | 3 seeded places (below) | Full data-driven safe-place list. |
| `activePlaceId` | `'p1'` | Which place is "tonight's" active place. |
| `placeEdit` | `null` | Place editor: `null` (list), a place id, or `'new'`. |
| `pd` | `null` | Draft copy of the place being edited. |

Seeded places (all fields carried per place: `id, mine, [owner], label, icon, address, unit, floor, building, entry, cross, lat, lng, gpsSamples, gpsAcc, floorFp`):

1. `p1` — mine, "My bedroom", icon `bed`, `1490 Oak Ridge Dr`, unit `Apt 4B`, floor `3`, building `Oakridge Court`, entry `Building door code #2140 · buzzer 4B · elevator to 3, left to end of hall`, cross `Between Elm St & 15th Ave`, lat `37.7649`, lng `-122.4194`, gpsSamples `4`, gpsAcc `5`, floorFp `true`.
2. `p2` — mine, "The lake cabin", icon `cabin`, `88 Pinecrest Rd`, unit `''`, floor `1`, building `''`, entry `Gate code 0714 · long gravel driveway, house at the far end`, cross `Off Route 9, past the red barn`, lat `38.9391`, lng `-120.0426`, gpsSamples `0`, gpsAcc `null`, floorFp `false`.
3. `ps1` — not mine, owner `Sam`, "Sam's place", icon `apartment`, `220 Marina Blvd`, unit `Unit 12`, floor `2`, building `Marina Flats`, entry `Callbox 12 · side entrance on Beach St · unit at top of the stairs`, cross `Corner of Marina & Beach`, lat `37.8058`, lng `-122.4229`, gpsSamples `3`, gpsAcc `6`, floorFp `true`.

#### Check-in flows

| Field | Initial | Controls |
|---|---|---|
| `std3` | `false` | Standard check-in flow open. |
| `stdStep` | `1` | Standard check-in step (1–4). |
| `sobYou` / `sobSam` | `false` / `false` | Standard step-1 sobriety attestations (both required). |
| `ful3` | `false` | Full check-in flow open. |
| `fulStep` | `1` | Full check-in step (1–6). |
| `fsobYou` / `fsobSam` | `false` / `false` | Full step-1 sobriety attestations. |
| `feel` | `''` | Full step-2 feeling: `Excited` \| `Comfortable` \| `Nervous` \| `Unsure`. |

#### Consent pulse

| Field | Initial | Controls |
|---|---|---|
| `cpScreen` | `false` | Consent-pulse settings screen open. |
| `cpOn` | `true` | Feature on/off (treated as on unless strictly `false`). |
| `cpInterval` | `5` | Nudge interval in minutes; cycles 3 → 5 → 10. |
| `cpStage` | `0` | 0 = calm listening, 1 = gentle nudge pending. Reset to 0 when a green ("Yes, yes") is heard. |

#### Pre-session safety timer (dead-man's check-in)

| Field | Initial | Controls |
|---|---|---|
| `stEnabled` | `false` | Timer armed for the next session. |
| `stDurMin` | `120` | Duration in minutes: 60 / 120 / 180. |
| `stPhase` | `null` | `null` \| `'run'` \| `'grace'` \| `'alerted'` \| `'safe'`. |
| `stEndAt` | `null` | Epoch-ms when the run phase ends. |
| `stGraceAt` | `null` | Epoch-ms when the 2-minute grace ends. |
| `nowMs` | `Date.now()` | Tick clock for the countdown displays. |

### 1.2 Lazily-defaulted fields (not in the initial object; read with defaults)

These are created on first mutation; readers fall back to the noted default.

#### Live session scoring & speaker demo

| Field | Default when unset | Controls |
|---|---|---|
| `ls7` | `2` | Grade index 0–4 into `['B','A−','A','A+','A++']`. |
| `ls7Caution` | falsy | An unresolved yellow is active. |
| `ls7Stopped` | falsy | A red/stop was called (session halted screen). |
| `ls7By` | `null` | Who called the active yellow: `'you'` \| `'partner'`. |
| `ls7StopBy` | `null` (display fallback `'partner'`) | Who called the red. |
| `ls7Blocked` | `null` | Who just tried (and failed) to lift someone else's yellow. |
| `ls7BlockedN` | 0 | Blocked-attempt counter (keys re-animation). |
| `flash` | unset | Full-screen flash color key: `'green'` \| `'yellow'` \| `'red'`. |
| `flashN` | 0 | Flash counter (keys re-animation; every event increments). |
| `spk` | `'you'` | Demo speaker selector: `'you'` (Jess) \| `'partner'` (Sam). |
| `silent` | falsy | Silent/non-verbal steering mode on. |
| `connState` | `'ok'` | Link demo: `ok` \| `recon` \| `offline`. |
| `battState` | `'ok'` | Battery demo: `ok` \| `low` \| `critical`. |

#### STI topic

| Field | Default | Controls |
|---|---|---|
| `sti` | `''` | STI flow screen: `''` \| `intro` \| `mine` \| `share` \| `talk` \| `satisfy` \| `finish` \| `verify`. |
| `stiDone` | falsy | STI topic completed. |
| `lt` | `''` | Last-tested chip: `Recent` \| `Year` \| `Longer` \| `Never`. |
| `cel` | `''` | Celibacy-since-test attestation: `'yes'` \| `'no'`. |
| `sh` | `''` (display fallback `'Verbal'`) | Sharing level: `Full` \| `Date` \| `Verbal`. |
| `satYou` / `satSam` | `''` | Mutual-satisfaction answers: `''` \| `'yes'` \| `'more'`. |
| `panels` | `{}` | Verified-result map keyed by panel id → `{src, date, kind: 'records'|'document'}`. |
| `hv` | `''` | Verify sub-state: `''` \| `upload` \| `parsing` \| `panel` \| `connect`. |
| `hvFile` | `''` | Name of the parsed upload. |
| `appt` | `null` | Testing appointment `{booked, place, date, told}`. |
| `apptEdit` | falsy | Appointment editor open. |
| `hsOpen` | falsy | Partner-facing disclosure ("what each of you sees") screen. |
| `panelOpen` | falsy | Low-cost panel finder screen. |

#### Identity / legality

| Field | Default | Controls |
|---|---|---|
| `orient` | `'straight'` | Orientation chip: straight/gay/lesbian/bi (identity only). |
| `mySex` | `'female'` | My sex — drives pregnancy-risk auto-mode. |
| `samSex` | `'male'` | Partner's sex. |
| `dob` | unset | My date of birth (ISO). |
| `myState` | `''` | Home state code (jurisdiction). |
| `soloGate` | falsy | Solo-session minor gate sheet open. |
| `soloDob` | unset | Attested other-person DOB in the solo gate. |
| `soloAtt` | falsy | Solo-gate attestation checkbox. |
| `soloOk` | falsy | Solo gate passed — future `openSheet` calls skip the gate. |

#### Prepped consent

| Field | Default | Controls |
|---|---|---|
| `prep3` | falsy | Prepped-consent saved earlier. |
| `fresh3` | falsy | "Re-sign tonight" confirmation open. |

#### Morning-after

| Field | Default | Controls |
|---|---|---|
| `ma3` | falsy | Morning-after screen open. |
| `ma7` | `'form'` | `'form'` \| `'done'` \| `'support'`. |
| `maRate` | `''` | `Wonderful` \| `Good` \| `NotRight`. |
| `maPressure` | `''` | `None` \| `Some`. |
| `maOv` | `''` | Manual grade override: `A+`, `A`, `B+`, `B`, `B−`, `C`. |
| `maOvOpen` | falsy | Override picker expanded. |
| `maSup` | `''` | Support detail screen: `counselor` \| `police` \| `survivor` \| `record`. |
| `maRecordSaved` | falsy | "Just record it" sealed record saved. |
| `maPoliceReq` | falsy | Police report text requested. |
| `maSurvReq` | falsy | Survivor advocate opt-in requested. |

#### Emergency style / drills / training

| Field | Default | Controls |
|---|---|---|
| `es7` | `'silent'` | Emergency style: `silent` \| `coach` \| `both`. |
| `st7` | `'freeze'` | Stress response: `flight` \| `fight` \| `freeze` \| `fawn`. |
| `es3` | falsy | Emergency-style screen open. |
| `es7View` | `'settings'` | `'settings'` \| `'drill'`. |
| `ds7` | `1` | Separation drill step 1–4. |
| `train3` | falsy | Cooling-down training open. |
| `t8` | `'intro'` | Training mode: `intro` \| `walk` \| `drill` \| `done`. |
| `w8` | `1` | Training step 1–4 (Stop/Separate/Settle/Talk). |
| `b8` | `0` | Breath counter in drill step 3 (0–5). |

#### Closeness dial

| Field | Default | Controls |
|---|---|---|
| `dial3` | falsy | Dial screen open. |
| `iwWant` | `''` | `More` \| `Same` \| `Less`. |
| `iwNote` | `''` | Free-text note. |
| `iwTalk` | falsy | "Open to talking" toggle (Less path). |
| `iwCues` | `[]` | Selected cue indices 1–3 (More path). |
| `iwZones` | `[]` | Selected green days (`Mon`…`Sun`). |
| `iwDone` | falsy | Signal sent. |

#### Journal

| Field | Default | Controls |
|---|---|---|
| `jd` | `''` | Open journal entry detail: `''` \| `'clear'` \| `'yellow'`. |
| `jDelPartners` | `[]` | Partner names whose entries were bulk-deleted. |
| `jmOpen` | falsy | Manage-entries screen open. |
| `jmConfirm` | `''` | Partner name pending delete confirmation. |
| `jmAck` | falsy | Delete acknowledgement checkbox. |
| `jmToast` | `''` | Post-delete toast text. |
| `jNotes` | seeded (§4.13) | Private note map keyed by entry kind (`yellow`/`clear`). |
| `jnOn` | falsy | Note editor open. |
| `jnDraft` | `null` | Note editor draft text. |
| `jnRev` | falsy | Revision-history viewer open. |
| `jSync` | falsy | Shared-record reconciliation screen open. |

#### Sealed clip

| Field | Default | Controls |
|---|---|---|
| `clipState` | `'idle'` | `idle` \| `kept` \| `delSent` \| `gone`. |
| `clipDel` | falsy | Delete-request confirmation sheet open. |
| `clipPlays` | `0` | Replay count (each logged + partner notified). |
| `clipCov` | falsy | Access-covenant sheet open. |
| `clipCovAgree` | falsy | Covenant agreement toggle. |
| `clipPlayerOn` | falsy | Player open. |
| `clipPlaying` | falsy | Playing vs paused. |

#### Onboarding / first run

| Field | Default | Controls |
|---|---|---|
| `onboard` | falsy | Onboarding overlay active. |
| `ob` | `'welcome'` | Step: `welcome, account, how, perms, lock, words, voice, pair, trial, done`. |
| `wp` | `0` | Welcome carousel page 0–4 (5 pages). |
| `obAcct` | unset (`'pick'`) | Account sub-step: `pick` \| `email` \| `identity`. |
| `acctName` / `acctEmail` | unset (display fallback name `'Jess Chen'`) | Account identity from sign-in or email form. |
| `tosAgree` | falsy | Terms & Privacy accepted (required to continue). |
| `tosNudge` | falsy | Highlighted nudge after trying to continue without agreeing. |
| `legalDoc` | `''` | Legal viewer: `''` \| `'tos'` \| `'privacy'`. |
| `obNameInput` / `obEmailInput` | `''` | Email sign-up form fields. |
| `recConsent` | falsy | Recording-consent checkbox on the "how" step (required for `perms`). |
| `obPin` | `0` | Onboarding PIN digit count (0–4). |
| `obBio` | falsy | Biometric unlock enabled at onboarding. |
| `obYellow` | `'Yellow'` | Chosen yellow word (`Yellow` \| `Pause` \| `Slow down`). |
| `obRed` | `'Red light'` | Chosen red word (`Red light` \| `Mayday` \| `Stop now`). |
| `obVoice` | `0` | Voice-enrollment recordings captured (0–3). |
| `opq` | unset (`'ask'`) | Pair step sub-state: `ask` \| `has` \| `needs`. |
| `inviteCopied` | falsy | "Copied" toast for invite link. |
| `qrGet` | unset | Data-URL of generated QR (encodes `https://get.safeword.app`). |
| `obResume` | falsy | Pairing was launched from onboarding; resume onboarding after. |
| `signOut` | falsy | Sign-out confirmation open. |

#### Plan / billing / pairing

| Field | Default | Controls |
|---|---|---|
| `plan` | unset (→ scenario default) | `primary` \| `secondary` \| `none` \| `lapsed`. |
| `pl` | `null` (→ scenario default) | Paired with a partner. |
| `trialActive` | falsy | 7-day free trial running. |
| `pv` | `''` | Pairing flow screen: `menu, qr, bump, match, done, confirm, license, licensepick`. |
| `billCycle` | `'annual'` | `annual` \| `monthly`. |
| `bhOpen` | falsy | Billing history open. |
| `pmtOpen` | falsy | Payment method open. |
| `bnOpen` / `bnCode` / `bnTried` | falsy / `''` / falsy | Bundle-code redemption sheet, its input, and "tried" flag (always yields no-match). |

#### Profile & settings

| Field | Default | Controls |
|---|---|---|
| `pf` | `''` | Profile sub-screen: `account, security, privacy, prefs, feedback, about, plan, places`. |
| `pcResearch` | falsy | Research-sharing toggle. |
| `pcCrash` | `null` (treated as **true**) | Crash-report toggle. |
| `fbCat` / `fbText` / `fbSent` | `''` / `''` / falsy | Feedback category (`Bug`/`Idea`/`Other`), text, sent flag. |
| `prLang` | `0` | Index into `['English','Español','Français','Deutsch','日本語']`. |
| `prCoach` | `0` | `['Calm · quiet','Warm · clear','Direct · firm']`. |
| `prMaTime` | `0` | `['10 AM','9 AM','Noon','8 PM','Off']`. |
| `prDrill` | `0` | `['Every 3 months','Monthly','Every 6 months','Off']`. |
| `prNotif` | `0` | `['Discreet — no content on lock screen','Standard — show a neutral title','Silent — no alerts']`. |
| `avIdx` | `0` | Avatar color index into `['#5E7B60','#C79A4B','#7C6BAF','#4C7A93','#B0654E']`. |
| `acctPro` | `'she / her'` | Pronouns. |
| `edField` / `edDraft` | `''` / `null` | Generic field editor (name / pronouns). |
| `delOpen` / `delArmed` / `delDone` | falsy | Delete-account two-step. |
| `cpOpen` / `cpPin` / `cpDone` | falsy / `0` / falsy | Change-PIN sheet (⚠ name collision with consent pulse, see §4.9). |
| `duOpen` / `duStage` / `duPin` / `duSet` | falsy / `0` / `0` / falsy | Duress PIN flow. |
| `pw` | `''` | Practice-safewords flow: `''` \| `red` \| `yellow` \| `done`. |
| `cw` / `cwRed` / `cwYellow` | `''` / `null` (→`'Red light'`) / `null` (→`'Yellow'`) | Change-safewords flow and values. |
| `bb` / `bbOn` / `bbOrdered` | `''` / falsy / falsy | Bystander button (Flic): flow `intro, found, done, order, ordered`; paired; ordered. |
| `vc` / `vcFresh` | `''` / falsy | Voice check flow (`menu, test, result`); freshly verified. |
| `rrOpen` / `rrVoice` | falsy / `0` | Voice re-record sheet; recordings captured 0–3. |

#### Ground rules

| Field | Default | Controls |
|---|---|---|
| `grRules` | `['Condoms, every time','Check in before anything new','“Yellow” means pause, no questions']` | The agreed rules list. |
| `grStamp` | `'May 12'` | Confirmation date stamp. |
| `grOn` | falsy | Ground-rules screen open. |
| `grView` | `'edit'` | `edit` \| `sent` \| `infoChoking` \| `infoAnal`. |
| `grNew` | `''` | New rule input. |
| `grDirty` | falsy | Unsent changes exist. |
| `grAwait` | falsy | Change sent, waiting for Sam. |

#### Trusted contact

| Field | Default | Controls |
|---|---|---|
| `tcOpen` | falsy | Trusted-contact screen. |
| `tcSet` | falsy | Contact linked (Maya Chen, sister, `(•••) •••-4471`). |
| `tcInvited` / `tcResent` | falsy | Invite sent / re-sent. |
| `tcOnAlarm` / `tcOnRed` / `tcOnWake` | `null` (treated **true**) | Per-event alert toggles. |

#### Biometric gate

| Field | Default | Controls |
|---|---|---|
| `bioAct` | `null` | Pending gated action key (see §4.24). |
| `bioPhase` | `'prompt'` | `prompt` \| `scanning` \| `success` \| `pin`. |
| `bioPinN` | `0` | Backup-PIN digits entered (0–4). |

#### Bond severance

| Field | Default | Controls |
|---|---|---|
| `bondSevered` | falsy | Severed banner shown. |
| `bondSeverCause` | unset | `'red'` \| `'revoke'` — picks the severed message. |
| `bondRules` | falsy | Bond rules screen open. |
| `bondConfirmSever` | falsy | Sever confirmation open. |

---

## 2. Lifecycle & Timers

### 2.1 `componentDidMount`

1. `_makeQr(0)` — QR generation (§2.4).
2. Starts `_stTick = setInterval(…, 1000)` — the **safety-timer tick** (1 s):
   - No-op unless `s.session` truthy AND `s.stPhase` set AND phase is not `'safe'`/`'alerted'`.
   - Every tick patches `nowMs = Date.now()`.
   - If `stPhase === 'run'` and `now >= stEndAt`: → `stPhase: 'grace'`, `stGraceAt: now + 120000` (**2-minute grace window**).
   - If `stPhase === 'grace'` and `now >= stGraceAt`: → `stPhase: 'alerted'`.

`componentWillUnmount` clears `_stTick`.

### 2.2 `componentDidUpdate`

- Session just started (`session` false→true) with `stEnabled`: arm the timer —
  `stPhase:'run'`, `stEndAt: now + stDurMin*60000`, `stGraceAt:null`, `nowMs: now`.
- Session just ended (true→false) while `stPhase` set: clear —
  `stPhase:null, stEndAt:null, stGraceAt:null`.

### 2.3 `_armAt(p)` helper

Returns the arming patch used when starting a session from within a `setState` updater:
`{}` if `!p.stEnabled`; otherwise
`{ stPhase:'run', stEndAt: now + (p.stDurMin || 120)*60000, stGraceAt: null, nowMs: now }`.

### 2.4 `_makeQr(tries)`

- No-op if `s.qrGet` already set.
- If `window.qrcode` exists: build QR type 0, error level `'M'`, data
  `'https://get.safeword.app'`, `createDataURL(6, 8)` → `qrGet`.
- On failure/unavailable: retry via `setTimeout(250 ms)` up to **40 tries**.

### 2.5 All timers/timeouts in the class

| Timer | Duration | Purpose |
|---|---|---|
| `_stTick` interval | 1000 ms | Safety-timer countdown & phase transitions (run→grace→alerted). |
| Grace window | 120 000 ms (2 min) | Between timer expiry and alerting the trusted contact. |
| Safety-timer run | `stDurMin` × 60 000 ms (60/120/180 min) | Dead-man run phase. |
| `stExtend` | +30 × 60 000 ms | Extends the run by 30 minutes (§4.22). |
| QR retry | 250 ms × ≤40 | Wait for the qrcode library. |
| `hvChoose` parse | 1600 ms | Fake document parse, then merge panels (§4.6). |
| `qrShare` copied toast | 1800 ms | Resets `inviteCopied` to false. |
| Bio scan | 1000 ms | `scanning` → `success` (if still scanning). |
| Bio success hold | 560 ms | `success` → run the gated action (both scan and PIN paths). |
| Bio PIN 4th digit | 140 ms | Delay before flipping to `success`. |

There is **no** interval for fake transcripts, score simulation, journal auto-relock,
consent-pulse auto-nudging, or prepped-consent countdown — all of those are manual
demo taps in the prototype.

### 2.6 Other helpers

- `_tcFirst()` → `'Maya'` (trusted contact first name).
- `fmtDate(iso)` → `'Ddd, Mon D'` (e.g. `'Sat, Jun 28'`); falls back to the raw string on parse error.
- `fmt(ms)` (safety-timer countdown) — clamps at 0; `h:MM:SS` when hours > 0 else `M:SS` (zero-padded minutes only in the hour form; seconds always padded).
- `fmtTs(ms)` (note timestamps) → `'Mon D, H:MM AM/PM'` (12-hour, hour 0 → 12).

---

## 3. Shared Constants

### 3.1 Palette tokens used in logic

`SP = '#5E7B60'` (primary green), `SPT = '#E7EEE4'` (primary tint),
`SGRAY = '#9BA295'`, `SGO = '#55875D'` (go green), `SDIS = '#C2C8BC'` (disabled).

Generic chip helper `chip2(on)` / `chip(on)` = `{bg: on ? SP : SPT, color: on ? '#fff' : SP}`.
Toggle helper `tg(on)` = `{bg: on ? SP : '#D5D9CF', x: on ? '20px' : '2px'}`.

### 3.2 People

```
PEOPLE = {
  you:     { name: 'Jess', initial: 'J', color: '#5E7B60' },
  partner: { name: paired ? 'Sam' : 'Partner', initial: paired ? 'S' : 'P', color: '#A76B4F' },
}
```

Partner-name helpers when unlinked go generic: `pName` = `'Sam'`/`'your partner'`,
`pNameCap`, `pLabel` (`'Sam'`/`'Partner'`), `pInit` (`'S'`/`'P'`),
`pairHeader` (`'You & Sam'`/`'You'`), `jSyncTitle` (`'In sync with Sam'`/`'Your private records'`).

---

## 4. Behavior by Area — every handler and derived value

### 4.1 Tabs

For each of `home, partner, safety, journal, profile`:
`is<Tab>` (active flag), `c<Tab>G` (icon color: SP active, SGRAY not), `f<Tab>`
(`"'FILL' 1"` active else `"'FILL' 0"`), `tab<Tab>` → `setState({tab: t})`.

### 4.2 Start sheet & session lifecycle

- `openSheet` — if user is a minor (`_myAge < 18`), NOT paired, and `!soloOk`:
  open the solo gate (`{soloGate: true}`) instead. Otherwise `{sheet: true}`.
- `closeSheet` → `{sheet: false}`.
- `startQuick` → `{session:true, sheet:false, sessionKind:'Quick start', ...(_armAt(p))}`.
- **`end3`** (End session — bond counting rule). Base patch:
  `{session:false, ls7:2, ls7Caution:false, ls7Stopped:false, ls7By:null, ls7StopBy:null, ls7Blocked:null, spk:'you', stPhase:null, stEndAt:null, stGraceAt:null}`.
  Then:
  - `redThisSession = !!p.ls7Stopped`; `yellowOpen = !!p.ls7Caution && !p.ls7Stopped`.
  - If `p.practice`: return base only (practice never counts).
  - Else if red: `bondGreens = 0`; and if `p.bondCertified`:
    `bondCertified:false, bondJournaled:false, bondSevered:true, bondSeverCause:'red'`
    (**a red severs a certified bond**).
  - Else if yellow still open: `bondGreens = 0` (streak breaks).
  - Else (clean green end): `bondGreens = min(9, (p.bondGreens||0) + 1)`.
- **`sosFromStop`** — from the red-stop screen straight into SOS:
  same session-reset fields as base plus `sos:1`, `bondGreens:0`, and if
  `p.bondCertified` then `{bondCertified:false, bondSevered:true}` (note: no
  `bondSeverCause` set here, so the generic severed message shows).

### 4.3 Journal lock

`locked = !s.unlocked`; `unlocked = s.unlocked`; `unlockJournal` → `{unlocked:true}`.
No relock handler or timer exists.

Practice card: `togglePractice` flips `practice`;
`pracCardBgG` = SPT when on else `#fff`; `pracBorderG` = SP on else `#E8EBE3`;
`practiceStatus` = `'On'`/`'Off'`.

### 4.4 Birth control — Five Nines

`detailBC` open/close via `openBC`/`closeBC`.

Method table (`id`, group, label, **f** = annual failures per 10,000):

| id | group | label | f |
|---|---|---|---|
| `implant` | hormonal | Implant | 10 |
| `pill` | hormonal | Pill / ring / patch | 700 |
| `iudh` | iud | Hormonal IUD | 20 |
| `iudc` | iud | Copper IUD | 80 |
| `condom` | barrier | Condoms | 1300 |
| `ring` | fam | Smart ring + cycle tracking | 200 |
| `withdrawal` | supp | Withdrawal | 2000 |
| `spermicide` | supp | Spermicide | 2800 |

**Selection rules** (`m<Id>Tap`):
- Tapping a selected method deselects it.
- Group `supp`: up to 2 supplemental methods may coexist; adding a 3rd drops the oldest selected supp.
- Any other group: selecting replaces any other selection in the *same* group.
- Mutual exclusion: selecting `iudh` removes all `hormonal` selections; selecting any `hormonal` removes `iudh`.

Mode chips `prevent|ttc|na` (`mode<K>Tap`); flags `bcPrevent/bcTtc/bcNa`.

**Five Nines math** (exact):
- `selFs = selected methods' f / 10000`.
- `fAnnual = selFs empty ? 0.85 : product(selFs)`.
- `f12 = 1 − (1 − min(fAnnual, 0.9999))^12`.
- `per10k = f12 × 10000` → `bcPer10k` = `'<1'` if < 1 else rounded + locale string.
- `nines = f12 > 0 ? max(0, floor(−log10(f12))) : 7`.
- `bcReliability = (100 − f12×100).toFixed(clamp(nines+1, 2, 5)) + '%'`.
- `bcNinesLabel` = `'Five nines ★'` when `nines >= 5`, else
  `['No nines yet','One nine','Two nines','Three nines','Four nines'][min(nines,4)]`.
- `bcMeterW = min(nines,5)/5 × 100 + '%'`;
  `bcNinesColorG` = `#8FBE97` at 5+ else `#AFC8B2`; `bcMeterColorG` = SGO at 5+ else `#8FBE97`.
- `bcSaveBgG` enabled (SP) when mode ≠ prevent OR ≥1 method selected; else SDIS.
- `bcVerdict`:
  - none selected: `'No layers yet. With no method, typical couples see ~8,500 pregnancies per 10,000 in a year.'`
  - 5+ nines: `'Five nines of care — fewer than 1 surprise per 10,000 couples over 12 years.'`
  - else: `'Layers multiply. Add another independent layer to climb toward five nines.'`

**`saveBC`**:
- ttc → `{detailBC:false, bcDone:true, bcSummary:'Trying to conceive — cycle care instead of prevention'}`
- na → `{detailBC:false, bcDone:true, bcSummary:"Doesn't apply to us"}`
- prevent with selections → `bcSummary = labels.join(' + ') + ' · ' + (nines>=5 ? 'five nines ★' : (100−f12×100).toFixed(2) + '% together')`, `bcDone:true`, close.
- prevent with nothing selected → just `{detailBC:false}` (not done).

**Sex-aware auto mode:** `pregRisk(a,b)` = true iff `(female,male)` or `(male,female)`.
`sx<K>Tap` sets `mySex` and recomputes `bcMode = pregRisk(newMySex, samSex) ? 'prevent' : 'na'`;
`ps<K>Tap` does the same for `samSex`. `bcAuto = !pregRisk(mySex, samSex)`;
`bcAutoRow = bcAuto && !bcDone`; `bcNotDone = !bcDone && !bcAuto`.
Orientation chips (`or<K>Tap`) set `orient` only — identity, no behavior.

### 4.5 Age + jurisdiction legality engine

Illustrative per-state law table `LEGAL` (`aoc` age of consent, `gap` close-in-age years, `floor` minimum):

```
AL 16/2/12  AK 16/3/13  AZ 18/2/15  CA 18/3/14  CO 17/4/15  CT 16/3/13
DC 16/4/13  FL 18/2/16  GA 16/3/14  HI 16/5/14  IL 17/5/13  MA 16/3/13
MI 16/3/13  NV 16/2/14  NJ 16/4/13  NM 17/4/13  NY 17/4/13  NC 16/4/13
OH 16/3/13  OR 18/3/15  PA 16/4/13  TX 17/3/14  VA 18/3/15  WA 16/2/14
```

`DEFAULT_LAW = {aoc:16, gap:4, floor:13}` (used when state unset/unknown).
`STATE_NAMES` maps codes → full names (`DC` → `'Washington, D.C.'`).

- `ageFromDob(iso)` — fractional age relative to fixed "now" **2026-07-03**:
  whole years since birth (birthday-adjusted) + days-since-last-birthday / 365. `null` on bad input.
- `fmtAge(x)` = `x.toFixed(1)`.
- `pairLegal(a,b)`: `null` if either null; `true` if both `>= aoc`;
  else `min(a,b) >= floor && |a−b| <= gap`.
- `legalRange(a)`: scans integer partner ages 12..99, returns `{min,max}` of legal ones.

Derived: `myAge`, `myAgeText`, `myAgeKnown`,
`myTooYoung` (**hard minimum: age < 14 cannot use Safer Yes**),
`myIsMinor` (14 ≤ age < 18), `myStateCode/Name/Set`, `acctLegalShown` (age & state known),
`legalRangeText` (`'X–Y'` or `'X and older'` when max ≥ 99),
`legalRangeYou` — copy explaining under/over aoc with the computed range.
Helpers stashed for reuse: `_pairLegal, _ageFromDob, _myAge, _law, _stateName`.

**Solo gate (unlinked minors):**
- `soloGateOn`, `soloGateClose`, `soloDobVal`, `soloDobChange`.
- `soloAge = ageFromDob(soloDob)`; `soloLegal = pairLegal(myAge, soloAge)` (null if either unknown).
- `soloVerdict`: legal → `'Attested age {age} — within your legal peer range for {state}.'`;
  illegal → `'Attested age {age} is outside your legal peer range ({range}). Safer Yes won’t start a solo session with them.'`.
- `soloAttToggle` flips `soloAtt`; `soloProceedBg` = SP only when `soloLegal === true && soloAtt`.
- `soloProceed` — guard `(soloLegal === true && soloAtt)` then
  `{soloGate:false, soloOk:true, sheet:true}` (gate never re-shows this run).

### 4.6 STI conversation flow

Screens: `stiOpen` → intro; `stiClose` → `''`; `stiToMine/Share/Talk/Satisfy/Finish` set the
corresponding `sti` value. `sti<Cap>` flags per screen. `stiOpen2 = !!sti`.

**Mine screen:** last-tested chips `lt<K>Tap` (Recent/Year/Longer/Never); celibacy chips
`celYesTap`/`celNoTap`. `stiMineBg` = SP when both `lt` and `cel` set; `stiMineNext` — guarded
`(lt && cel)` → `{sti:'share'}`.

**Share screen:** `sh<K>Tap` (Full/Date/Verbal); `stiShareBg` = SP when `sh` set;
`stiShareNext` — guarded → `{sti:'talk'}`.

**Mutual-satisfaction gate** (`sti === 'satisfy'`):
- `satYouYesTap/satYouMoreTap/satSamYesTap/satSamMoreTap` set `satYou`/`satSam` to `'yes'`/`'more'`.
- Chip colors: yes-active `{bg:#E7EEE4, color:#3E6B45, bd:#B9CDB6}`; more-active
  `{bg:#FBF3E2, color:#B07D1E, bd:#E6CE97}`; inactive `{bg:#fff, color:#7A8175, bd:#E4E8DE}`.
- `satBothAnswered = !!satYou && !!satSam`.
- `satBothYes = satYou==='yes' && satSam==='yes'` — only then is the seal button surfaced.
- `satNeedsMore = satYou==='more' || satSam==='more'` — holds the topic open.
- `satWaiting = !satBothYes && !satNeedsMore`.
- `satMoreWho` = `'You both'` / `'You'` / `'Sam'`; `satMoreVerb` = `'want'` (both or you) / `'wants'` (Sam).
- `satSealTap` → `{sti:'finish'}`; `stiComplete` → `{sti:'', stiDone:true}`.
- `stiHomePrompt = paired && !stiDone`.

**Verified results (per-panel model).** 8 panels:
`hiv HIV, ct Chlamydia, gc Gonorrhea, syph Syphilis, hepb Hepatitis B, hepc Hepatitis C, hsv Herpes (HSV), trich Trichomoniasis`.
Each `panels[key]` entry = `{src, date, kind:'records'|'document'}`.

Per-row derived: `ok`, `statusShort` (`'Negative'`/`'Not on file'`),
`status` (`'Negative · {date}'`), `sourceLabel` (`'From uploaded report'` for documents /
`'From records · {src}'` / `'No result on file'`), `sourceIcon`
(`description`/`verified_user`/`help_outline`), `sourceColor` (`#9A7B3C` doc / `#55875D` records / `#AEB5A8` none),
`icon` (`check_circle`/`error_outline`), `color` (`#55875D`/`#C1902F`).

Provenance: `prov` = `none` (0 verified) / `records` (no docs) / `document` (no records) / `mixed`.
Badges: label `'Verified from records'` / `'From a document you uploaded'` / `'Records + uploaded report'`;
icon `verified_user` except `description` for document; colors `#55875D` vs `#9A7B3C` (bg `#E4EEE3` vs `#F6EFDF`).
`provNote`: records → `'Pulled directly from your health records — signed by the lab, not typed in.'`;
document → `'Read from a report you uploaded. Sam sees it came from a document, not a verified feed.'`;
mixed → `'{nRecords} from records, {nDocs} from an uploaded report.'`

Counters: `panelVerifiedN`, `panelTotalN` (8), `panelAllDone`, `panelHasMissing`
(some but not all), `panelMissingText` (labels joined `', '`), `panelMissingAre`
(`"isn't"` if exactly 1 missing else `"aren't"`).
Verify card: `stiVer = vcount > 0`; title `'Verified — with gaps'` vs `'Verified status'`;
summary `'All 8 panels verified · Apr 18'` vs `'{n} of 8 verified · {missing} not on file'`;
card bg/border/icon amber when gappy (`#FBF3E2`/`#E6C983`/`gpp_maybe`/`#C1902F`) else green
(`#E9F1E9`/`#55875D`/`verified`/`#55875D`).

- `stiVerify` → `{sti:'verify', hv: panels non-empty ? 'panel' : ''}` (jump straight to summary if anything imported).
- `hvSearch` → `hvHealthImport()`: sets `panels[hiv, ct, gc, syph] = {src: platformHealthApp, date:'Apr 18', kind:'records'}` (merged over existing) and `hv:'panel'`. Source = `'CommonHealth'` (android) / `'Apple Health'` (ios).
- `hvUpload` → `{hv:'upload'}`; pickers `hvPickFiles/Photos/Portal` → `hvChoose(kind)`:
  file names `files:'LabCorp_STI_Panel_Apr18.pdf'`, `photos:'IMG_4821_lab.jpg'`,
  `portal:'MyChart_Results_Apr18.pdf'` (fallback `'lab_report.pdf'`). Sets `{hv:'parsing', hvFile}`,
  then after **1600 ms** (only if still `parsing`) merges `{src: hvFile, date:'Apr 18', kind:'document'}`
  into every EMPTY slot of `hiv, ct, gc, syph, hepb, hepc, trich` (**never `hsv`** — a standard
  panel doesn't cover herpes) and sets `hv:'panel'`.
- `hvSelfReport` → `{sti:'mine'}`; `hvUsePanel` → `{sti:'mine'}`; `hvConnect` → `{hv:'connect'}`.
- `connectProviderText`: android → `'CommonHealth connects to thousands of US clinics, labs, and health systems.'`; ios → `'Health Records works with most US hospitals, labs, and patient portals.'`

**Testing appointment:** `apptStartEdit`/`apptCancelEdit` toggle `apptEdit`. `apptSave` reads the
two input refs (`placeRef`/`dateRef`); requires both non-empty; sets
`{apptEdit:false, appt:{booked:true, place, date: fmtDate(raw), told:false}}`.
`apptTellPartner` sets `appt.told = true`. `apptClearBook` → `{appt:null, apptEdit:false}`.
`apptStatusLine` = `'Sam has been notified'` when told else `'Tap to let Sam know'`.
`apptEditing = apptEdit && !booked`; `apptNotBooked = !booked && !editing`; `apptNotTold = booked && !told`.

**Partner-facing disclosure** (`hsOpen`): Sam's level is hard-coded `'Full'` in the demo.
Your level `shYou = s.sh || 'Verbal'`; `hsYouLevel` = `'Full results'`/`'Tested-date only'`/`'Conversation only'`.
`hsYouCelWarn = cel === 'no'`; icon `error`/`check_circle`; color `#C1902F`/`#55875D`;
line: no → `'You reported partners since your last test — retest pending'`,
else `'No new partners reported since your last test'`.

### 4.7 Setup progress (Partner tab)

`doneCount = 4 + ((bcAuto || bcDone) ? 1 : 0) + (stiDone ? 1 : 0)` — 4 topics are pre-done in
the demo; BC counts when done OR auto-N/A. `pgText = '{n} of 6 done'`; `pgFrac = '{n}/6'`;
`pgPct = round(n/6×100) + '%'`. `pgSub`:
- 6 → `'All six done — you’re fully set up'`
- BC done/auto only → `'One conversation left — the STI talk'`
- STI done only → `'One topic left — birth control'`
- neither → `'Two left — birth control and the STI talk'`

### 4.8 Check-in flows

**Standard (4 steps):** `stdIs1..4`; `stdLabel = 'Step {min(step,4)} of 4'`;
`stdProg = min(step,4)/4×100 + '%'`. Sobriety cards `sobYouTap`/`sobSamTap` toggle;
on-style `{border:#55875D, bg:#E9F1E9, icon:check_circle, color:#55875D}` /
off `{#E8EBE3, #fff, radio_button_unchecked, SDIS}`.
`std1Continue` — guarded both true → step 2. `stdNext2` → 3; `stdNext3` → 4;
`stdBack` → `max(1, step−1)`.
`startStandard3` → `{sheet:false, std3:true, stdStep:1, sobYou:false, sobSam:false}`.
`stdClose3` resets same fields with `std3:false`.
`stdBegin3` → `{std3:false, stdStep:1, sobYou:false, sobSam:false, session:true, sessionKind:'Standard · check-in done in 1m 40s', ...(_armAt)}`.

**Full (6 steps):** `fulIs1..6`; label `'Step {min(step,6)} of 6'`; progress `/6`.
`fsobYouTap`/`fsobSamTap`; `ful1Continue` guarded → step 2.
Feelings `Excited/Comfortable/Nervous/Unsure` — `feel<F>Tap` sets `feel`;
`ful2Continue` guarded `feel` → step 3. `ful3Next`→4, `ful4Next`→5, `ful5Next`→6; `fulBack` → `max(1, −1)`.
`startFull3` → `{sheet:false, ful3:true, fulStep:1, fsobYou:false, fsobSam:false, feel:''}`;
`fulClose3` resets; `fulBegin3` → `{…reset, session:true, sessionKind:'Full check-in · everything green', ...(_armAt)}`.

**Prepped consent:** `prep3Save` (from either check-in flow) →
`{std3:false, ful3:false, stdStep:1, fulStep:1, prep3:true, sobYou:false, sobSam:false, fsobYou:false, fsobSam:false, feel:'', tab:'home'}`.
`prep3Begin` → `{fresh3:true}` (fresh re-sign confirmation).
`prep3FreshSign` → `{fresh3:false, prep3:false, session:true, sessionKind:'Prepped earlier · re-signed just now', ...(_armAt)}`.
`prep3NotTonight` → `{fresh3:false, prep3:false}` (prep is discarded). No countdown timer;
re-signing is an explicit tap.

### 4.9 Live session — grade, safewords, speaker rules

**Grade:** `grades = ['B','A−','A','A+','A++']`; `gi = ls7 ?? 2`; `ls7Grade = grades[gi]`.
`ls7Color`: `gi>=3` → `#8FBE97`; `gi===2` → `#CBD4C9`; else `#D9A648`.
`ls7BarW = (gi+1)/5×100 + '%'`.
`ls7Note`: caution → `'Yellow heard — slowing down, checking in'`;
`gi>=4` → `'Ovation — both phones heard a clear yes'`;
`gi===3` → `'Enthusiasm heard — score rising'`;
`gi===2` → `'All green · steady'`; else `'Recovering — keep talking to each other'`.
`ls7Live = !ls7Stopped`; `ls7Stopped`; `ls7CautionOn`.

**Demo speaker (spk):** `setSpkYou`/`setSpkPartner`; `spkName = PEOPLE[spk].name`;
chip styles: you-active bg `rgba(143,190,151,.28)` color `#DCECDD`; partner-active bg
`rgba(167,107,79,.32)` color `#F0D9CD`; inactive bg `rgba(255,255,255,.06)` color `#8B948A`.

**Safeword events (spoken, attributed to `spk`):**
- `ev7Go` ("Yes, yes"): if a yellow is active and its owner (`ls7By`) is someone else —
  **blocked**: `{flash:'green', flashN+1, ls7Blocked: by, ls7BlockedN+1}` (only the person who
  called the yellow can lift it). Otherwise:
  `{ls7: min(4, gi+1), ls7Caution:false, ls7By:null, ls7Blocked:null, cpStage:0, flash:'green', flashN+1}`.
- `ev7Yellow`: `{ls7: max(0, gi−2), ls7Caution:true, ls7By: spk, ls7Blocked:null, flash:'yellow', flashN+1}` (**yellow costs 2 grade steps**).
- `ev7Red`: `{ls7Stopped:true, ls7StopBy: spk, flash:'red', flashN+1}`.

**Silent (tap) steering** — same rules with actor fixed to `'you'`:
- `silToggle` flips `silent`; sub copy on: `'On — steer by tapping, mic not required'`,
  off: `"Deaf, hard-of-hearing, or can't speak safely? Tap instead."`
- `silYes`: if active yellow owned by not-you → `{ls7Blocked:'you', flash:'green', flashN+1}`;
  else same as `ev7Go` success branch.
- `silYellow`: like `ev7Yellow` with `ls7By:'you'`. `silRed`: like `ev7Red` with `ls7StopBy:'you'`.

**Brake / blocked / stop attribution:** when caution, `brakeName/Initial/AvBg` come from
`PEOPLE[ls7By || 'you']`. `ls7BlockedOn = !!ls7Blocked`; `blockedName = PEOPLE[ls7Blocked]`,
`ownerName = PEOPLE[ls7By || 'you']`. Red: `stopBy = ls7StopBy || 'partner'` →
`stopByName/Initial/Bg`.

**Ambient glow:** color `green #9CF0A8` (4 s breathing period) or `yellow #FFCB4F` (2.6 s);
none when stopped. **Flash overlay:** `{green:'#4FA564', yellow:'#E0A93A', red:'#CE4634'}`,
1.5 s `swFlashPulse`, keyed by `flashN`.

**Consent pulse in-session:** `cpCardOn = cpOn && session && !ls7Stopped`.
`cpNudge` → `{cpStage:1}` (simulated nudge); a green (`ev7Go`/`silYes` success) resets `cpStage:0`.
Nudged card: bg `rgba(224,193,120,.14)`, title `'A gentle nudge'`, sub
`'One soft buzz on your phone. Say “Yes, yes” if you’re into it — nothing happens if you don’t.'`;
calm: title `'Consent pulse · on'`, sub `'A soft nudge every {int} min. Say “Yes, yes” anytime to lift the score.'`
Settings screen: `cpOpen` → `{cpScreen:true}`; `cpToggle` flips (`cpOn === false ? true : false`);
`cpCycleInt` cycles `[3,5,10]`; row sub on: `'On · gentle “Yes, yes” nudge every {int} min'`,
off: `'Off · optional enthusiasm nudge'`; toggle sub on: `'On — a soft nudge every {int} min'`,
off: `'Off — turn on when you both want it'`.

> ⚠ **Prototype name collision:** later in the file, Change PIN assigns `vals.cpOn = !!s.cpOpen`
> and `vals.cpClose = set({cpOpen:false, cpPin:0, cpDone:false})`, overwriting the consent-pulse
> `cpClose` (`{cpScreen:false}`). The consent-pulse screen relies on `cpClose` too, so in the
> prototype closing consent-pulse actually clears Change-PIN state. In Flutter keep these as
> separate, unambiguous events (`consentPulseClosed` vs `changePinClosed`).

### 4.10 Connectivity & battery resilience (demo)

`conn = connState || 'ok'`; `batt = battState || 'ok'`;
`battPct = critical→6, low→14, ok→82`.
`connChipDot`: ok `#7FB388`, recon `#D9A648`, offline `#BE5747`.
`connChipText`: unpaired → `'Detecting on this phone'`; ok → `"Sam's phone · in sync"`;
recon → `"Reconnecting to Sam's phone…"`; offline → `"Sam's phone offline · you're still covered"`.
`battIcon`: `battery_alert` / `battery_2_bar` / `battery_full`; colors `#E89A8B`/`#F0DDB0`/`#AEB5A8`.

Resilience banner shows when `conn !== 'ok' || batt !== 'ok'`.
**Priority: critical battery > offline link > low battery > reconnecting.** Exact copy:
- critical: title `'Battery critical · {pct}%'`; body (paired)
  `"Safer Yes keeps listening in the background, but if your phone dies it can't call for help. Plug in now, or tell Sam so a phone stays awake."`
  (unpaired: `"…Plug in now to stay covered."`); icon `battery_alert`; red tones
  (bg `rgba(190,87,71,.16)`, border `rgba(190,87,71,.4)`).
- offline: title `'Link to {partner phone} lost'`; body
  `"You're still protected — your phone detects safewords on its own and can reach Neighbor 911 without a connection. Your lights just won't mirror on {partner phone} until it's back."`; icon `wifi_off`; amber tones (`rgba(217,166,72,.14)` / `.42`).
- low: title `'Battery low · {pct}%'`; body `"Listening continues. Plug in when you can so you stay covered for the whole session."`; icon `battery_2_bar`; amber tones.
- recon: title `'Reconnecting…'`; body `"The link to {partner phone} dropped for a moment. Your phone never stopped listening — reconnecting now to re-sync your lights."`; icon `sync`; amber.

Demo cyclers: `connCycle` ok→recon→offline→ok; `battCycle` ok→low→critical→ok.

### 4.11 Bedroom Bond

Verification list (5 items, icon/title/sub):
1. `record_voice_over` — 'You learned the words' — 'Your safewords are set — one word, and everything stops.'
2. `pause_circle` — 'You honored a pause' — 'A “yellow” landed and you slowed down instead of pushing through.'
3. `restart_alt` — 'You came back on your terms' — 'The person who called it brought the night back with a clear green.'
4. `shield` — 'You rehearsed the exit' — 'Run the Stop · Separate · Settle drill together, all the way through.'
5. `spa` — 'You found your rhythm' — 'A full green night, hands-free — no fumbling for the phone.'

**Requirements:**
1. `topicsMet = (bcAuto || bcDone) && stiDone` (`reqTopicsCount = '{doneCount} of 6'`).
2. `greensMet = bondGreens >= 5` (`reqGreensCount = '{min(greens,5)} of 5'`; 5 dot indicators
   `on: i <= greens`, on-color `#55875D`, off `#DDE1D6`).
3. Verifications `V = [true, true, true, !!bondDrill, bondGreens >= 1]` — items 1–3 pre-done in
   demo; item 4 = drill; item 5 = at least one green. `verifsMet = all(V)`;
   `reqVerifsCount = '{count(V)} of 5'`.

**`allMet = topicsMet && greensMet && verifsMet`** (`bondAllMet`).
`bondGroupsCount = '{groupsMet} of 3 met'` where groupsMet counts the three requirement groups.

Derived flags: `bondReady = paired && !bondCertified && allMet`;
`bondLocked = paired && !bondCertified && !allMet`; `bondShowPartnerCard = paired`;
`bondNames` = `'Jess & Sam'` / `'Jess'`; `bondDate = 'July 2, 2026'` (static);
`bondArcTitle` = allMet ? `'What you’ve built together'` : `'Building your bond'`;
`bondArcSub` = allMet ?
`'Five green nights, every topic covered, every step verified. The two of you are fluent in this now.'`
: `'A trusted bond is earned, not switched on. Here’s what’s left before you can certify it together.'`
`bondSeveredMsg`: cause `'red'` →
`'Your bond is set aside. There’s nothing to prove right now — take care of yourself and each other first.'`;
otherwise `'Your bond was severed. When you’re both ready, you can earn it again from scratch.'`

Handlers:
- `openBond` → `{bondOpen:true, bondSevered:false}` (opening clears the severed banner);
  `closeBond`; `openBondRules`/`closeBondRules` (`bondRules`).
- `certifyBond` — guarded `allMet` → `{bondCertified:true, bondOpen:false, bondCert:true, bondSevered:false}`.
- `viewCert` → `{bondCert:true, bondOpen:false}`; `closeCert`.
- `saveBondJournal` → `{bondJournaled:true}`;
  `bondJournalCard = paired && bondCertified && bondJournaled && !bondSevered`;
  `viewCertFromJournal` → `{bondCert:true, tab:'partner', bondOpen:false}`.
- Severance: `askSever` → `{bondConfirmSever:true}`; `cancelSever`;
  `severBond` → `{bondCertified:false, bondJournaled:false, bondGreens:0, bondDrill:false, bondCert:false, bondConfirmSever:false, bondSevered:true, bondSeverCause:'revoke'}` —
  **revocation resets the streak AND the drill; re-earning starts from scratch.**
- Also severed by: red-ended session (§4.2 `end3`), `sosFromStop`, and unlinking (§4.20 `pvUnlink`).

### 4.12 Morning-after feedback

Rating chips `maR{Wonderful|Good|NotRight}Tap`; pressure chips `maP{None|Some}Tap`.
`ma3Open` → `{ma3:true, ma7:'form'}`;
`ma3Done` → `{ma3:false, ma7:'form', maRate:'', maPressure:'', maOv:'', maOvOpen:false}`.
`ma7SubmitBg` enabled when both answered.
**`ma7Submit`** — guarded; routes `ma7 = maPressure === 'Some' ? 'support' : 'done'`.

**Grade:** `gradeMap = {Wonderful:'A+', Good:'A', NotRight:'B−'}`;
`ma7Grade = maOv || gradeMap[maRate] || 'A'`.
`ma7GradeColor`: `'A+'` → `#55875D`; starts with `'A'` → SP; else `#C1902F`.
`ma7DoneTitle`: NotRight → `'Logged — thanks for being honest'` else `'Logged — all clear'`.
`ma7DoneSub`:
- NotRight → `'“Not right” caps last night at B− before session cues — yellows or a red pull it lower. Honest scores keep the whole system honest.'`
- Good → `"A solid A. Last night's score blends your check-in, the session cues, and both morning answers."`
- else → `"Last night's score blends your check-in, the session itself, and both morning answers. It's in your journal now."`

Override picker: `ma7OvToggle` flips `maOvOpen`; options `{OvAp:'A+', OvA:'A', OvBp:'B+', OvB:'B', OvBm:'B−', OvC:'C'}`
via `ma<K>Tap` → `{maOv: value}`; `ma7OvLogged = !!maOv`.

**Support detail screens** (`maSup`): `maSupGo{Counselor|Police|Survivor|Record}` set the screen;
`maSupBack` → `''`. `maRecordSave` → `{maRecordSaved:true, maSup:''}`;
record card: saved → icon color `#55875D`, glyph `check_circle`, title `'Recorded and sealed'`,
sub `'Kept in your record · Jun 22 · yours to use later'`; unsaved → `#848A7E`, `history_edu`,
`'Just record it for now'`, `'Sealed, timestamped, yours to use later — or never'`.
`maSupGoPoliceText` → `{maPoliceReq:true}`; `maSupGoSurvivorOptIn` → `{maSurvReq:true}`.

### 4.13 Journal

**Entry detail:** `jdOpenClear` → `{jd:'clear'}`; `jdOpenYellow` → `{jd:'yellow'}`; `jdClose` → `{jd:''}`.

**Entries model (static, 5 entries):**

| id | partner | month | date | kind | dots | status |
|---|---|---|---|---|---|---|
| j1 | Sam | June 2026 | Sat, Jun 28 | Standard | G G G | All clear · nothing recorded |
| j2 | Sam | June 2026 | Sun, Jun 22 | Practice | G Y G | One yellow · 30-sec clip saved, deletes Jul 22 |
| j3 | Alex | January 2026 | Sat, Jan 18 | Standard | G G G | All clear · nothing recorded |
| j4 | Alex | December 2025 | Fri, Dec 20 | Standard | G G G | All clear · nothing recorded |
| j5 | Alex | December 2025 | Sun, Dec 7 | Practice | G Y G | One yellow · clip already expired |

(Standard kindColor `#5E7B60` bg `#E7EEE4`; Practice `#C1902F` bg `#F3EAD3`; dot colors
`#55875D` green / `#C1902F` yellow.) Entries whose partner is in `jDelPartners` are hidden.
Groups are built by month preserving order; each entry gets `open: set({jd: entry.jd})` and
`title = '{date} · with {partner}'`.

**Score trend (with Sam):** empty if Sam deleted; else fixed series
`Apr 12 B 80 · Apr 27 B+ 84 · May 10 A- 90 · May 24 A 93 · Jun 8 A 93 · Jun 22 A- 90 · Jun 28 A+ 97`.
Chart geometry: x from 8 to 292, y from 74 (bottom) to 10 (top), value range 75–100;
points rounded to 1 decimal. `trendHas = length >= 2`; `trendLast` = last grade;
direction icon `trending_up/down/flat` (color `#55875D` / `#BE5747` / `#848A7E`);
`trendSummary = '{n} sessions · trending up from {first}'` / `'down from {first}'` / `'steady around {last}'`.

**Manage entries / partner-scoped delete:**
`jmOpen` → `{jmOpen:true, jmToast:'', jmConfirm:'', jmAck:false}`; `jmClose` resets those.
Partner rows (unique partner names not yet deleted): current = `'Sam'`
(tag `CURRENT`, avatar `#5E7B60`, deletable false, sub `'{n} entries · linked now'`);
others tag `PAST` (`#8A6A2C` on `#F3EAD3`), sub `'… · no longer linked'`, `del` → `{jmConfirm:name, jmAck:false}`.
`jmAckToggle` flips ack; confirm button bg `#BE5747` when acked else `#E2C9C3`;
label `'Delete {n} entries'`. **`jmDoDelete`** — guarded `jmAck` →
`{jDelPartners: […prev, jmConfirm], jmConfirm:'', jmAck:false, jmToast:'Deleted all entries with {name}.'}`.
(This is one of the biometric-gated actions — see §4.24.)

**Private notes (per entry, never shared, tamper-evident revisions).**
Seed: `noteSeed.yellow` = current text
`'Talked it all the way through the next morning. Sam heard me, owned it, and we agreed on a signal for next time. I feel respected — and safer with them, not less.'`
created `2026-06-22T23:41`, updated `2026-06-24T08:06`, with 2 revisions
(`2026-06-22T23:41` "Still shaken…", `2026-06-23T09:15` "Talked a little…").

- `jdNoteMeta = 'Written {fmtTs(createdAt)}'` + (` · last edited {fmtTs(updatedAt)}` if different).
- `jdNoteRevLabel`: with text → `'Version history · {n} earlier version(s)'`;
  deleted → `'A deleted note’s {n} earlier version(s) is/are still sealed here'`.
- `jdNoteRowLabel`: `'Edit your private note'` / `'Add a private note — only you ever see it'`.
- `jnOpen` → `{jnOn:true, jnDraft: current text or ''}`; `jnClose` → `{jnOn:false, jnDraft:null}`;
  `jnChange` updates draft; save button enabled when trimmed draft non-empty.
- **`jnSave`** (guarded non-empty trim): no previous note →
  `{text, createdAt:now, updatedAt:now, revisions:[]}`. Text changed → push previous text (if any)
  onto revisions as `{text: prev.text, at: prev.updatedAt || prev.createdAt}`, set new text,
  keep createdAt, `updatedAt:now`. Unchanged → keep as-is. Then close editor.
- **`jnDelete`**: keeps the record — pushes current text to revisions, sets
  `{text:'', createdAt: kept, updatedAt:now, revisions, deleted:true}`. Revisions survive until the
  whole entry is deleted.
- Revision viewer (`jnRevOpen`/`jnRevClose`): first item is Current (tag bg `#E7EEE4` fg `#3E7A46`)
  or Deleted (tag bg `#F2E1DD` fg `#BE5747`, text
  `'You deleted this note on {ts}. Its earlier versions stay sealed with the entry.'`),
  then revisions newest-first tagged `Earlier` (bg `#EDEFE8` fg `#848A7E`).

**Shared-record reconciliation:** `jdShared = (jd is yellow|clear) && Sam not deleted`;
`jSyncOpen/Close`; `jSyncChipShown = Sam not deleted`.

### 4.14 Sealed clip

State machine `clipState`: `idle → kept` (`clipKeep`, unilateral) and
`idle/kept → delSent` (`clipDelStart` opens confirm → `clipDelSend` → `{clipDel:false, clipState:'delSent'}`)
→ `gone` (`clipSamConfirm` — partner confirms on their phone → `{clipState:'gone', clipDel:false}`).
`clipDelCancel` → `{clipDel:false}`.
`clipStatusLine`: kept → `'Kept — no auto-delete. Either of you can still remove it.'`;
delSent → `'Delete requested — waiting for Sam to confirm on their phone'`;
gone → `'Deleted on both phones · nothing remains'`;
idle → `'Sealed & encrypted · auto-deletes Jul 22'`.

**Replay covenant:** `clipReplayable = clipState !== 'gone'`.
`clipPlayLine`: 0 plays → `'For your eyes — or a trusted professional’s'`;
else `'Opened {n}× · Sam notified each time'`.
`clipPlayOpen` → `{clipCov:true, clipCovAgree:false}`; `clipCovToggle` flips agreement;
play button bg `#8A6A2C` when agreed else `#D9CDB0`.
**`clipPlayStart`** — guarded `clipCovAgree` →
`{clipCov:false, clipPlayerOn:true, clipPlaying:true, clipPlays:+1}` (every open is counted/logged).
Player: `clipPlayToggle` flips playing; `clipPlayDone` → `{clipPlayerOn:false, clipPlaying:false}`;
glyph `pause`/`play_arrow`; `clipElapsed` = `'0:11'` playing / `'0:00'` paused;
`clipLoggedLine = 'Opened {n}× · logged Jul 3 · Sam has been notified.'`
Waveform: 42 bars, height `8 + round(|sin(i×1.7 + 0.6)| × 46)` px, animated when playing.

### 4.15 Emergency style, separation drill, cooling-down training

**Style chooser:** `es{Silent|Coach|Both}Tap` set `es7`; stress-response chips
`st7{Flight|Fight|Freeze|Fawn}Tap` set `st7` (lowercase).
`es3Open` → `{es3:true, es7View:'settings', ds7:1}`; `es3Close` mirrors.
`es7Drill` → `{es7View:'drill', ds7:1}`; `es7Back` → settings.
Drill steps `ds7` 1–4; `ds7Next` → `min(4, +1)`; dots 1–3 lit gold `#E8CE9A` when reached;
`ds7NotDone = ds7 < 4`.

**Cooling-down training (Stop · Separate · Settle · Talk):**
`train3Open` → `{train3:true, t8:'intro', w8:1, b8:0}`; `train3Close` mirrors.
`t8Start` → `{t8:'walk', w8:1, b8:0}`. Step titles `['Stop','Separate','Settle','Talk']`;
`w8StepLabel = 'Step {w8} of 4'`; mode label `'Drill — do it for real'` / `'Watch how it works'`.

Walk texts (steps 1–4):
1. `'“Yellow heard. Everything pauses. Hands to yourselves — nobody moves for three seconds.”'`
2. `'“Step back — just a few paces, enough to breathe your own air. Get dressed. No arguing on the way.”'`
3. `'“Sit down where you are — cross-legged works. Slow breaths. Let the heat drain away; the next talk needs cool heads, not hot ones.”'`
4. `'“When you’re both breathing slow, talk — one voice at a time, no touching yet. Take all the time you need.”'`

Drill texts:
1. `'Freeze where you are. Count three seconds out loud, together.'`
2. `'Actually move — a few paces back, close enough to stay kind, far enough to think. Get dressed.'`
3. `'Sit — cross-legged or however’s comfortable. Tap the button on each slow breath. Five, together.'`
4. `'Talk in turns: one sentence each about how you’re feeling. Then decide together what’s next.'`

Figure animation: figures at left `132px`/`178px` on step 1 else `96px`/`214px`;
seated (step ≥ 3) body 36×26 px with `swBreathe 4s` else 18×54 px static.
**Breath gate:** `w8Breath = drill && step 3`; `b8Tap` → `min(5, +1)`;
label `'Five slow breaths — done'` at 5 else `'Breath {n} of 5'`.
`w8Ready = !(drill && step 3 && b8 < 5)` — button dimmed until 5 breaths.
Button labels: walk → `'Next'` (steps 1–3) / `'Now drill it — for real'` (step 4);
drill → `'Done — next'` / `'We talked — drill complete'`.
**`w8Next`:** blocked in drill step 3 with < 5 breaths; step < 4 → step+1;
end of walk → `{t8:'drill', w8:1, b8:0}`;
end of drill → **`{t8:'done', bondDrill:true}`** (this is how bond verification #4 completes).

### 4.16 Closeness dial

Want chips `iwW{More|Same|Less}Tap`; next button enabled when `iwWant` set.
`iwNoteChange`; `iwTalkTap` toggles; cue toggles `iwC1..3Tap` (multi-select array);
day chips `iwD{Mon..Sun}Tap` (multi-select `iwZones`).
`dial3Open`/`dial3Close`; **`dial3Send`** — guarded `iwWant` → `{dial3:false, iwDone:true}`.
Card title when done: More → `'Signal sent — more closeness'`; Less → `'Signal sent — less for now'`;
Same → `'Signal sent — happily in sync'`; else `'How close, lately?'`.
Card sub when done: More → `'{n} cue(s) shared'` (or `'No cues yet'`) + `' · green: {day list}'` if
zones chosen; Less → `iwTalk ? 'Sam knows — and that you’re open to talking' : 'Sam simply knows — no reasons needed'`;
Same → `'Sam knows you’re content as-is'`.
Not done: `'Tell Sam you’d welcome more — or need less — without making it a whole conversation'`.

### 4.17 Onboarding

`OB_STEPS = ['welcome','account','how','perms','lock','words','voice','pair','trial','done']`.
`obStart` → `{onboard:true, ob:'welcome', wp:0}`; `obFinish` → `{onboard:false, ob:'welcome'}`.
Progress bars span steps account…trial: lit `#5E7B60` when current index ≥ that step's index;
`obShowProg` for indices 1–8.

**Welcome carousel:** 5 pages (`WP_TOTAL = 5`). `wpBack` → `max(0, −1)` (hidden on page 0);
`wpNext` → next page, or on last page → `{ob:'account'}`; `wpSkip` → account;
button label `'Get started'` on last page else `'Next'`; dot widths 22px current / 7px, colors `#5E7B60`/`#CBD2C4`.

**Account step:** sub-states pick/email/identity.
- Provider sign-in (`obAcctApple` → name `'Jess Chen'` email `'jess@icloud.com'`;
  `obAcctGoogle` → `'jess@gmail.com'`): **requires `tosAgree`** — otherwise sets `{tosNudge:true}`
  and stops. On success → `{acctName, acctEmail, obAcct:'identity'}`.
- `tosToggle` flips agree and clears nudge; nudged unchecked box turns
  bg `#FBEDE9` border `#E9C4BB`, check color `#BE5747`.
- Legal viewer: `legalOpenTos`/`legalOpenPrivacy` (+ `…Stop` variants calling
  `stopPropagation`) set `legalDoc`; `legalClose`; title `'Privacy Policy'` / `'Terms of Service'`.
- Email path: `obAcctEmailOpen` (same ToS guard) → `{obAcct:'email'}`; `obAcctEmailBack` → pick.
  Ready when trimmed name length > 1 AND email matches `/.+@.+\..+/`.
  `obAcctEmailDone` (guarded) → `{acctName, acctEmail, obAcct:'identity'}`.
- Identity sub-step: `obDobChange` → `dob`; `obStateChange` → `myState`; state options from
  `STATE_NAMES`; sex/orientation reuse `sx*/ps*/or*` handlers.
  `idReady = dob parses && myState && mySex && !(myAge < 14)`.
  `obIdContinue` (guarded) → `{ob:'how'}`. Button label `'Too young for Safer Yes'` when
  `myTooYoung` else `'Continue'`.
  Minor notes (14–17): `obIdMinorNote = 'You’re under 18. Safer Yes will keep you protected but limit linking to a legal peer range for {state} — {range}.'`;
  `obIdGuardianNote = 'Because you’re under 18, we strongly encourage you to only be intimate when a parent or legal guardian knows about and supports your choices — and to use Safer Yes with their permission.'`

**How step:** `recConsentToggle` flips; `obToPerms` — guarded `recConsent` → `{ob:'perms'}`.

**Perms step:** `pmMicTap`/`pmBtTap`/`pmNotifTap` set flags; continue enabled when
**mic AND bluetooth** granted (notifications optional).

**Lock step (PIN):** 12-key pad (`1..9, '', 0, del`); digit press → `obPin = min(4, +1)`;
del → `max(0, −1)`. `obPinSet = obPin >= 4`; continue enabled at 4.
`obBioTap` → `{obBio:true}`; sub `'Enabled'` / `'Faster than typing your PIN'`.

**Words step:** yellow options `['Yellow','Pause','Slow down']`, red options
`['Red light','Mayday','Stop now']`; taps set `obYellow`/`obRed`. Selected yellow chip
`fg #8A6A2C bg #F3EAD3 bd #DCC489`; selected red `fg #BE5747 bg #F6E5E1 bd #E3B3AB`;
unselected `fg #6C7264 bg #fff bd #E8EBE3`.

**Voice step:** 3 recordings. `obVoiceRec` → `min(3, +1)`. Phrases by count:
0 → `'“Safeword, safeword”'`; 1 → `'“{obYellow}”'`; 2 → `'“{obRed}”'`; 3 → `'All three captured'`.
Button label: done → `'Voiceprint ready'`; 0 → `'Hold to record'`; else `'Record next phrase'`.
Bars: `< obVoice` `#55875D`, `=== obVoice` `#5E7B60`, else `#D4D9CE`; mic icon `verified` at 3.

**Pair step:** `obToPair` → `{ob:'pair', opq:'ask'}`; `opqSetHas`/`opqSetNeeds`/`opqBack`.
Invite link `'get.safeword.app/j/JESS-7K2P'`. `qrShare`: uses `navigator.share`
(title `'Join me on Safer Yes'`, text
`'I’m setting up Safer Yes so we can look out for each other. Install it and run setup to the pairing step, then we’ll link up: {url}'`,
url `'https://get.safeword.app/j/JESS-7K2P'`) — fallback copies url to clipboard and shows
`inviteCopied` for **1800 ms**.
`obPairQr` → `{onboard:false, pv:'qr', obResume:true}`;
`obPairBump` → `{onboard:false, pv:'bump', obResume:true}` (drop into the real pairing flow,
resume onboarding after — see §4.20).

**Trial step:** `obToTrial` → `{ob: trialNeeded ? 'trial' : 'done'}`.
`trialFinePrint = 'Billed through {store} when your 7 days end. Cancel anytime before Jul 9 and you won’t be charged.'`
Sub-cases: `trialPlanSecondary` (covered free), `trialPlanChoose` (none/lapsed), `trialPlanHave` (primary).
`trialShowPartnerOpt = paired && (plan none|lapsed)`.
`obTrialSubscribe` → `{plan:'primary', trialActive:true, ob:'done'}`;
`obTrialContinue` → done; `obTrialPartner` → `{plan:'secondary', ob:'done'}`.
`obDoneTrialLine`: secondary → `'You’re covered free under your partner’s plan — no charge while you’re linked.'`;
trialActive → `'Your 7-day free trial has started — we’ll remind you before it renews on Jul 9.'`;
else `'Safer Yes Plus is active for the two of you.'`

**Sign out:** `soOpen`/`soClose`; `soConfirm` → `{signOut:false, onboard:true, ob:'welcome', wp:0, tab:'home'}` (biometric-gated).

### 4.18 Profile sub-screens, prefs, feedback

`pfGo{Account|Security|Privacy|Prefs|Feedback|About|Plan|Places}` → `{pf: name}`;
`pfClose` → `{pf:'', fbSent:false, fbCat:'', fbText:''}`.
Privacy toggles: `pcResearchTap` flips `pcResearch` (default off);
`pcCrashTap` flips `pcCrash` (default **on** — `null` treated as true).
Feedback: category chips Bug/Idea/Other; send enabled when category set AND text length > 2;
`fbSend` (guarded) → `{fbSent:true}`.
Preference rows cycle on tap: `{[key]: (cur + 1) % opts.length}` for `prLang, prCoach, prMaTime, prDrill, prNotif` (option lists in §1.2).

**Account edits:** `acctInitial` = first char of trimmed name, uppercased, fallback `'J'`.
`acctPhotoNext` cycles `avIdx` through 5 colors.
Field editor: `edOpenName` → `{edField:'name', edDraft: acctName || 'Jess Chen'}`;
`edOpenPro` similarly with `'she / her'`; `edClose`; `edChange`;
`edSave` (guarded trimmed non-empty) writes `acctName` or `acctPro` and closes.
Pronoun chips: `'she / her', 'he / him', 'they / them', 'she / they', 'he / they'` → set draft.

**Delete account (two-step):** `delOpenFn` → `{delOpen:true, delArmed:false}`; `delClose`;
`delArm` → `{delArmed:true}`; `delConfirm` → `{delOpen:false, delArmed:false, delDone:true}` (bio-gated).

**Change PIN:** `cpOpenFn` → `{cpOpen:true, cpPin:0, cpDone:false}`; keypad digits →
`min(4, +1)` and at 4 also `cpDone:true`; del → `max(0, −1)`. (See §4.9 collision note.)

**Duress PIN:** `duOpenFn` → `{duOpen:true, duStage:0, duPin:0}`; `duStart` → stage 1;
keypad digit at 4th → `{duPin:4, duStage:2, duSet:true}`; `duRemove` →
`{duSet:false, duOpen:false, duStage:0, duPin:0}`. Dots fill `#BE5747`.
Row sub: on → `'On · a decoy code that silently alerts Neighbor 911'`;
off → `'Off · set a decoy code for forced unlocks'`; action `'Change'`/`'Set up'`.

**Practice safewords:** `pwOpen` → red → (`pwHeardRed`) yellow → (`pwHeardYellow`) done → `pwClose`.

**Change safewords:** `cwOpen` → edit; inputs `cwRedChange`/`cwYellowChange`
(defaults `'Red light'`/`'Yellow'`); ready when each is null-or-length>1;
`cwSave` (guarded) → `{cw:'saved'}`; `cwPractice` → `{cw:'', pw:'red'}` (jump into practice).

**Voice re-record:** `rrOpen` → `{rrOpen:true, rrVoice:0}`; `rrRec` → `min(3, +1)`;
phrases use `cwYellow`/`cwRed` (fallbacks `'Yellow'`/`'Red light'`); final label
`'All three re-captured'`; button `'Hold to record'` at 0 else `'Record next phrase'`.

**Bystander button (Flic):** `bbOpen` → intro; `bbScan` → found; `bbConnect` → `{bb:'done', bbOn:true}`;
`bbOrder` → order; `bbPay` → `{bb:'ordered', bbOrdered:true}`; `bbClose`.
Row sub: on → `'Safer Yes #A4F2 · under the pillow · 92% battery'`;
ordered → `'On the way — arrives Mon, Jul 8 · pair it then'`;
else `'Flic — press anytime for silent help · $30 in-app'`.

**Voice check:** `vcOpen` → menu; `vcTest` → test; `vcResult` → `{vc:'result', vcFresh:true}`;
`vcBackMenu`; `vcClose`. Status: fresh → `'Verified just now · strong match'` /
row `'Your voice, verified just now'`; else `'Verified 3 days ago · strong match'` /
`'Your voice, verified 3 days ago'`.

**Packages list:** static 12 entries (Flutter BSD-3, sherpa-onnx Apache-2.0, SQLCipher BSD,
onnxruntime MIT, flutter_bloc MIT, provider MIT, flutter_secure_storage BSD-3, geolocator MIT,
flutter_local_notifications BSD-3, cryptography Apache-2.0, flutter_blue_plus BSD-3, lottie Apache-2.0).

**Bundle code:** `bnOpen` → `{bnOpen:true, bnCode:'', bnTried:false}`; typing resets `bnTried`;
`bnCheck` (guarded non-blank) → `{bnTried:true}` (always "no match" in prototype).

### 4.19 Ground rules (two-signature document)

Defaults `GR_DEF` (§1.2). Row sub: awaiting → `'Change sent — waiting for Sam'`;
else `'{n} rules · confirmed {grStamp}'`. Flow sub: `'{n} of them, as you agreed on {grStamp}.'`
- `grOpen2` → `{grOn:true, grView:'edit'}`.
- `grClose` → `{grOn:false, grNew:'', grAwait: (grView === 'sent' ? true : prev), grView:'edit'}` —
  closing after sending keeps the awaiting flag.
- Delete rule i → filter it out, `grDirty:true`. `grAdd` (guarded trimmed) appends, clears input, dirty.
- Suggestions: `'No choking'` always; `'No anal sex'` **only for different-sex pairings**
  (`(female,male)` or `(male,female)` from `mySex`/`samSex`); then
  `'Phones stay out of reach', 'No photos, ever', 'Nothing new without a sober yes'`.
  Tapping adds if absent (`grDirty:true`) and returns to edit; info buttons open
  `grView:'infoChoking'`/`'infoAnal'` (with stopPropagation); `grInfoBack` → edit;
  `grAddChoking`/`grAddAnal` add from the info screens.
- `grSend` (guarded `grDirty`) → `{grView:'sent'}`.
- `grSamConfirm` (demo: Sam confirms) → `{grOn:false, grView:'edit', grDirty:false, grAwait:false, grStamp:'today', grNew:''}`.

### 4.20 Partner pairing / unlink

Screens `pv`: `menu, qr, bump, match, done, confirm, license, licensepick`.
`pairOpen` → menu; `pairClose`; `pvQr`; `pvBump`; `pvPaired` → match (handshake done — show the
received card BEFORE committing); `pvMatchReject` → menu; `pvConfirm` → confirm (unlink screen).

**Pairing legality:** Sam's card attests DOB `1998-09-14`;
`samAttestLine = 'Born Sep 14, 1998 · attested age {fmtAge}'`.
`matchLegal = _myAge == null ? null : _pairLegal(_myAge, samAttAge)`.
`matchCanConfirm = matchLegal !== false` (unknown age → allowed, can't judge → don't block).
`matchLegalNote`: true → `'This pairing is within the legal range for {state}.'`;
false → `'This pairing isn’t legal under {state} law (their attested age of {age} is outside your legal peer range). Safer Yes can’t link you.'`;
null → `'Add your date of birth in Preferences so Safer Yes can confirm this link is legal where you live.'`

**`pvMatchConfirm`** (commits the pairing):
- If `matchLegal === false` → no-op.
- `cp = p.plan || defaultPlan`; `needs = cp === 'none' || cp === 'lapsed'`.
- `obResume && needs` → `{pl:true, pv:'', onboard:true, ob:'trial', obResume:false}` (couple decides who pays at the trial gate).
- `obResume && cp === 'secondary'` → `{pl:true, pv:'', onboard:true, ob:'done', obResume:false}` (already covered).
- else → `{pl:true, pv:'license'}` (existing subscriber enfolds partner).

License screens: `pvLicenseConfirm` → `{plan:'primary', pv:'done'}`;
`pvToLicensePick` → licensepick; `pvLicenseBack`; `pvPickMe` → `{plan:'primary', pv:'done'}`;
`pvPickPartner` → `{plan:'secondary', pv:'done'}`.
`pvUnlinkLicenseLine`: secondary → `'Your free coverage continues 30 days — then you can start your own plan'`;
else `'Sam keeps Safer Yes free for 30 days, then can start their own plan'`.
`pvDoneCoverage`: secondary → `'Sam’s Couples plan now covers you both — you won’t be charged while you’re linked.'`;
else `'Your Couples plan now covers you both — Sam is protected free for as long as you’re linked.'`
**`pvDoneClose`:** not resuming → `{pv:'', onboard:false}`; resuming →
`{pv:'', onboard:true, ob: needs ? 'trial' : 'done', obResume:false}`.

**`pvUnlink`** (biometric-gated):
`{pl:false, pv:'menu', plan: p.plan === 'secondary' ? 'lapsed' : p.plan, bondCertified:false, bondJournaled:false, bondGreens:0, bondDrill:false, bondSevered:false}` —
unlinking severs the bond silently (no severed banner) and a secondary account lapses.
After unlink the partner identity clears immediately: `pvDevName` = `'Your next partner’s phone'`,
letter `'+'`, bg `#C2C8BC` (paired: `"Sam's phone"`, `'S'`, `#C79A4B`).
`plSub` = `'Linked · phone paired'` / `'Not linked — tap to pair'`;
`plMenuStatus` = `'Connected · keys exchanged May 3'` (color `#55875D`) / `'Waiting to pair'` (`#C1902F`).

### 4.21 Couples license / billing

Plan values: `primary | secondary | none | lapsed`. Billing cadence `billCycle`: `annual | monthly`
(`billSetAnnual`/`billSetMonthly`; exactly one at a time).
`planCycleLabel` = `'Annual Plan'` / `'Monthly Subscription'`.
`billSwitchNote`: annual → `'You’re on the Annual Plan — $18 charged once a year. You can switch to monthly; it takes effect at your next renewal.'`;
monthly → `'You’re on the Monthly Subscription — $3 charged each month. Switch to annual to save 50% ($18/yr vs $36).'`
`planTitle`: primary/secondary → `'Safer Yes Plus · Couples'`; lapsed → `'Free coverage ended'`; none → `'No active plan'`.
`planRole`: primary → trial ? `'Free trial — 6 days left'` : `'You’re the primary subscriber'`;
secondary → `'Covered under {Sam|your partner}’s plan — free'`;
lapsed → `'Your relationship coverage has ended'`; none → `'Start a plan to use Safer Yes'`.
Price lines: primary annual `'$18 / year · renews Jul 2027'`, monthly `'$3 / month · renews Aug 2'`;
trial variants `'Free until Jul 9, then $18 / year'` / `'…$3 / month'`;
secondary `'$0 — your partner covers the couple'`; none/lapsed `'$18 / year, or $3 / month'`.
Partner coverage card: linked → name `'Sam Rivera'`, sub `'Covered under your plan — free while you’re linked'`, letter `'S'`, bg `#C79A4B`;
unlinked → `'No partner linked'`, `'Your next partner joins free the moment you link'`, `'+'`, `#C2C8BC`.
`planStartOwn` → `{plan:'primary'}`. `pfGoPlan` → `{pf:'plan'}`.
Billing history (static, all badge `Paid`, bg `#E7EEE4` fg `#55875D`):
`Jul 28, 2026 · Safer Yes Plus · Couples — annual · $18.00`; same `Jul 28, 2025`;
`Jul 28, 2024 · Safer Yes Plus · first year · $18.00`.
`pmtOpen`/`pmtClose` toggle the payment-method sheet.

### 4.22 Trusted contact & pre-session safety timer

**Trusted contact** (Maya Chen · sister · `(•••) •••-4471`, rides on Neighbor 911):
`tcOpenFn`/`tcClose`; `tcInviteFn` → `{tcInvited:true, tcSet:false, tcResent:false}`;
`tcResend` → `{tcResent:true}`;
`tcCheckLink` (link accepted) → `{tcSet:true, tcInvited:false, tcOnWake:true, tcOnAlarm:true, tcOnRed:true}`;
`tcRemove` → `{tcSet:false, tcInvited:false, tcResent:false, tcOpen:false}`.
`tcPending = tcInvited && !tcSet`; per-event toggles flip
(`tcToggleAlarm/Red/Wake`: `p.x === false` → true pattern; default on).
Row sub: set → `'Maya Chen · sister · linked on Neighbor 911'`;
invited → `'Maya Chen · waiting to link on Neighbor 911'`;
else `'Off — add someone alerted if you raise an alarm'`. Action: `Edit` / `Linking` / `Add`.
SOS integration: `tcSosShow = tcSet && tcOnAlarm !== false`;
`tcSosLine = 'Maya (sister) also gets a critical alert with your location.'`

**Safety timer:** `stToggle` flips `stEnabled` (toggle red `#BE5747` when on).
Duration picks `stPick60/120/180`; chips red when selected. Labels `'1 hour'/'2 hours'/'3 hours'`.
Row sub: off → `'Off — a check-in that alerts your trusted contact if you go quiet'`;
on+contact → `'On · {dur} — Maya alerted if you go quiet'`; on → `'On · {dur}'`.
Live banner phases (only while `session`): `stRun/stGrace/stAlerted/stSafe`;
countdown texts via `fmt(stEndAt − nowMs)` and `fmt(stGraceAt − nowMs)`.
- `stImSafe` → `{stPhase:'safe'}` (**biometric-gated** entry point `bioImSafe`).
- `stExtend` → `{stPhase:'run', stEndAt: (grace ? Date.now() : stEndAt) + 30×60000, stGraceAt:null}` — +30 min; from grace, restarts from now.
- `stDismiss` → `{stPhase:null}`.
- `stContactFirst` = `'Maya'` if set else `'your trusted contact'`.

Phase machinery (tick + arming) is in §2.

### 4.23 SOS

`sos` stages: `openSos` → 1 (choice); `closeSos` → 0; `sosQuiet` → 2 (alerted);
`sosSend` → 3 (tips); `sosAlertedBack` → 2.
Stand-down: `sosStandAsk` → 4; `sosStandConfirm` → 5 (**biometric-gated** via `bioStandDown`);
`sosStandKeep` → 2 (keep the alarm); `sosStandDone` → 0.
Flags: `sosChoice` (1), `sosAlerted` (2), `sosTips` (3), `sosStand` (4), `sosStoodDown` (5).
Entry from a red stop: `sosFromStop` (§4.2).

**VPN warning:** `vpnToggle` flips; `vpnClear` → false.
Status: on → `'VPN on — 911 location may be wrong'` (`#BE5747`);
off → `'No VPN detected — location is accurate'` (`#55875D`).

**Safe places (dispatchable location):**
- `fmtPlace(p)` = join of `[building, unit, 'Floor '+floor]` present parts with `' · '`.
- `dispatchLine(p)` = `address` + (` — ` + fmtPlace) when non-empty.
- `capStatus(p)`: 0 samples → `{done:false, label:'Location not captured yet', chip:'Capture needed', chipBg:'#F6E9C9', chipColor:'#8A6D1F'}`.
  Else `confirmed = samples >= 3 && acc <= 8`;
  `label = 'Pinned to ±{acc} m · {n} capture(s)'`; chip `'Precise'` (bg `#DCEBD9`) if confirmed
  else `'Captured'` (bg `#EAF0E5`), color `#3E6B45`.
- Rows (`placesMine` = mine, `placesPartner` = partner's): each has `open` →
  `{pf:'places', placeEdit:id, pd:{...place}}` and `setActive` → `{activePlaceId:id}`;
  active row shows dot `#5E7B60`, bg `#EEF3EA`.
- Active place summary: `activePlaceLabel` (fallback `'No place set'`), sub (fallback
  `'Pick where tonight is happening'`), `activePlaceDispatch`, `Entry`, `Cross`, icon
  (fallback `location_off`), owner (`'Your place'` / `'{owner}’s place'`),
  `activePlaceAccText` = `'On-site GPS fix · ±{acc} m'` or `'Approximate — no on-site capture yet'`.
- `placesManage` → `{pf:'places', placeEdit:null, pd:null, sheet:false}`.
- `placeAddNew` → editor with fresh draft `{id:'p'+Date.now(), mine:true, icon:'place', …empty, gpsSamples:0, gpsAcc:null, floorFp:false}`.
- Field setters `pdSet{Label|Address|Building|Unit|Floor|Entry|Cross}` write into `pd`.
- **`captureHere`** (on-site GPS capture): increments `gpsSamples`;
  accuracy schedule `n=1→11 m, n=2→7, n=3→5, n≥4→max(3, prev−1)`;
  `floorFp` becomes true once a floor is set and ≥1 sample; if the place already exists in the
  list, the list copy is updated live.
- `placeSave` — guarded `label && address`; inserts or replaces by id; closes editor.
- `placeDelete` — removes by id; clears `activePlaceId` if it pointed at the deleted place; closes.
- `pdCanSave = label && address`; capture button text `'Capture again to sharpen it'` /
  `"I'm here now — capture location"`; card amber before first capture (`#FCF6E8`/`#EAD9AE`)
  else neutral (`#F4F7F1`/`#E3E9DD`).
- Editor title: new → `'Add a safe place'`; partner's → `'{owner}’s place'`; else `'Edit safe place'`.
  Delete shown only for own, existing places.

### 4.24 Biometric confirmation gate

Purpose: prove the phone's **owner** (not whoever holds it) pressed a sensitive button.
Gated actions map (`_bioActs`) — key → underlying handler:

| Key | Action executed | Label | Sub copy |
|---|---|---|---|
| `imSafe` | `stImSafe` | Clear the safety check-in | "Clearing a safety check-in stops the alert to your trusted contact — so only you can silence it, not someone holding your phone." |
| `end` | `end3` | End this session | 'Ending a session turns off your protection. Only the phone owner can do that.' |
| `standDown` | `sosStandConfirm` | Call off the alarm | "Calling off an alarm needs to be you — so it can't be cancelled under pressure by someone else." |
| `unlink` | `pvUnlink` | Unlink this partner | "Unlinking is permanent and clears your shared coverage. Confirm it's you." |
| `signout` | `soConfirm` | Sign out of Safer Yes | "Confirm it's you before signing out." |
| `delAcct` | `delConfirm` | Delete your account | 'This erases everything on this phone. Confirm it really is you.' |
| `jDelAll` | `jmDoDelete` | Delete all shared records | "Confirm it's you before permanently deleting these records." |

Fallback sub: `"Confirm it's you before this happens."`

Entry points `bio{ImSafe|End|StandDown|Unlink|Signout|DelAcct|JDelAll}` →
`{bioAct:key, bioPhase:'prompt', bioPinN:0}`.

Flow:
- `bioScan` → `{bioPhase:'scanning'}`; after **1000 ms** (only if still scanning) →
  `'success'`; after **560 ms** more (only if still success) → `runBioAct()`.
- `runBioAct()` clears `{bioAct:null, bioPhase:'prompt', bioPinN:0}` **then** invokes the stored
  action callback.
- `bioUsePin` → `{bioPhase:'pin', bioPinN:0}`. Digit press increments; on the 4th:
  hold `bioPinN:4`, after **140 ms** → `'success'`, after **560 ms** → `runBioAct()`.
  Backspace decrements. Dots fill `#5E7B60`.
- `bioCancel` → `{bioAct:null, bioPhase:'prompt', bioPinN:0}` (action never runs).

---

## 5. Flutter implementation notes (non-normative)

1. The prototype's "fixed now" of `2026-07-03` in `ageFromDob` must become the real current date.
2. Resolve the `cp*` name collision (consent pulse vs Change PIN) — see §4.9.
3. `end3`, `stImSafe`, `sosStandConfirm`, `pvUnlink`, `soConfirm`, `delConfirm`, `jmDoDelete`
   must only ever be reachable through the biometric gate in the real app (the prototype wires
   both direct and gated paths).
4. Demo affordances that will be replaced by real systems: `spk` speaker selector,
   `connCycle`/`battCycle`, `cpNudge` simulate button, `pvPaired`, `clipSamConfirm`,
   `grSamConfirm`, `tcCheckLink`, the fixed Sam DOB, fixed trend series, and the 1600 ms fake
   document parse — but their **state effects** (documented above) are the contract.
