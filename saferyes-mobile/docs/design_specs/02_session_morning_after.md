# Design Spec 02 — Session, Check-in Flows, Morning-After & Safety Training

Faithful transcription of `design/saferyes-mobile/Safer Yes App.dc.html` lines 708–1531
(plus the supporting state logic at lines ~4700–7130), covering:

1. Session — live-grade listening screen (incl. safety-timer banners, silent mode, consent pulse, demo controls)
2. Red stop screen ("Everything stopped")
3. Standard check-in flow (4 steps)
4. Full check-in flow (6 steps)
5. Closeness dial sheet ("Lately, I'd like…")
6. Morning-after check-in (form / done / support) + 4 support detail screens (counselor, police, survivor matching, just-record-it)
7. Cooling-down training (Stop · Separate · Settle · Talk)
8. Emergency style chooser + separation drill

Reference screenshots: `screenshots/07-listening-live-score.png`, `08-red-stop.png`,
`09-morning-after.png`, `10-closeness-dial.png`, `14-emergency-style.png`.

---

## 0. Shared design tokens

### Fonts
- **Lora, serif** — display headings, safeword phrases, grades, timers.
- **Albert Sans, sans-serif** — everything else (body, labels, buttons); it is the app default.
- **'Material Symbols Rounded'** — icon font; `font-variation-settings:'FILL' 1` = filled variant (noted per icon below).

### Core palette (constants in code)
| Token | Hex | Use |
|---|---|---|
| `SP` | `#5E7B60` | Primary green (buttons, active chips) |
| `SPT` | `#E7EEE4` | Primary tint (inactive chip bg, light pills) |
| `SGRAY` | `#9BA295` | Inactive tab gray |
| `SGO` | `#55875D` | "Go" green (success, progress on final step) |
| `SDIS` | `#C2C8BC` | Disabled button/text |
| Light bg | `#F5F6F0` | Light screens background |
| Sheet bg | `#FAFBF7` | Bottom sheet background |
| Dark session bg | `#232B24` | Live listening screen |
| Dark training bg | `#26302A` | Training/drill screens |
| Red stop bg | `#3A2422` | Red stop screen |
| Ink | `#2C3229` | Primary dark text on light |
| Muted | `#848A7E` | Secondary text on light |
| Red | `#BE5747` | Stop/danger |
| Yellow | `#D9A648` (chips) / `#C1902F` (text/dots on light) | Caution |
| Session green | `#8FBE97` | Positive on dark |

### Keyframe animations (verbatim)
```css
@keyframes swPulse{0%,100%{transform:scale(1);opacity:.55}50%{transform:scale(1.18);opacity:1}}
@keyframes swBreathe{0%,100%{transform:scale(1)}50%{transform:scale(1.18)}}
@keyframes swFlashPulse{0%{opacity:0}10%{opacity:.94}28%{opacity:.32}48%{opacity:.94}70%{opacity:.18}100%{opacity:0}}
@keyframes swAmbient{0%,100%{opacity:.4}50%{opacity:1}}
@keyframes swSpin{to{transform:rotate(360deg)}}
@keyframes swWave{0%,100%{transform:scaleY(.35)}50%{transform:scaleY(1)}}
@keyframes bioPulse{0%,100%{transform:scale(1);box-shadow:0 0 0 0 rgba(94,123,96,.4)}50%{transform:scale(1.06);box-shadow:0 0 0 16px rgba(94,123,96,0)}}
```

### People model
```js
PEOPLE = {
  you:     { name: 'Jess', initial: 'J', color: '#5E7B60' },
  partner: { name: paired ? 'Sam' : 'Partner', initial: paired ? 'S' : 'P', color: '#A76B4F' },
}
```
Partner-name helpers (go generic when unlinked): `pName` = `'Sam'` / `'your partner'`;
`pNameCap` = `'Sam'` / `'Your partner'`; `pLabel` = `'Sam'` / `'Partner'`; `pInit` = `'S'` / `'P'`.

### Biometric gate (used by session actions)
Sensitive buttons don't run their action directly; they open a Face ID / fingerprint
confirmation dialog first: `openBio(key) = set({ bioAct: key, bioPhase: 'prompt', bioPinN: 0 })`.
- `bioImSafe = openBio('imSafe')` → on success runs `stImSafe` (`set({stPhase:'safe'})`).
  Label: **"Clear the safety check-in"**. Sub: *"Clearing a safety check-in stops the alert to your trusted contact — so only you can silence it, not someone holding your phone."*
- `bioEnd = openBio('end')` → on success runs `end3` (see §1.13).
  Label: **"End this session"**. Sub: *"Ending a session turns off your protection. Only the phone owner can do that."*

---

## 1. Session — live-grade listening screen

Visible when `session && ls7Live` (`ls7Live = !s.ls7Stopped`). `data-screen-label="Listening live score"`.

**Container:** full-screen, `background:#232B24`, `padding:52px 26px 24px`, flex column,
`align-items:center`, `gap:13px`, `text-align:center`. z-index 12. `{{ ambientEl }}` overlay behind (see §1.14).

### 1.1 Pulse orb (`{{ pulse }}`)
- Outer circle 110×110, `border-radius:50%`, `background:rgba(255,255,255,.12)`,
  `animation: swPulse 2.4s ease-in-out infinite`.
- Inner circle 72×72, `background:rgba(255,255,255,.16)`.
- Center icon: Material Symbols Rounded **`graphic_eq`**, 32px, `#fff`, FILL 1.

### 1.2 Title + session kind
- Title: **"Listening for your safewords"** — Lora serif, 22px, `#fff`.
- Subtitle `{{ sessionKind }}`: 12px, `#8B948A`, `margin-top:-4px`. Values set at session start:
  - Quick start → `'Quick start'`
  - Standard flow → `'Standard · check-in done in 1m 40s'`
  - Full flow → `'Full check-in · everything green'`
  - Prepped → `'Prepped earlier · re-signed just now'`

### 1.3 Connectivity + battery chips (row, gap 8, wrap, centered)
Both chips: `background:rgba(255,255,255,.07)`, `border:1px solid rgba(255,255,255,.14)`,
`border-radius:11px`, `padding:5px 10px`, text 11.5px `#CBD4C9`.

**Connectivity chip** (7×7 dot + text). onClick `{{ connCycle }}` (demo cycler:
ok → recon → offline → ok).
- `connChipDot`: ok `#7FB388` · recon `#D9A648` · offline `#BE5747`
- `connChipText`: unpaired → **"Detecting on this phone"**; ok → **"Sam's phone · in sync"**;
  recon → **"Reconnecting to Sam's phone…"**; offline → **"Sam's phone offline · you're still covered"**

**Battery chip** (icon 15px + text). onClick `{{ battCycle }}` (ok → low → critical → ok).
- Pct: ok 82% · low 14% · critical 6% (`battPctText` = `pct + '%'`)
- `battIcon`: ok `battery_full` · low `battery_2_bar` · critical `battery_alert`
- `battIconColor`: ok `#AEB5A8` · low `#F0DDB0` · critical `#E89A8B`

### 1.4 Resilience banner (`resilOn` = conn !== 'ok' || batt !== 'ok'; priority: critical battery > offline link > low battery > reconnecting)
Card: flex row gap 10, `border-radius:14px`, `padding:11px 13px`, full width, text-align left.
Icon 20px (FILL not set), title 12.5px w700, body 11.5px lh 1.45 mt 3.

| State | Title | Body | Icon | bg / border | icon / title / body colors |
|---|---|---|---|---|---|
| batt critical | `Battery critical · 6%` | paired: *"Safer Yes keeps listening in the background, but if your phone dies it can't call for help. Plug in now, or tell Sam so a phone stays awake."* · unpaired: *"…Plug in now to stay covered."* | `battery_alert` | `rgba(190,87,71,.16)` / `rgba(190,87,71,.4)` | `#E89A8B` / `#F0C9C1` / `#E7B4AB` |
| conn offline | `Link to Sam's phone lost` (unpaired: "your partner's phone") | *"You're still protected — your phone detects safewords on its own and can reach Neighbor 911 without a connection. Your lights just won't mirror on Sam's phone until it's back."* | `wifi_off` | `rgba(217,166,72,.14)` / `rgba(217,166,72,.42)` | `#F0DDB0` / `#F0DDB0` / `#E8CE9A` |
| batt low | `Battery low · 14%` | *"Listening continues. Plug in when you can so you stay covered for the whole session."* | `battery_2_bar` | same yellow as above | same yellow |
| recon | `Reconnecting…` | *"The link to Sam's phone dropped for a moment. Your phone never stopped listening — reconnecting now to re-sync your lights."* | `sync` | same yellow | same yellow |

### 1.5 Safety check-in banner (`stBannerOn` = session && stPhase truthy)
Timer engine: arm at session start if `stEnabled` → `stPhase:'run'`, `stEndAt = now + stDurMin*60000`
(default `stDurMin:120`). 1-second tick: at `stEndAt` → `stPhase:'grace'`, `stGraceAt = now + 120000`
(2-min grace); at `stGraceAt` → `stPhase:'alerted'`. `stContactFirst` = `'Maya'` if trusted contact set, else `'your trusted contact'`.
Countdown format `h:mm:ss` or `m:ss`.

**Phase `run` (`stRun`):** card `background:rgba(255,255,255,.07)`, border `rgba(255,255,255,.16)`,
radius 16, `padding:12px 14px`, column gap 10.
- Row: icon `alarm` 19px `#9BB89F` FILL 1 · left block: overline **"Safety check-in"** (11px w700
  `#8B948A`, ls .06em, uppercase) + line **"Maya alerted if you go quiet"** (12px `#CBD4C9`)
  · right: countdown `{{ stCountText }}` Lora 24px `#fff` tabular-nums.
- Buttons row (gap 8): **"I'm safe"** (flex 1, 13px w700, `#26302A` on `#9BB89F`, radius 12,
  pad 10 0) onClick `{{ bioImSafe }}`; **"+30 min"** (`#CBD4C9` on `rgba(255,255,255,.1)`,
  pad 10 16) onClick `{{ stExtend }}`.
- `stExtend` mutation: `setState(p => ({ stPhase:'run', stEndAt:(p.stPhase==='grace'?Date.now():p.stEndAt)+30*60000, stGraceAt:null }))`

**Phase `grace` (`stGrace`):** card `background:rgba(190,87,71,.2)`, border
`rgba(230,120,105,.55)`, radius 16, pad 12 14, **`animation: swAmbient 1.6s ease-in-out infinite`** (pulsing).
- Icon `notification_important` 19px `#F0A99B` FILL 1. Title **"Time's up — are you safe?"**
  (12.5px w700 `#F3B7AB`). Sub **"Texting Maya your location in {{ stGraceText }}"** (11.5px `#E7B4AB`).
- Buttons: **"I'm safe — cancel"** (flex 1, 13px w700 `#fff` on `#5E7B60`, radius 12, pad 11 0)
  onClick `{{ bioImSafe }}`; **"+30 min"** (`#F0DDB0` on `rgba(255,255,255,.1)`, pad 11 14) onClick `{{ stExtend }}`.

**Phase `alerted` (`stAlerted`):** card `rgba(190,87,71,.18)` / border `rgba(190,87,71,.5)`,
radius 16, pad 12 14, row gap 10, text left.
- Icon `mark_chat_read` 20px `#E89A8B`. Title **"Maya was texted your location"** (12.5px w700 `#F3B7AB`).
- Body **"Sent at the timer's end. If you're okay, let them know."** (11.5px `#E7B4AB` lh 1.45).
- Inline button **"I'm safe now"** (12px w700 `#fff` on `#5E7B60`, radius 11, pad 7 14)
  onClick `{{ stImSafe }}` = `set({ stPhase:'safe' })` (no bio gate here).

**Phase `safe` (`stSafe`):** card `rgba(155,184,159,.16)` / border `rgba(155,184,159,.4)`,
radius 16, pad 11 14, row gap 9, centered items, text left.
- Icon `check_circle` 19px `#9BB89F` FILL 1. Title **"Safety timer cleared"** (12.5px w700 `#C5DBC8`).
- Sub **"Maya wasn't contacted."** (11.5px `#AEC3B1`).
- Right link **"Dismiss"** (12px w700 `#9BB89F`) onClick `{{ stDismiss }}` = `set({ stPhase:null })`.

### 1.6 Session score card (always shown)
Card: `background:rgba(255,255,255,.07)`, border `rgba(255,255,255,.14)`, `border-radius:20px`,
`padding:14px 18px`, full width.
- Header row: overline **"Session score · live"** (11px w700 `#848A7E`, ls .08em, uppercase)
  ↔ grade `{{ ls7Grade }}` Lora 28px, color `{{ ls7Color }}`.
- Progress track: 6px tall, radius 3, `rgba(255,255,255,.12)`, mt 9. Fill: width `{{ ls7BarW }}`,
  bg `{{ ls7Color }}`, `transition: width .4s`.
- Note `{{ ls7Note }}`: 12px `#AEB5A8`, mt 8, lh 1.45.

**Grade model:** `grades = ['B','A−','A','A+','A++']`, index `gi = s.ls7 ?? 2` (starts at `'A'`).
- `ls7Color`: gi ≥ 3 → `#8FBE97`; gi === 2 → `#CBD4C9`; else `#D9A648`.
- `ls7BarW = ((gi+1)/5*100)+'%'`.
- `ls7Note` (in priority order): caution active → **"Yellow heard — slowing down, checking in"**;
  gi ≥ 4 → **"Ovation — both phones heard a clear yes"**; gi === 3 → **"Enthusiasm heard — score rising"**;
  gi === 2 → **"All green · steady"**; else → **"Recovering — keep talking to each other"**.

### 1.7 Yellow caution card (`ls7CautionOn` = !!s.ls7Caution)
Card: column gap 6, `background:rgba(217,166,72,.14)`, border `rgba(217,166,72,.42)`, radius 14,
pad 10 13, full width.
- Row: 24×24 avatar circle bg `{{ brakeAvBg }}` (caller's PEOPLE color) with initial
  `{{ brakeInitial }}` (11px w700 `#fff`) + **"{{ brakeName }} called yellow"** (12.5px w700 `#F0DDB0`).
- Body: **"Stop · Separate · Settle, then check in. Only {{ brakeName }} can lift it."**
  (11.5px `#E8CE9A` lh 1.45). `brakeName/Initial/AvBg` from `PEOPLE[s.ls7By || 'you']`.

### 1.8 Green-blocked pill (`ls7BlockedOn` = !!s.ls7Blocked)
Row gap 8, `background:rgba(190,87,71,.16)`, border `rgba(190,87,71,.4)`, radius 14, pad 8 13.
- Icon `block` 16px `#E89A8B`.
- Text: **"{{ blockedName }}'s green can't lift this — only {{ ownerName }} can"** (11.5px `#E7B4AB`
  lh 1.4). `blockedName = PEOPLE[s.ls7Blocked].name`, `ownerName = PEOPLE[s.ls7By || 'you'].name`.

### 1.9 Not-recording pill (always)
Row gap 7, `border:1px solid rgba(255,255,255,.18)`, radius 14, pad 6 13.
- 7×7 dot `#7FB388` + text **"Not recording — unless a conflict goes yellow or red"** (11.5px `#CBD4C9`).

### 1.10 Silent · non-verbal mode row (always) — onClick `{{ silToggle }}` (`setState(p => ({silent: !p.silent}))`)
Row: full width, gap 11, radius 16, pad 11 14.
- `silRowBg`: on `rgba(143,190,151,.14)` / off `rgba(255,255,255,.06)`.
- `silRowBorder`: on `rgba(143,190,151,.4)` / off `rgba(255,255,255,.14)`.
- Icon `sign_language` 20px FILL 1, `silIconColor`: on `#8FBE97` / off `#AEB5A8`.
- Title **"Silent · non-verbal mode"** (12.5px w700 `#fff`).
- Sub `{{ silSub }}` (11px `#B7C0B4` lh 1.4): on → **"On — steer by tapping, mic not required"**;
  off → **"Deaf, hard-of-hearing, or can't speak safely? Tap instead."**
- Toggle: 44×26 track radius 13, `silTglBg`: on `#6E9E77` / off `rgba(255,255,255,.2)`,
  `transition: background .2s`. Knob 22×22 white circle, top 2, `left: {{ silKnobX }}`
  (on `20px` / off `2px`), `box-shadow:0 1px 3px rgba(0,0,0,.25)`, `transition: left .2s`.

**Silent tap panel** (shown when `silent`): card full width, `rgba(255,255,255,.05)` bg,
border `rgba(255,255,255,.14)`, radius 16, pad 13, column gap 9.
- Overline: **"Tap to steer — no need to speak"** (10.5px w700 `#9AA79B`, ls .06em, uppercase, left).
- 3 buttons (row gap 8; each flex 1, 13px w700, radius 14, pad 15 4):
  - **"Yes"** — `#232B24` on `#8FBE97` — onClick `{{ silYes }}`:
    ```js
    setState(p => {
      const owner = p.ls7By;
      if (p.ls7Caution && owner && owner !== 'you') return { ls7Blocked:'you', flash:'green', flashN:(p.flashN||0)+1 };
      return { ls7: Math.min(4,(p.ls7==null?2:p.ls7)+1), ls7Caution:false, ls7By:null, ls7Blocked:null, cpStage:0, flash:'green', flashN:(p.flashN||0)+1 };
    })
    ```
  - **"Ease off"** — `#232B24` on `#D9A648` — onClick `{{ silYellow }}` =
    `setState(p => ({ ls7: Math.max(0,(p.ls7==null?2:p.ls7)-2), ls7Caution:true, ls7By:'you', ls7Blocked:null, flash:'yellow', flashN:(p.flashN||0)+1 }))`
  - **"Stop"** — `#fff` on `#BE5747` — onClick `{{ silRed }}` =
    `setState(p => ({ ls7Stopped:true, ls7StopBy:'you', flash:'red', flashN:(p.flashN||0)+1 }))`
- Footnote: **"A soft buzz confirms each tap and your partner sees the same colour change. Works when you can't speak — or in a language voice detection can't follow yet."** (11px `#9AA79B` lh 1.4, left).

### 1.11 Consent pulse card (`cpCardOn` = cpOn && session && !ls7Stopped; `cpOn` defaults true, `cpInterval` default 5, `cpStage` 0 = calm, ≥1 = nudge pending)
Card: full width, radius 16, pad 12 15, text left. `cpNud = cpStage >= 1`.
- `cpCardBg`: nudge `rgba(224,193,120,.14)` / calm `rgba(255,255,255,.07)`.
- `cpCardBorder`: nudge `rgba(224,193,120,.4)` / calm `rgba(255,255,255,.14)`.
- 32×32 circle `cpDotBg`: nudge `rgba(224,193,120,.22)` / calm `rgba(143,190,151,.2)`;
  icon `favorite` 18px FILL 1, `cpDotColor`: nudge `#E8CE9A` / calm `#8FBE97`.
- `cpTitle` (12.5px w700 `#fff`): nudge **"A gentle nudge"** / calm **"Consent pulse · on"**.
- `cpSub` (11px `#B7C0B4` lh 1.4): nudge **"One soft buzz on your phone. Say “Yes, yes” if you're into it — nothing happens if you don't."** / calm **"A soft nudge every 5 min. Say “Yes, yes” anytime to lift the score."** (interval text = `cpInterval`).

### 1.12 Demo section (above End button; top border `1px dashed rgba(255,255,255,.15)`, pt 11)
- Overline **"Demo — whose voice, then the event"** (10px w700 `#848A7E`, ls .08em, uppercase, mb 8).
- Speaker toggle row (gap 6, mb 8) — two chips (flex 1, 11px w700, radius 10, pad 7 4, with
  16×16 initial circle: J on `#5E7B60`, `{{ pInit }}` on `#A76B4F`):
  - **"Jess"** onClick `{{ setSpkYou }}` = `set({ spk:'you' })`. Active: bg `rgba(143,190,151,.28)`,
    color `#DCECDD`; inactive: bg `rgba(255,255,255,.06)`, color `#8B948A`.
  - **"{{ pLabel }}"** (Sam) onClick `{{ setSpkPartner }}` = `set({ spk:'partner' })`. Active: bg
    `rgba(167,107,79,.32)`, color `#F0D9CD`; inactive same as above.
- Event row (gap 8; each flex 1, 12px w700, radius 12, pad 10 4):
  - **"“Yes, yes!”"** — `#232B24` on `#8FBE97` — onClick `{{ ev7Go }}`:
    ```js
    setState(p => {
      const by = p.spk || 'you';
      // Only the person who called the yellow can lift it
      if (p.ls7Caution && p.ls7By && p.ls7By !== by) {
        return { flash:'green', flashN:(p.flashN||0)+1, ls7Blocked:by, ls7BlockedN:(p.ls7BlockedN||0)+1 };
      }
      return { ls7: Math.min(4,(p.ls7==null?2:p.ls7)+1), ls7Caution:false, ls7By:null, ls7Blocked:null, cpStage:0, flash:'green', flashN:(p.flashN||0)+1 };
    })
    ```
  - **"“Yellow”"** — `#232B24` on `#D9A648` — onClick `{{ ev7Yellow }}` =
    `setState(p => ({ ls7: Math.max(0,(p.ls7==null?2:p.ls7)-2), ls7Caution:true, ls7By:p.spk||'you', ls7Blocked:null, flash:'yellow', flashN:(p.flashN||0)+1 }))`
  - **"“Red light”"** — `#fff` on `#BE5747` — onClick `{{ ev7Red }}` =
    `setState(p => ({ ls7Stopped:true, ls7StopBy:p.spk||'you', flash:'red', flashN:(p.flashN||0)+1 }))`
- If `cpCardOn`: nudge button `{{ cpStepLabel }}` (mt 8, centered, 11.5px w700 `#E9EEE7` on
  `rgba(255,255,255,.1)`, radius 12, pad 9) onClick `{{ cpNudge }}` = `set({ cpStage:1 })`.
  Label: nudge pending → **"Nudging — tap “Yes, yes” to answer"** / calm → **"Simulate a nudge"**.

### 1.13 End session button
Full width, centered, 14px w700 `#fff`, `border:1.5px solid rgba(255,255,255,.4)`, radius 16,
pad 12. Text **"End session"**. onClick `{{ bioEnd }}` (bio gate) → runs `end3`:
```js
vals.end3 = () => this.setState(p => {
  const base = { session:false, ls7:2, ls7Caution:false, ls7Stopped:false, ls7By:null, ls7StopBy:null, ls7Blocked:null, spk:'you', stPhase:null, stEndAt:null, stGraceAt:null };
  // Counting rule: clean green end (not practice, no red/stop, no unresolved yellow)
  // advances the streak; a red resets it and severs any certified bond; practice never counts.
  const redThisSession = !!p.ls7Stopped;
  const yellowOpen = !!p.ls7Caution && !p.ls7Stopped;
  if (p.practice) return base;
  if (redThisSession) {
    base.bondGreens = 0;
    if (p.bondCertified) { base.bondCertified=false; base.bondJournaled=false; base.bondSevered=true; base.bondSeverCause='red'; }
  } else if (yellowOpen) {
    base.bondGreens = 0; // ended with a yellow still open — streak breaks
  } else {
    base.bondGreens = Math.min(9, (p.bondGreens || 0) + 1);
  }
  return base;
});
```

### 1.14 Ambient breathing glow (`{{ ambientEl }}`)
A soft continuous edge-pulse in the state color, absolutely positioned over the whole phone
frame (`inset:0`, `pointer-events:none`, z-index 20, `border-radius:34`).
- `AMB = { green:'#9CF0A8', yellow:'#FFCB4F' }`; key = stopped → none; caution → yellow; else green.
- Duration: yellow `2.6s`, green `4s`; `animation: swAmbient <dur> ease-in-out infinite`.
- Inner frame: `border: 24px solid <color>`, `box-shadow: inset 0 0 34px 6px <color>`, radius 34.

### 1.15 Full-screen safeword flash (`{{ flashEl }}`)
Triggered by any `flash` state change (keyed with `flashN` counter so it replays).
- `FLASH = { green:'#4FA564', yellow:'#E0A93A', red:'#CE4634' }`.
- Overlay: `inset:0`, solid bg in flash color, `pointer-events:none`, z-index 60, radius 34,
  starts `opacity:0`, `animation: swFlashPulse 1.5s ease-out both` (double-flash decay per keyframes above).

---

## 2. Red stop screen ("Everything stopped")

Visible when `session && ls7Stopped`. `data-screen-label="Red stop"`.

**Container:** full-screen, `background:#3A2422`, `padding:56px 28px 30px`, flex column,
centered both axes, `gap:15px`, text-align center.

- Icon disc: 80×80 circle `rgba(190,87,71,.25)`; icon **`front_hand`** 38px `#E89A8B` FILL 1.
- Title: **"Everything stopped"** — Lora, 27px, w500, `#fff`.
- Who-called pill: row gap 9, `background:rgba(190,87,71,.2)`, border `rgba(190,87,71,.4)`,
  radius 14, pad 8 14. 24×24 avatar circle bg `{{ stopByBg }}` with `{{ stopByInitial }}` (11px
  w700 `#fff`) + **"{{ stopByName }} said red light"** (12.5px w700 `#F0C9C1`).
  `stopBy = s.ls7StopBy || 'partner'`; name/initial/bg from PEOPLE.
- Body (13.5px `#D9B5AE` lh 1.6): **"Both phones responded — lights up, session over. A 30-second clip was sealed to tonight's record and auto-deletes Aug 1 unless one of you keeps it. Now: Stop · Separate · Settle."**
- Spacer `flex:1; max-height:36px`.
- Button **"We're okay — end quietly"**: full width, 14.5px w700, `#3A2422` on `#fff`, radius 16,
  pad 14. onClick `{{ end3 }}` (direct, no bio gate — see §1.13; a red end resets `bondGreens` to 0 and severs a certified bond).
- Button **"Get help — Neighbor 911"**: full width, 14.5px w700, `#fff` on `#BE5747`, radius 16,
  pad 14. onClick `{{ sosFromStop }}`:
  ```js
  setState(p => ({ session:false, ls7:2, ls7Caution:false, ls7Stopped:false, ls7By:null, ls7StopBy:null, ls7Blocked:null, spk:'you', sos:1, stPhase:null, stEndAt:null, stGraceAt:null, bondGreens:0, ...(p.bondCertified ? { bondCertified:false, bondSevered:true } : {}) }))
  ```

---

## 3. Standard check-in flow (`std3`, steps `stdStep` 1–4)

`data-screen-label="Standard flow"`, full-screen overlay, `background:#F5F6F0`, z-index 12.
Every step: `padding:56px 24px 36px`, flex column `gap:14px`.

**Shared step chrome:**
- Header row: step 1 shows **"Cancel"** (13px w600 `#848A7E`) onClick `{{ stdClose3 }}` =
  `set({ std3:false, stdStep:1, sobYou:false, sobSam:false })`; steps 2–4 show back control
  (`arrow_back_ios_new` 16px + **"Back"**, `#5E7B60` 13px w600) onClick `{{ stdBack }}` =
  `setState(p => ({ stdStep: Math.max(1, p.stdStep-1) }))`. Right side: `{{ stdLabel }}` =
  `'Step N of 4'` (12px `#848A7E`).
- Progress bar: 5px track `#E7EEE4` radius 3; fill `width: stdProg` = `N/4*100%`, bg `#5E7B60`
  (`#55875D` on step 4), `transition: width .3s`.
- Flow entry: `startStandard3 = set({ sheet:false, std3:true, stdStep:1, sobYou:false, sobSam:false })`.

### Step 1 — Sobriety (`stdIs1`)
- H1 (Lora 25px w500 `#2C3229`, mt 8): **"Clear of alcohol & drugs?"**
- Body (13.5px `#848A7E` lh 1.55): **"Consent isn't real if either of you is impaired. Confirm you've had no alcohol or drugs tonight that could cloud a yes — or a no. Tap your name when that's true."**
- Two person cards (row gap 12, mt 6; each flex 1, radius 20, pad 20 14, centered,
  border 1.5px). Toggle state via `sob('sobYou'/'sobSam')`:
  - off: bg `#fff`, border `#E8EBE3`, icon `radio_button_unchecked` color `#C2C8BC`
  - on: bg `#E9F1E9`, border `#55875D`, icon `check_circle` color `#55875D`
  - Card 1: 52×52 avatar `#5E7B60` "J" (20px w600 white) · name **"Jess"** (14.5px w700 `#2C3229`
    mt 10) · status icon 24px FILL 1 mt 6. onClick `{{ sobYouTap }}` = `setState(p => ({sobYou: !p.sobYou}))`.
  - Card 2: avatar `#C79A4B` `{{ pInit }}` · **"{{ pLabel }}"** (Sam). onClick `{{ sobSamTap }}` =
    `setState(p => ({sobSam: !p.sobSam}))`.
- Note (12px `#848A7E` lh 1.5): **"Had a few? No judgment — Safer Yes will suggest waiting and can set a check-back reminder."**
- Spacer, then footnote (11.5px `#848A7E` lh 1.45 centered): **"Sam's phone nearby? You'd each sign on your own — Safer Yes switches to duo automatically."** (`{{ pNameCap }}` = "Sam"/"Your partner")
- CTA: centered, 15px w700 `#fff`, radius 18, pad 15, with icon `fingerprint` 20px + text
  **"Sign for both — Face ID / fingerprint"**. bg `{{ std1BgG }}` = both confirmed ? `#5E7B60` : `#C2C8BC`.
  onClick `{{ std1Continue }}` = `if (sobYou && sobSam) setState({ stdStep: 2 })`.

### Step 2 — Ground rules (`stdIs2`)
- H1: **"Your ground rules"**
- Sub `{{ grFlowSub }}` (13.5px `#848A7E`): `'<n> of them, as you agreed on May 12.'`
  (rules count; `grStamp` default `'May 12'`).
- Rules card: bg `#fff`, radius 20, `box-shadow:0 1px 4px rgba(44,50,41,.05)`, mt 4. Each row
  (`{{ grList }}`, default rules): pad 15 18, bottom border `#EEF0E9`, 8×8 diamond
  (radius 2, bg `#5E7B60`, rotate 45°) + rule text 14.5px `#2C3229`. Default `GR_DEF`:
  1. **"Condoms, every time"**
  2. **"Check in before anything new"**
  3. **"“Yellow” means pause, no questions"**
- Link **"Edit rules"** (centered 13px w600 `#5E7B60`, pad 4) onClick `{{ grOpen2 }}` (opens ground-rules editor, out of scope here).
- CTA **"Still good — continue"** (15px w700 `#fff` on `#5E7B60`, radius 18, pad 15) onClick
  `{{ stdNext2 }}` = `set({ stdStep: 3 })`.

### Step 3 — Say them out loud (`stdIs3`)
- H1: **"Say them out loud"**
- Body: **"Take turns. Your phones learn tonight's voices — and hearing the words makes them easy to reach for later."**
- Two phrase cards (column gap 12, mt 8; each bg `#fff`, radius 20, pad 20, centered, shadow
  `0 1px 4px rgba(44,50,41,.05)`):
  - 12×12 dot `#BE5747` + **"“Red light”"** (Lora 24px `#2C3229`); caption **"Stops everything, both phones respond"** (12.5px `#848A7E` mt 4).
  - 12×12 dot `#C1902F` + **"“Yellow”"** (Lora 24px); caption **"Slow down and check in"**.
- CTA **"We said them"** (same style as step-2 CTA) onClick `{{ stdNext3 }}` = `set({ stdStep: 4 })`.

### Step 4 — Both green (`stdIs4`, text-align center)
- Overlapping avatar pair, centered: each 92×92 circle, `border:4px solid #55875D`, bg `#fff`,
  containing 64×64 avatar (J on `#5E7B60`; `{{ pInit }}` on `#C79A4B`; 24px w600 white); second
  overlaps with `margin-left:-16px`.
- H1 (Lora 27px w500 `#2C3229`): **"You're both green"**
- Body (13.5px `#848A7E` lh 1.5): **"Check-in done in 1 minute 40 seconds."** `<br>` **"Have a lovely evening."**
- CTA **"Begin listening now"** (15px w700 `#fff` on `#55875D`, radius 18, pad 15) onClick
  `{{ stdBegin3 }}` = `setState(p => ({ std3:false, stdStep:1, sobYou:false, sobSam:false, session:true, sessionKind:'Standard · check-in done in 1m 40s', ...this._armAt(p) }))`
  (`_armAt` arms the safety timer if `stEnabled`).
- Secondary **"Save for later tonight"** (15px w700 `#5E7B60` on `#E7EEE4`, radius 18, pad 15)
  onClick `{{ prep3Save }}` = `set({ std3:false, ful3:false, stdStep:1, fulStep:1, prep3:true, sobYou:false, sobSam:false, fsobYou:false, fsobSam:false, feel:'', tab:'home' })`.

---

## 4. Full check-in flow (`ful3`, steps `fulStep` 1–6)

`data-screen-label="Full flow"`, same chrome as Standard but label `'Step N of 6'`,
progress `N/6*100%`. Entry: `startFull3 = set({ sheet:false, ful3:true, fulStep:1, fsobYou:false, fsobSam:false, feel:'' })`.
Cancel (step 1): `{{ fulClose3 }}` = `set({ ful3:false, fulStep:1, fsobYou:false, fsobSam:false, feel:'' })`.
Back (steps 2–6): `{{ fulBack }}` = `setState(p => ({ fulStep: Math.max(1, p.fulStep-1) }))`.

### Step 1 — Sobriety (`fulIs1`)
Identical layout to Standard step 1 with these differences:
- Body copy: **"No alcohol or drugs tonight that could impair a yes — or a no? Each of you, tap your name to confirm."**
- No "Had a few?" note.
- State keys `fsobYou`/`fsobSam`, taps `{{ fsobYouTap }}`/`{{ fsobSamTap }}` (toggles), CTA bg
  `{{ ful1BgG }}` (both ? `#5E7B60` : `#C2C8BC`), onClick `{{ ful1Continue }}` =
  `if (fsobYou && fsobSam) setState({ fulStep: 2 })`.
- Same fingerprint CTA text **"Sign for both — Face ID / fingerprint"**, same duo footnote.

### Step 2 — Feelings (`fulIs2`)
- H1: **"How are you feeling?"**
- Body: **"One word each. Sam answers on their phone — you won't see each other's answer unless you both share."**
- Feeling chips (wrap, gap 10, mt 8; each 14px w700, radius 16, pad 12 20):
  **"Excited"**, **"Comfortable"**, **"Nervous"**, **"Unsure"**. Selected: bg `#5E7B60`
  color `#fff`; unselected: bg `#E7EEE4` color `#5E7B60`. onClick `feel<X>Tap` = `set({ feel:'<X>' })` (single select).
- Note (12px `#848A7E` lh 1.5): **"“Nervous” or “Unsure” gently slows the flow down — more talking, no rushing."**
- CTA **"Continue"**, bg `{{ ful2BgG }}` = feel chosen ? `#5E7B60` : `#C2C8BC`, onClick
  `{{ ful2Continue }}` = `if (feel) setState({ fulStep: 3 })`.

### Step 3 — Health recap (`fulIs3`)
- H1: **"Health recap"** · sub (13.5px `#848A7E`): **"What you've set up together — still accurate?"**
- Two rows (each bg `#fff`, radius 20, pad 15 18, shadow `0 1px 4px rgba(44,50,41,.05)`, row
  gap 12, icon `check_circle` 21px `#55875D` FILL 1):
  - **"Birth control"** (14.5px w600 `#2C3229`) / **"Hormonal IUD + condoms · five nines ★"** (12px `#848A7E`)
  - **"STI status"** / **"Both tested this year · shared privately"**
- CTA **"Still accurate — continue"** onClick `{{ ful3Next }}` = `set({ fulStep: 4 })`.

### Step 4 — Ground rules (`fulIs4`)
- H1: **"Your ground rules"** (no sub). Same rules card as Standard step 2 (same `grList`).
- CTA **"Still good — continue"** onClick `{{ ful4Next }}` = `set({ fulStep: 5 })`.

### Step 5 — Say them out loud (`fulIs5`)
- H1: **"Say them out loud"** · body: **"Take turns — the phones learn tonight's voices."**
- Same two phrase cards as Standard step 3 but **without** the captions (dot + phrase only):
  `#BE5747` + **"“Red light”"**; `#C1902F` + **"“Yellow”"** (Lora 24px `#2C3229`).
- CTA **"We said them"** onClick `{{ ful5Next }}` = `set({ fulStep: 6 })`.

### Step 6 — Both green (`fulIs6`, centered)
Same avatar pair + **"You're both green"** as Standard step 4.
- Body: **"Full check-in complete — feelings shared, health confirmed, rules refreshed."**
- CTA **"Begin listening now"** onClick `{{ fulBegin3 }}` =
  `setState(p => ({ ful3:false, fulStep:1, fsobYou:false, fsobSam:false, feel:'', session:true, sessionKind:'Full check-in · everything green', ...this._armAt(p) }))`
- Secondary **"Save for later tonight"** onClick `{{ prep3Save }}` (same as §3 step 4).

---

## 5. Closeness dial sheet (`dial3`) — "Lately, I'd like…"

Modal bottom sheet, z-index 10. Scrim: `rgba(30,38,30,.45)` full-screen, onClick `{{ dial3Close }}`
= `set({ dial3:false })`. Sheet: anchored bottom, bg `#FAFBF7`, `border-radius:26px 26px 0 0`,
`padding:22px 22px 28px`, `max-height:640px`, scrollable. `data-screen-label="Closeness sheet"`.
Entry: `dial3Open = set({ dial3:true })`.

- Grab handle: 38×4, radius 2, `#D4D9CE`, centered, mb 16.
- Title: **"Lately, I'd like…"** — Lora 21px w500 `#2C3229`.
- Want chips (row gap 9, mt 14; each flex 1, 13px w700, radius 14, pad 12 2):
  **"More"** / **"The same"** / **"Less, for now"**. Keys More/Same/Less; selected bg `#5E7B60`
  color `#fff`, unselected bg `#E7EEE4` color `#5E7B60`. onClick `iwW<K>Tap` = `set({ iwWant:'<K>' })`.

### Conditional — `iwWantMore` (want === 'More')
- Section label **"Cues to share — optional"** (12px w700 `#848A7E`, ls .06em, uppercase, margin 16 0 8).
- 3 cue rows (column gap 8; each radius 14, pad 11 14, border 1.5px, row gap 10). Toggle
  (multi-select array `iwCues`): off → bg `#fff`, border `#E8EBE3`, icon `add_circle` color `#C2C8BC`;
  on → bg `#E7EEE4`, border `#5E7B60`, icon `check_circle` color `#5E7B60` (icon 20px FILL 1; text 13px w600 `#2C3229`):
  1. **"A hand on your shoulder = “try me”"**
  2. **"Candle lit on the nightstand"**
  3. **"Our playlist on = green light"**
  - onClick `iwC<i>Tap`: `setState(p => { const cur=p.iwCues||[]; return { iwCues: cur.includes(i) ? cur.filter(x=>x!==i) : cur.concat(i) }; })`
- Section label **"Green evenings — optional"** (same style).
- Day chips row (gap 6): **"Mo" "Tu" "We" "Th" "Fr" "Sa" "Su"** (each flex 1, 11.5px w700,
  radius 10, pad 10 0; selected `#5E7B60`/`#fff`, unselected `#E7EEE4`/`#5E7B60`). Multi-select
  array `iwZones` (keys Mon…Sun), toggled like cues via `iwD<Day>Tap`.
- Footnote: **"Computed from calendar free/busy blocks on this phone — no AI involved."** (10.5px `#AEB5A8`, mt 7).

### Conditional — `iwWantLess` (want === 'Less')
- Section label **"Say more — optional"** (same style).
- Text input: placeholder **"A sentence, or nothing at all"**; full width, bg `#fff`, border
  1.5px `#E8EBE3`, radius 14, pad 12 14, Albert Sans 13.5px `#2C3229`. value `{{ iwNote }}`,
  onChange `{{ iwNoteChange }}` = `setState({ iwNote: e.target.value })`.
- Toggle row (mt 8, radius 14, pad 11 14, row gap 10): **"I'm open to talking it through"**
  (13px w600 `#2C3229`). States as cue rows (`iwTalk` boolean): icon `check_circle`/`add_circle`,
  colors `#5E7B60`/`#C2C8BC`, bg `#E7EEE4`/`#fff`, border `#5E7B60`/`#E8EBE3`.
  onClick `{{ iwTalkTap }}` = `setState(p => ({ iwTalk: !p.iwTalk }))`.

### Footer (always)
- Note (11.5px `#848A7E` lh 1.5, mt 12): **"A signal, never a demand — a “less” needs no reason, though one may ride along if you want."**
- CTA **"Send to Sam"** (centered 14.5px w700 `#fff`, radius 16, pad 14, mt 12). bg
  `{{ iwNextBg }}` = want chosen ? `#5E7B60` : `#C2C8BC`. onClick `{{ dial3Send }}` =
  `if (iwWant) setState({ dial3:false, iwDone:true })`.
- **"Cancel"** (centered 13px w600 `#848A7E`, pad 12 0 0) onClick `{{ dial3Close }}`.

### Home-card feedback after send (for reference — rendered elsewhere)
- `iwCardTitle`: not sent → **"How close, lately?"**; sent More → **"Signal sent — more closeness"**;
  Less → **"Signal sent — less for now"**; Same → **"Signal sent — happily in sync"**.
- `iwCardSub`: not sent → **"Tell Sam you'd welcome more — or need less — without making it a whole conversation"**;
  sent More → `'<n> cue(s) shared'` (or **"No cues yet"**) + `' · green: Mon, Tue…'` if days picked;
  sent Less → `iwTalk` ? **"Sam knows — and that you're open to talking"** : **"Sam simply knows — no reasons needed"**;
  sent Same → **"Sam knows you're content as-is"**.

---

## 6. Morning-after check-in (`ma3`, view `ma7`: 'form' | 'done' | 'support')

`data-screen-label="Morning after"`, full-screen, bg `#F5F6F0`, z-index 12, scrollable.
Entry `ma3Open = set({ ma3:true, ma7:'form' })`. Exit `ma3Done = set({ ma3:false, ma7:'form', maRate:'', maPressure:'', maOv:'', maOvOpen:false })`.

### 6.1 Form (`ma7IsForm`) — padding 58 26 30, column gap 16
- Back control: `arrow_back_ios_new` 18px + **"Home"** (`#5E7B60` 14px w600) onClick `{{ ma3Done }}`.
- H1: **"About last night"** — Lora 26px w500 `#2C3229`.
- Question 1 label: **"How was it, for you?"** (13px w700 `#848A7E`, ls .06em, uppercase, mb 10).
  Chips (row gap 9; each flex 1, 13.5px w700, radius 15, pad 13 4): **"Wonderful"**, **"Good"**,
  **"Not right"** (keys Wonderful/Good/NotRight). Selected bg `#5E7B60`/color `#fff`; unselected
  bg `#E7EEE4`/color `#5E7B60`. onClick `maR<K>Tap` = `set({ maRate:'<K>' })`.
- Question 2 label: **"Any pressure, or a boundary crossed?"** (same style).
  Chips: **"None"**, **"Some — I want to say more"** (keys None/Some). Same chip styling.
  onClick `maP<K>Tap` = `set({ maPressure:'<K>' })`.
- Note (12px `#848A7E` lh 1.5): **"Honest answers make the scores mean something. "Not right" or "Some" never notifies Sam."**
- CTA **"Done"** (centered 15px w700 `#fff`, radius 18, pad 15). bg `{{ ma7SubmitBg }}` = both
  answered ? `#5E7B60` : `#C2C8BC`. onClick `{{ ma7Submit }}`:
  `if (!maRate || !maPressure) return; setState({ ma7: maPressure === 'Some' ? 'support' : 'done' })`.

### 6.2 Done (`ma7IsDone`) — padding 56 26 28, column gap 13, centered text
- Grade badge: 92×92 circle, `border:4px solid {{ ma7GradeColor }}`, bg `#fff`; grade
  `{{ ma7Grade }}` Lora 32px in same color.
  - `gradeMap = { Wonderful:'A+', Good:'A', NotRight:'B−' }`; `ma7Grade = s.maOv || gradeMap[maRate] || 'A'`.
  - `ma7GradeColor`: `'A+'` → `#55875D`; other A-grades → `#5E7B60`; else → `#C1902F`.
- Title `{{ ma7DoneTitle }}` (Lora 24px w500 `#2C3229`): NotRight → **"Logged — thanks for being honest"**;
  otherwise → **"Logged — all clear"**.
- Sub `{{ ma7DoneSub }}` (13px `#848A7E` lh 1.55):
  - NotRight: **"“Not right” caps last night at B− before session cues — yellows or a red pull it lower. Honest scores keep the whole system honest."**
  - Good: **"A solid A. Last night's score blends your check-in, the session cues, and both morning answers."**
  - Wonderful/default: **"Last night's score blends your check-in, the session itself, and both morning answers. It's in your journal now."**
- If override closed (`ma7OvClosed`): underlined link **"Doesn't feel right? Set the grade yourself"**
  (13px w600 `#5E7B60`, `text-underline-offset:3px`) onClick `{{ ma7OvToggle }}` =
  `setState(p => ({ maOvOpen: !p.maOvOpen }))`.
- If override open (`ma7OvOpen`): card bg `#fff`, radius 18, pad 14, shadow `0 1px 4px rgba(44,50,41,.05)`.
  - Label **"Your score — the one that counts"** (12px w700 `#848A7E`, ls .06em, uppercase, mb 9).
  - Grade buttons row (gap 7; each flex 1, 13px w700, `border:1px solid #E8EBE3`, radius 11,
    pad 9 0): **"A+" "A" "B+" "B" "B−" "C"**. Selected: bg `#5E7B60` color `#fff`; unselected:
    bg `#fff` color `#5E7B60`. onClick `maOv<K>Tap` = `set({ maOv:'<grade>' })`.
  - If `ma7OvLogged` (`!!s.maOv`): row centered mt 10 — icon `history_edu` 15px `#848A7E` +
    **"Override logged — your score stands, the computed one stays in the sealed record"** (11.5px `#848A7E`).
- Bottom button **"Done"** (centered 14.5px w700 `#5E7B60` on `#E7EEE4`, radius 16, pad 14)
  onClick `{{ ma3Done }}`.

### 6.3 Support hub (`ma7IsSupport`) — padding 58 26 30, column gap 14 (reached when pressure = "Some")
- Icon disc: 64×64 circle `#E7EEE4`; icon `volunteer_activism` 30px `#5E7B60` FILL 1.
- H1 (Lora 25px w500 `#2C3229`, lh 1.25): **"We hear you."** `<br>` **"You set the pace now."**
- Body (13.5px `#848A7E` lh 1.6): **"Your answer is sealed to your record. Nothing happens without you choosing it."**
- Four option cards (each bg `#fff`, border 1.5px, radius 18, pad 14 16, row gap 12, chevron
  `chevron_right` 20px `#AEB5A8`; title 14px w700 `#2C3229`; sub 12px `#848A7E` mt 1 lh 1.45):
  1. **"Talk with a counselor"** / **"Referral to BetterHelp or another telehealth service."**
     — icon `support_agent` 22px `#5E7B60`, border `#E8EBE3`. onClick `{{ maSupGoCounselor }}` = `set({ maSup:'counselor' })`.
  2. **"Report a crime to police"** / **"If a line was crossed into assault, police should triage it. We'll precompose the 911 text or dial with you — you press send. Your sealed record can go with you."**
     — icon `local_police` 22px `#BE5747`, border `#E8D5D0`. onClick `{{ maSupGoPolice }}` = `set({ maSup:'police' })`.
  3. **"You may not be alone"** / **"If others reported the same person, connect anonymously in a moderated space"**
     — icon `diversity_2` 22px `#C79A4B`, border `#E8EBE3`. onClick `{{ maSupGoSurvivor }}` = `set({ maSup:'survivor' })`.
  4. Record card (dynamic; border `#E8EBE3`) — onClick `{{ maSupGoRecord }}` = `set({ maSup:'record' })`:
     - unsaved: icon `history_edu` color `#848A7E`, title **"Just record it for now"**, sub **"Sealed, timestamped, yours to use later — or never"**
     - saved: icon `check_circle` color `#55875D`, title **"Recorded and sealed"**, sub **"Kept in your record · Jun 22 · yours to use later"**
- Bottom button **"Done for now"** (14.5px w700 `#5E7B60` on `#E7EEE4`, radius 16, pad 14)
  onClick `{{ ma3Done }}`.

### 6.4 Support detail — Talk with a counselor (`maSupIsCounselor`)
Full overlay z-index 14, bg `#F5F6F0`, padding 56 24 30, column gap 14.
`data-screen-label="Counselor referral"`. Back: `arrow_back_ios_new` 18px + **"Back"**
(`#5E7B60` 14px w600) onClick `{{ maSupBack }}` = `set({ maSup:'' })`.
- Header: 46×46 circle `#E7EEE4` with `support_agent` 24px `#5E7B60` FILL 1 + title
  **"Talk with a counselor"** (Lora 24px w500 `#2C3229` lh 1.15).
- Body (14px `#3C4237` lh 1.6): **"Talking to someone trained helps — whether last night was confusing, upsetting, or just heavy. This is a referral, not therapy inside the app."**
- Coverage callout: bg `#E7EEE4`, radius 16, pad 13 15, row gap 10; icon `school` 20px `#5E7B60`.
  Title **"You may already have free coverage"** (13.5px w700 `#2C3229`); body **"School, employer, and insurance plans often include free, confidential counseling — worth checking on your own before anything paid."** (12.5px `#5A6152` lh 1.5).
- Section label **"Referral options"** (12px w700 `#848A7E`, ls .06em, uppercase).
- Options card (bg `#fff`, radius 18, shadow `0 1px 4px rgba(44,50,41,.05)`; rows pad 14 16,
  dividers `#EEF0E9`; left icon 21px `#5E7B60`; name 14px w600 `#2C3229`; sub 12px `#848A7E`;
  trailing icon 19px `#AEB5A8`):
  1. `videocam` · **"BetterHelp"** / **"Licensed therapists · video, phone, or text · often within 48h"** · trailing `open_in_new`
  2. `diversity_1` · **"RAINN hotline"** / **"Free, confidential, 24/7 · trained sexual-assault support"** · trailing `call`
  3. `psychology` · **"Find a local therapist"** / **"Search by insurance and specialty · you control what's shared"** · trailing `open_in_new`
- Disclaimer (11.5px `#848A7E` lh 1.55): **"Safer Yes doesn't provide counseling itself and can't guarantee any provider. These are independent services — your record is never shared without you choosing to bring it."**
- Footer link **"Back to support"** (centered 13.5px w600 `#848A7E`, pad 4) onClick `{{ maSupBack }}`.

### 6.5 Support detail — Report a crime to police (`maSupIsPolice`)
`data-screen-label="Report to police"`, same overlay chrome/back as 6.4.
- Header: 46×46 circle `#F2E1DD` with `local_police` 24px `#BE5747` FILL 1 + title
  **"Report a crime to police"** (Lora 24px w500).
- Body: **"If a line was crossed into assault, police can triage it. You stay in control the whole way — nothing sends until you press it."**
- Numbered steps card (bg `#fff`, radius 18, pad 4 16, shadow; rows pad 13 0, dividers
  `#EEF0E9`; number = 22×22 circle `#E7EEE4`, 12px w700 `#5E7B60`; text 13px `#3C4237` lh 1.5):
  1. **"We precompose a 911 text with the date, time, and that you're reporting a sexual assault — you read it, edit it, and **you press send.**"** ("you press send" bold)
  2. **"Text-to-911 has coverage almost everywhere and works when a call isn't safe. We can dial instead if you'd rather speak."**
  3. **"Your sealed record — timeline, grades, any clip — can go with you as evidence, only if you choose to bring it."**
- Medical callout: bg `#F7EEDF`, radius 16, pad 12 15, row gap 10; icon `medical_services` 20px
  `#8A6A2C`. Text (12.5px `#4A4636` lh 1.55): **"Care can come before police. A hospital can do a forensic exam within a few days that preserves evidence — you can decide about reporting afterward."**
- If `maPoliceUnreq` (`!s.maPoliceReq`): CTA **"Precompose a 911 text"** (centered 14.5px w700
  `#fff` on `#BE5747`, radius 16, pad 14) onClick `{{ maSupGoPoliceText }}` = `set({ maPoliceReq:true })`.
- If `maPoliceReq`: draft card — bg `#fff`, border 1.5px `#E8D5D0`, radius 16, pad 14 16:
  - Header row: `sms` 20px `#BE5747` + **"Draft ready · to 911"** (13.5px w700 `#2C3229`).
  - Draft body (12.5px `#4A4636` lh 1.55, on `#FBF6EF` radius 10 pad 10 12):
    **"I'm reporting a sexual assault that happened tonight, Jun 22, at [your location]. I'm safe now and can respond by text."**
  - Outline button **"You send it — press to open Messages"** (13.5px w700 `#BE5747`, border
    1.5px `#BE5747`, radius 12, pad 11, mt 10).
  - Footnote (11px `#848A7E` lh 1.5 centered, mt 7): **"Nothing is sent until you press send in your texting app. Edit the location and wording first."**
- Disclaimer (11.5px `#848A7E` lh 1.55 centered): **"We can't guarantee how police will respond, and reporting is always your choice. If you're in immediate danger, use the emergency button."**

### 6.6 Support detail — You may not be alone (`maSupIsSurvivor`)
`data-screen-label="You may not be alone"`, same overlay chrome/back.
- Header: 46×46 circle `#EFE6D6` with `diversity_2` 24px `#C79A4B` FILL 1 + title
  **"You may not be alone"** (Lora 24px w500).
- Body: **"Some people find strength in knowing others reported the same person. This is opt-in, anonymous, and built to protect you — not to accuse anyone publicly."**
- Facts card (bg `#fff`, radius 18, pad 4 16, shadow; rows pad 13 0, dividers `#EEF0E9`; icons
  20px `#C79A4B`; heading 13.5px w600 `#2C3229`; body 12.5px `#6C7264` lh 1.5):
  1. `lock` · **"Nothing is shared until there's a match"** / **"Your report is held encrypted. Only if someone else independently names the same person does the option to connect appear — to both of you."**
  2. `shield_person` · **"You stay anonymous"** / **"No names, no contact details. A trained moderator holds the space — you choose whether to say anything at all."**
  3. `gavel` · **"It's support, not a verdict"** / **"A match isn't proof of anything. It can help you feel less alone and, if you choose, strengthen a report you take elsewhere."**
- If `maSurvUnreq`: CTA **"Add my report privately"** (14.5px w700 `#fff` on `#C79A4B`,
  radius 16, pad 14) onClick `{{ maSupGoSurvivorOptIn }}` = `set({ maSurvReq:true })`.
- If `maSurvReq`: confirmation callout — bg `#F7EEDF`, radius 16, pad 13 15, row gap 10; icon
  `verified_user` 21px `#C79A4B` FILL 1; title **"Added privately"** (13.5px w700 `#2C3229`);
  body (12.5px `#6C6249` lh 1.5): **"Held encrypted. If another person independently names the same individual, you'll both be offered a moderated space — never before. Withdraw anytime to erase it."**
- Disclaimer (11.5px `#848A7E` lh 1.55 centered): **"You can withdraw at any time, which erases your entry. This never contacts the other person or law enforcement on its own."**

### 6.7 Support detail — Just record it for now (`maSupIsRecord`)
`data-screen-label="Just record it"`, same overlay chrome/back.
- Header: 46×46 circle `#E9EBE4` with `history_edu` 24px `#6C7264` FILL 1 + title
  **"Just record it for now"** (Lora 24px w500).
- Body: **"You don't have to decide anything tonight. This seals what happened, with a trustworthy timestamp, so the choice stays open — for later, or never."**
- Facts card (bg `#fff`, radius 18, pad 4 16, shadow; rows pad 13 0, dividers; icons 20px
  `#5E7B60`; text 13px `#3C4237` lh 1.5):
  1. `schedule` · **"Timestamped and cryptographically sealed — tamper-evident if it's ever needed."**
  2. `lock` · **"Stays on your phone, encrypted. No one — not Sam, not us — can open it but you."**
  3. `how_to_reg` · **"Later you can bring it to a counselor, police, or nowhere at all. It's yours."**
- If `maRecordSaved`: callout bg `#E7EEE4`, radius 16, pad 13 15, row gap 10; `check_circle`
  21px `#55875D` FILL 1 + **"Recorded and sealed to your Jun 22 entry. You can find it in your journal."** (13px `#3E4A3F` lh 1.5).
- If `maRecordUnsaved`: CTA **"Seal it to my record"** (14.5px w700 `#fff` on `#5E7B60`,
  radius 16, pad 14) onClick `{{ maRecordSave }}` = `set({ maRecordSaved:true, maSup:'' })`
  (saves AND returns to the support hub, where the record card now shows the saved state).
- Link **"Back to support"** (centered 13.5px w600 `#848A7E`, pad 4) onClick `{{ maSupBack }}`.

---

## 7. Cooling-down training (`train3`; mode `t8`: 'intro' | 'walk' | 'drill' | 'done'; step `w8` 1–4; breath counter `b8` 0–5)

`data-screen-label="Cooling-down training"`, full-screen, bg `#26302A`, z-index 13, scrollable.
Entry `train3Open = set({ train3:true, t8:'intro', w8:1, b8:0 })`.
Exit `train3Close = set({ train3:false, t8:'intro', w8:1, b8:0 })`.

### 7.1 Intro (`t8IsIntro`) — padding 58 28 30, column gap 15, centered
- Overline **"Safety · Training"** (11px w700 `#848A7E`, ls .1em, uppercase).
- H1 (Lora 27px w500 `#fff` lh 1.25): **"When a safeword lands,"** `<br>` **"what do you actually do?"**
- Body (13.5px `#AEB5A8` lh 1.65): **"Bodies in a hot state don't think well. Four moves get you disentangled, cooled down, and able to talk carefully — practiced in daylight so it's automatic at midnight."**
- Four pill chips (centered, wrap, gap 8; 12.5px w700 `#E8CE9A`, border 1px
  `rgba(232,206,154,.4)`, radius 12, pad 6 13): **"Stop"**, **"Separate"**, **"Settle"**, **"Talk"**.
- CTA **"Show me how it works"** (14.5px w700 `#26302A` on `#fff`, radius 16, pad 14) onClick
  `{{ t8Start }}` = `set({ t8:'walk', w8:1, b8:0 })`.
- Link **"Back to Safety"** (12px w600 `#848A7E`) onClick `{{ train3Close }}`.

### 7.2 Active (walk or drill; `t8Active`) — padding 52 26 26, column gap 12
The training runs twice: first as a narrated **walk-through** (`t8 === 'walk'`), then as a
**drill** (`t8 === 'drill'`), each with the same 4 steps.

- Header row: mode label `{{ t8ModeLabel }}` (11px w700 `#848A7E`, ls .08em, uppercase):
  walk → **"Watch how it works"**; drill → **"Drill — do it for real"**. Right: `{{ w8StepLabel }}`
  = `'Step N of 4'` (12px `#848A7E`).
- Step title `{{ w8Title }}` — Lora 36px `#E8CE9A` centered — one of **"Stop" / "Separate" / "Settle" / "Talk"**.
- **Figure animation stage:** relative box height 185, bg `rgba(255,255,255,.04)`, border 1px
  `rgba(255,255,255,.08)`, radius 20. Ground line: absolute left/right 14, bottom 16, 1px
  `rgba(255,255,255,.18)`.
  - Two stick figures (head 20×20 circle + body pill radius 11), Jess `#9CC4A3`, Sam `#DFBA76`,
    absolutely positioned at bottom 17, `transition: left .9s ease`:
    - Step 1 (together): Jess left `132px`, Sam left `178px`. Steps 2–4 (separated): Jess `96px`, Sam `214px`.
    - Standing (steps 1–2): body 18×54. Seated (steps 3–4): body 36×26; `transition: width .7s ease, height .7s ease`.
    - Head animation `{{ p8Anim }}`: seated → `swBreathe 4s ease-in-out infinite`; standing → `none`.
  - Step-4 overlay (`w8Is4`): centered at top 52 — Lora 16px `rgba(255,255,255,.55)`, letter-spacing
    3px: **"“ · · · ”   “ · · · ”"**
  - Step-3 overlay (`w8Is3`): centered at top 26 — 11px `rgba(255,255,255,.4)`, ls .08em:
    **"breathe in · · · breathe out"**
- Step text `{{ w8Text }}` (14px `#CBD4C9` lh 1.65, centered, min-height 84):
  - **Walk texts** (steps 1–4, spoken-coach voice):
    1. **"“Yellow heard. Everything pauses. Hands to yourselves — nobody moves for three seconds.”"**
    2. **"“Step back — just a few paces, enough to breathe your own air. Get dressed. No arguing on the way.”"**
    3. **"“Sit down where you are — cross-legged works. Slow breaths. Let the heat drain away; the next talk needs cool heads, not hot ones.”"**
    4. **"“When you're both breathing slow, talk — one voice at a time, no touching yet. Take all the time you need.”"**
  - **Drill texts** (steps 1–4, imperative):
    1. **"Freeze where you are. Count three seconds out loud, together."**
    2. **"Actually move — a few paces back, close enough to stay kind, far enough to think. Get dressed."**
    3. **"Sit — cross-legged or however's comfortable. Tap the button on each slow breath. Five, together."**
    4. **"Talk in turns: one sentence each about how you're feeling. Then decide together what's next."**
- **Breath button** (only `t8==='drill' && w8===3`, `w8Breath`): centered, 13.5px w700 `#E8CE9A`,
  border 1.5px `rgba(232,206,154,.5)`, radius 16, pad 12. Label `{{ b8Label }} — tap on each exhale`
  where `b8Label` = b8 ≥ 5 ? **"Five slow breaths — done"** : **"Breath N of 5"**.
  onClick `{{ b8Tap }}` = `setState(p => ({ b8: Math.min(5, (p.b8||0)+1) }))`.
- Progress dots: 4 × 8×8 circles, gap 6; `w8Dot<i>` = w8 ≥ i ? `#E8CE9A` : `rgba(255,255,255,.25)`.
- Next button (centered 14.5px w700 `#26302A`, radius 16, pad 14, `transition: background .2s`):
  - bg `{{ w8BtnBg }}`: ready `#fff`; gated (drill step 3 with b8 < 5) `rgba(255,255,255,.25)`.
  - label `{{ w8BtnLabel }}`: walk → steps 1–3 **"Next"**, step 4 **"Now drill it — for real"**;
    drill → steps 1–3 **"Done — next"**, step 4 **"We talked — drill complete"**.
  - onClick `{{ w8Next }}`:
    ```js
    const st=this.state; const mode2=st.t8; const stp=st.w8||1;
    if (mode2==='drill' && stp===3 && (st.b8||0) < 5) return;   // breath gate
    if (stp < 4) this.setState({ w8: stp+1 });
    else if (mode2==='walk') this.setState({ t8:'drill', w8:1, b8:0 });
    else this.setState({ t8:'done', bondDrill:true });          // completing drill sets bondDrill
    ```
- Link **"Exit training"** (12px w600 `#848A7E`) onClick `{{ train3Close }}`.

### 7.3 Done (`t8IsDone`) — padding 58 28 30, column gap 15, centered
- Badge: 80×80 circle `rgba(143,190,151,.18)`; icon `check` 38px `#8FBE97` FILL 1.
- Title (Lora 26px w500 `#fff`): **"Drilled — it's in your bones now"**
- Body (13.5px `#AEB5A8` lh 1.65): **"Stop, Separate, Settle, Talk. Muscle memory takes reps — we'll nudge you both to run it again in three months."**
- CTA **"Done"** (14.5px w700 `#26302A` on `#fff`, radius 16, pad 14) onClick `{{ train3Close }}`.

---

## 8. Emergency style (`es3`; view `es7View`: 'settings' | 'drill'; drill step `ds7` 1–4)

`data-screen-label="Emergency style"`, full-screen, bg `#F5F6F0`, z-index 13, scrollable.
Entry `es3Open = set({ es3:true, es7View:'settings', ds7:1 })`.
Exit `es3Close = set({ es3:false, es7View:'settings', ds7:1 })`.

### 8.1 Settings (`es7IsSettings`) — padding 56 24 28, column gap 13
- Back control: `arrow_back_ios_new` 18px + **"Safety"** (`#5E7B60` 14px w600) onClick `{{ es3Close }}`.
- H1 (Lora 25px w500 `#2C3229`): **"If things go wrong, how should we help?"**
- Three radio cards (single-select, `es7` key, default `'silent'`; each radius 18, pad 14 16,
  border 1.5px, row gap 12; leading icon 22px FILL 1; title 14px w700 `#2C3229`; sub 12px
  `#848A7E` mt 2 lh 1.5). Selected: bg `#E7EEE4`, border `#5E7B60`, icon `check_circle`
  color `#5E7B60`; unselected: bg `#fff`, border `#E8EBE3`, icon `radio_button_unchecked` color `#C2C8BC`.
  onClick `es<K>Tap` = `set({ es7:'<k>' })`:
  1. **"Silent alarm"** — **"No sounds, no lights. We'll try to get someone to your door — the button activates nearby neighbors where there's coverage, and precomposes a 911 text with your location that **you tap to send** (text-to-911 always has coverage)."** ("you tap to send" bold)
  2. **"Coached separation"** — **"Both phones speak up and walk you both through it, calmly: **Stop · Separate · Settle**."** (bold as marked)
  3. **"Both"** — **"Coaching out loud while help is being activated."**
- Stress-style card (bg `#fff`, radius 18, pad 14 16, shadow `0 1px 4px rgba(44,50,41,.05)`):
  - Label **"Under stress, I tend to…"** (12px w700 `#848A7E`, ls .06em, uppercase, mb 4).
  - Sub **"This tunes the coaching — how fast it talks, how much it decides for you."** (11.5px `#848A7E` lh 1.45, mb 10).
  - Chips (row gap 8; each flex 1, 12.5px w700, radius 12, pad 9 2): **"Flight" "Fight" "Freeze"
    "Fawn"** (single-select `st7`, default `'freeze'`; selected bg `#5E7B60`/`#fff`, unselected
    `#E7EEE4`/`#5E7B60`). onClick `st7<K>Tap` = `set({ st7:'<k>' })`.
- CTA **"Preview the separation drill"** (centered 14.5px w700 `#fff` on `#5E7B60`, radius 16,
  pad 14) onClick `{{ es7Drill }}` = `set({ es7View:'drill', ds7:1 })`.

### 8.2 Separation drill preview (`es7IsDrill`) — dark screen, bg `#26302A`, padding 56 28 28, column gap 14, centered
- Overline **"Practice drill — both phones speaking"** (11px w700 `#848A7E`, ls .1em, uppercase).
- Step content (`ds7` = 1–4; big word Lora 44px `#E8CE9A`; body 14px `#AEB5A8` lh 1.6; quoted
  coach speech in italics colored `#CBD4C9`):
  - **`ds7Is1` — "Stop"**: *"Either of you says the safeword — or presses the button. Both phones speak:* **“Heard. Everything stops now. Hands to yourselves.”**"* (quote italic `#CBD4C9`)
  - **`ds7Is2` — "Separate"**: *"The phones coach you both, out loud:* **“Step back — a few paces, enough to breathe your own air. Get dressed. No arguing on the way.”**"*
  - **`ds7Is3` — "Settle"**: **“Sit down, slow your breathing, let the heat drain away. Talk when your heads are cool.”** *(italic)* followed by plain text **"Neighbor 911 stays one word away."**
  - **`ds7Is4` — complete**: 76×76 circle `rgba(143,190,151,.18)` with `check` 36px `#8FBE97`
    FILL 1; title **"Drill complete"** (Lora 27px `#fff`); body **"Like “Stop, Drop, and Roll” — practicing it once in daylight makes it muscle memory at midnight."**
- Progress dots: 3 × 8×8 circles, gap 6; `ds7Dot<i>` = ds7 ≥ i ? `#E8CE9A` : `rgba(255,255,255,.25)`
  (note: only 3 dots for the 3 named steps; step 4 is the completion state).
- If `ds7NotDone` (ds7 < 4): button **"Next"** (14.5px w700 `#26302A` on `#fff`, radius 16,
  pad 14) onClick `{{ ds7Next }}` = `setState(p => ({ ds7: Math.min(4, (p.ds7||1)+1) }))`.
- If `ds7Is4`: button **"Done"** (same style) onClick `{{ es7Back }}` = `set({ es7View:'settings', ds7:1 })`.
- Link **"Exit drill"** (12px w600 `#848A7E`) onClick `{{ es7Back }}`.

---

## Appendix — state flag quick reference

| Flag | Meaning |
|---|---|
| `session` / `sessionKind` | live session on; label under title |
| `ls7` (0–4) | grade index into `['B','A−','A','A+','A++']`, default 2 |
| `ls7Caution` / `ls7By` | yellow active / who called it (`'you'`\|`'partner'`) |
| `ls7Blocked` | who tried to lift someone else's yellow |
| `ls7Stopped` / `ls7StopBy` | red called → red stop screen / who called it |
| `spk` | demo speaker attribution (`'you'` default) |
| `flash` / `flashN` | full-screen flash color + replay counter |
| `connState` / `battState` | `ok\|recon\|offline` / `ok\|low\|critical` (demo) |
| `stEnabled/stDurMin/stPhase/stEndAt/stGraceAt` | safety timer (phases `run→grace→alerted`, or `safe`) |
| `silent` | non-verbal tap steering panel on |
| `cpOn/cpInterval/cpStage` | consent pulse feature / minutes (3\|5\|10) / 0 calm · 1 nudging |
| `std3/stdStep/sobYou/sobSam` | standard flow visibility, step 1–4, sobriety taps |
| `ful3/fulStep/fsobYou/fsobSam/feel` | full flow, step 1–6, sobriety, feeling word |
| `prep3` | check-in saved for later tonight |
| `dial3/iwWant/iwCues/iwZones/iwNote/iwTalk/iwDone` | closeness sheet state |
| `ma3/ma7/maRate/maPressure/maOv/maOvOpen` | morning-after: view form\|done\|support; answers; override |
| `maSup` | support detail: `''\|counselor\|police\|survivor\|record` |
| `maPoliceReq/maSurvReq/maRecordSaved` | 911 draft composed / survivor report added / record sealed |
| `train3/t8/w8/b8` | training on; mode intro\|walk\|drill\|done; step 1–4; breaths 0–5 |
| `bondDrill` | set true on drill completion (feeds Bedroom Bond requirement) |
| `es3/es7View/es7/st7/ds7` | emergency style screen; settings\|drill; silent\|coach\|both; flight\|fight\|freeze\|fawn; drill step 1–4 |
| `bioAct/bioPhase` | biometric confirmation gate for `imSafe`/`end` etc. |
