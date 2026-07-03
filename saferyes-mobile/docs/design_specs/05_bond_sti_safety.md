# Design Spec 05 — Bedroom Bond, STI Flow & Safety Tools

Transcribed verbatim from `design/saferyes-mobile/Safer Yes App.dc.html`, lines 2906–3853 (markup) plus
the corresponding state logic (lines ~4802–4830, ~5135–5590, ~6359–6443, ~6838–6846, ~7058–7073).
Reference screenshots: `design/saferyes-mobile/screenshots/11-sti-conversation.png` (STI intro),
`design/saferyes-mobile/screenshots/12-bond-certificate.png` (Bond certificate).

Conventions used throughout this document:

- `{{ binding }}` = a template binding in the prototype. Its computed value/logic is given where known.
- `set({ ... })` = the prototype's `(patch) => () => this.setState(patch)` helper — i.e. the tap
  applies exactly that state patch.
- All body text is **Albert Sans** (the app default) unless a style explicitly says **Lora, serif**.
- Icons are **Material Symbols Rounded**; "filled" means `font-variation-settings:'FILL' 1`.

## Shared constants (from `renderVals`)

```js
const SP  = '#5E7B60';  // primary sage green
const SPT = '#E7EEE4';  // primary tint (chip idle bg)
const SGRAY = '#9BA295';
const SGO = '#55875D';  // "go" green
const SDIS = '#C2C8BC'; // disabled

const PEOPLE = {
  you:     { name: 'Jess', initial: 'J', color: '#5E7B60' },
  partner: { name: paired ? 'Sam' : 'Partner', initial: paired ? 'S' : 'P', color: '#A76B4F' },
};
vals.pInit = paired ? 'S' : 'P';
```

### The `{{ pulse }}` widget (used by Safeword practice & Voice check)

A pulsing listening indicator, defined once:

- Outer circle: 110×110, `border-radius:50%`, background `rgba(255,255,255,.12)`,
  `display:grid;place-items:center`, animation `swPulse 2.4s ease-in-out infinite`.
- Inner circle: 72×72, `border-radius:50%`, background `rgba(255,255,255,.16)`, grid-centered.
- Icon: Material Symbols Rounded `graphic_eq`, 32px, `#fff`, filled.

---

# 1. Bedroom Bond — five-night arc + certify (`data-screen-label="Bond arc"`)

**Visibility:** `sc-if value="{{ bondOpen }}"` — `vals.bondOpen = !!s.bondOpen`.
Opened via `openBond` = `set({ bondOpen: true, bondSevered: false })`; closed via
`closeBond` = `set({ bondOpen: false })`.

**Container:** `position:absolute;inset:0;background:#F5F6F0;z-index:18;overflow-y:auto`.
Inner column: `min-height:100%;padding:52px 26px 30px;display:flex;flex-direction:column;gap:16px`.

## 1.1 Back row

- onClick `{{ closeBond }}`. Row: `display:flex;align-items:center;gap:6px;color:#5E7B60;font-size:14px;font-weight:600;cursor:pointer`.
- Icon `arrow_back` 20px, then text **"Back"**.

## 1.2 Header (centered column, gap 4px)

- Medal disc: 62×62 circle, background `linear-gradient(150deg,#2E3B30,#3F5340)`, grid-centered,
  `box-shadow:0 8px 20px rgba(46,59,48,.3)`. Icon `workspace_premium` 32px `#E2CB96` **filled**.
- Title `{{ bondArcTitle }}`: Lora serif, 27px, weight 500, `#2C3229`, `margin-top:8px`, `line-height:1.16`.
- Subtitle `{{ bondArcSub }}`: 13px `#6C7264`, line-height 1.55, `max-width:290px`, `margin-top:2px`.

Copy logic:

```js
vals.bondArcTitle = allMet ? 'What you’ve built together' : 'Building your bond';
vals.bondArcSub = allMet
  ? 'Five green nights, every topic covered, every step verified. The two of you are fluent in this now.'
  : 'A trusted bond is earned, not switched on. Here’s what’s left before you can certify it together.';
```

## 1.3 Requirement card 1 — Partner-tab topics

Card: `background:#fff;border-radius:18px;box-shadow:0 1px 4px rgba(44,50,41,.05);padding:15px 16px`.
Row `display:flex;align-items:center;gap:11px`:

- Leading mark icon `{{ reqTopicsMark }}` 22px, color `{{ reqTopicsMarkColor }}`, filled.
  Mark logic (shared for all three requirements):
  `mark(ok) = { m: ok ? 'check_circle' : 'radio_button_unchecked', c: ok ? '#55875D' : '#C2C8BC' }`.
- Title: **"Everything set up together"** — 14.5px weight 700 `#2C3229`.
- Sub: **"Every topic in the Partner tab — pairing, ground rules, birth control, STI conversation."**
  — 12px `#848A7E`, `margin-top:1px`.
- Trailing count chip `{{ reqTopicsCount }}`: 12px weight 800 `#5E7B60`, background `#E7EEE4`,
  `border-radius:10px;padding:4px 10px;flex:none`. Value = `doneCount + ' of 6'`
  (doneCount = `4 + ((bcAuto || s.bcDone) ? 1 : 0) + (s.stiDone ? 1 : 0)`).
  Met when `topicsMet = (bcAuto || s.bcDone) && !!s.stiDone`.

## 1.4 Requirement card 2 — five green nights in a row

Same card style. Row same as above:

- Mark `{{ reqGreensMark }}` / `{{ reqGreensMarkColor }}` (met when `greens >= 5`).
- Title: **"Five green nights in a row"**.
- Sub: **"Five sessions that ended green — back to back. A yellow left open or any red resets the count."**
- Count chip `{{ reqGreensCount }}` = `Math.min(greens, 5) + ' of 5'` (`greens = s.bondGreens || 0`).

Progress dots below (`display:flex;gap:7px;margin-top:12px;padding-left:33px`), one bar per
`{{ bondGreenDots }}` entry (always 5):

- Each: `flex:1;height:7px;border-radius:4px;background:{{ d.bg }}`.
- `bondGreenDots = [1..5].map(i => ({ on: i <= greens, bg: i <= greens ? '#55875D' : '#DDE1D6' }))`.

## 1.5 Requirement card 3 — Bond verifications

Card: `background:#fff;border-radius:18px;box-shadow:0 1px 4px rgba(44,50,41,.05);overflow:hidden`.

Header row (`padding:15px 16px 11px`, gap 11px): mark `{{ reqVerifsMark }}`/`{{ reqVerifsMarkColor }}`,
title **"Bond verifications"** (14.5px/700/`#2C3229`), count chip `{{ reqVerifsCount }}`
(`verifDone + ' of 5'`). Divider: `height:1px;background:#EEF0E9`.

Then `sc-for list="{{ bondNights }}"` — five rows, each
`display:flex;gap:12px;align-items:flex-start;padding:11px 16px`:

- Leading disc: 32×32 circle, background `{{ n.icoBg }}`, grid-centered; icon `{{ n.icon }}` 18px,
  color `{{ n.icoColor }}`, filled.
- Title `{{ n.t }}`: 13.5px weight 700 `#2C3229` (wrapper `flex:1;padding-top:2px`).
- Sub `{{ n.s }}`: 11.5px `#848A7E`, line-height 1.45, `margin-top:1px`.
- Trailing mark `{{ n.mark }}` 19px, color `{{ n.markColor }}`, filled, `margin-top:5px`.

The five bond nights (verbatim data):

| # | icon | title (`t`) | sub (`s`) |
|---|------|-------------|-----------|
| 1 | `record_voice_over` | You learned the words | Your safewords are set — one word, and everything stops. |
| 2 | `pause_circle` | You honored a pause | A “yellow” landed and you slowed down instead of pushing through. |
| 3 | `restart_alt` | You came back on your terms | The person who called it brought the night back with a clear green. |
| 4 | `shield` | You rehearsed the exit | Run the Stop · Separate · Settle drill together, all the way through. |
| 5 | `spa` | You found your rhythm | A full green night, hands-free — no fumbling for the phone. |

Done flags: `V = [true, true, true, !!s.bondDrill, greens >= 1]`. Per-row styling:

```js
mark:      V[i] ? 'check_circle' : 'radio_button_unchecked',
markColor: V[i] ? '#55875D' : '#C2C8BC',
icoBg:     V[i] ? '#E7EEE4' : '#EEF0E9',
icoColor:  V[i] ? '#5E7B60' : '#AEB5A8',
```

`verifsMet = V.every(Boolean)`; `verifDone = V.filter(Boolean).length`.

## 1.6 "How the count works" info row

onClick `{{ openBondRules }}` (= `set({ bondRules: true })`).
Row: `display:flex;align-items:center;gap:9px;background:#EDE3CF;border-radius:14px;padding:12px 15px;cursor:pointer`:

- Icon `info` 20px `#8A6A2C`.
- Text (flex:1, 12.5px `#4A4636`, line-height 1.45): **"How the count works — and how a bond can be severed"**.
- Trailing `chevron_right` 19px `#8A6A2C`.

## 1.7 Footer (after spacer `flex:1`)

**If `{{ bondAllMet }}`** (`allMet = topicsMet && greensMet && verifsMet`):

- Mutual-agreement card: `background:#fff;border-radius:14px;padding:11px 14px;display:flex;gap:9px;align-items:center;box-shadow:0 1px 4px rgba(44,50,41,.05)`.
  Icon `how_to_reg` 19px `#55875D` filled. Text 12.5px `#4A4A44` line-height 1.4:
  **"Sam agreed to mark this on their phone. It takes both of you."**
- Gold CTA — onClick `{{ certifyBond }}`:
  `text-align:center;font-size:15px;font-weight:700;color:#26302A;background:linear-gradient(120deg,#F0DCA8,#D8B36A);border-radius:16px;padding:15px;cursor:pointer;box-shadow:0 6px 16px rgba(199,154,75,.35);display:flex;align-items:center;justify-content:center;gap:8px`.
  Icon `workspace_premium` 20px + label **"Certify your bond"**.
  Handler: `() => { if (allMet) this.setState({ bondCertified: true, bondOpen: false, bondCert: true, bondSevered: false }); }`.

**If `{{ bondNotAllMet }}`** (`!allMet`):

- Locked pill: `text-align:center;font-size:14.5px;font-weight:700;color:#A7AC9F;background:#EDEFE9;border-radius:16px;padding:15px;display:flex;align-items:center;justify-content:center;gap:8px`.
  Icon `lock` 20px + label **"Finish every step to certify"**. (No onClick.)

## 1.8 Related bond state (for completeness)

```js
vals.bondGroupsCount = groupsMet + ' of 3 met';   // groupsMet = topicsMet + greensMet + verifsMet
vals.bondCertified = bondCertified; vals.bondNotCertified = !bondCertified;
vals.bondNames = paired ? 'Jess & Sam' : 'Jess';
vals.bondReady  = paired && !bondCertified && allMet;   // fully earned, not yet marked
vals.bondLocked = paired && !bondCertified && !allMet;  // in progress
vals.bondShowPartnerCard = paired;
vals.bondDate = 'July 2, 2026';
vals.bondSevered = !!s.bondSevered;
vals.bondSeveredMsg = s.bondSeverCause === 'red'
  ? 'Your bond is set aside. There’s nothing to prove right now — take care of yourself and each other first.'
  : 'Your bond was severed. When you’re both ready, you can earn it again from scratch.';
vals.viewCert = set({ bondCert: true, bondOpen: false });
vals.viewCertFromJournal = set({ bondCert: true, tab: 'partner', bondOpen: false });
vals.bondJournalCard = paired && bondCertified && !!s.bondJournaled && !s.bondSevered;
```

Automatic severance elsewhere in the app: on a red during a session while certified,
`{ bondCertified: false, bondJournaled: false, bondSevered: true, bondSeverCause: 'red' }` and
`bondGreens: 0`; the SOS-from-stop path also does
`bondGreens: 0, ...(p.bondCertified ? { bondCertified: false, bondSevered: true } : {})`.

---

# 2. Bedroom Bond — the certificate (`data-screen-label="Bond certificate"`)

**Visibility:** `sc-if value="{{ bondCert }}"` (`!!s.bondCert`).
**Container:** `position:absolute;inset:0;background:radial-gradient(circle at 50% 22%,#3A4A3C,#232B24);z-index:19;overflow-y:auto`.
Inner column: `min-height:100%;padding:46px 24px 28px;display:flex;flex-direction:column;gap:16px`.

## 2.1 Close row

onClick `{{ closeCert }}` (= `set({ bondCert: false })`).
`display:flex;align-items:center;gap:6px;color:#C7D3C6;font-size:14px;font-weight:600;cursor:pointer` —
icon `close` 20px, text **"Close"**.

## 2.2 The gold certificate card (full design detail)

Outer card: `background:#FBF8EF;border-radius:22px;padding:30px 26px 26px;box-shadow:0 20px 50px rgba(0,0,0,.35);border:1px solid #E7DCC2;position:relative;overflow:hidden`.

- Inner engraved frame: absolutely positioned `inset:9px;border:1.5px solid #E2D2A8;border-radius:15px;pointer-events:none`.
- Content: relative, centered column, `text-align:center;gap:4px`.

Elements top-to-bottom:

1. **Gold medal**: 78×78 circle, background `radial-gradient(circle at 35% 30%,#F3E0AE,#C79A4B)`,
   grid-centered, `box-shadow:0 4px 14px rgba(199,154,75,.5)`, `border:3px solid #FBF8EF`,
   `outline:1.5px solid #D8B36A`. Icon `workspace_premium` 40px `#5A4111` filled.
2. Eyebrow: **"Certificate of"** — 11px weight 800 `#A9853B`, `letter-spacing:.22em`,
   uppercase, `margin-top:12px`.
3. Title: **"Bedroom Bond"** — Lora serif 31px weight 600 `#2C3229`, line-height 1.05.
4. Gold rule: `width:38px;height:2px;background:#D8B36A;border-radius:2px;margin:11px 0 9px`.
5. **"This certifies that"** — 12.5px `#7A6A48`, `letter-spacing:.04em`, uppercase, weight 700.
6. Names `{{ bondNames }}` (e.g. **"Jess & Sam"**) — Lora serif 26px weight 500 `#2C3229`, `margin-top:3px`.
7. Body: **"have built a fluent, trusted consent practice together — five encounters of clear yeses,
   honored pauses, and steady communication."** — 13px `#5A6152`, line-height 1.6,
   `max-width:270px`, `margin-top:11px`.
8. Five night-icon medallions (`display:flex;gap:7px;margin-top:16px`), one per `{{ bondNights }}`:
   26×26 circle background `#EFE7D2`, grid-centered, icon `{{ n.icon }}` 15px `#A9853B` filled
   (i.e. `record_voice_over`, `pause_circle`, `restart_alt`, `shield`, `spa`).
9. Date row (`display:flex;align-items:center;gap:8px;margin-top:18px;width:100%;justify-content:center`):
   hairline `height:1px;background:#E2D2A8;flex:1;max-width:60px` — text
   **"Certified {{ bondDate }}"** ("Certified July 2, 2026") 11.5px `#8A7A55` weight 600
   `letter-spacing:.03em` — matching hairline.
10. Footer line: **"Marked together, on both phones · Safer Yes"** — 10.5px `#A99B78`,
    `margin-top:4px`, *italic*.

## 2.3 Privacy note

`display:flex;align-items:flex-start;gap:10px;background:rgba(255,255,255,.07);border-radius:14px;padding:13px 15px`:

- Icon `lock` 19px `#8FBE97` filled, `margin-top:1px`.
- Text 12px `#BFC8BB` line-height 1.5: **"Kept on your phones, private to the two of you. Not posted,
  not scored, not shared with anyone — and there's no streak to keep up now that it's yours."**

## 2.4 "How this can be severed" row (after spacer `flex:1`)

onClick `{{ openBondRules }}`.
`display:flex;align-items:center;gap:9px;background:rgba(255,255,255,.07);border-radius:13px;padding:11px 14px;cursor:pointer`:

- Icon `gavel` 18px `#C7B58A`.
- Text (flex:1, 12px `#BFC8BB`, line-height 1.4): **"How this can be severed or revoked"**.
- `chevron_right` 18px `#8B948A`.

## 2.5 Button row (`display:flex;gap:10px`)

**If `{{ bondNotJournaled }}`** (`!s.bondJournaled`):

- onClick `{{ saveBondJournal }}` (= `set({ bondJournaled: true })`):
  `flex:1;text-align:center;font-size:14px;font-weight:700;color:#DCE6DB;background:rgba(255,255,255,.1);border-radius:15px;padding:14px;cursor:pointer;display:flex;align-items:center;justify-content:center;gap:7px`.
  Icon `bookmark` 19px + **"Keep in journal"**.

**If `{{ bondJournaled }}`**:

- Static (no onClick): `flex:1;...;color:#8FBE97;background:rgba(143,190,151,.14);border-radius:15px;padding:14px;...gap:7px`.
  Icon `bookmark_added` 19px filled + **"Saved to journal"**.

Always:

- onClick `{{ closeCert }}`: `flex:1;text-align:center;font-size:14px;font-weight:700;color:#26302A;background:#fff;border-radius:15px;padding:14px;cursor:pointer` — **"Done"**.

## 2.6 Revoke link

onClick `{{ askSever }}` (= `set({ bondConfirmSever: true })`).
`text-align:center;font-size:12.5px;font-weight:600;color:#C99B93;padding:6px 0 2px;cursor:pointer` —
**"Revoke this bond"**.

## 2.7 Sever confirmation sheet (`sc-if value="{{ bondConfirmSever }}"`)

Overlay inside the certificate screen: `position:absolute;inset:0;background:rgba(20,24,19,.62);display:flex;flex-direction:column;justify-content:flex-end;z-index:2`.

Bottom sheet: `background:#F5F6F0;border-radius:24px 24px 0 0;padding:26px 24px 30px;display:flex;flex-direction:column;gap:13px`:

1. Icon disc: 44×44 circle `#F3E0DC`, grid-centered; icon `link_off` 24px `#B5564A` (not filled).
2. Title: **"Revoke your bond?"** — Lora serif 22px weight 500 `#2C3229`.
3. Body 13px `#5A6152` line-height 1.6: **"Either of you can undo this at any time — trust is ongoing,
   not permanent. The certificate is removed from both phones and the green-night count starts over
   from zero. You can earn it again whenever you're both ready."**
4. Destructive CTA — onClick `{{ severBond }}`:
   `text-align:center;font-size:14.5px;font-weight:700;color:#fff;background:#B5564A;border-radius:15px;padding:14px;cursor:pointer;margin-top:2px` — **"Revoke the bond"**.
   Handler patch (verbatim): `set({ bondCertified: false, bondJournaled: false, bondGreens: 0,
   bondDrill: false, bondCert: false, bondConfirmSever: false, bondSevered: true, bondSeverCause: 'revoke' })`.
5. Cancel — onClick `{{ cancelSever }}` (= `set({ bondConfirmSever: false })`):
   `text-align:center;font-size:14px;font-weight:700;color:#5E7B60;padding:10px;cursor:pointer` — **"Keep it"**.

---

# 3. Bedroom Bond — counting rule & severance (`data-screen-label="Bond rules"`)

**Visibility:** `sc-if value="{{ bondRules }}"` (`!!s.bondRules`). Closed via `closeBondRules` =
`set({ bondRules: false })`.
**Container:** `position:absolute;inset:0;background:#F5F6F0;z-index:20;overflow-y:auto`; inner
column `padding:52px 26px 34px;gap:16px`.

- Back row (onClick `{{ closeBondRules }}`): `#5E7B60` 14px/600, icon `arrow_back` 20px, text **"Back"**.
- Title: **"How the bond works"** — Lora serif 26px weight 500 `#2C3229`, line-height 1.2.

## 3.1 Section: "What counts as a green night"

Section label: **"What counts as a green night"** — 12px weight 800 `#5E7B60`,
`letter-spacing:.06em`, uppercase, `margin:2px 2px 8px`.

White card (`border-radius:18px;box-shadow:0 1px 4px rgba(44,50,41,.05);overflow:hidden`), four rows
each `display:flex;gap:11px;padding:13px 16px;align-items:flex-start`, dividers
`height:1px;background:#EEF0E9;margin-left:47px`. Row text 13px `#3E4A3F` line-height 1.5.

| icon (20px, filled, `margin-top:1px`) | icon color | copy (bold lead) |
|---|---|---|
| `check_circle` | `#55875D` | **Ends green.** The session finishes with no red stop and no yellow left unresolved. |
| `check_circle` | `#55875D` | **Real, not practice.** Practice-mode sessions never count toward the bond. |
| `check_circle` | `#55875D` | **Both of you, linked.** Solo sessions build your own history, not a shared bond. |
| `looks_5` | `#55875D` | **Five in a row.** The count must reach five consecutive green nights — it never counts frequency, only the unbroken streak. |

## 3.2 Section: "What resets the count to zero"

Section label: **"What resets the count to zero"** — same style but color `#B5564A`.

White card, two rows (same row style); icons `error` 20px `#B5564A` (NOT filled), `margin-top:1px`:

1. "A session ends on a **red** stop, or with a **yellow still open**."
2. "The count is a **streak** — one broken night sends it back to zero, by design. There's never
   pressure to keep it alive."

## 3.3 Section: "When a certified bond is severed"

Section label: **"When a certified bond is severed"** — same style, color `#8A6A2C`.

White card, three rows; icons 20px `#8A6A2C` (not filled), `margin-top:1px`:

| icon | copy |
|---|---|
| `how_to_reg` | **Either of you revokes it.** Consent is ongoing — one tap from either partner removes it from both phones, no reason needed. |
| `crisis_alert` | **A red or SOS during a session.** A red breaks the trust the certificate stands for — the bond is severed and the streak restarts. |
| `link_off` | **You unlink as partners.** The bond lives between the two of you — unpairing ends it, and nothing carries into a future partnership. |

## 3.4 Closing dark card

`background:#26302A;border-radius:16px;padding:14px 16px;font-size:12.5px;color:#C7D3C6;line-height:1.55`:

**"Severing is never a punishment or a public mark — it just means the certificate no longer reflects
where you are. You can always earn it again, from zero, when you're both ready."**

---

# 4. STI low-cost panel finder (`data-screen-label="Panel finder"`)

**Visibility:** `sc-if value="{{ panelOn }}"` — `vals.panelOn = !!s.panelOpen`;
`panelOpenFn` = `set({ panelOpen: true })`; `panelClose` = `set({ panelOpen: false })`.
**Container:** `position:absolute;inset:0;background:#F5F6F0;z-index:17;overflow-y:auto`; inner
column `padding:56px 24px 30px;gap:14px`.

- Back row (onClick `{{ panelClose }}`): icon `arrow_back_ios_new` 18px, text **"Back"**
  (`#5E7B60` 14px/600).
- Title: **"Where to get tested"** — Lora serif 25px weight 500 `#2C3229`, line-height 1.2.
- Intro 13.5px `#3C4237` line-height 1.6: **"Costs vary. Many insurance plans cover STI testing in
  full, and public clinics offer free or sliding-scale visits. These are starting points — check each
  for current pricing. Safer Yes never sees your results unless you choose to bring them in."**

## 4.1 Options card

White card `border-radius:18px;box-shadow:0 1px 4px rgba(44,50,41,.05);overflow:hidden`. Four rows,
each `display:flex;gap:12px;align-items:center;padding:14px 16px;cursor:pointer` with
`border-bottom:1px solid #EEF0E9` (except last). Leading icon 21px `#5E7B60`; title 14px/600
`#2C3229`; sub 12px `#848A7E`; trailing `open_in_new` 19px `#AEB5A8`. (No onClick handlers wired in
the prototype — these are external links.)

| icon | title | sub |
|---|---|---|
| `health_and_safety` | Through your insurance | Often fully covered — you'll need an order from your provider and clearance under your plan first *(sub has `line-height:1.45`)* |
| `local_hospital` | Planned Parenthood | Free or sliding-scale at many centers |
| `public` | GetTested (CDC) | Free & low-cost sites by ZIP code |
| `local_shipping` | At-home mail-in kit | Convenient, usually not covered · check price before you buy |

## 4.2 Tip banner

`background:#E7EEE4;border-radius:14px;padding:12px 15px;font-size:12px;color:#3E4A3F;line-height:1.55`:

**"Your insurance, doctor, or a campus clinic is often the cheapest route — many cover testing at no
cost. We'll hold your STI topic open so you can finish once you have results."**

## 4.3 Appointment logging (three mutually-exclusive states)

State model: `appt = s.appt || null` →

```js
vals.apptBooked   = !!(appt && appt.booked);
vals.apptDate     = (appt && appt.date) || '';
vals.apptPlace    = (appt && appt.place) || '';
vals.apptTold     = !!(appt && appt.told);
vals.apptEditing  = !!s.apptEdit && !vals.apptBooked;
vals.apptNotBooked = !vals.apptBooked && !vals.apptEditing;
vals.apptNotTold  = vals.apptBooked && !vals.apptTold;
vals.apptStatusLine = vals.apptTold ? 'Sam has been notified' : 'Tap to let Sam know';
```

### State A — `{{ apptNotBooked }}`: entry card

onClick `{{ apptStartEdit }}` (= `this.setState({ apptEdit: true })`).
Card: `background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;padding:14px 16px;display:flex;gap:12px;align-items:center;cursor:pointer`:

- Icon `edit_calendar` 22px `#5E7B60`.
- Title: **"I've made an appointment"** — 14px/700 `#2C3229`.
- Sub: **"Enter the clinic and date so you can tell Sam it's on the way"** — 12px `#848A7E`.
- Trailing `chevron_right` 20px `#AEB5A8`.

### State B — `{{ apptEditing }}`: form card

Card: `background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;padding:15px 16px;display:flex;flex-direction:column;gap:13px`:

1. Header: **"Log your appointment"** — 14px/700 `#2C3229`.
2. Field label **"CLINIC OR PROVIDER"** — 11px/700 `#9AA093`, `letter-spacing:.04em`, `margin-bottom:5px`.
   Text input `ref={{ placeRef }}`, placeholder **"e.g. City Health Clinic"** —
   `width:100%;border:1.5px solid #E2E6DC;border-radius:11px;padding:11px 12px;font-size:14px;color:#2C3229;font-family:'Albert Sans',sans-serif;outline:none`.
3. Field label **"DATE"** (same style). `<input type="date">` `ref={{ dateRef }}`, same input styling.
4. Button row (`display:flex;gap:9px`):
   - **"Cancel"** — onClick `{{ apptCancelEdit }}` (= `setState({ apptEdit: false })`):
     `flex:1;text-align:center;font-size:13.5px;font-weight:600;color:#848A7E;background:#F0F1EC;border-radius:12px;padding:12px`.
   - **"Save appointment"** — onClick `{{ apptSave }}`:
     `flex:2;...font-weight:700;color:#fff;background:#5E7B60;border-radius:12px;padding:12px`.
     Handler: reads both inputs; if either is empty, no-op; otherwise
     `setState({ apptEdit: false, appt: { booked: true, place, date: this.fmtDate(raw), told: false } })`.
     `fmtDate` renders e.g. `"Mon, Jul 8"` (`Day, Mon D`).

### State C — `{{ apptBooked }}`: confirmation card

Card: `background:#EAF1FA;border-radius:16px;padding:14px 16px;display:flex;flex-direction:column;gap:12px`:

1. Header row (gap 11px, centered): icon `event_available` 24px `#3F6FA8` filled; title
   **"Appointment booked"** 14px/700 `#2C3229`; sub `{{ apptPlace }} · {{ apptDate }}` 12.5px `#5A6B80`.
2. If `{{ apptNotTold }}`: CTA — onClick `{{ apptTellPartner }}`
   (= `setState(st => ({ appt: { ...st.appt, told: true } }))`):
   `text-align:center;font-size:14px;font-weight:700;color:#fff;background:#3F6FA8;border-radius:14px;padding:12px` —
   **"Let Sam know I've booked a test"**.
3. If `{{ apptTold }}`: confirmation row
   (`display:flex;gap:8px;align-items:center;justify-content:center;color:#2E4A6B;font-size:13px;font-weight:600`):
   icon `check_circle` 18px `#3F6FA8` + **"Sam's been told a test is on the way"**.
4. **"Change or cancel"** — onClick `{{ apptClearBook }}` (= `setState({ appt: null, apptEdit: false })`):
   `text-align:center;font-size:12.5px;font-weight:600;color:#8393A6;cursor:pointer`.

## 4.4 Footer

After spacer, onClick `{{ panelClose }}`:
`text-align:center;font-size:14px;font-weight:600;color:#848A7E;padding:4px;cursor:pointer` —
**"I'll finish this later"**.

---

# 5. All packages / Open-source licenses (`data-screen-label="Packages"`)

**Visibility:** `sc-if value="{{ pkgOn }}"` (`!!s.pkgOpen`); `pkgOpenFn` = `set({ pkgOpen: true })`,
`pkgClose` = `set({ pkgOpen: false })`.
**Container:** `background:#F5F6F0;z-index:17;overflow-y:auto`; inner `padding:56px 24px 30px;gap:14px`.

- Back row (onClick `{{ pkgClose }}`): icon `arrow_back_ios_new` 18px + text **"About"** (`#5E7B60` 14px/600).
- Title: **"Open-source licenses"** — Lora 26px/500 `#2C3229`.
- Sub 12.5px `#848A7E` line-height 1.5: **"Safer Yes itself is proprietary, but it stands on
  open-source shoulders. 214 packages in all — a sample below."**
- White card (radius 18, shadow `0 1px 4px rgba(44,50,41,.05)`, overflow hidden) with a row per
  `{{ pkgList }}` entry: `display:flex;justify-content:space-between;align-items:center;padding:12px 16px;border-bottom:1px solid #EEF0E9;cursor:pointer` —
  left `{{ p.n }}` 13.5px `#2C3229`, right `{{ p.l }} ›` 12px `#848A7E`.

`pkgList` (verbatim): Flutter · BSD-3, sherpa-onnx · Apache-2.0, SQLCipher · BSD, onnxruntime · MIT,
flutter_bloc · MIT, provider · MIT, flutter_secure_storage · BSD-3, geolocator · MIT,
flutter_local_notifications · BSD-3, cryptography · Apache-2.0, flutter_blue_plus · BSD-3,
lottie · Apache-2.0.

---

# 6. Practice saying the safewords (`data-screen-label="Safeword practice"`)

**Visibility:** `sc-if value="{{ pwOpen2 }}"`. State machine: `pw = s.pw || ''` with steps
`'red' | 'yellow' | 'done'`; `pwIsRed/pwIsYellow/pwIsDone` are equality flags.

```js
vals.pwOpen        = set({ pw: 'red' });
vals.pwHeardRed    = set({ pw: 'yellow' });
vals.pwHeardYellow = set({ pw: 'done' });
vals.pwClose       = set({ pw: '' });
```

**Container:** `position:absolute;inset:0;background:#232B24;z-index:13;overflow-y:auto` (dark screen).

## 6.1 Step `red` (`{{ pwIsRed }}`)

Centered column (`padding:56px 28px 30px;gap:16px;text-align:center`), spacer above and below:

- `{{ pulse }}` widget (see Shared constants).
- Eyebrow: **"Practice · 1 of 2"** — 11px/700 `#848A7E`, `letter-spacing:.1em`, uppercase.
- Title: **"Say your stop word"** — Lora 24px/500 `#fff`.
- Word card: `background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.14);border-radius:18px;padding:16px 26px`.
  Inside (`inline-flex;gap:10px`): 12×12 dot `#BE5747`, then **"“Red light”"** — Lora 26px `#fff`.
- Helper 12.5px `#AEB5A8` line-height 1.55 `padding:0 8px`: **"Once at normal volume, once as a
  whisper. Saying it out loud in daylight makes it easy to reach for at midnight."**
- CTA — onClick `{{ pwHeardRed }}`:
  `width:100%;text-align:center;font-size:14.5px;font-weight:700;color:#26302A;background:#fff;border-radius:16px;padding:14px` —
  **"Simulate — word heard"**.
- Link — onClick `{{ pwClose }}`: 12px/600 `#848A7E` — **"Exit practice"**.

## 6.2 Step `yellow` (`{{ pwIsYellow }}`)

Same layout. Differences:

- Eyebrow: **"Practice · 2 of 2"**.
- Title: **"Now your slow word"**.
- Word card dot `#C1902F`, word **"“Yellow”"** (Lora 26px `#fff`).
- Progress pill: `display:flex;align-items:center;gap:7px;border:1px solid rgba(143,190,151,.4);border-radius:14px;padding:7px 14px` —
  icon `check_circle` 16px `#8FBE97` filled + text 12px `#CBD4C9`:
  **"“Red light” recognized — normal voice and whisper"**.
- CTA — onClick `{{ pwHeardYellow }}`: **"Simulate — word heard"** (same style).
- **"Exit practice"** link (same).

## 6.3 Step `done` (`{{ pwIsDone }}`)

Centered column (`gap:15px;text-align:center`), spacers:

- Success disc: 80×80 circle `rgba(143,190,151,.18)`, grid-centered; icon `check` 38px `#8FBE97` filled.
- Title: **"Both words, both volumes"** — Lora 26px/500 `#fff`.
- Body 13.5px `#AEB5A8` line-height 1.6 `padding:0 8px`: **"Recognized clearly. Sam should practice on
  their phone too — the phones listen for both your voices."**
- CTA — onClick `{{ pwClose }}`: white pill (same as above) — **"Done"**.

---

# 7. Change the safewords (`data-screen-label="Change safewords"`)

**Visibility:** `sc-if value="{{ cwOpen2 }}"`. State: `cw = s.cw || ''`, steps `'edit' | 'saved'`.

```js
vals.cwOpen = set({ cw: 'edit' });
vals.cwClose = set({ cw: '' });
vals.cwRed    = s.cwRed == null ? 'Red light' : s.cwRed;
vals.cwYellow = s.cwYellow == null ? 'Yellow' : s.cwYellow;
vals.cwRedChange    = (e) => this.setState({ cwRed: e.target.value });
vals.cwYellowChange = (e) => this.setState({ cwYellow: e.target.value });
const cwReady = (s.cwRed == null || s.cwRed.length > 1) && (s.cwYellow == null || s.cwYellow.length > 1);
vals.cwSaveBg = cwReady ? '#5E7B60' : '#C2C8BC';
vals.cwSave = () => { if (cwReady) this.setState({ cw: 'saved' }); };
vals.cwPractice = set({ cw: '', pw: 'red' });   // jumps straight into safeword practice
```

**Container:** `background:#F5F6F0;z-index:13;overflow-y:auto`.

## 7.1 Step `edit` (`{{ cwIsEdit }}`) — `padding:56px 24px 30px;gap:14px`

- Back row (onClick `{{ cwClose }}`): icon `arrow_back_ios_new` 18px + **"Safety"** (`#5E7B60` 14px/600).
- Title: **"Change your safewords"** — Lora 26px/500 `#2C3229`.
- Stop-word field group:
  - Label row (`gap:8px;margin-bottom:8px`): 10×10 dot `#BE5747` + label
    **"Stop word — ends everything"** — 13px/700 `#848A7E`, `letter-spacing:.06em`, uppercase.
  - Input `value={{ cwRed }}` `onChange={{ cwRedChange }}`:
    `width:100%;background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;padding:15px 16px;font-family:Lora,serif;font-size:18px;color:#2C3229;outline:none`.
- Slow-word field group: dot `#C1902F`, label **"Slow word — pause and check in"**, input
  `value={{ cwYellow }}` `onChange={{ cwYellowChange }}` — same input styling.
- Tips card: `background:#EDE3CF;border-radius:18px;padding:13px 16px`; text 12.5px `#4A4636`
  line-height 1.6: **"Picking good words:** two or more syllables recognize better · never something
  you'd say by accident in bed · avoid each other's names · the phones will veto words too close to
  everyday speech." (lead **"Picking good words:"** bold).
- Note 12px `#848A7E` line-height 1.5: **"Changing safewords needs both of you — Sam confirms the new
  words on their phone before they take effect."**
- CTA (after spacer) — onClick `{{ cwSave }}`:
  `text-align:center;font-size:14.5px;font-weight:700;color:#fff;background:{{ cwSaveBg }};border-radius:16px;padding:14px` —
  **"Send to Sam to confirm"**. Background `#5E7B60` when both words length > 1, else disabled `#C2C8BC`.

## 7.2 Step `saved` (`{{ cwIsSaved }}`) — centered, `padding:56px 26px 30px;gap:15px`

- Icon disc: 76×76 circle `#E7EEE4`; icon `forward_to_inbox` 34px `#55875D` filled.
- Title: **"Sent to Sam"** — Lora 25px/500 `#2C3229`.
- Body 13.5px `#848A7E` line-height 1.6 `padding:0 8px`:
  **"“{{ cwRed }}” and “{{ cwYellow }}” take effect once Sam confirms — and after you've each
  practiced them out loud once, so the phones learn the new sounds."**
- CTA — onClick `{{ cwPractice }}` (= `set({ cw: '', pw: 'red' })`):
  green pill `color:#fff;background:#5E7B60;border-radius:16px;padding:14px;font-size:14.5px;font-weight:700` —
  **"Practice them now"**.
- Link — onClick `{{ cwClose }}`: 13px/600 `#848A7E` `padding:2px` — **"Later"**.

---

# 8. Bystander button pairing (`data-screen-label="Bystander button"`)

**Visibility:** `sc-if value="{{ bbOpen2 }}"`. State: `bb = s.bb || ''`, steps
`'intro' | 'found' | 'done' | 'order' | 'ordered'`.

```js
vals.bbOpen    = set({ bb: 'intro' });
vals.bbScan    = set({ bb: 'found' });
vals.bbConnect = set({ bb: 'done', bbOn: true });
vals.bbClose   = set({ bb: '' });
vals.bbOrder   = set({ bb: 'order' });
vals.bbPay     = set({ bb: 'ordered', bbOrdered: true });
vals.bbOn = !!s.bbOn; vals.bbOff = !s.bbOn;
vals.bbRowSub = s.bbOn
  ? 'Safer Yes #A4F2 · under the pillow · 92% battery'
  : s.bbOrdered
    ? 'On the way — arrives Mon, Jul 8 · pair it then'
    : 'Flic — press anytime for silent help · $30 in-app';
```

**Container:** `background:#F5F6F0;z-index:13;overflow-y:auto`.

## 8.1 Step `intro` (`{{ bbIsIntro }}`) — `padding:56px 24px 30px;gap:14px`

- Back row (onClick `{{ bbClose }}`): `arrow_back_ios_new` 18px + **"Safety"**.
- Title: **"Bystander button"** — Lora 26px/500 `#2C3229`.
- Button illustration (centered, `padding:8px 0`): 88×88 circle `#26302A` with
  `box-shadow:0 8px 20px rgba(38,48,42,.3)`, containing a 56×56 circle `#3A463C` with
  `border:2px solid rgba(255,255,255,.15)`.
- Body 13.5px `#848A7E` line-height 1.6 centered `padding:0 8px`: **"A physical button for when
  speaking isn't possible — under the pillow, on the nightstand, anywhere in reach. It works even if
  your phone is across the room."**
- "What each press means" card: `background:#fff;border-radius:20px;padding:15px 18px;box-shadow:0 1px 4px rgba(44,50,41,.05)`:
  - Header: **"What each press means"** — 12px/700 `#848A7E`, `letter-spacing:.06em`, uppercase,
    `margin-bottom:9px`.
  - Row 1 (`gap:10px;padding:5px 0`): 10×10 dot `#C1902F` + 13.5px `#2C3229`:
    **"Single press** — yellow: pause and check in" (bold "Single press").
  - Row 2: 10×10 dot `#BE5747` + **"Double press** — red: everything stops".
  - Row 3: icon `sos` 16px `#BE5747` filled + **"Press & hold** — silent SOS, exactly like the red button".
- CTA (after spacer) — onClick `{{ bbScan }}`: green pill
  (`color:#fff;background:#5E7B60;border-radius:16px;padding:14px;font-size:14.5px;font-weight:700;display:flex;...;gap:8px`)
  with icon `bluetooth_searching` 20px — **"Scan for buttons"**.
- Link — onClick `{{ bbOrder }}`: 13px/600 `#5E7B60` `padding:2px` —
  **"Don't have one? Order a button — $30, shipped"**.

## 8.2 Step `order` (`{{ bbIsOrder }}`)

- Back row (onClick `{{ bbOpen }}` → returns to intro): `arrow_back_ios_new` + **"Back"**.
- Title: **"Order a button"** — Lora 26px/500 `#2C3229`.
- Product card (`background:#fff;border-radius:20px;padding:18px;box-shadow:0 1px 4px rgba(44,50,41,.05);display:flex;gap:14px;align-items:center`):
  - Illustration: 64×64 circle `#26302A` containing 40×40 circle `#3A463C` border
    `2px solid rgba(255,255,255,.15)`.
  - Name: **"Safer Yes Bystander Button"** — 15px/700 `#2C3229`.
  - Specs 12px `#848A7E` line-height 1.45: **"Works offline over Bluetooth · 2-year battery · sweat-
    and splash-resistant (IP44 — not for underwater)"**.
  - Price: **"$30"** — Lora 20px `#2C3229`, followed by **"· free shipping"** in Albert Sans 12px `#848A7E`.
- Ship-to card (`background:#fff;border-radius:20px;padding:15px 18px;` same shadow):
  - Header row (space-between): **"Ship to"** (12px/700 `#848A7E` uppercase `letter-spacing:.06em`)
    and **"Edit"** (12.5px/600 `#5E7B60`, cursor pointer, no handler wired).
  - **"Jess Chen"** — 14px/600 `#2C3229`, `margin-top:8px`.
  - **"123 Alder Street, Apt 4B\nBoca Raton, FL 33432"** — 13px `#848A7E`, line-height 1.5.
- Privacy note 11.5px `#848A7E` line-height 1.5 `padding:0 4px`: **"Ships in plain packaging —
  nothing on the box says what's inside. The charge appears as \"LL Hardware.\""**
- CTA (after spacer) — onClick `{{ bbPay }}`:
  `text-align:center;font-size:15px;font-weight:700;color:#fff;background:#1A1A1A;border-radius:16px;padding:15px;...gap:8px`
  with icon `wallet` 20px — **"Pay $30 — Apple Pay / Google Pay"**.

## 8.3 Step `ordered` (`{{ bbIsOrdered }}`) — centered success

- Icon disc: 80×80 circle `#E7EEE4`; icon `local_shipping` 38px `#55875D` filled.
- Title: **"On its way"** — Lora 25px/500 `#2C3229`.
- Body 13.5px `#848A7E` line-height 1.6: **"Arrives **Monday, Jul 8** in plain packaging. When it
  lands, come back here and tap Scan — pairing takes ten seconds. Receipt sent to jess@example.com."**
  ("Monday, Jul 8" is bold.)
- CTA — onClick `{{ bbClose }}`: green pill — **"Done"**.

## 8.4 Step `found` (`{{ bbIsFound }}`)

- Back row (onClick `{{ bbOpen }}`): **"Back"**.
- Title: **"Found one"** — Lora 26px/500 `#2C3229`.
- Device card: `background:#fff;border:1.5px solid #5E7B60;border-radius:20px;padding:16px 18px;display:flex;align-items:center;gap:12px;box-shadow:0 3px 12px rgba(94,123,96,.14)`:
  - Illustration: 44×44 circle `#26302A` containing 26×26 circle `#3A463C`.
  - Name: **"Safer Yes button #A4F2"** — 15px/700 `#2C3229`.
  - Sub: **"Flic 2 · 92% battery · very close"** — 12px `#848A7E`.
  - Trailing status: 8×8 dot `#55875D` + **"In range"** 12px/600 `#55875D`.
- Helper 12.5px `#848A7E` line-height 1.55: **"Press the button once now to prove it's yours — that
  press won't trigger anything during setup."**
- CTA (after spacer) — onClick `{{ bbConnect }}` (= `set({ bb: 'done', bbOn: true })`): green pill —
  **"Simulate press — connect"**.

## 8.5 Step `done` (`{{ bbIsDone }}`) — centered success

- Icon disc: 80×80 circle `#E7EEE4`; icon `check_circle` 38px `#55875D` filled.
- Title: **"Button connected"** — Lora 25px/500 `#2C3229`.
- Body 13.5px `#848A7E` line-height 1.6: **"Safer Yes #A4F2 is armed whenever a session is listening.
  Put it where a hand would naturally fall — under the pillow beats the nightstand. Test it during
  your next drill."**
- CTA — onClick `{{ bbClose }}`: green pill — **"Done"**.

---

# 9. The STI conversation (`data-screen-label="STI conversation"`)

**Visibility:** `sc-if value="{{ stiOpen2 }}"` — `sti = s.sti || ''`; `stiOpen2 = !!sti`.
**Step values:** `'intro' | 'mine' | 'verify' | 'share' | 'talk' | 'satisfy' | 'finish'`
(flags `stiIntro/stiMine/stiShare/stiTalk/stiSatisfy/stiFinish` generated by equality; `stiVerifyScreen = sti === 'verify'`).

Navigation handlers (verbatim):

```js
vals.stiOpen     = set({ sti: 'intro' });
vals.stiClose    = set({ sti: '' });
vals.stiToMine   = set({ sti: 'mine' });
vals.stiToShare  = set({ sti: 'share' });
vals.stiToTalk   = set({ sti: 'talk' });
vals.stiToFinish = set({ sti: 'finish' });
vals.stiToSatisfy = set({ sti: 'satisfy' });
vals.satSealTap  = set({ sti: 'finish' });        // only surfaced when both say yes
vals.stiComplete = set({ sti: '', stiDone: true });
vals.stiDone = !!s.stiDone; vals.stiNotDone = !s.stiDone;
vals.stiHomePrompt = paired && !s.stiDone;
```

**Container:** `position:absolute;inset:0;background:#F5F6F0;z-index:13;overflow-y:auto`. Each step
fills `min-height:100%` with `padding:56px 24px 30px` (finish uses `56px 26px 30px`; talk gap is 13px,
others 14–15px).

## 9.1 Step `intro` (`{{ stiIntro }}`) — see screenshot 11-sti-conversation.png

- Back row (onClick `{{ stiClose }}`): `arrow_back_ios_new` 18px + **"Partner"** (`#5E7B60` 14px/600).
- Title: **"The STI conversation"** — Lora 26px/500 `#2C3229`.
- Intro 13.5px `#848A7E` line-height 1.6: **"The talk everyone dreads, made ten minutes long and once
  ever. You each answer privately, share only what you choose, then talk it through with a little help."**
- Steps card (`background:#fff;border-radius:20px;padding:16px 18px;box-shadow:0 1px 4px rgba(44,50,41,.05)`),
  three rows each `display:flex;gap:11px;align-items:center;padding:6px 0` with a numbered disc
  (24×24 circle `#E7EEE4`, 12px/800 `#5E7B60`) and 13.5px `#2C3229` text:
  1. **"Your status, answered privately — Sam does the same on their phone"**
  2. **"Choose how much to share — full results, dates only, or just talk"**
  3. **"Talk, with three gentle prompts to carry you through it"**
- Legal/limits banner: `background:#F3EAD3;border-radius:16px;padding:13px 15px;display:flex;gap:10px;align-items:flex-start` —
  icon `balance` 20px `#8A6A2C` `margin-top:1px`; text 12px `#6C6249` line-height 1.55:
  **"Safer Yes can't certify anyone is STI-free. What we can attest is that **dated lab results exist
  for each major panel**. Kept-up, negative testing lets you place reasonable confidence in the
  provider, the testing process, and each other's word — it is not a medical clearance."**
- Privacy dark card: `background:#26302A;border-radius:16px;padding:12px 15px`; text 12px `#CBD4C9`
  line-height 1.55: **"Answers are encrypted on your phone. Sam never sees more than the sharing
  level you pick — and neither does anyone else, ever."**
- CTA (after spacer) — onClick `{{ stiToMine }}`: green pill
  (`14.5px/700 #fff` on `#5E7B60`, radius 16, padding 14) — **"Start — about 10 minutes"**.

## 9.2 Step `mine` (`{{ stiMine }}`) — "Your status — private for now"

- Back row (onClick `{{ stiOpen }}` → back to intro): **"Back"**.
- Title: **"Your status — private for now"** — Lora 25px/500 `#2C3229`.

### Last full STI panel chips

Section label: **"Last full STI panel"** — 13px/700 `#848A7E`, `letter-spacing:.06em`, uppercase,
`margin-bottom:9px`. Chips wrap (`display:flex;gap:8px;flex-wrap:wrap`), each
`font-size:13px;font-weight:700;border-radius:14px;padding:11px 15px;cursor:pointer`:

- **"Within 3 months"** — onClick `{{ ltRecentTap }}` = `set({ lt: 'Recent' })`
- **"Within a year"** — `{{ ltYearTap }}` = `set({ lt: 'Year' })`
- **"Longer ago"** — `{{ ltLongerTap }}` = `set({ lt: 'Longer' })`
- **"Never tested"** — `{{ ltNeverTap }}` = `set({ lt: 'Never' })`

Chip styling: `chip2(on) = { bg: on ? '#5E7B60' : '#E7EEE4', color: on ? '#fff' : '#5E7B60' }`.

### Since that test

Section label: **"Since that test"** (same label style). Two half-width chips
(`flex:1;text-align:center;...;padding:11px 12px`, same chip2 colors):

- **"Celibate since"** — onClick `{{ celYesTap }}` = `set({ cel: 'yes' })`
- **"I've had partners"** — `{{ celNoTap }}` = `set({ cel: 'no' })`

### `{{ celNo }}` warning banner (only when `cel === 'no'`)

`background:#F3EAD3;border-radius:16px;padding:13px 15px;display:flex;gap:10px;align-items:flex-start` —
icon `event_repeat` 20px `#8A6A2C`; text 12.5px `#6C6249` line-height 1.5:
**"Then that panel may not reflect today. Please **get tested again and update this before your first
Safer Yes session** — it's the honest thing, and it protects you both."**

### Verify card — not yet verified (`{{ stiNotVer }}`, i.e. `vcount === 0`)

onClick `{{ stiVerify }}`. Card: `background:#fff;border:1.5px solid #E8EBE3;border-radius:18px;padding:14px 16px;display:flex;gap:12px;align-items:center;cursor:pointer`:

- Icon `verified` 22px `#5E7B60` (unfilled).
- Title: **"Verify from my medical records"** — 14px/700 `#2C3229`.
- Sub 12px `#848A7E` line-height 1.45: **"Pull results from {{ healthAppName }} — or upload a lab
  report if they're not in there. \"Verified\" carries more weight than \"self-reported.\""**
- `chevron_right` 20px `#AEB5A8`.

`healthAppName` = `'CommonHealth'` on Android, `'Apple Health'` on iOS.

`stiVerify` handler: `() => this.setState(st => ({ sti: 'verify', hv: (st.panels && Object.keys(st.panels).length) ? 'panel' : '' }))`
— jumps straight to the panel summary if anything is already imported.

### Verify card — verified state (`{{ stiVer }}`, `vcount > 0`)

Same layout, onClick `{{ stiVerify }}`; dynamic styling:

```js
vals.stiVerTitle = panelHasMissing ? 'Verified — with gaps' : 'Verified status';
vals.stiVerSummary = panelAllDone
  ? ('All ' + PANELS.length + ' panels verified · Apr 18')
  : (vcount + ' of ' + PANELS.length + ' verified · ' + missingLabels.join(', ') + ' not on file');
vals.stiVerCardBg     = panelHasMissing ? '#FBF3E2' : '#E9F1E9';
vals.stiVerCardBorder = panelHasMissing ? '#E6C983' : '#55875D';
vals.stiVerIcon       = panelHasMissing ? 'gpp_maybe' : 'verified';   // shown filled
vals.stiVerIconColor  = panelHasMissing ? '#C1902F' : '#55875D';
```

### Testing help

- Note 12px `#848A7E` line-height 1.5: **"Never tested? No shame — we'll point you to clinics and
  at-home options, and you can finish this after."**
- "See testing options" row — onClick `{{ panelOpenFn }}`:
  `display:flex;align-items:center;gap:8px;background:#E7EEE4;border-radius:14px;padding:12px 14px;cursor:pointer` —
  icon `travel_explore` 20px `#5E7B60`; text **"See testing options"** 13px/600 `#5E7B60`;
  `chevron_right` 19px `#8FA890`.
- If `{{ apptBooked }}`: booked chip — onClick `{{ panelOpenFn }}`:
  `background:#EAF1FA;border-radius:14px;padding:12px 14px;gap:9px` — icon `event_available` 20px
  `#3F6FA8` filled; title **"Test booked · {{ apptDate }}"** 13px/700 `#2C3229`; sub
  `{{ apptStatusLine }}` 11.5px `#5A6B80` ("Sam has been notified" / "Tap to let Sam know");
  `chevron_right` 19px `#8FA6C0`.

### Continue

onClick `{{ stiMineNext }}`: pill `14.5px/700 #fff`, radius 16, padding 14, background
`{{ stiMineBg }}` = `(lt && cel) ? '#5E7B60' : '#C2C8BC'` — **"Continue"**.
Handler: `() => { if (this.state.lt && this.state.cel) this.setState({ sti: 'share' }); }` —
gated on both questions being answered.

## 9.3 Step `verify` (`{{ stiVerifyScreen }}`) — "Pull from your health records"

- Back row (onClick `{{ stiToMine }}`): **"Back"**.
- Title: **"Pull from your health records"** — Lora 25px/500 `#2C3229`.

Sub-state machine `hv = s.hv || ''`: `'' (idle) | 'connect' | 'upload' (pick) | 'parsing' | 'panel'`.

```js
vals.hvIdle = hv === '';
vals.hvSearch = () => this.hvHealthImport();
vals.hvUpload = set({ hv: 'upload' });
vals.hvSelfReport = set({ sti: 'mine' });
vals.hvIsPick = hv === 'upload'; vals.hvIsParsing = hv === 'parsing'; vals.hvIsPanel = hv === 'panel';
vals.hvFile = s.hvFile || '';
vals.hvPickFiles = () => this.hvChoose('files');
vals.hvPickPhotos = () => this.hvChoose('photos');
vals.hvPickPortal = () => this.hvChoose('portal');
vals.hvUsePanel = set({ sti: 'mine' });
vals.hvConnect = set({ hv: 'connect' }); vals.hvIsConnect = hv === 'connect';
```

Simulation helpers:

- `hvHealthImport()`: imports `hiv, ct, gc, syph` as `{ src: healthAppName, date: 'Apr 18', kind: 'records' }`,
  then `hv: 'panel'` (health apps typically carry only part of a panel — import what's there, flag the rest).
- `hvChoose(kind)`: sets `hv: 'parsing'` with `hvFile` from
  `{ files: 'LabCorp_STI_Panel_Apr18.pdf', photos: 'IMG_4821_lab.jpg', portal: 'MyChart_Results_Apr18.pdf' }`;
  after 1600 ms merges `hiv, ct, gc, syph, hepb, hepc, trich` (everything except herpes/HSV) as
  `{ src: hvFile, date: 'Apr 18', kind: 'document' }` where not already present, then `hv: 'panel'`.

### 9.3.1 `{{ hvIdle }}`

- Intro 13.5px `#848A7E` line-height 1.6: **"We'll look for a recent STI panel in
  {{ healthAppName }}. If it's there, it imports as **verified** — nothing leaves your phone."**
- Health-app card (`background:#fff;border-radius:18px;padding:15px 16px;box-shadow:0 1px 4px rgba(44,50,41,.05);display:flex;gap:12px;align-items:center`):
  icon `health_and_safety` 24px `#5E7B60`; title `{{ healthAppName }}` 14px/700 `#2C3229`; sub
  **"Read-only access to your lab results"** 12px `#848A7E`.
- "Not connected yet?" card — onClick `{{ hvConnect }}`:
  `background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;padding:13px 15px;...gap:11px` —
  icon `link` 22px `#5E7B60`; title **"Not connected yet?"** 14px/700; sub
  **"Set up lab-result sharing with {{ healthAppName }}"** 12px `#848A7E`; `chevron_right` 20px `#AEB5A8`.
- "Haven't been tested?" card — onClick `{{ panelOpenFn }}` (same card style):
  icon `event_available` 22px `#5E7B60`; title **"Haven't been tested?"**; sub
  **"See testing options, log your visit — then let Sam know"**; `chevron_right`.
- CTA (after spacer) — onClick `{{ hvSearch }}`: green pill — **"Search {{ healthAppName }}"**.
- Link — onClick `{{ hvUpload }}`: 13.5px/600 `#5E7B60` `padding:4px` —
  **"Or upload a lab report instead"**.

### 9.3.2 `{{ hvIsConnect }}`

- Intro 13.5px `#848A7E` line-height 1.6: **"Most labs and clinics can send results straight to
  {{ healthAppName }}. Set it up once and future panels — including past ones — import automatically."**
- Steps card (`background:#fff;border-radius:18px;padding:16px 18px;` shadow, column gap 14). Three
  numbered rows (24×24 circle `#5E7B60`, white 13px/700 number; text 13px `#2C3229` line-height 1.5):
  1. **"Open **{{ healthAppName }}** and go to health records — add a provider or connect an account"**
  2. **"Search for your lab or portal — **LabCorp, Quest, MyChart**, or your clinic / campus health center"**
  3. **"Sign in to link it — results flow in automatically, then come back and search"**
- Info banner (`background:#E7EEE4;border-radius:14px;padding:11px 14px;gap:9px`): icon `info` 18px
  `#5E7B60`; text 12px `#3E4A3F` line-height 1.5: **"{{ connectProviderText }} Can't find your lab?
  Not every one supports it — you can still upload a PDF."**
  - `connectProviderText` = Android: `'CommonHealth connects to thousands of US clinics, labs, and health systems.'`
    / iOS: `'Health Records works with most US hospitals, labs, and patient portals.'`
- CTA — onClick `{{ hvSearch }}`: green pill — **"I've connected it — search again"**.
- Link — onClick `{{ hvUpload }}`: **"Upload a report instead"**.

### 9.3.3 `{{ hvIsPick }}` (hv === 'upload')

- Intro 13.5px `#848A7E` line-height 1.6: **"Choose the lab report — a PDF from your clinic's portal
  or MyChart, or a photo of your results. It's read on your phone; the file itself never leaves it."**
- Three source cards (column, gap 10; each `background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;padding:14px 16px;gap:12px`,
  leading icon 23px `#5E7B60`, title 14px/700, sub 12px `#848A7E`, trailing `chevron_right` 20px `#AEB5A8`):

| onClick | icon | title | sub |
|---|---|---|---|
| `{{ hvPickPortal }}` | `picture_as_pdf` | Choose a PDF | From Files, MyChart, or your patient portal |
| `{{ hvPickPhotos }}` | `photo_library` | Choose a photo | A picture of your printed or on-screen results |
| `{{ hvPickFiles }}` | `folder_open` | Browse Files | iCloud Drive, Google Drive, Downloads |

- Privacy banner (`#E7EEE4`, radius 14, padding 11px 14px): icon `lock` 18px `#5E7B60`; text 12px
  `#3E4A3F`: **"Safer Yes reads the panel names and dates to mark you verified, then discards the
  document. It's never uploaded or shared."**

### 9.3.4 `{{ hvIsParsing }}`

Centered between spacers (`gap:16px;padding:20px 0`):

- Spinner: 52×52 circle, `border:4px solid #E3E8DE;border-top-color:#5E7B60;animation:swSpin .9s linear infinite`.
- **"Reading your report"** — 15px/700 `#2C3229`; below it `{{ hvFile }}` — 12.5px `#848A7E`, `margin-top:3px`.

### 9.3.5 `{{ hvIsPanel }}` — the panel summary

**Panel model.** Eight major panels:

```js
const PANELS = [
  ['hiv','HIV'], ['ct','Chlamydia'], ['gc','Gonorrhea'], ['syph','Syphilis'],
  ['hepb','Hepatitis B'], ['hepc','Hepatitis C'], ['hsv','Herpes (HSV)'], ['trich','Trichomoniasis'],
];
```

Per-row derived data (`panelRows`):

```js
ok: !!e,
statusShort: e ? 'Negative' : 'Not on file',
status: e ? ('Negative · ' + e.date) : 'Not on file',
sourceLabel: e ? (isDoc ? 'From uploaded report' : ('From records · ' + e.src)) : 'No result on file',
sourceIcon: e ? (isDoc ? 'description' : 'verified_user') : 'help_outline',
sourceColor: e ? (isDoc ? '#9A7B3C' : '#55875D') : '#AEB5A8',
icon: e ? 'check_circle' : 'error_outline',
color: e ? '#55875D' : '#C1902F',
```

Provenance badge (`prov` = 'records' if only records-sourced, 'document' if only uploads, 'mixed', or 'none'):

```js
provBadgeLabel: 'Verified from records' | 'From a document you uploaded' | 'Records + uploaded report' | '';
provBadgeIcon:  prov === 'document' ? 'description' : 'verified_user';
provBadgeColor: prov === 'document' ? '#9A7B3C' : '#55875D';
provBadgeBg:    prov === 'document' ? '#F6EFDF' : '#E4EEE3';
provNote: 'Pulled directly from your health records — signed by the lab, not typed in.'   // records
        | 'Read from a report you uploaded. Sam sees it came from a document, not a verified feed.'  // document
        | nRecords + ' from records, ' + nDocs + ' from an uploaded report.'               // mixed
panelVerifiedN = vcount;  panelTotalN = 8;  panelAllDone = vcount === 8;
panelHasMissing = vcount > 0 && vcount < 8;
panelMissingText = missingLabels.join(', ');
panelMissingAre = missingLabels.length === 1 ? "isn't" : "aren't";
```

Layout:

- Header row (gap 11px): icon `task_alt` 24px `#55875D` filled + **"{{ panelVerifiedN }} of
  {{ panelTotalN }} panels verified"** — 15px/700 `#2C3229`.
- Provenance badge: `background:{{ provBadgeBg }};border-radius:14px;padding:11px 14px;gap:10px` —
  icon `{{ provBadgeIcon }}` 19px `{{ provBadgeColor }}` filled; label `{{ provBadgeLabel }}`
  13px/700 `{{ provBadgeColor }}`; note `{{ provNote }}` 12px `#6C6249` line-height 1.5 `margin-top:2px`.
- If `{{ panelHasMissing }}`: warning card `background:#FBF3E2;border-radius:16px;padding:13px 15px;gap:10px` —
  icon `error_outline` 20px `#C1902F`; text 12.5px `#6C6249` line-height 1.5:
  **"{{ panelMissingText }}** {{ panelMissingAre }} on file. Add a report to verify — or leave them,
  and Sam will see exactly which are missing." (missing list bold).
- Panel list card (`background:#fff;border-radius:18px;padding:6px 16px;` shadow). Row per
  `{{ panelRows }}`: `display:flex;align-items:center;gap:11px;padding:10px 0;border-bottom:1px solid #F0F1EC` —
  status icon `{{ row.icon }}` 20px `{{ row.color }}`; label `{{ row.label }}` 13.5px/600 `#2C3229`;
  source line: `{{ row.sourceIcon }}` 13px + `{{ row.sourceLabel }}` 11px in `{{ row.sourceColor }}`;
  trailing `{{ row.statusShort }}` 12px/600 `{{ row.color }}`.
- If `{{ panelHasMissing }}`: secondary button — onClick `{{ hvUpload }}`:
  `text-align:center;font-size:13.5px;font-weight:700;color:#5E7B60;background:#E7EEE4;border-radius:16px;padding:13px;...gap:8px` with icon `upload_file` 20px —
  **"Add missing from a report"**.
- CTA (after spacer) — onClick `{{ hvUsePanel }}` (= `set({ sti: 'mine' })`): green pill —
  **"Use these results"**.

## 9.4 Step `share` (`{{ stiShare }}`) — "How much to share?"

- Back row (onClick `{{ stiToMine }}`): **"Back"**.
- Title: **"How much to share?"** — Lora 25px/500 `#2C3229`.
- Sub 13px `#848A7E` line-height 1.55: **"Sam picks their own level — you might choose differently,
  and that's fine."**

Three level cards, each `border-radius:18px;padding:14px 16px;cursor:pointer` with dynamic
`background:{{ sh*Bg }}`; title 14px/700 `{{ sh*Color }}`; sub 12px same color at `opacity:.75`,
`margin-top:2px`. Selection uses `chip2` (`selected: bg #5E7B60 / text #fff`; idle: bg `#E7EEE4` /
text `#5E7B60`). Taps: `shFullTap` = `set({ sh: 'Full' })`, `shDateTap` = `set({ sh: 'Date' })`,
`shVerbalTap` = `set({ sh: 'Verbal' })`.

| title | sub |
|---|---|
| **Full results** | Sam sees the panel — dates, results, verification |
| **Tested-date only** | Sam sees when and whether it was verified — not the details |
| **We'll just talk** | Nothing shared in-app — the conversation is the disclosure |

- Continue (after spacer) — onClick `{{ stiShareNext }}`: pill with background
  `{{ stiShareBg }}` = `sh ? '#5E7B60' : '#C2C8BC'` — **"Continue"**.
  Handler: `() => { if (this.state.sh) this.setState({ sti: 'talk' }); }`.

## 9.5 Step `talk` (`{{ stiTalk }}`) — "Now talk — phones down"

Column gap 13px.

- Back row (onClick `{{ stiToShare }}`): **"Back"**.
- Title: **"Now talk — phones down"** — Lora 25px/500 `#2C3229`.
- Sub 13px `#848A7E` line-height 1.55: **"Three prompts, in order. Take turns, no interrupting, and
  let the awkward parts be awkward — they pass."**

Three prompt cards, each `background:#fff;border-radius:20px;padding:17px;box-shadow:0 1px 4px rgba(44,50,41,.05)`;
eyebrow 11px/700 uppercase `letter-spacing:.06em`; prompt Lora 17px `#2C3229` `margin-top:6px` line-height 1.4:

| eyebrow | eyebrow color | prompt |
|---|---|---|
| START HERE | `#C79A4B` | “When were we each last tested — and how did that panel go?” |
| THEN | `#5E7B60` | “What does protection mean for us, given what we just shared?” |
| AND A PROMISE | `#8A6A2C` | “If anything ever changes for either of us, how do we want to tell each other?” |

- CTA (after spacer) — onClick `{{ stiToSatisfy }}` (= `set({ sti: 'satisfy' })`): green pill —
  **"We talked it through"**.

## 9.6 Step `satisfy` (`{{ stiSatisfy }}`) — the mutual-satisfaction gate

Design intent (comment, verbatim): *"Each partner must actively say they're satisfied with the
testing they saw — or flag that they want more testing first, which holds the topic open. The talk
leads here; the topic can't complete until both say yes."*

- Back row (onClick `{{ stiToTalk }}`): **"Back"**.
- Title: **"Are you each satisfied?"** — Lora 25px/500 `#2C3229`.
- Sub 13.5px `#848A7E` line-height 1.6: **"Now that you've each seen what the other shared, you both
  say so — in your own words, on your own phone. Either of you can ask for more testing first; the
  topic waits until you're both comfortable."**

### Gate state & logic (verbatim)

```js
const satYou = s.satYou || '';   // '' | 'yes' | 'more'
const satSam = s.satSam || '';   // '' | 'yes' | 'more' (the other phone)
vals.satYouYesTap  = set({ satYou: 'yes' });
vals.satYouMoreTap = set({ satYou: 'more' });
vals.satSamYesTap  = set({ satSam: 'yes' });
vals.satSamMoreTap = set({ satSam: 'more' });
const satChip = (active, tone) => active
  ? (tone === 'more' ? { bg: '#FBF3E2', color: '#B07D1E', bd: '#E6CE97' }
                     : { bg: '#E7EEE4', color: '#3E6B45', bd: '#B9CDB6' })
  : { bg: '#fff', color: '#7A8175', bd: '#E4E8DE' };
// per person: sat{You|Sam}{Yes|More}{Bg|Color|Bd}, sat{You|Sam}Answered = !!v
vals.satBothAnswered = !!satYou && !!satSam;
vals.satBothYes   = satYou === 'yes' && satSam === 'yes';
vals.satNeedsMore = satYou === 'more' || satSam === 'more';
vals.satWaiting   = !(satYou === 'yes' && satSam === 'yes') && !(satYou === 'more' || satSam === 'more');
vals.satMoreWho = satYou === 'more' && satSam === 'more' ? 'You both'
  : satYou === 'more' ? 'You' : satSam === 'more' ? 'Sam' : '';
vals.satMoreVerb = (satYou === 'more' && satSam === 'more') ? 'want' : (satYou === 'more' ? 'want' : 'wants');
```

Notes: `satNeedsMore` fires as soon as EITHER answers "more" (even before the other answers);
`satBothYes` requires both explicit yeses; `satWaiting` covers everything else (nobody answered, or
one yes pending). Selecting the other chip simply overwrites the value — answers are freely changeable.

### "You" card (person card, `background:#fff;border-radius:20px;padding:15px 16px;` shadow)

- Header row (gap 11, `margin-bottom:12px`): avatar 38×38 circle `#5E7B60`, white **"J"** 15px/600;
  name **"You"** 14.5px/700 `#2C3229`; sub **"On the testing Sam shared"** 12px `#848A7E`.
  If `{{ satYouAnswered }}`: trailing icon `check_circle` 20px `#8FA890` filled.
- Answer chips (`display:flex;gap:9px`), each
  `flex:1;text-align:center;font-size:13px;font-weight:700;border:1.5px solid {{ bd }};border-radius:13px;padding:11px 10px;line-height:1.3`
  with dynamic bg/color/bd per `satChip`:
  - **"I'm satisfied"** — onClick `{{ satYouYesTap }}`.
  - **"More testing first"** — onClick `{{ satYouMoreTap }}`.

### "Sam" card (same card style)

- Avatar 38×38 circle `#C79A4B`, white **"S"**; name **"Sam"**; sub **"On the testing you shared"**.
  If `{{ satSamAnswered }}`: trailing `check_circle` 20px `#8FA890` filled.
- Chips: **"Satisfied"** — onClick `{{ satSamYesTap }}`; **"More testing first"** — onClick
  `{{ satSamMoreTap }}` (simulation of the other phone).
- Footnote 11px `#AEB5A8` `margin-top:9px` line-height 1.4: **"Sam answers on their own phone —
  shown here so you can see where you both stand."**

### Outcome card — `{{ satNeedsMore }}`

`background:#FBF3E2;border-radius:18px;padding:15px 16px;display:flex;flex-direction:column;gap:12px`:

- Row (gap 10): icon `pending_actions` 21px `#B07D1E` `margin-top:1px`; text 13px `#6C6249`
  line-height 1.55: **"{{ satMoreWho }} {{ satMoreVerb }} more testing before this is settled — and
  that's completely okay. The topic stays open, no session starts on it, and nobody's rushed. Book a
  panel and pick this back up once results are in."**
  (Renders e.g. "You want…", "Sam wants…", "You both want…".)
- Inner action row — onClick `{{ panelOpenFn }}`:
  `background:#fff;border-radius:13px;padding:12px 14px;gap:9px` — icon `travel_explore` 20px
  `#5E7B60`; **"See testing options"** 13px/700 `#2C3229`; `chevron_right` 19px `#AEB5A8`.

### Footer (after `flex:1;min-height:8px` spacer) — exactly one of three

- `{{ satBothYes }}`: CTA — onClick `{{ satSealTap }}` (= `set({ sti: 'finish' })`):
  `text-align:center;font-size:14.5px;font-weight:700;color:#fff;background:#55875D;border-radius:16px;padding:14px` —
  **"You're both satisfied — continue"**.
- `{{ satNeedsMore }}`: button — onClick `{{ stiClose }}` (= `set({ sti: '' })`):
  `font-size:14px;font-weight:700;color:#8A6A2C;background:#F3EAD3;border-radius:16px;padding:13px` —
  **"Save & come back after testing"**. (Topic remains incomplete; `stiDone` is NOT set.)
- `{{ satWaiting }}`: static pill (no onClick):
  `font-size:13.5px;font-weight:600;color:#AEB5A8;background:#F0F1EC;border-radius:16px;padding:14px` —
  **"Waiting on both of you to answer"**.

## 9.7 Step `finish` (`{{ stiFinish }}`) — sealed

Centered column (`padding:56px 26px 30px;gap:15px;text-align:center`), spacers top/bottom:

- Interlocked avatars (`display:flex;justify-content:center`): two 92×92 circles with
  `border:4px solid #55875D;background:#fff`, grid-centered; first contains 64×64 circle `#5E7B60`
  white **"J"** 24px/600; second (overlapping, `margin-left:-16px`) contains 64×64 circle `#C79A4B`
  white `{{ pInit }}` ("S" when paired, else "P").
- Title (with line break): **"The talk everyone dreads —\ndone, once, forever"** — Lora 25px/500 `#2C3229`.
- Body 13.5px `#848A7E` line-height 1.6 `padding:0 8px`: **"You both said you're satisfied with what
  you saw. Sealed to your consent record at your chosen sharing levels — it only reopens if either of
  you updates your status or asks for fresh testing."**
- Disclaimer card: `background:#F3EAD3;border-radius:14px;padding:11px 14px;font-size:11.5px;color:#6C6249;line-height:1.5;text-align:left`:
  **"This records that dated lab results were attested — not a guarantee that either of you is free
  of every STI. Keep testing on your provider's schedule."**
- CTA — onClick `{{ stiComplete }}` (= `set({ sti: '', stiDone: true })`):
  `color:#fff;background:#55875D;border-radius:16px;padding:14px;font-size:14.5px;font-weight:700` —
  **"Complete the topic"**.

---

# 10. Shared health status (`data-screen-label="Shared health status"`)

**Visibility:** `sc-if value="{{ hsOn }}"` — `vals.hsOn = !!s.hsOpen`; `hsOpenFn` =
`set({ hsOpen: true })`, `hsClose` = `set({ hsOpen: false })`.
**Container:** `background:#F5F6F0;z-index:14;overflow-y:auto`; inner `padding:56px 24px 30px;gap:14px`.

State logic:

```js
const samShare = 'Full';                    // Sam chose to share full results in this demo
const shYou = s.sh || 'Verbal';
vals.hsYouFull = shYou === 'Full'; vals.hsYouDate = shYou === 'Date'; vals.hsYouVerbal = shYou === 'Verbal';
vals.hsYouLevel = shYou === 'Full' ? 'Full results' : shYou === 'Date' ? 'Tested-date only' : 'Conversation only';
vals.hsYouCelWarn = cel === 'no';
vals.hsYouCelIcon = cel === 'no' ? 'error' : 'check_circle';
vals.hsYouCelColor = cel === 'no' ? '#C1902F' : '#55875D';
vals.hsYouCelLine = cel === 'no'
  ? 'You reported partners since your last test — retest pending'
  : 'No new partners reported since your last test';
```

- Back row (onClick `{{ hsClose }}`): `arrow_back_ios_new` 18px + **"Partner"**.
- Title: **"Shared health status"** — Lora 26px/500 `#2C3229`.
- Sub 13px `#848A7E` line-height 1.55: **"What each of you can see is set by the level you each
  chose — they can differ, and that's fine."**

## 10.1 Sam → you

Section label: **"Sam shared with you · Full results"** — 12px/700 `#848A7E`, `letter-spacing:.06em`,
uppercase, `margin-top:2px`.

Card (`background:#fff;border-radius:20px;padding:16px 18px;` shadow; column gap 12):

- Header row (gap 12): avatar 42×42 circle `#C79A4B` white **"S"** 17px/600; name **"Sam Rivera"**
  15px/600 `#2C3229`; sub **"Full panel · Apr 2, 2026"** 12px `#848A7E`. Trailing verified badge:
  `display:flex;gap:4px;background:#E9F1E9;border-radius:10px;padding:4px 9px` — icon `verified`
  15px `#55875D` filled + **"Verified"** 11px/700 `#55875D`.
- Divider `height:1px;background:#EEF0E9`.
- Result chips (`display:flex;flex-wrap:wrap;gap:7px`), each 12px `#3E4A3F` on `#F2F4EF`,
  `border-radius:10px;padding:6px 10px` — verbatim: **"HIV · neg"**, **"Chlamydia · neg"**,
  **"Gonorrhea · neg"**, **"Syphilis · neg"**, **"Hep B · neg"**, **"Hep C · neg"**,
  **"Herpes · neg"**, **"Trich · neg"**.
- Attestation row (gap 8): icon `check_circle` 18px `#55875D` + 12.5px `#3E4A3F`:
  **"Reports no new partners since testing"**.

## 10.2 You → Sam

Section label: **"You shared with Sam · {{ hsYouLevel }}"** (same style, `margin-top:6px`).

Card (same style):

- Header: avatar 42×42 circle `#5E7B60` white **"J"**; name **"You (Jess)"** 15px/600; sub
  **"This is exactly what Sam can see"** 12px `#848A7E`.
- Divider.
- **If `{{ hsYouFull }}`:**
  - Provenance badge: `background:{{ provBadgeBg }};border-radius:12px;padding:9px 12px;gap:8px;margin-bottom:8px` —
    icon `{{ provBadgeIcon }}` 17px `{{ provBadgeColor }}` filled + `{{ provBadgeLabel }}` 12px/700.
  - Panel rows (same `panelRows` as §9.3.5, slightly smaller): row `gap:10px;padding:7px 0;border-bottom:1px solid #F0F1EC`;
    status icon 18px `{{ row.color }}`; label 13px `#2C3229`; source icon 12px + label 10.5px in
    `{{ row.sourceColor }}`; trailing `{{ row.statusShort }}` 12px/600 `{{ row.color }}`.
  - If `{{ panelHasMissing }}`: note 12px `#8A6A2C` line-height 1.5 on `#FBF3E2`, radius 12,
    padding 9px 12px: **"{{ panelMissingText }}** {{ panelMissingAre }} on file — Sam sees this gap,
    so nothing's hidden."
- **If `{{ hsYouDate }}`:** 13px `#3E4A3F` line-height 1.5: **"Tested-date only — Sam sees
  **Apr 18, 2026 · verified**, not the individual results."**
- **If `{{ hsYouVerbal }}`:** 13px `#3E4A3F`: **"Conversation only — nothing is stored in-app. The
  disclosure lived in your talk."**
- Celibacy line (gap 8): icon `{{ hsYouCelIcon }}` 18px `{{ hsYouCelColor }}` + 12.5px `#3E4A3F`
  `{{ hsYouCelLine }}`.
- If `{{ apptBooked }}`: booked note on `#EAF1FA`, radius 12, padding 9px 12px, gap 8 — icon
  `event_available` 18px `#3F6FA8`; text 12.5px `#2E4A6B` line-height 1.45: **"Test booked for
  **{{ apptDate }}** — Sam can see this is on the way"**.

## 10.3 Bottom legal banner

`background:#F3EAD3;border-radius:16px;padding:13px 15px;gap:10px` — icon `balance` 20px `#8A6A2C`;
text 12px `#6C6249` line-height 1.55: **"Safer Yes doesn't certify anyone is STI-free. This shows
that **dated lab results were attested** for the major panels — HIV, chlamydia, gonorrhea, syphilis,
hepatitis B & C, herpes, and trichomoniasis. Treat it as informed confidence, not a medical clearance."**

---

# 11. Consent pulse settings (`data-screen-label="Consent pulse"`)

**Visibility:** `sc-if value="{{ cpScreenOn }}"` — `!!s.cpScreen`; `cpOpen` = `set({ cpScreen: true })`,
`cpClose` = `set({ cpScreen: false })`.
**Container:** `background:#F5F6F0;z-index:14;overflow-y:auto`; inner `padding:56px 24px 34px;gap:14px`.

State logic:

```js
const cpOn = s.cpOn !== false;          // ON by default
const cpInt = s.cpInterval || 5;
vals.cpToggle = () => this.setState((p) => ({ cpOn: p.cpOn === false ? true : false }));
vals.cpToggleBg = cpOn ? '#55875D' : '#C2C8BC';
vals.cpKnobLeft = cpOn ? '23px' : '3px';
vals.cpToggleSub = cpOn ? 'On — a soft nudge every ' + cpInt + ' min' : 'Off — turn on when you both want it';
vals.cpRowSub = cpOn ? ('On · gentle “Yes, yes” nudge every ' + cpInt + ' min') : 'Off · optional enthusiasm nudge';
vals.cpIntChip = cpInt + ' min';
vals.cpCycleInt = () => this.setState((p) => { const arr = [3, 5, 10]; const i = arr.indexOf(p.cpInterval || 5); return { cpInterval: arr[(i + 1) % arr.length] }; });
```

Layout top-to-bottom:

1. Back row (onClick `{{ cpClose }}`): `arrow_back_ios_new` 18px + **"Safety"**.
2. Header row (gap 11): icon disc 46×46 circle `#E7EEE4` with `favorite` 24px `#5E7B60` filled;
   title **"Consent pulse"** — Lora 24px/500 `#2C3229`, line-height 1.15.
3. Intro 14px `#3C4237` line-height 1.6: **"A gentle, optional invitation to keep saying yes. Every
   few minutes your phone gives one soft buzz — and if you feel like it, you say **“Yes, yes.”**
   That lifts your live score. Say nothing and nothing happens: silence is never treated as a no."**
4. FRIES banner (`background:#E7EEE4;border-radius:16px;padding:13px 15px;gap:10px`): icon
   `volunteer_activism` 20px `#5E7B60`; text 12.5px `#3E4A3F` line-height 1.5: **"The E in FRIES.**
   Consent is **Enthusiastic** — a yes that keeps being a yes. This is a recurring *invitation* to
   say it, never a demand. Withdrawal still works the way it always has: “Yellow” to pause, “Red
   light” to stop." (bold "The E in FRIES." and "Enthusiastic"; italic "invitation").
5. Toggle card — onClick `{{ cpToggle }}` (entire card is the tap target):
   `background:#fff;border-radius:18px;padding:15px 18px;` shadow; title **"Consent pulse"**
   15px/700 `#2C3229`; sub `{{ cpToggleSub }}` 12px `#848A7E`. Switch: 50×30 track,
   `border-radius:16px;background:{{ cpToggleBg }};transition:background .2s`; knob 24×24 white
   circle at `top:3px;left:{{ cpKnobLeft }}` (`23px` on / `3px` off), `transition:left .2s`,
   `box-shadow:0 1px 3px rgba(0,0,0,.2)`.
6. Interval card — onClick `{{ cpCycleInt }}` (cycles 3 → 5 → 10 → 3): same card style; icon
   `schedule` 21px `#5E7B60`; title **"How often"** 14.5px/600; sub
   **"Tap to change — 3, 5, or 10 minutes"** 12px `#848A7E`; trailing chip `{{ cpIntChip }}`
   (e.g. "5 min") — 13.5px/700 `#5E7B60` on `#E7EEE4`, radius 12, `padding:6px 13px`.
7. Section label: **"How it feels"** — 12px/700 `#848A7E`, `letter-spacing:.06em`, uppercase.
8. "How it feels" card (white, radius 18, shadow, overflow hidden). Three rows
   (`gap:12px;padding:14px 16px`, dividers `#EEF0E9` inset `margin-left:48px`); icons 20px `#8FBE97`
   filled `margin-top:1px`; titles 14px/600 `#2C3229`; subs 12px `#848A7E` line-height 1.45:

   | icon | title | sub |
   |---|---|---|
   | `vibration` | One soft buzz | A single gentle nudge on your own phone — easy to miss, easy to ignore. |
   | `trending_up` | Say “Yes, yes” → score lifts | A clear yes nudges your live enthusiasm score up. That’s the only thing it does. |
   | `favorite` | Silence is fine | Quiet just leaves the score where it is. No escalation, no second buzz, never an alarm. |

9. "Why it's built this way" dark card (`background:#26302A;border-radius:18px;padding:15px 17px`):
   header **"Why it’s built this way"** 13px/700 `#fff` `margin-bottom:8px`; three rows
   (`gap:9px`, icon `check` 17px `#8FBE97` `margin-top:1px`, text 12px `#CBD4C9` line-height 1.5):
   - **"Silence during intimacy is normal — it never counts as a no. Only “Yellow” and “Red light”
     pause or stop things."**
   - **"You both switch it on together — a shared ritual, not a test either of you sets for the other."**
   - **"Nothing is recorded — the pulse just listens for the word, live, and forgets it."**
10. CTA (after `flex:1;min-height:8px`) — onClick `{{ cpClose }}`: green pill
    (`14.5px/700 #fff` on `#5E7B60`, radius 16, padding 14) — **"Done"**.

In-session companion state (defined here, rendered on the session screen): `cpCardOn = cpOn &&
!!s.session && !s.ls7Stopped`; nudge stage `cpStage` (0 calm / 1 nudge pending); nudged colors
`bg rgba(224,193,120,.14) / border rgba(224,193,120,.4) / dot rgba(224,193,120,.22) / #E8CE9A`, calm
colors `rgba(255,255,255,.07) / rgba(255,255,255,.14) / rgba(143,190,151,.2) / #8FBE97`; titles
"A gentle nudge" / "Consent pulse · on"; subs "One soft buzz on your phone. Say “Yes, yes” if you’re
into it — nothing happens if you don’t." / "A soft nudge every N min. Say “Yes, yes” anytime to lift
the score."; `cpNudge` = `set({ cpStage: 1 })`.

---

# 12. Voice check (`data-screen-label="Voice check"`)

**Visibility:** `sc-if value="{{ vcOpen2 }}"` — `vc = s.vc || ''`, steps `'menu' | 'test' | 'result'`.

```js
vals.vcOpen = set({ vc: 'menu' });
vals.vcClose = set({ vc: '' });
vals.vcTest = set({ vc: 'test' });
vals.vcResult = set({ vc: 'result', vcFresh: true });
vals.vcBackMenu = set({ vc: 'menu' });
vals.vcJessStatus = s.vcFresh ? 'Verified just now · strong match' : 'Verified 3 days ago · strong match';
vals.vcRowSub = s.vcFresh ? 'Your voice, verified just now' : 'Your voice, verified 3 days ago';
```

**Container:** `background:#F5F6F0;z-index:13;overflow-y:auto`.

## 12.1 Step `menu` (`{{ vcIsMenu }}`) — `padding:56px 24px 30px;gap:14px`

- Back row (onClick `{{ vcClose }}`): `arrow_back_ios_new` 18px + **"Safety"**.
- Title: **"Voice check"** — Lora 26px/500 `#2C3229`.
- Intro 13px `#848A7E` line-height 1.55: **"Your phones know your voices. That's how a safeword
  counts *no matter who says it* — and how enthusiasm gets credited to the right person. All
  on-device."** (italic "no matter who says it").
- Voiceprint card (white, radius 20, shadow, overflow hidden), two rows
  (`gap:12px;padding:14px 18px`, divider `#EEF0E9` inset `margin-left:50px`):
  - **Jess row**: avatar 40×40 circle `#5E7B60` white **"J"** 16px/600; title
    **"Jess — your voiceprint"** 14.5px/600 `#2C3229`; status `{{ vcJessStatus }}` 12px/600
    `#55875D`. Trailing mini signal bars (`gap:2px;align-items:flex-end`): 4×8, 4×12, 4×16, all
    `border-radius:2px;background:#55875D`.
  - **Sam row**: avatar 40×40 circle `#C79A4B` white **"S"**; title **"Sam — on Sam's phone"**;
    status **"Verified 2 weeks ago · worth refreshing"** 12px/600 `#C1902F`. Bars: 4×8 `#C1902F`,
    4×12 `#C1902F`, 4×16 `#E8EBE3` (third bar hollow).
- Re-verify tips card (`background:#EDE3CF;border-radius:18px;padding:13px 16px`): text 12.5px
  `#4A4636` line-height 1.55: **"When to re-verify:** after a cold, in a new bedroom, or if a drill
  ever mishears you. Background noise and echo weaken matching — a 20-second check keeps it sharp."
  (bold lead).
- CTA (after spacer) — onClick `{{ vcTest }}`: green pill with icon `graphic_eq` 20px —
  **"Run a 20-second check"**.
- Link — onClick `{{ rrOpen }}` (opens the separate re-record flow): 13px/600 `#5E7B60` `padding:2px` —
  **"Re-record my voiceprint from scratch"**.

## 12.2 Step `test` (`{{ vcIsTest }}`) — dark listening screen

Container override: `background:#232B24;padding:56px 28px 30px`, centered column, gap 16,
`text-align:center`; spacers top/bottom:

- `{{ pulse }}` widget.
- Title: **"Say it like you mean it"** — Lora 24px/500 `#fff`.
- Read-aloud card: `background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.14);border-radius:18px;padding:16px 20px`:
  - Eyebrow **"Read aloud"** — 11px/700 `#848A7E`, `letter-spacing:.08em`, uppercase, `margin-bottom:6px`.
  - Script: **"“Red light. Yellow.\nRed light.”"** — Lora 21px `#E8CE9A`, line-height 1.5.
- Helper 12.5px `#AEB5A8` line-height 1.55 `padding:0 8px`: **"Normal voice, then a whisper — the
  check covers both, because safewords don't always come out loud."**
- CTA — onClick `{{ vcResult }}` (= `set({ vc: 'result', vcFresh: true })`): white pill
  (`width:100%;14.5px/700 #26302A` on `#fff`, radius 16, padding 14) — **"Simulate the check"**.
- Link — onClick `{{ vcBackMenu }}`: 12px/600 `#848A7E` — **"Cancel"**.

## 12.3 Step `result` (`{{ vcIsResult }}`) — light success screen

`padding:56px 26px 30px;gap:15px;text-align:center`, spacers:

- Icon disc: 80×80 circle `#E7EEE4`; icon `verified` 38px `#55875D` filled.
- Title: **"Matched — that's you"** — Lora 26px/500 `#2C3229`.
- Body 13.5px `#848A7E` line-height 1.6 `padding:0 8px`: **"94% confidence, spoken and whispered.
  Your safewords will land, and your yeses get credited to you. Sam should run one on their phone
  too."**
- CTA — onClick `{{ vcBackMenu }}`: green pill — **"Done"**.
