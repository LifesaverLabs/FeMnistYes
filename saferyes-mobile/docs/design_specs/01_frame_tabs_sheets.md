# Safer Yes — Design Spec 01: Frame, Tabs & Core Sheets

Source: `design/saferyes-mobile/Safer Yes App.dc.html` (lines 1–707 of markup + the
state/logic script at lines 4697–7163). This spec covers the global styles, the
phone frame, the five bottom-tab surfaces (Home, Partner, Safety, Journal
locked + unlocked, Profile), the SOS pill, the tab bar, the safeword flash
overlay, the sign-out confirm sheet, the start-a-session sheet, and the
solo-mode age gate.

Conventions used below:

- All copy is **verbatim** from the prototype (including `·` middots, curly
  quotes, em/en dashes, and `**bold**` spans marked where the HTML uses `<b>`).
- "MSR" = font-family `'Material Symbols Rounded'` glyph. `FILL 1` means
  `font-variation-settings:'FILL' 1` (filled variant); default is outline
  (`FILL 0`) unless noted.
- Two font families only: **Lora** (serif; weights 400/500/600) and
  **Albert Sans** (sans; weights 400/500/600/700). Everything defaults to
  Albert Sans; Lora is called out explicitly wherever used.
- State mutations are transcribed from the prototype's handlers. `set({...})`
  means "on tap, apply this state patch".

Google Fonts loaded:

```
Lora:wght@400;500;600
Albert+Sans:wght@400;500;600;700
Material+Symbols+Rounded:opsz,wght,FILL,GRAD@20..48,300..600,0..1,0
```

---

## 1. Global styles & @keyframes

Page (prototype canvas, outside the phone): `body { margin:0; background:#EAE9E2 }`

```css
@keyframes swPulse      { 0%,100%{transform:scale(1);opacity:.55} 50%{transform:scale(1.18);opacity:1} }
@keyframes swBreathe    { 0%,100%{transform:scale(1)} 50%{transform:scale(1.18)} }
@keyframes swFlashPulse { 0%{opacity:0} 10%{opacity:.94} 28%{opacity:.32} 48%{opacity:.94} 70%{opacity:.18} 100%{opacity:0} }
@keyframes swAmbient    { 0%,100%{opacity:.4} 50%{opacity:1} }
@keyframes swSpin       { to{transform:rotate(360deg)} }
@keyframes swWave       { 0%,100%{transform:scaleY(.35)} 50%{transform:scaleY(1)} }
@keyframes bioPulse     { 0%,100%{transform:scale(1);box-shadow:0 0 0 0 rgba(94,123,96,.4)}
                          50%{transform:scale(1.06);box-shadow:0 0 0 16px rgba(94,123,96,0)} }
```

Usage in this range: `swFlashPulse` drives the full-screen safeword flash
(`1.5s ease-out both`); `swAmbient` drives the in-session breathing edge glow
(`4s ease-in-out infinite` for green, `2.6s` for yellow).

### Prototype page chrome (NOT part of the app — reference only)

Column wrapper: `min-height:100vh; display:flex; flex-direction:column;
align-items:center; gap:16px; padding:40px 0 70px; font-family:'Albert Sans'`.
Above the phone:

- "Safer Yes" — Lora serif, 22px, `#2C3229`
- "Clean prototype · Sage · everything wired — tabs, Start flows, Prep Consent, Closeness dial, Five Nines, live score, training, SOS" — 12px `#848A7E`, margin-top 3px

---

## 2. Phone frame

```
width: 390px; height: 844px;
background: #F5F6F0;              /* app canvas */
border-radius: 34px;
overflow: hidden;
box-shadow: 0 24px 70px rgba(44,50,41,.22);
position: relative;
```

### Content scroll region

`position:absolute; top:0; left:0; right:0; bottom:84px; overflow-y:auto`
— everything scrolls above the fixed 84px tab bar. Exactly one tab surface
renders at a time (`isHome` / `isPartner` / `isSafety` / `isJournal` /
`isProfile`, driven by `s.tab`).

### Global state notes (from the logic script)

- Initial state (relevant subset): `tab:'home'`, `sheet:false`, `session:false`,
  `unlocked:false`, `practice:false`, `bcDone:false`, `bcMode:'prevent'`,
  `vpnOn:false`, `activePlaceId:'p1'`, `stEnabled:false`, `stDurMin:120`,
  `bondGreens:4`, `bondCertified:false`, `cpOn:true`, `cpInterval:5`, `sos:0`.
- Props: `scenario` ∈ `subscriber` (default) | `new` | `covered`;
  `platform` ∈ `ios` | `android`.
- `paired` ("`plOn`") = `s.pl ?? (scenario !== 'new')` → **true** in the default
  `subscriber` scenario. `plOff = !paired`.
- Palette constants: `SP = #5E7B60` (sage primary), `SPT = #E7EEE4` (sage
  tint), `SGRAY = #9BA295`, `SGO = #55875D` (go green), `SDIS = #C2C8BC`
  (disabled).

---

## 3. Home tab (`s.tab === 'home'`)

Container: `padding:64px 26px 120px; display:flex; flex-direction:column; gap:14px`.

### 3.1 Greeting header

- Date line: "Wednesday, July 2" — 13px, weight 500, `#848A7E`
- Greeting: "Good evening,`<br>`Jess" — Lora serif, 32px, weight 500,
  `#2C3229`, margin-top 2px, line-height 1.15 (two lines)

### 3.2 Setup-progress card — shown when `plOn` (paired)

Tap → `tabPartner` = `set({ tab: 'partner' })`.

White card: `background:#fff; border-radius:22px; padding:15px 18px;
box-shadow:0 1px 4px rgba(44,50,41,.05); row, gap 12, cursor:pointer`.

- Left: 44×44 progress ring — conic gradient
  `conic-gradient(#5E7B60 0 {pgPct}, #E7EEE4 {pgPct} 100%)` with a white inner
  circle (inset 4px) containing `{pgFrac}` — 11px, weight 800, `#5E7B60`.
  - `doneCount = 4 + ((bcAuto || s.bcDone) ? 1 : 0) + (s.stiDone ? 1 : 0)`
  - `pgFrac = doneCount + '/6'` (default **"4/6"**), `pgPct = round(doneCount/6*100)+'%'` (default **67%**)
- Middle (flex 1):
  - "Set up with Sam" — 14.5px, weight 600, `#2C3229`
  - `{pgSub}` — 12px `#848A7E`, margin-top 1px. Values:
    - all 6 done → "All six done — you’re fully set up"
    - BC done/auto only → "One conversation left — the STI talk"
    - STI done only → "One topic left — birth control"
    - neither (default) → "Two left — birth control and the STI talk"
- Right: MSR `chevron_right` 20px `#AEB5A8`

### 3.3 No-partner card — shown when `plOff` (unpaired)

Tap → `pairOpen` = `set({ pv: 'menu' })` (opens the pairing flow).

Same white card shell (`border-radius:22px; padding:15px 18px`):

- Left: 44×44 circle, `background:#EEF0E9`, `border:1.5px dashed #C2C8BC`,
  MSR `person_add` 22px `#848A7E`
- Middle:
  - "No partner linked" — 14.5px, weight 600, `#2C3229`
  - "Pair a phone to set up together — or start solo below" — 12px `#848A7E`
- Right: pill button "Pair" — 12px, weight 700, white on `#5E7B60`,
  border-radius 12px, padding 5px 12px

### 3.4 Prepped-consent card — shown when `prep3On` (`!!s.prep3`)

Dark card: `background:#26302A; border-radius:22px; padding:18px`.

- Header row (gap 10): MSR `verified_user` 22px `#8FBE97` FILL 1 +
  "Consent prepped · with Sam" — 15px, weight 700, `#fff`
- Body: "Signed at 8:12 PM · valid **5h 48m** more. Starting takes one fresh
  5-second re-sign." — 12.5px `#AEB5A8`, margin-top 6px, line-height 1.5;
  "5h 48m" is `<b>` colored `#8FBE97`
- Primary button: "Begin listening" — centered, 14.5px weight 700, `#26302A`
  on `#fff`, border-radius 16px, padding 13px, margin-top 13px.
  Tap → `prep3Begin` = `set({ fresh3: true })` (opens the fresh re-sign sheet).
- Text button: "Redo check-in" — centered, 12px weight 600, `#AEB5A8`,
  padding 9px 0 0. Tap → `startStandard3` =
  `set({ sheet:false, std3:true, stdStep:1, sobYou:false, sobSam:false })`.

### 3.5 Start CTA + Prep row — shown when `prep3Off` (`!s.prep3`, default)

**Start Safer Yes hero** — tap → `openSheet`:

```js
openSheet = () => {
  const pd = s.pl == null ? defaultPaired : s.pl;
  const minor = myAge != null && myAge < 18;
  if (minor && !pd && !s.soloOk) { setState({ soloGate: true }); return; }  // age gate
  setState({ sheet: true });
};
```

Card: `background:#5E7B60; border-radius:24px; padding:28px 24px;
box-shadow:0 8px 24px rgba(94,123,96,.3); column, gap 6`.

- Top row (space-between):
  - "Start Safer Yes" — Lora serif, 24px, weight 500, `#fff`
  - 44×44 circle `rgba(255,255,255,.18)` containing MSR `mic` 24px `#fff` FILL 1
- "One tap. Choose how much check-in." — 13px `#D6E0D4`

**Prep Consent row** — tap → `startStandard3` (same patch as above).

Card: `background:#fff; border:1.5px solid #E8EBE3; border-radius:20px;
padding:13px 18px; row, gap 12; margin-top:-2px`.

- Left: 38×38 circle `#E7EEE4`, MSR `schedule` 20px `#5E7B60`
- Middle:
  - "Prep Consent for later" — 14px, weight 700, `#2C3229`
  - "Check in over dinner, start listening when ready" — 11.5px `#848A7E`
- Right: MSR `chevron_right` 20px `#AEB5A8`

### 3.6 Practice / Drill twin cards (always shown)

Row, gap 12; each card `flex:1; border-radius:18px; padding:13px`.

**Practice mode** — tap → `togglePractice` = toggle `s.practice`.

- Background `{pracCardBgG}`: `#E7EEE4` when practice on, `#fff` when off.
  Border `1.5px solid {pracBorderG}`: `#5E7B60` on, `#E8EBE3` off.
- Top row (space-between): MSR `school` 20px `#5E7B60` + status text
  `{practiceStatus}` = "On"/"Off" — 11px, weight 700, `#5E7B60`
- "Practice mode" — 13px, weight 600, `#2C3229`, margin-top 5px
- "Doesn't count toward scores" — 11px `#848A7E`, margin-top 1px

**Run a drill** — tap → `train3Open` = `set({ train3:true, t8:'intro', w8:1, b8:0 })`.

- `background:#fff; border:1.5px solid #E8EBE3`
- MSR `shield` 20px `#C79A4B` (gold)
- "Run a drill" — 13px, weight 600, `#2C3229`, margin-top 5px
- "Stop · Separate · Settle" — 11px `#848A7E`, margin-top 1px

### 3.7 Closeness dial card (always shown)

Tap (whole card) → `dial3Open` = `set({ dial3: true })`.

Card: `background:#fff; border-radius:20px; padding:14px 17px;
box-shadow:0 1px 4px rgba(44,50,41,.05)`.

Main row (gap 12):

- Left: 40×40 circle `#EDE3CF`, MSR `thermostat` 21px `#8A6A2C` FILL 1
- Middle:
  - `{iwCardTitle}` — 14px, weight 700, `#2C3229`. Default (not yet sent):
    **"How close, lately?"**. After sending (`s.iwDone`):
    - want More → "Signal sent — more closeness"
    - want Less → "Signal sent — less for now"
    - want Same → "Signal sent — happily in sync"
  - `{iwCardSub}` — 11.5px `#848A7E`, line-height 1.4. Default:
    **"Tell Sam you’d welcome more — or need less — without making it a whole
    conversation"**. After sending:
    - More → "`N` cue(s) shared" (or "No cues yet") + optional " · green: `<days>`"
    - Less → "Sam knows — and that you’re open to talking" (if `iwTalk`) else
      "Sam simply knows — no reasons needed"
    - Same → "Sam knows you’re content as-is"
- Right: MSR `chevron_right` 20px `#AEB5A8`

Partner sub-row — only when `plOn`:

- Divider: 1px `#EEF0E9`, margin `11px 0 9px`
- Row (gap 9): 26×26 circle `#C79A4B`, white "S" (11px, weight 600) +
  "Sam's dial: **about the same** · updated Sunday" — 12px `#848A7E`;
  "about the same" is `<b>` in `#2C3229`

### 3.8 About last night card (always shown)

Tap → `ma3Open` = `set({ ma3: true, ma7: 'form' })`.

Card: white, radius 20, padding 14px 17px, shadow as above, row gap 12.

- Left: 40×40 circle `#E7EEE4`, MSR `wb_twilight` 21px `#5E7B60` FILL 1
- Middle:
  - "About last night" — 14px, weight 700, `#2C3229`
  - "Two taps, private, shapes your session score" — 11.5px `#848A7E`
- Right: MSR `chevron_right` 20px `#AEB5A8`

### 3.9 STI nudge banner — shown when `stiHomePrompt` (= `paired && !s.stiDone`)

Tap → `stiOpen` = `set({ sti: 'intro' })`.

Card: `background:#EDE3CF; border-radius:18px; padding:13px 17px`.

- Eyebrow: "Try this together" — 11.5px, weight 700, `#8A6A2C`,
  letter-spacing .06em, uppercase
- Body: "You and Sam haven't had the STI conversation yet. Ten minutes, once —
  then it's done." — 13px `#4A4636`, margin-top 4px, line-height 1.45

---

## 4. Partner tab (`s.tab === 'partner'`)

Container: `padding:64px 24px 120px; column; gap:16px`.

### 4.1 Header

`{pairHeader}` — Lora serif, 28px, weight 500, `#2C3229`.
Paired → **"You & Sam"**; unpaired → **"You"**.

### 4.2 Partner identity card — when `plOn`

Tap → `pairOpen` = `set({ pv: 'menu' })`.

White card, radius 20, padding 16px 18px, row gap 12, shadow
`0 1px 4px rgba(44,50,41,.05)`.

- Left: 48×48 circle `#C79A4B`, white "S" 19px weight 600
- Middle: "Sam Rivera" — 16px, weight 600, `#2C3229`;
  "Linked · phone paired" — 12.5px `#848A7E`
- Right: MSR `check_circle` 22px `#55875D` FILL 1

### 4.3 Shared health status card — when `stiDone` (`!!s.stiDone`)

Tap → `hsOpenFn` = `set({ hsOpen: true })`.

White card, radius 20, padding 15px 18px, row gap 12.

- Left: 44×44 **rounded square** (radius 12) `#E7EEE4`, MSR
  `health_and_safety` 23px `#5E7B60` FILL 1
- Middle: "Shared health status" — 15px, weight 600;
  "See what you and Sam disclosed" — 12.5px `#848A7E`
- Right: MSR `chevron_right` 20px `#AEB5A8`

### 4.4 No-partner card — when `plOff`

Tap → `pairOpen`.

- Left: 48×48 circle `#EEF0E9`, `border:1.5px dashed #C2C8BC`,
  MSR `person_add` 22px `#848A7E`
- Middle: "No partner linked" — 16px, weight 600;
  "Single since Jul 2 · today" — 12.5px `#848A7E`
- Right: "Pair" pill — 12px, weight 700, white on `#5E7B60`, radius 12,
  padding 5px 12px

### 4.5 Fresh-start notice — when `plOff`

`background:#EEF0E9; border:1.5px dashed #C2C8BC; border-radius:20px;
padding:18px; text-align:center`.

"Nothing carries over from before. When you pair with a new partner, setup
starts completely fresh — new signatures, new ground rules, new conversations."
— 13.5px `#848A7E`, line-height 1.6.

### 4.6 "Set up together" checklist — when `plOn`

Section header row (baseline space-between, margin `4px 2px 10px`):

- "Set up together" — 13px, weight 700, `#848A7E`, letter-spacing .06em, uppercase
- `{pgText}` = `doneCount + ' of 6 done'` (default **"4 of 6 done"**) — 12.5px `#848A7E`

Card: white, radius 20, shadow, `overflow:hidden`. Rows are
`padding:14px 18px; row; gap:12`, separated by 1px `#EEF0E9` dividers with
`margin-left:50px`. Row layout: 21px status icon, flex-1 text block (title
14.5px weight 600 `#2C3229`; sub 12px `#848A7E`), right accessory.

1. **Link Sam** — tap → `pairOpen`. Icon `check_circle` `#55875D` FILL 1.
   Sub: "Done May 3 · QR or phone bump". Chevron `#AEB5A8`.
2. **Pair Sam's phone** — tap → `pairOpen`. Icon `check_circle` `#55875D`
   FILL 1. Sub: "Both phones listen during sessions". Chevron.
3. **Ground rules** — tap → `grOpen2` = `set({ grOn: true, grView: 'edit' })`.
   Icon `check_circle` `#55875D` FILL 1. Sub `{grRowSub}`:
   - awaiting partner confirm (`s.grAwait`) → "Change sent — waiting for Sam"
   - else → "`N` rules · confirmed `<stamp>`" (default **"3 rules · confirmed May 12"**)
   Chevron.
4. **Recording permissions** — *no tap handler*. Icon `check_circle`
   `#55875D` FILL 1. Sub: "Only if a conflict goes yellow or red ·
   auto-deletes in 30 days". No chevron.
5. **Birth control** — tap → `openBC` = `set({ detailBC: true })`. Three
   variants:
   - `bcDone` (`s.bcDone`): icon `check_circle` `#55875D` FILL 1; sub
     `{bcSummary}` (e.g. "Implant + Condoms · five nines ★", "Trying to
     conceive — cycle care instead of prevention", "Doesn't apply to us");
     chevron.
   - `bcNotDone` (`!s.bcDone && !bcAuto` — default): icon
     `radio_button_unchecked` `#C2C8BC`; sub "Layer methods toward five nines
     of care"; right accessory pill **"Continue"** — 12px weight 700 white on
     `#5E7B60`, radius 12, padding 5px 12px.
   - `bcAutoRow` (`bcAuto && !s.bcDone`, i.e. same-sex pairing): icon
     `check_circle` `#55875D` FILL 1; sub "Not a pregnancy risk for your
     pairing — auto-completed"; chevron.
6. **STI conversation** — tap → `stiOpen` = `set({ sti: 'intro' })`. Variants:
   - `stiNotDone` (default): icon `radio_button_unchecked` `#C2C8BC`; sub
     "Guided, private, once — 10 minutes"; right pill **"Start"** — 12px
     weight 700 `#5E7B60` on `#E7EEE4`, radius 12, padding 5px 12px.
   - `stiDone`: icon `check_circle` `#55875D` FILL 1; sub "Done · both tested
     this year, shared privately"; chevron.

### 4.7 Anniversary banner — when `plOn` (always within paired view)

`background:#EDE3CF; border-radius:18px; padding:14px 18px; row; gap:12`.

- MSR `celebration` 22px `#8A6A2C`
- "Six months together on **Aug 14** — a good day to revisit your ground
  rules." — 13px `#4A4636`, line-height 1.45 ("Aug 14" is `<b>`)

### 4.8 Bedroom Bond cards — when `plOn`; exactly one of three states

State derivation: `topicsMet = (bcAuto||bcDone) && stiDone`;
`greensMet = bondGreens >= 5` (initial `bondGreens:4`);
`verifsMet` = all 5 verifications done (`[true, true, true, !!s.bondDrill,
bondGreens>=1]`); `allMet = topicsMet && greensMet && verifsMet`;
`groupsMet` = count of the three groups met → `bondGroupsCount = groupsMet + ' of 3 met'`.

- `bondLocked` = `paired && !bondCertified && !allMet` (**default state**)
- `bondReady` = `paired && !bondCertified && allMet`
- `bondCertified` = `s.bondCertified`

**a) In-progress card (`bondLocked`)** — tap → `openBond` =
`set({ bondOpen: true, bondSevered: false })`.

White card: radius 22, padding 16px 18px, shadow, `border:1.5px solid #E8EBE3`.

- Left: 44×44 circle `#EEF0E9`, MSR `workspace_premium` 23px `#9BA295`
- Middle:
  - Eyebrow "Bedroom Bond · in progress" — 11px, weight 800, `#9BA295`,
    letter-spacing .08em, uppercase
  - "Earn it together" — 15px, weight 700, `#2C3229`, margin-top 2px
  - "`{bondGroupsCount}` · tap to see what's left" — 12px `#848A7E`
    (default "0 of 3 met · tap to see what's left"; note `topicsMet`/`verifsMet`
    depend on BC/STI/drill state)
- Right: chevron `#AEB5A8`
- Nested notice — only when `bondSevered` (`s.bondSevered`):
  `margin-top:11px; background:#F3EAD3; border-radius:12px; padding:9px 12px;`
  12px `#8A6A2C`, line-height 1.45. Text `{bondSeveredMsg}`:
  - cause `red` → "Your bond is set aside. There’s nothing to prove right now —
    take care of yourself and each other first."
  - cause `revoke` → "Your bond was severed. When you’re both ready, you can
    earn it again from scratch."

**b) Ready-to-certify card (`bondReady`)** — tap → `openBond`.

`background:linear-gradient(150deg,#2E3B30,#3F5340); border-radius:22px;
padding:20px 20px 18px; box-shadow:0 10px 26px rgba(46,59,48,.28);
position:relative; overflow:hidden`.

- Decorative glow: absolute circle 120×120 at `right:-24px; top:-24px`,
  `background:radial-gradient(circle,rgba(226,203,150,.28),transparent 70%)`
- Header row (gap 8): MSR `workspace_premium` 19px `#E2CB96` FILL 1 +
  "Five nights in" — 11px, weight 800, `#E2CB96`, letter-spacing .1em, uppercase
- "Your bond is ready`<br>`to certify" — Lora serif, 22px, weight 500, `#fff`,
  margin-top 9px, line-height 1.2
- "You've found your rhythm together. Mark it — once, privately, just the two
  of you." — 12.5px `#C7D3C6`, line-height 1.5, margin-top 6px, max-width 250px
- Inline chip button (margin-top 13px): `background:rgba(255,255,255,.14);
  border-radius:13px; padding:8px 14px; gap:6` —
  "See what you've built" 13px weight 700 `#fff` + MSR `arrow_forward` 17px `#fff`

**c) Certified card (`bondCertified`)** — tap → `viewCert` =
`set({ bondCert: true, bondOpen: false })`.

`background:#26302A; border-radius:22px; padding:16px 18px; row; gap:14;
box-shadow:0 8px 22px rgba(38,48,42,.24)`.

- Left: 46×46 circle,
  `background:radial-gradient(circle at 35% 30%,#F0DCA8,#C79A4B)`,
  `box-shadow:0 2px 8px rgba(199,154,75,.5)`, MSR `workspace_premium` 24px
  `#5A4111` FILL 1
- Middle:
  - "Bedroom Bond" — 11px, weight 800, `#E2CB96`, letter-spacing .09em, uppercase
  - "Certified" — 15.5px, weight 700, `#fff`, margin-top 2px
  - "Jess & Sam · `{bondDate}`" — 12px `#AEB5A8` (`bondDate` = "July 2, 2026";
    names = "Jess & Sam" when paired, "Jess" solo)
- Right: MSR `chevron_right` 20px `#8B948A`

---

## 5. Safety tab (`s.tab === 'safety'`)

Container: `padding:64px 24px 120px; column; gap:16px`.

Header: "Safety" — Lora serif, 28px, weight 500, `#2C3229`.

### 5.1 Your safewords card

White, radius 20, padding 16px 18px, shadow.

- Section label: "Your safewords" — 13px, weight 700, `#848A7E`,
  letter-spacing .06em, uppercase, margin-bottom 10px
- Row 1 (gap 12, padding 8px 0): 10×10 dot `#BE5747` +
  "“Red light”" — 15px weight 600 `#2C3229`;
  "Stops everything, both phones alert" — 12px `#848A7E`
- Row 2: 10×10 dot `#C1902F` + "“Yellow”" — 15px weight 600;
  "Slow down and check in" — 12px `#848A7E`
- Button row (margin-top 10, gap 10), each `flex:1; text-align:center;
  font-size:13px; font-weight:700; color:#5E7B60; background:#E7EEE4;
  border-radius:14px; padding:10px`:
  - "Practice saying them" — tap → `pwOpen` = `set({ pw: 'red' })`
  - "Change words" — tap → `cwOpen` = `set({ cw: 'edit' })`

### 5.2 Safe places card

White, radius 20, shadow, `overflow:hidden`.

- Header row (gap 12, padding 14px 18px 12px): MSR `location_on` 21px `#5E7B60`
  + "Safe places" — 14.5px weight 600; "Exact indoor directions for 911 —
  floor, unit, entry codes" — 12px `#848A7E`
- Active-place inset: `margin:0 16px 13px; background:#F4F7F1;
  border-radius:14px; padding:12px 14px; row; gap:11; align-items:flex-start`
  - MSR `{activePlaceIcon}` 19–20px `#5E7B60` FILL 1, margin-top 1px.
    Default active place is `p1` → icon **`bed`**; other place icons in data:
    `cabin`, `apartment`; fallback `place`; no active place → `location_off`.
  - Eyebrow: "Active tonight · auto-detected" — 10px, weight 800, `#5E7B60`,
    letter-spacing .05em, uppercase
  - `{activePlaceLabel}` — 14px, weight 700, `#2C3229` (default **"My bedroom"**;
    no place → "No place set")
  - `{activePlaceSub}` — 12px `#6C7264` (building · unit · "Floor N" joined by
    " · "; default **"Oakridge Court · Apt 4B · Floor 3"**; no place →
    "Pick where tonight is happening")
- Divider 1px `#EEF0E9` margin-left 50px
- Manage row (padding 13px 18px) — tap → `placesManage` =
  `set({ pf:'places', placeEdit:null, pd:null, sheet:false })`:
  MSR `tune` 21px `#5E7B60` + "Manage safe places" 14px weight 600;
  "Your places + Sam's, shared both ways" 12px `#848A7E`; chevron `#AEB5A8`

### 5.3 Emergency card (grouped rows)

White, radius 20, shadow, overflow hidden. Rows padding 14px 18px, gap 12;
dividers 1px `#EEF0E9` margin-left 50px. Leading icons 21px `#5E7B60` unless
noted; titles 14.5px weight 600 `#2C3229`; subs 12px `#848A7E`.

1. **Emergency dispatch** — no tap. MSR `health_and_safety`.
   Sub: "Neighbor 911 — nearby neighbors + text-to-911 you send".
   Right status: 8×8 dot `#55875D` + "Connected" — 12.5px weight 600 `#55875D`.
2. **VPN & location** — MSR `vpn_lock`, icon color `{vpnDot}`: `#BE5747` when
   VPN on, `#55875D` when off. Sub `{vpnStatus}` colored `{vpnStatusColor}`:
   - on → "VPN on — 911 location may be wrong" (`#BE5747`)
   - off (default) → "No VPN detected — location is accurate" (`#55875D`)
   Right: toggle 42×24, radius 12, track `{vpnKnobBg}` (`#BE5747` on /
   `#D5D9CF` off), white 20×20 knob at left `20px` on / `2px` off,
   knob shadow `0 1px 2px rgba(0,0,0,.2)`.
   Tap toggle → `vpnToggle` = `set({ vpnOn: !vpn })`.
3. **Emergency style** — tap → `es3Open` = `set({ es3:true,
   es7View:'settings', ds7:1 })`. MSR `tune`.
   Sub: "Silent alarm · coached separation · both". Chevron.
4. **Cooling-down training** — tap → `train3Open` = `set({ train3:true,
   t8:'intro', w8:1, b8:0 })`. MSR `self_improvement`.
   Sub: "Stop · Separate · Settle · Talk — drilled every few months". Chevron.
5. **Bystander button** — tap → `bbOpen` = `set({ bb: 'intro' })`. MSR
   `bluetooth`. Sub `{bbRowSub}`:
   - connected (`s.bbOn`) → "Safer Yes #A4F2 · under the pillow · 92% battery"
   - ordered → "On the way — arrives Mon, Jul 8 · pair it then"
   - default → "Flic — press anytime for silent help · $30 in-app"
   Right accessory: when `bbOff` (default) a pill **"Connect"** — 12px weight
   700 `#5E7B60` on `#E7EEE4`, radius 12, padding 5px 12px; when `bbOn` the
   dot+"Connected" status (as row 1).
6. **Voice check** — tap → `vcOpen` = `set({ vc: 'menu' })`. MSR `graphic_eq`.
   Sub `{vcRowSub}`: fresh → "Your voice, verified just now"; default →
   "Your voice, verified 3 days ago". Chevron.
7. **Consent pulse** — tap → `cpOpen` = `set({ cpScreen: true })`. MSR
   `favorite` FILL 1. Sub `{cpRowSub}`:
   - on (default; `cpOn !== false`, interval 5) → "On · gentle “Yes, yes” nudge
     every 5 min"
   - off → "Off · optional enthusiasm nudge"
   Right accessory: when feature off a pill **"Set up"** (`#5E7B60` on
   `#E7EEE4`, as "Connect"); when on (default) dot+"On" status — 8×8 dot
   `#55875D`, "On" 12.5px weight 600 `#55875D`.

### 5.4 Drill promo card

Tap → `train3Open` (same patch as above).

`background:#26302A; border-radius:20px; padding:18px`.

- "Run the 30-second drill" — Lora serif, 17px, `#fff`
- "Stop, Separate, Settle, Talk — practiced in daylight so it's muscle memory
  at midnight." — 12.5px `#AEB5A8`, margin-top 4px, line-height 1.5
- Button: "Start drill" — inline-block, 13px, weight 700, `#26302A` on `#fff`,
  radius 14, padding 9px 18px, margin-top 12px

---

## 6. Journal tab (`s.tab === 'journal'`)

Two states: `locked` (= `!s.unlocked`, **default**) and `unlocked`.

### 6.1 Locked state

Full-height centered column: `height:100%; display:flex; column;
align-items:center; justify-content:center; padding:0 40px;
text-align:center; gap:14px`.

- 76×76 circle `#E7EEE4` with MSR `lock` 34px `#5E7B60` FILL 1
- "Your journal is private" — Lora serif, 23px, weight 500, `#2C3229`
- "Sessions, notes and milestones stay on this phone, encrypted. Only you can
  open them." — 13.5px `#848A7E`, line-height 1.55
- Button (margin-top 8): MSR `familiar_face_and_zone` 19px + "Unlock — Face ID
  / fingerprint" — 14px, weight 700, `#fff` on `#5E7B60`, radius 16,
  padding 13px 26px, row gap 8.
  Tap → `unlockJournal` = `set({ unlocked: true })`.

### 6.2 Unlocked state

Container: `padding:64px 24px 120px; column; gap:16px`.

**Header row** (baseline space-between):

- "Journal" — Lora serif, 28px, weight 500, `#2C3229`
- Right: MSR `lock` 15px + "On-device only" — 12.5px `#848A7E`, row gap 5

**Chips row** (space-between, margin `-4px 2px 0`):

- Sync chip — shown when `jSyncChipShown` (= no bulk-delete of Sam's records;
  default true). Tap → `jSyncOpen` = `set({ jSync: true })`.
  MSR `cloud_done` 15px FILL 1 + "In sync with Sam" — 12px, weight 600,
  `#3E7A46` on `#E7EEE4`, border-radius 20, padding 5px 11px, gap 6.
- "Manage entries" — tap → `jmOpen` = `set({ jmOpen:true, jmToast:'',
  jmConfirm:'', jmAck:false })`. MSR `tune` 16px + label — 12.5px, weight 600,
  `#5E7B60`, gap 5.

**Bond milestone card** — shown when `bondJournalCard`
(= `paired && bondCertified && s.bondJournaled && !s.bondSevered`; hidden by
default). Tap → `viewCertFromJournal` = `set({ bondCert:true, tab:'partner',
bondOpen:false })`.

`background:#26302A; border-radius:20px; padding:15px 17px; row; gap:13;
box-shadow:0 6px 18px rgba(38,48,42,.2)`.

- Left: 44×44 circle `radial-gradient(circle at 35% 30%,#F0DCA8,#C79A4B)`,
  shadow `0 2px 8px rgba(199,154,75,.4)`, MSR `workspace_premium` 23px
  `#3A2E12` FILL 1
- "Milestone · July 2, 2026" — 11px, weight 700, `#C7B58A`,
  letter-spacing .06em, uppercase
- "Bedroom Bond · Jess & Sam" — Lora serif, 17px, `#F5F0E4`, margin-top 2px
- Right: chevron 20px `#8B948A`

**Score trend card** — shown when `trendHas` (≥2 scores with current partner;
default true). White, radius 20, padding `16px 18px 13px`, shadow.

- Header (baseline space-between):
  - "Score trend · with Sam" — 12px, weight 700, `#848A7E`,
    letter-spacing .06em, uppercase
  - `{trendLast}` — Lora serif, 23px, `#55875D`, line-height 1
    (default **"A+"**)
- Direction line (gap 5, margin-top 3, margin-bottom 11): MSR
  `{trendDirIcon}` 15px colored `{trendDirColor}` + `{trendSummary}` — 12px
  `#848A7E`. Icon: `trending_up` `#55875D` / `trending_down` `#BE5747` /
  `trending_flat` `#848A7E`. Default summary: **"7 sessions · trending up
  from B"**.
- SVG chart: `viewBox="0 0 300 92"`, width 100%, height 92, overflow visible.
  - 3 gridlines `#EEF0E9` stroke-width 1 at y = 10, 42, 74 (x from 8 to 292)
  - Area polygon fill `#E7EEE4` opacity .7 (line points closed to baseline y=74)
  - Polyline stroke `#5E7B60`, width 2.5, round caps/joins
  - Last point: circle r 4.5, fill `#55875D`, white stroke width 2
  - Point mapping: x spans 8→292 evenly; y = 74 − 64·((v−75)/(100−75)).
    Demo data (with Sam): Apr 12 B/80 · Apr 27 B+/84 · May 10 A-/90 ·
    May 24 A/93 · Jun 8 A/93 · Jun 22 A-/90 · Jun 28 A+/97.
- Footer labels (space-between, margin-top 5): first/last dates — 10.5px
  `#AEB5A8` (default "Apr 12" / "Jun 28")

**Entry list** — grouped by month. Month header: `{g.month}` — 13px,
weight 700, `#848A7E`, letter-spacing .06em, uppercase, margin `8px 2px -6px`.

Each entry card (tap → `set({ jd: e.jd })` opening the entry detail —
`jd:'clear'` or `jd:'yellow'`): white, radius 20, padding 15px 18px, shadow.

- Title row (space-between): `{e.title}` = "`<date>` · with `<partner>`" —
  14.5px, weight 600, `#2C3229`; kind badge `{e.kind}` — 11px, weight 700,
  color `{e.kindColor}` on `{e.kindBg}`, radius 10, padding 3px 9px.
  Kinds: "Standard" (`#5E7B60` on `#E7EEE4`), "Practice" (`#C1902F` on `#F3EAD3`).
- Status row (gap 7, margin-top 9): three 9×9 dots (gap 4) colored per entry;
  `{e.statusText}` — 12.5px, weight 600, `{e.statusColor}`;
  `{e.statusNote}` — 12px `#848A7E`.

Demo entries (visible set; entries for a deleted partner are filtered out):

| Month | Title | Kind | Dots | Status | Note |
|---|---|---|---|---|---|
| June 2026 | Sat, Jun 28 · with Sam | Standard | green·green·green (`#55875D`×3) | All clear (`#55875D`) | · nothing recorded |
| June 2026 | Sun, Jun 22 · with Sam | Practice | `#55875D`,`#C1902F`,`#55875D` | One yellow (`#C1902F`) | · 30-sec clip saved, deletes Jul 22 |
| January 2026 | Sat, Jan 18 · with Alex | Standard | green×3 | All clear | · nothing recorded |
| December 2025 | Fri, Dec 20 · with Alex | Standard | green×3 | All clear | · nothing recorded |
| December 2025 | Sun, Dec 7 · with Alex | Practice | `#55875D`,`#C1902F`,`#55875D` | One yellow (`#C1902F`) | · clip already expired |

**Reflection card** (bottom, static):

`background:#E7EEE4; border-radius:18px; padding:14px 18px`.

- "Reflection" — 12px, weight 700, `#5E7B60`, letter-spacing .06em, uppercase
- "Three sessions this month, all ended green. Anything you'd like to note for
  yourselves?" — 13.5px `#3E4A3F`, margin-top 4px, line-height 1.5
- "Add a private note →" — 13px, weight 600, `#5E7B60`, margin-top 6px
  (no handler wired in prototype)

---

## 7. Profile tab (`s.tab === 'profile'`)

Container: `padding:64px 24px 120px; column; gap:16px`.

Header: "Profile" — Lora serif, 28px, weight 500, `#2C3229`.

### 7.1 Account card

Tap → `pfGoAccount` = `set({ pf: 'account' })`.

White card, radius 20, padding 16px 18px, row gap 12, shadow.

- Left: 48×48 circle `#5E7B60`, white "J" 19px weight 600
- "Jess Chen" — 16px, weight 600, `#2C3229`
- "jess@example.com" — 12.5px `#848A7E`
- Chevron 20px `#AEB5A8`

### 7.2 Plan card

Tap → `pfGoPlan` = `set({ pf: 'plan' })`.

- Left: 44×44 rounded square (radius 12) `#E7EEE4`, MSR `verified_user` 23px
  `#5E7B60` FILL 1
- `{planTitle}` — 15px, weight 600. By plan: primary/secondary →
  **"Safer Yes Plus · Couples"**; lapsed → "Free coverage ended"; none →
  "No active plan".
- `{planRole}` — 12.5px `#848A7E`. primary → "You’re the primary subscriber"
  (or "Free trial — 6 days left" if `trialActive`); secondary → "Covered under
  Sam’s plan — free" ("your partner’s" if unpaired); lapsed → "Your
  relationship coverage has ended"; none → "Start a plan to use Safer Yes".
  Default (subscriber scenario): **"You’re the primary subscriber"**.
- Chevron.

### 7.3 Settings group (grouped rows)

White, radius 20, shadow, overflow hidden. Row anatomy identical to Safety
grouped rows (icon 21px `#5E7B60`, title 14.5px weight 600, sub 12px
`#848A7E`, chevron `#AEB5A8`, dividers `#EEF0E9` inset 50px).

1. **Security** — tap → `pfGoSecurity` = `set({ pf: 'security' })`.
   MSR `fingerprint`. Sub: "Biometrics & PIN · on".
2. **Privacy & legal** — tap → `pfGoPrivacy` = `set({ pf: 'privacy' })`.
   MSR `policy`. Sub: "Your agreements and data choices".
3. **Preferences** — tap → `pfGoPrefs` = `set({ pf: 'prefs' })`.
   MSR `tune`. Sub: "Identity, notifications, language".
4. **Send feedback** — tap → `pfGoFeedback` = `set({ pf: 'feedback' })`.
   MSR `feedback`. Sub: "Bugs, ideas, anything".
5. **About & open-source licenses** — tap → `pfGoAbout` = `set({ pf: 'about' })`.
   MSR `description`. Sub: "Safer Yes v2.0".

### 7.4 Replay onboarding card

Single-row white card — tap → `obStart` = `set({ onboard:true, ob:'welcome',
wp:0 })`.

- MSR `restart_alt` 21px `#5E7B60`
- "Replay welcome & setup" — 14.5px, weight 600
- "See the first-run tour again" — 12px `#848A7E`
- Chevron.

### 7.5 Sign out

Text button: "Sign out" — centered, 14px, weight 600, `#BE5747`, padding 6px.
Tap → `soOpen` = `set({ signOut: true })` (opens the sign-out sheet, §10).

---

## 8. SOS pill (all tabs, floating)

Tap → `openSos` = `set({ sos: 1 })` (opens SOS choice screen).

```
position: absolute; right: 16px; bottom: 104px;   /* 20px above tab bar */
width: 54px; height: 54px; border-radius: 50%;
background: #BE5747;
box-shadow: 0 6px 16px rgba(190,87,71,.4);
z-index: 5;
```

Label: "SOS" — 13px, weight 800, `#fff`, letter-spacing .04em, centered.

---

## 9. Tab bar (fixed bottom)

```
position: absolute; left/right/bottom: 0; height: 84px;
background: rgba(255,255,255,.96);
border-top: 1px solid #E8EBE3;
display: grid; grid-template-columns: repeat(5, 1fr);
align-items: start; padding-top: 10px; z-index: 4;
```

Each item: column, centered, gap 3, cursor pointer. Icon: MSR 24px. Label:
10px, weight 600. Active color `#5E7B60` with `'FILL' 1`; inactive `#9BA295`
with `'FILL' 0`. Tap → `set({ tab: '<name>' })`.

| Tab | Icon | Label |
|---|---|---|
| home | `home` | Home |
| partner | `favorite` | Partner |
| safety | `shield` | Safety |
| journal | `auto_stories` | Journal |
| profile | `person` | Profile |

### 9.1 Safeword flash overlay (`{flashEl}`)

Rendered between the tab bar and the modal sheets whenever `s.flash` is set
(`'green' | 'yellow' | 'red'`, set by in-session go/yellow/red events):

```
position:absolute; inset:0; pointer-events:none; z-index:60;
border-radius:34px; opacity:0;
background: green #4FA564 · yellow #E0A93A · red #CE4634;
animation: swFlashPulse 1.5s ease-out both;   /* re-keyed by flashN counter */
```

(Related, for sessions: the ambient breathing edge glow uses
`swAmbient 4s ease-in-out infinite` (green `#9CF0A8`) or `2.6s` (yellow
`#FFCB4F`) as a 24px solid inset border + `inset 0 0 34px 6px` glow,
z-index 20, border-radius 34.)

---

## 10. Sign-out confirm sheet — shown when `soOn` (`!!s.signOut`); z-index 20

Scrim: `position:absolute; inset:0; background:rgba(30,38,30,.5)` — tap →
`soClose` = `set({ signOut: false })`.

Sheet: anchored bottom, `background:#FAFBF7; border-radius:26px 26px 0 0;
padding:24px 22px 30px`.

- Grabber: 38×4, radius 2, `#D4D9CE`, centered, margin-bottom 18
- Centered stack (gap 6):
  - 60×60 circle `#F6E5E1` with MSR `logout` 28px `#BE5747`
  - "Sign out of Safer Yes?" — Lora serif, 22px, weight 500, `#2C3229`,
    margin-top 4px
  - "Your records stay safely encrypted on this device. You'll need your PIN
    or Face ID to sign back in — nothing is deleted." — 13px `#6C7266`,
    line-height 1.55, padding 0 10px
- Destructive button: "Sign out" — centered, 15px, weight 700, `#fff` on
  `#BE5747`, radius 16, padding 15px, margin-top 20px.
  Tap → `bioSignout` = biometric gate `set({ bioAct:'signout',
  bioPhase:'prompt', bioPinN:0 })`. The gate shows label "Sign out of Safer
  Yes" and sub "Confirm it's you before signing out."; on success it runs
  `soConfirm` = `set({ signOut:false, onboard:true, ob:'welcome', wp:0,
  tab:'home' })` (drops back to first-run welcome).
- Cancel: "Stay signed in" — centered, 14.5px, weight 700, `#5E7B60`,
  padding 14px. Tap → `soClose`.

---

## 11. Start sheet — shown when `sheet` (`s.sheet`); z-index 10

Scrim: `rgba(30,38,30,.45)` — tap → `closeSheet` = `set({ sheet: false })`.

Sheet: bottom-anchored, `background:#FAFBF7; border-radius:26px 26px 0 0;
padding:24px 22px 30px`. Grabber 38×4 `#D4D9CE`, margin-bottom 18.

### 11.1 VPN warning banner — only when `vpnOn`

`background:#FBEDE9; border:1px solid #E9C4BB; border-radius:14px;
padding:11px 13px; margin-bottom:14px; row; gap:10; align-items:flex-start`.

- MSR `vpn_lock` 19px `#BE5747`, margin-top 1px
- "Turn off your VPN" — 12.5px, weight 700, `#A5412F`
- "A VPN can send 911 the wrong location. Turn it off so your real spot is
  ready if you ever need help." — 11.5px `#9A5C50`, line-height 1.4
- Button: "I've turned it off" — inline-block, 11.5px, weight 700, `#fff` on
  `#BE5747`, radius 10, padding 6px 12px, margin-top 7px.
  Tap → `vpnClear` = `set({ vpnOn: false })`.

### 11.2 Active-place banner — when `hasActivePlace` (default true)

`background:#F4F7F1; border-radius:14px; padding:11px 13px;
margin-bottom:14px; row; gap:10; align-items:center`.

- MSR `{activePlaceIcon}` 19px `#5E7B60` FILL 1 (default `bed`)
- "`{activePlaceLabel}` `· auto-detected`" — label 12.5px weight 700
  `#2C3229`; the "· auto-detected" span weight 500 `#9AA093`.
  Default: **"My bedroom · auto-detected"**.
- "911 would get: `{activePlaceSub}`" — 11.5px `#6C7264`, margin-top 1px.
  Default: **"911 would get: Oakridge Court · Apt 4B · Floor 3"**.
- Right: "Change" — 11.5px, weight 700, `#5E7B60`.
  Tap → `placesManage` = `set({ pf:'places', placeEdit:null, pd:null,
  sheet:false })` (closes the sheet and opens the places manager).

### 11.3 Heading

- "How much check-in tonight?" — Lora serif, 21px, weight 500, `#2C3229`
- "Every option listens for your safewords. Depth just adds conversation." —
  13px `#848A7E`, margin-top 4px

### 11.4 Depth options (column, gap 10, margin-top 18)

Shared row anatomy: white card, radius 18, padding 14px 16px, row gap 12;
42×42 leading circle; title 15px weight 700 `#2C3229`; sub 12.5px `#848A7E`;
trailing chevron 20px.

1. **Quick start** — tap → `startQuick` = `setState(p => ({ session:true,
   sheet:false, sessionKind:'Quick start', ...armSafetyTimer(p) }))`.
   Border `1.5px solid #E8EBE3`. Circle `#E7EEE4`, MSR `bolt` 22px `#5E7B60`.
   Sub: "10 seconds — listening starts right away". Chevron `#AEB5A8`.
2. **Standard** (highlighted) — tap → `startStandard3` = `set({ sheet:false,
   std3:true, stdStep:1, sobYou:false, sobSam:false })`.
   Border `1.5px solid #5E7B60`; extra shadow `0 3px 12px rgba(94,123,96,.14)`.
   Circle `#5E7B60`, MSR `handshake` 22px `#fff`.
   Title row gap 8 with badge **"RECOMMENDED"** — 10px, weight 800, `#fff` on
   `#5E7B60`, radius 8, padding 2px 7px, letter-spacing .04em.
   Sub: "2 minutes — signatures, ground rules, safewords". Chevron `#5E7B60`.
3. **Full check-in** — tap → `startFull3` = `set({ sheet:false, ful3:true,
   fulStep:1, fsobYou:false, fsobSam:false, feel:'' })`.
   Border `1.5px solid #E8EBE3`. Circle `#E7EEE4`, MSR `spa` 22px `#5E7B60`.
   Sub: "10 minutes — feelings, health recap, ground rules". Chevron `#AEB5A8`.

### 11.5 Safety timer card (margin-top 14)

Card: white, `border:1.5px solid {stCardBorder}` — `#E6C3BB` when timer
enabled, `#E8EBE3` when off (default) — radius 18, padding 14px 16px.

Header row — tap → `stToggle` = toggle `s.stEnabled`:

- 42×42 circle `#F4DED8`, MSR `alarm` 22px `#BE5747`,
  `FILL {stFill}` (1 on / 0 off)
- "Safety timer `· optional`" — title 15px weight 700 `#2C3229`; the
  "· optional" span 11px weight 700 `#9AA093`
- Sub `{stRowSub}` — 12.5px `#848A7E`:
  - off (default) → "Off — a check-in that alerts your trusted contact if you
    go quiet"
  - on + trusted contact set → "On · `<1 hour|2 hours|3 hours>` — Maya alerted
    if you go quiet"
  - on, no contact → "On · `<duration>`"
- Toggle: 44×26, radius 14, track `{stTglBg}` (`#BE5747` on / `#D4D9CE` off),
  `transition:background .2s`; white 22×22 knob, left `20px`/`2px`,
  `transition:left .2s`, shadow `0 1px 3px rgba(0,0,0,.2)`.

Expanded content — only when `stEnabled` (margin-top 13):

- Label: "Check in within" — 11px, weight 700, `#848A7E`,
  letter-spacing .05em, uppercase, margin-bottom 7px
- Duration chips (row, gap 7), each `flex:1; text-align:center; 13px;
  weight 700; border-radius:12px; padding:9px 0; border:1.5px solid`:
  **"1 hr"** / **"2 hr"** / **"3 hr"** → `stPick60`/`stPick120`/`stPick180` =
  `set({ stDurMin: 60|120|180 })` (default 120). Selected chip: white text on
  `#BE5747`, border `#BE5747`; unselected: `#6C7264` on `#fff`, border `#E8EBE3`.
- If a trusted contact is set (`stHasContact` = `!!s.tcSet`):
  `background:#F4F7F1; border-radius:12px; padding:10px 12px; row; gap:9;
  align-items:flex-start; margin-top:11px` — MSR `contact_emergency` 18px
  `#5E7B60` + "If you don't tap **I'm safe** in time, we hold 2 minutes, then
  text Maya Chen (sister) your location. You can extend or clear it anytime."
  — 11.5px `#4B5145`, line-height 1.5 ("I'm safe" is `<b>`).
- If not (`stNoContact`, default) — tap → `tcOpenFn` = `set({ tcOpen: true })`:
  `background:#F9E9E5; border-radius:12px; padding:10px 12px; row; gap:9;
  align-items:center; margin-top:11px` — MSR `person_add` 18px `#BE5747` +
  "Add a trusted contact first — that's who we'd text if you go quiet." —
  11.5px `#7A3A30`, line-height 1.45 + MSR `chevron_right` 18px `#BE5747`.

Cancel: "Cancel" — centered, 14px, weight 600, `#848A7E`, padding 16px 0 0.
Tap → `closeSheet`.

Note: when a session starts with `stEnabled`, the timer arms:
`stPhase:'run', stEndAt: now + stDurMin·60000`. On expiry → `stPhase:'grace'`
(`stGraceAt = now + 120000`, i.e. the 2-minute hold), then → `'alerted'`.

---

## 12. Solo-mode age gate — shown when `soloGateOn` (`!!s.soloGate`); z-index 13

Opens instead of the start sheet when an **unlinked minor** (14 ≤ age < 18, no
paired partner, not yet `soloOk`) taps Start (see `openSheet`, §3.5).

Scrim: `rgba(30,38,30,.5)` — tap → `soloGateClose` = `set({ soloGate: false })`.

Sheet: bottom-anchored, `background:#FAFBF7; border-radius:26px 26px 0 0;
padding:24px 22px 30px; max-height:660px; overflow-y:auto`. Grabber 38×4
`#D4D9CE`.

- Header row (gap 9): MSR `shield_person` 24px `#8A6A2C` +
  "One check before you start" — Lora serif, 21px, weight 500, `#2C3229`
- Body — 13px `#6C7264`, line-height 1.55, margin-top 8px:
  "You’re not linked to a partner’s phone, so this would run in single-user
  mode. Because you’re under 18, Safer Yes needs the other person’s date of
  birth attested before it will start — this keeps you inside the legal peer
  range for `{myStateName}` (`{legalRangeText}`)."
  - `myStateName` from a 24-state name table keyed by `s.myState`
  - `legalRangeText` e.g. "16–19" or "16 and older" (computed from the state's
    age-of-consent/close-in-age model)
- Field block (margin-top 16):
  - Label: "Their date of birth" — 12px, weight 700, `#848A7E`,
    letter-spacing .04em, uppercase, margin-bottom 7px
  - `<input type="date">`, `max="2026-07-03"` (today), value `{soloDobVal}`,
    onChange → `setState({ soloDob: e.target.value })`. Style: full width,
    `background:#fff; border:1.5px solid #E8EBE3; border-radius:16px;
    padding:14px 16px; font-size:16px; color:#2C3229; outline:none`.
- Verdict banner (margin-top 12), one of:
  - **Legal** (`soloLegal`): `background:#E7EEE4; border-radius:14px;
    padding:12px 14px; row; gap:9` — MSR `verified_user` 19px `#55875D` +
    verdict 12.5px `#3E4A3F`, line-height 1.5:
    "Attested age `<X.X>` — within your legal peer range for `<state>`."
  - **Illegal** (`soloIllegal`): `background:#F6E1DC` — MSR `gavel` 19px
    `#BE5747` + verdict 12.5px `#7A3A30`:
    "Attested age `<X.X>` is outside your legal peer range
    (`<legalRangeText>`). Safer Yes won’t start a solo session with them."
  - (No DOB entered → neither banner.)
- Attestation checkbox — only when `soloLegal` (margin-top 14). Tap →
  `soloAttToggle` = toggle `s.soloAtt`. Row gap 10, align flex-start:
  - MSR `{soloCheckIcon}` 22px: `check_box` `#5E7B60` when checked,
    `check_box_outline_blank` `#AEB5A8` when not
  - "I attest this date of birth is accurate to the best of my knowledge. This
    attestation is signed and recorded." — 12.5px `#3E4A3F`, line-height 1.5
- Primary button (margin-top 16): "Attest & continue" — centered, 15px,
  weight 700, `#fff`, radius 16, padding 15px. Background `{soloProceedBg}`:
  `#5E7B60` when legal **and** attested, else `#C2C8BC` (disabled look).
  Tap → `soloProceed`:
  ```js
  soloProceed = () => {
    if (soloLegal !== true || !s.soloAtt) return;      // no-op unless valid
    setState({ soloGate: false, soloOk: true, sheet: true });  // → start sheet
  };
  ```
- Cancel: "Cancel" — centered, 14px, weight 600, `#848A7E`, padding 14px 0 0.
  Tap → `soloGateClose`.

Legality model (prototype-illustrative, "NOT legal advice" per source
comment): per-state `{ aoc, gap, floor }` for 24 states (AL, AK, AZ, CA, CO,
CT, DC, FL, GA, HI, IL, MA, MI, NV, NJ, NM, NY, NC, OH, OR, PA, TX, VA, WA);
default `{ aoc:16, gap:4, floor:13 }`. A pairing is legal when both ≥ aoc, OR
the younger ≥ floor AND |age gap| ≤ gap. Ages are fractional (years +
days/365, computed against 2026-07-03). Hard minimum to use the app at all:
14.0.

---

## 13. Quick color reference

| Token | Hex | Use |
|---|---|---|
| Sage primary | `#5E7B60` | CTAs, active tab, icons, rings |
| Sage tint | `#E7EEE4` | icon chips, secondary buttons, area fill |
| Go green | `#55875D` | check icons, "Connected"/"On" status, trend up |
| Deep green (dark cards) | `#26302A` | prep card, drill promo, certified bond |
| Bond gradient greens | `#2E3B30` → `#3F5340` | bond-ready card |
| Ink | `#2C3229` | titles |
| Muted text | `#848A7E` | subtitles |
| Secondary muted | `#6C7264` / `#6C7266` | body copy on sheets |
| Faint | `#AEB5A8` | chevrons, tertiary text |
| Disabled / inactive | `#C2C8BC` / `#9BA295` | unchecked icons, inactive tabs |
| Divider | `#EEF0E9` | hairlines |
| Card border | `#E8EBE3` | outlined cards, tab-bar top border |
| App canvas | `#F5F6F0` | phone background |
| Sheet background | `#FAFBF7` | all bottom sheets |
| Inset panel | `#F4F7F1` | active-place chips |
| Alert red | `#BE5747` | SOS, sign out, safety timer, red safeword |
| Red tints | `#F6E5E1` / `#F4DED8` / `#F9E9E5` / `#FBEDE9` | red icon chips/banners |
| Amber | `#C1902F` | yellow safeword dot, practice badge |
| Gold | `#C79A4B` | Sam avatar, drill shield, bond medal |
| Gold text (dark) | `#8A6A2C` | banners on `#EDE3CF` |
| Cream banner | `#EDE3CF` | STI nudge, anniversary, dial chip |
| Bond golds | `#E2CB96` / `#F0DCA8` / `#C7B58A` | bond eyebrows/medal |
| Grabber | `#D4D9CE` | sheet handles |
| Flash colors | `#4FA564` / `#E0A93A` / `#CE4634` | green/yellow/red flash |
| Ambient glow | `#9CF0A8` / `#FFCB4F` | in-session edge pulse |
