# Design Spec 04 — Profile Sub-Screens, Plan & Billing, Security Flows

Source: `design/saferyes-mobile/Safer Yes App.dc.html`, lines 2094–2905 (markup) plus the
state/handler definitions that drive them (React-style `vals` bindings, lines ~4842–7160).
Screenshot reference: `design/saferyes-mobile/screenshots/05-profile.png`.

This document is a faithful transcription of the prototype. All copy is verbatim (including
typographic quotes/dashes), all colors are exact hex, all state logic is quoted from the
prototype source.

Shared style constants used throughout (from the prototype JS):

```js
const SP = '#5E7B60';      // primary sage green
const SPT = '#E7EEE4';     // primary tint (chip off-state bg)
const SGRAY = '#9BA295';
const SGO = '#55875D';     // "go"/success green
const SDIS = '#C2C8BC';    // disabled button bg
const chip = (on) => ({ bg: on ? SP : SPT, color: on ? '#fff' : SP });
```

Global typography: body font is `'Albert Sans', sans-serif`; display/serif headings use
`Lora, serif`. Icons are `'Material Symbols Rounded'`; filled variants use
`font-variation-settings:'FILL' 1`.

---

## 1. Profile sub-screens router

Markup (line 2094–2096):

```html
<!-- Profile sub-screens -->
<sc-if value="{{ pfOpen2 }}">
<div data-screen-label="Profile detail"
     style="position:absolute;inset:0;background:#F5F6F0;z-index:13;overflow-y:auto">
```

State (lines 6331–6338):

```js
// Profile sub-screens
const pf = s.pf || '';
for (const st of ['account', 'security', 'privacy', 'prefs', 'feedback', 'about', 'plan', 'places']) {
  vals['pfIs' + cap(st)] = pf === st;
  vals['pfGo' + cap(st)] = set({ pf: st });
}
vals.pfOpen2 = !!pf;
vals.pfClose = set({ pf: '', fbSent: false, fbCat: '', fbText: '' });
```

- `pf` state values: `''` (closed), `'account'`, `'security'`, `'privacy'`, `'prefs'`,
  `'feedback'`, `'about'`, `'plan'`, `'places'`.
- Container: full-screen overlay, background `#F5F6F0`, `z-index:13`, vertical scroll.
- `pfClose` also resets feedback state (`fbSent:false, fbCat:'', fbText:''`).
- Extra alias defined in the plan section: `vals.pfGoPlan = set({ pf: 'plan' })`.

Every sub-screen below lives inside this container with an inner column:
`min-height:100%; box-sizing:border-box; padding:56px 24px 30px; display:flex;
flex-direction:column; gap:13px` (Places and Plan use `gap:12px` / `gap:14px` respectively;
noted per screen).

---

## 2. Safe places — `pfIsPlaces` (lines 2098–2206)

Inner column: `padding:56px 24px 30px; gap:12px`.
Two mutually exclusive sub-states: `placeListShown` (default true) and `placeEditing`.

State (lines 6757–6760):

```js
const pd = s.pd;
const editing = s.placeEdit != null;
vals.placeEditing = editing;
vals.placeListShown = !editing;
```

### 2.1 List view (`placeListShown`)

- Back link (onClick `pfClose`): row `display:flex;align-items:center;gap:6px;color:#5E7B60;
  font-size:14px;font-weight:600;cursor:pointer`; icon `chevron_left` at 20px; text **"Safety"**
  (this screen is entered from the Safety tab, not Profile).
- Title: **"Safe places"** — Lora serif 26px weight 500 `#2C3229`.
- Intro copy: 12.5px `#848A7E` line-height 1.5, `margin-top:-4px`:

  > If a safeword triggers 911, GPS alone gives a dot on a map. A safe place adds the floor, unit and entry codes so responders reach the actual room. Capture each place once on-site — standing in the spot — and the app learns exactly where it is.

- Section header: **"Your places"** — 12px weight 700 `#848A7E`, letter-spacing .05em,
  uppercase, `margin:8px 2px -3px`.

- Place rows (`sc-for list="placesMine" as="p"`), column gap 9px. Each row:
  - Card: `background:{{ p.rowBg }};border-radius:16px;padding:13px 15px;
    box-shadow:0 1px 4px rgba(44,50,41,.05);display:flex;align-items:center;gap:12px`.
  - Radio dot (onClick `p.setActive`): 22×22 circle, `border:2px solid {{ p.dotBorder }};
    background:{{ p.dotBg }}`. When `p.active`: icon `check` 14px white, FILL 1.
  - Body (onClick `p.open`, flex:1):
    - Label: 14.5px weight 700 `#2C3229` — `{{ p.label }}`
    - Sub: 12px `#848A7E`, margin-top 1px — `{{ p.sub }}`
    - Capture chip: inline-flex, 9.5px weight 800, letter-spacing .03em, uppercase,
      `color:{{ p.capChipColor }};background:{{ p.capChipBg }};border-radius:8px;padding:3px 7px`
      — `{{ p.capChip }}`
  - Trailing icon (onClick `p.open`): `edit` 20px `#AEB5A8`.

- Add button (onClick `placeAddNew`): `border:1.5px dashed #C4CBBD;border-radius:16px;
  padding:13px;` centered row gap 8px, `color:#5E7B60;font-size:13.5px;font-weight:700;
  margin-top:2px`; icon `add_location_alt` 19px; text **"Add a safe place"**.

- Partner section (`sc-if hasPartnerPlaces`, default true):
  - Header: **"Shared with you"** — same header style, `margin:12px 2px -3px`.
  - Rows (`sc-for list="placesPartner" as="p"`): identical card, but the chip line adds an
    owner label: `<div style="font-size:11px;color:#9AA093">{{ p.ownerLabel }}</div>` next to
    the capture chip (row gap 6px), and the trailing icon is `visibility` (view-only) instead
    of `edit`.

- Privacy note card: `display:flex;gap:9px;align-items:flex-start;background:#EEF0E9;
  border-radius:14px;padding:12px 14px;margin-top:10px`; icon `lock` 18px `#5E7B60`
  (margin-top 1px); text 11.5px `#6C7264` line-height 1.45:

  > Addresses and codes are encrypted on your device and only decrypted for 911 during an active alarm. A linked partner sees your places so either of you can be found.

Row-model state (lines 6700–6739):

```js
const places = s.places || [];
const activeId = s.activePlaceId;
const fmtPlace = (p) => {
  const parts = [];
  if (p.building) parts.push(p.building);
  if (p.unit) parts.push(p.unit);
  if (p.floor) parts.push('Floor ' + p.floor);
  return parts.join(' · ');
};
const capStatus = (p) => {
  const n = p.gpsSamples || 0;
  if (!n) return { done: false, confirmed: false, label: 'Location not captured yet',
                   chip: 'Capture needed', chipBg: '#F6E9C9', chipColor: '#8A6D1F' };
  const acc = p.gpsAcc;
  const confirmed = n >= 3 && acc <= 8;
  return { done: true, confirmed, acc, samples: n,
           label: 'Pinned to ±' + acc + ' m · ' + n + (n === 1 ? ' capture' : ' captures'),
           chip: confirmed ? 'Precise' : 'Captured',
           chipBg: confirmed ? '#DCEBD9' : '#EAF0E5', chipColor: '#3E6B45' };
};
const mkRow = (p) => {
  const cs = capStatus(p);
  return {
    id: p.id, label: p.label, icon: p.icon || 'place',
    sub: fmtPlace(p) || p.address,
    ownerLabel: (p.owner || 'Partner') + '’s saved place',
    active: p.id === activeId,
    dotBg: p.id === activeId ? '#5E7B60' : 'transparent',
    dotBorder: p.id === activeId ? '#5E7B60' : '#CBD2C2',
    rowBg: p.id === activeId ? '#EEF3EA' : '#fff',
    capChip: cs.chip, capChipBg: cs.chipBg, capChipColor: cs.chipColor,
    open: set({ pf: 'places', placeEdit: p.id, pd: { ...p } }),
    setActive: set({ activePlaceId: p.id }),
  };
};
vals.placesMine = places.filter(p => p.mine).map(mkRow);
vals.placesPartner = places.filter(p => !p.mine).map(mkRow);
vals.hasPartnerPlaces = places.some(p => !p.mine);
```

Capture chip states, summarized:

| State | Chip text | Chip bg | Chip color |
|---|---|---|---|
| No captures | `Capture needed` | `#F6E9C9` | `#8A6D1F` |
| Captured (< 3 samples or acc > 8 m) | `Captured` | `#EAF0E5` | `#3E6B45` |
| Confirmed (≥ 3 samples and acc ≤ 8 m) | `Precise` | `#DCEBD9` | `#3E6B45` |

Add-new mutation (line 6800):

```js
vals.placeAddNew = set({ pf: 'places', placeEdit: 'new',
  pd: { id: 'p' + Date.now(), mine: true, icon: 'place', label: '', address: '', building: '',
        unit: '', floor: '', entry: '', cross: '', lat: null, lng: null, gpsSamples: 0,
        gpsAcc: null, floorFp: false } });
```

Entry from Safety tab: `vals.placesManage = set({ pf: 'places', placeEdit: null, pd: null, sheet: false });`

### 2.2 Editor view (`placeEditing`)

- Back link (onClick `placeBackToList`): same style, icon `chevron_left` 20px, text
  **"Safe places"**.
- Title: `{{ pdTitle }}` — Lora 24px weight 500 `#2C3229`.

```js
vals.pdTitle = s.placeEdit === 'new' ? 'Add a safe place'
  : (pd.mine === false ? ((pd.owner || 'Partner') + '’s place') : 'Edit safe place');
```

#### 2.2.a Partner (read-only) variant — `pdIsPartner` (`pd.mine === false`)

- Notice card: `background:#EEF0E9;border-radius:12px;padding:10px 13px;font-size:11.5px;
  color:#6C7264;line-height:1.4`:

  > Shared by your partner — view only. Ask them to update it on their phone.

- Detail card: `background:#fff;border-radius:18px;padding:16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05);` column gap 12px:
  - Header row (gap 8px): icon `{{ pdCapIcon }}` 19px `#5E7B60` FILL 1;
    label block — small header **"Precise location"** (11px weight 700 `#848A7E`,
    letter-spacing .04em, uppercase) over `{{ pdCapLabel }}` (13.5px `#2C3229`);
    trailing chip `{{ pdCapChip }}` (9.5px weight 800 uppercase,
    `color:{{ pdCapChipColor }};background:{{ pdCapChipBg }};border-radius:8px;padding:4px 8px`).
  - Divider: 1px `#EEF0E9`.
  - Field blocks (each: 11px weight-700 uppercase `#848A7E` header, margin-bottom 3px, then value):
    - **"Address"** → `{{ pdAddressShow }}` 14px `#2C3229`
    - **"Building · unit · floor"** → `{{ pdSub }}` 14px `#2C3229`
    - **"Entry & access"** → `{{ pdEntryShow }}` 13.5px `#3E4A3F` line-height 1.45
    - **"Nearest cross-street"** → `{{ pdCrossShow }}` 13.5px `#3E4A3F`
- Button (onClick `placeBackToList`): **"Done"** — centered, 14.5px weight 700 `#5E7B60`,
  bg `#E7EEE4`, radius 16px, padding 14px, margin-top 4px.

#### 2.2.b Own place (editable) variant — `pdIsMine` (`pd.mine !== false`)

- Capture card: `background:{{ pdCapCardBg }};border:1px solid {{ pdCapCardBorder }};
  border-radius:18px;padding:15px 16px;` column gap 11px:
  - Header row (gap 9px): icon `{{ pdCapIcon }}` 21px `#5E7B60` FILL 1; block —
    **"Precise location"** (13.5px weight 700 `#2C3229`) over `{{ pdCapLabel }}` (11.5px
    `#6C7264`); trailing chip `{{ pdCapChip }}` (9.5px weight 800 uppercase, chip colors as above,
    padding 4px 8px).
  - Capture button (onClick `captureHere`): centered, 13.5px weight 700 white on `#5E7B60`,
    radius 14px, padding 12px, row gap 7px; icon `gps_fixed` 18px; label `{{ pdCapBtn }}`.
  - Info line: 11px `#7C836F` line-height 1.45, flex gap 6px; icon `info` 14px `#9AA093`
    (margin-top −1px); text:

    > Tap only while you're standing in this exact spot. Each on-site capture is averaged with the last to tighten the fix — a dropped map pin can't do that.

    Plus, when `pdFloorFp`: `<span style="color:#4C6650;font-weight:600">Floor {{ pdFloor }} confirmed from nearby Wi-Fi.</span>`

  Capture-card conditional styling (lines 6785–2789 of JS):

  ```js
  vals.pdCapBtn = pcs.done ? 'Capture again to sharpen it' : "I'm here now — capture location";
  vals.pdCapIcon = pcs.done ? 'my_location' : 'location_searching';
  vals.pdCapCardBg = pcs.done ? '#F4F7F1' : '#FCF6E8';
  vals.pdCapCardBorder = pcs.done ? '#E3E9DD' : '#EAD9AE';
  vals.pdFloorFp = !!pd.floorFp;
  ```

- Form card: white, radius 18px, padding 16px, shadow `0 1px 4px rgba(44,50,41,.05)`,
  column gap 11px. Field label style: 11px weight 700 `#848A7E`, letter-spacing .04em,
  uppercase, margin-bottom 5px. Inputs: `width:100%;border:1.5px solid #E3E7DD;
  border-radius:12px;padding:11px 13px;font-size:14px;color:#2C3229;font-family:inherit;
  outline:none`.
  - **"Label"** — input, placeholder `My bedroom`, value `pdLabel`, onInput `pdSetLabel`
  - **"Street address"** — placeholder `1490 Oak Ridge Dr`, value `pdAddress`, onInput `pdSetAddress`
  - **"Building"** + inline suffix `· optional` (`text-transform:none;letter-spacing:0;
    font-weight:500;color:#AEB5A8`) — placeholder `Oakridge Court`, value `pdBuilding`,
    onInput `pdSetBuilding`
  - Row (gap 10px): **"Unit / room"** (flex:1) placeholder `Apt 4B`, value `pdUnit`, onInput
    `pdSetUnit`; **"Floor"** (fixed `width:92px`) placeholder `3`, value `pdFloor`, onInput
    `pdSetFloor`
  - **"Entry & access notes"** — `<textarea rows="2">`, placeholder
    `Door code, buzzer, which stairwell, gate…`, value `pdEntry`, onInput `pdSetEntry`,
    plus `resize:none;line-height:1.4`
  - **"Nearest cross-street"** — placeholder `Between Elm St & 15th Ave`, value `pdCross`,
    onInput `pdSetCross`

- Floor note: flex gap 6px, `color:#9AA093;font-size:11px;padding:0 2px`; icon `height`
  15px (margin-top −1px); text line-height 1.4:

  > Floor number gives responders your vertical location — vital in tall buildings, where GPS can't tell which floor you're on.

- Save button (onClick `placeSave`): **"Save place"** — centered 14.5px weight 700 white,
  `background:{{ pdSaveColor }}`, radius 16px, padding 14px, margin-top 2px.
- Delete link (only when `pdShowDelete`, onClick `placeDelete`): **"Delete this place"** —
  centered 13.5px weight 700 `#BE5747`, padding 6px.

Editor state & mutations (lines 6761–6823):

```js
if (pd) {
  vals.pdLabel = pd.label || '';
  vals.pdAddress = pd.address || '';
  vals.pdBuilding = pd.building || '';
  vals.pdUnit = pd.unit || '';
  vals.pdFloor = pd.floor || '';
  vals.pdEntry = pd.entry || '';
  vals.pdCross = pd.cross || '';
  vals.pdIsNew = s.placeEdit === 'new';
  vals.pdIsPartner = pd.mine === false;
  vals.pdIsMine = pd.mine !== false;
  vals.pdShowDelete = pd.mine !== false && s.placeEdit !== 'new';
  vals.pdSub = fmtPlace(pd) || '—';
  vals.pdAddressShow = pd.address || '—';
  vals.pdEntryShow = pd.entry || '—';
  vals.pdCrossShow = pd.cross || '—';
  const pcs = capStatus(pd);
  vals.pdCapDone = pcs.done;
  vals.pdCapConfirmed = pcs.confirmed;
  vals.pdCapNeeded = !pcs.done;
  vals.pdCapLabel = pcs.label;
  vals.pdCapChip = pcs.chip;
  vals.pdCapChipBg = pcs.chipBg;
  vals.pdCapChipColor = pcs.chipColor;
  // pdCapBtn / pdCapIcon / pdCapCardBg / pdCapCardBorder / pdFloorFp — see above
}
const setPd = (k) => (e) => this.setState(st => ({ pd: { ...(st.pd || {}), [k]: (e && e.target ? e.target.value : e) } }));
vals.pdSetLabel = setPd('label');
vals.pdSetAddress = setPd('address');
vals.pdSetBuilding = setPd('building');
vals.pdSetUnit = setPd('unit');
vals.pdSetFloor = setPd('floor');
vals.pdSetEntry = setPd('entry');
vals.pdSetCross = setPd('cross');
vals.captureHere = () => this.setState(st => {
  const d = st.pd; if (!d) return {};
  const n = (d.gpsSamples || 0) + 1;
  const acc = n === 1 ? 11 : n === 2 ? 7 : n === 3 ? 5 : Math.max(3, (d.gpsAcc || 5) - 1);
  const nd = { ...d, gpsSamples: n, gpsAcc: acc, floorFp: d.floorFp || (!!d.floor && n >= 1) };
  const exists = st.places.some(p => p.id === nd.id);
  const list = exists ? st.places.map(p => p.id === nd.id ? nd : p) : st.places;
  return { pd: nd, places: list };
});
vals.placeBackToList = set({ placeEdit: null, pd: null });
vals.placeSave = () => this.setState(st => {
  const d = st.pd; if (!d || !d.label || !d.address) return {};
  const exists = st.places.some(p => p.id === d.id);
  const list = exists ? st.places.map(p => p.id === d.id ? d : p) : [...st.places, d];
  return { places: list, placeEdit: null, pd: null };
});
vals.placeDelete = () => this.setState(st => ({
  places: st.places.filter(p => p.id !== (st.pd && st.pd.id)),
  activePlaceId: st.activePlaceId === (st.pd && st.pd.id) ? null : st.activePlaceId,
  placeEdit: null, pd: null,
}));
vals.pdCanSave = !!(pd && pd.label && pd.address);
vals.pdSaveColor = (pd && pd.label && pd.address) ? '#5E7B60' : '#C4CBBD';
```

GPS-capture accuracy sequence: 1st capture ±11 m → 2nd ±7 m → 3rd ±5 m → each further
capture −1 m, floor of ±3 m. Floor fingerprint (`floorFp`) turns on once a floor number is
set and at least one capture exists.

---

## 3. Account — `pfIsAccount` (lines 2208–2271)

Inner column: `padding:56px 24px 30px; gap:13px`.

- Back link (onClick `pfClose`): icon `arrow_back_ios_new` 18px; text **"Profile"** —
  `color:#5E7B60;font-size:14px;font-weight:600` (this back-link style repeats on all
  profile sub-screens).

- Avatar block (centered column, gap 8px, padding 6px 0):
  - Avatar: 76×76 circle, `background:{{ acctAvBg }}`, white text, weight 600, 30px —
    `{{ acctInitial }}`.
  - Link (onClick `acctPhotoNext`): **"Change photo"** — 13px weight 600 `#5E7B60`.

- Identity card: white, radius 20px, shadow `0 1px 4px rgba(44,50,41,.05)`, overflow hidden.
  Rows are `display:flex;justify-content:space-between;align-items:center;padding:14px 18px`;
  dividers `height:1px;background:#EEF0E9;margin-left:18px`. Row label 13.5px `#848A7E`;
  value 14px weight 600 `#2C3229`.
  - **"Name"** → `{{ acctName }}` + `edit` icon 17px `#AEB5A8` (onClick `edOpenName`)
  - **"Pronouns"** → `{{ acctPro }}` + `edit` icon (onClick `edOpenPro`)
  - **"Email"** → **"jess@example.com"** (static, no edit)
  - **"Sign-in"** → **"Apple ID / Google · linked"** (static)

- Orientation & sex card: white, radius 20px, padding 15px 18px, shadow as above.
  - Header: **"Orientation & sex"** — 12px weight 700 `#848A7E`, letter-spacing .06em,
    uppercase, margin-bottom 4px.
  - Explainer (11.5px `#848A7E` line-height 1.45, margin-bottom 10px), verbatim including
    bold span:

    > Used for one thing only: whether pregnancy is a risk for your pairing. Orientation is who you are — the **sexes on the two profiles** are what decide the birth-control topic, so bi and pan users get the right check-ins with each partner. Never shown to anyone.

  - Orientation chips (row gap 7px; each `flex:1;text-align:center;font-size:12px;
    font-weight:700;border-radius:12px;padding:10px 2px`):
    **"Straight"** (onClick `orStraightTap`), **"Gay"** (`orGayTap`), **"Lesbian"**
    (`orLesbianTap`), **"Bi / other"** (`orBiTap`). Selected: white on `#5E7B60`;
    unselected: `#5E7B60` on `#E7EEE4`.
  - Row (gap 8px, margin-top 12px): label **"Your sex"** (12px `#848A7E`, fixed width 130px)
    then chips **"Female"** (`sxFemaleTap`) / **"Male"** (`sxMaleTap`) — same chip style but
    `padding:9px 2px`.
  - Row (gap 8px, margin-top 8px): label **"Sam's sex"** with suffix
    `<span style="color:#AEB5A8">· from Sam's profile</span>` then chips **"Female"**
    (`psFemaleTap`) / **"Male"** (`psMaleTap`).

  Chip state (lines 4993–5019):

  ```js
  const orient = s.orient || 'straight';
  for (const k of ['Straight', 'Gay', 'Lesbian', 'Bi']) {
    const on = orient === k.toLowerCase();
    vals['or' + k + 'Bg'] = on ? SP : SPT;
    vals['or' + k + 'Color'] = on ? '#fff' : SP;
    vals['or' + k + 'Tap'] = set({ orient: k.toLowerCase() });
  }
  const mySex = s.mySex || 'female';
  const samSex = s.samSex || 'male';
  const pregRisk = (a, b) => (a === 'female' && b === 'male') || (a === 'male' && b === 'female');
  for (const k of ['Female', 'Male']) {
    const kv = k.toLowerCase();
    const on1 = mySex === kv;
    vals['sx' + k + 'Bg'] = on1 ? SP : SPT;
    vals['sx' + k + 'Color'] = on1 ? '#fff' : SP;
    vals['sx' + k + 'Tap'] = () => this.setState((p) => ({
      mySex: kv,
      bcMode: pregRisk(kv, p.samSex || 'male') ? 'prevent' : 'na',
    }));
    const on2 = samSex === kv;
    vals['ps' + k + 'Bg'] = on2 ? SP : SPT;
    vals['ps' + k + 'Color'] = on2 ? '#fff' : SP;
    vals['ps' + k + 'Tap'] = () => this.setState((p) => ({
      samSex: kv,
      bcMode: pregRisk(p.mySex || 'female', kv) ? 'prevent' : 'na',
    }));
  }
  ```

  Note: changing either sex also flips the birth-control mode (`bcMode`) between
  `'prevent'` and `'na'` based on pregnancy risk of the pairing.

- Age & jurisdiction card: white, radius 20px, padding 15px 18px, shadow as above.
  - Header: **"Age & jurisdiction"** — same uppercase header style.
  - Explainer (11.5px `#848A7E` line-height 1.45, margin-bottom 10px):

    > Your birthdate and home state set a baseline for whether a link is legal — the law that actually applies is wherever you are together when you become intimate. Age is shown to the day. Guidance built into the app — not legal advice.

  - Row (gap 8px, margin-bottom 9px): label **"Date of birth"** (12px `#848A7E`, width 96px);
    `<input type="date" value="{{ myDob }}" onChange="{{ obDobChange }}" max="2026-07-03">` —
    `flex:1;background:#F5F6F0;border:1.5px solid #E8EBE3;border-radius:12px;padding:9px 11px;
    font-size:14px;color:#2C3229;outline:none`.
  - Row (gap 8px): label **"Home state"** (width 96px);
    `<select onChange="{{ obStateChange }}" value="{{ myStateCode }}">` — same input style,
    plus `appearance:none`. First option: **"Choose…"** (value `""`), then
    `sc-for obStateOptions` → `<option value="{{ st.code }}">{{ st.name }}</option>`.
  - Legal-range banner (`sc-if acctLegalShown` — shown when both DOB and state set):
    `background:#F1F3EC;border-radius:12px;padding:10px 12px;margin-top:11px;` flex gap 8px;
    icon `balance` 17px `#5E7B60` (margin-top 1px); text 12px `#5A6152` line-height 1.5:

    > **{{ myAgeText }}** years old · legal peer range in {{ myStateName }}: **{{ legalRangeText }}**

  - Minor/guardian banner (`sc-if myIsMinor`): `background:#E7EEE4;border-radius:12px;
    padding:10px 12px;margin-top:9px;` flex gap 8px; icon `family_restroom` 17px `#5E7B60`
    FILL 1; text 12px `#3E4A3F` line-height 1.5 — `{{ obIdGuardianNote }}`:

    > Because you’re under 18, we strongly encourage you to only be intimate when a parent or legal guardian knows about and supports your choices — and to use Safer Yes with their permission.

- Footer note (11.5px `#848A7E` line-height 1.5, padding 0 4px):

  > Your name and photo are only ever shown to a linked partner — never to anyone else, never publicly.

- Spacer `flex:1`, then delete button (onClick `delOpenFn`): **"Delete my account & all data"**
  — centered, 13.5px weight 700 `#BE5747`, bg `#F9E9E5`, radius 16px, padding 13px.

Account state (lines 6849–6857):

```js
const acctName = s.acctName || 'Jess Chen';
const acctPro = s.acctPro || 'she / her';
vals.acctName = acctName;
vals.acctPro = acctPro;
vals.acctInitial = acctName.trim().charAt(0).toUpperCase() || 'J';
const AV_COLORS = ['#5E7B60', '#C79A4B', '#7C6BAF', '#4C7A93', '#B0654E'];
const avIdx = s.avIdx || 0;
vals.acctAvBg = AV_COLORS[avIdx];
vals.acctPhotoNext = () => this.setState((p) => ({ avIdx: ((p.avIdx || 0) + 1) % AV_COLORS.length }));
```

Age/legality engine (lines 5031–5100) — illustrative model, "NOT legal advice":

```js
const LEGAL = {
  AL:{aoc:16,gap:2,floor:12}, AK:{aoc:16,gap:3,floor:13}, AZ:{aoc:18,gap:2,floor:15},
  CA:{aoc:18,gap:3,floor:14}, CO:{aoc:17,gap:4,floor:15}, CT:{aoc:16,gap:3,floor:13},
  DC:{aoc:16,gap:4,floor:13}, FL:{aoc:18,gap:2,floor:16}, GA:{aoc:16,gap:3,floor:14},
  HI:{aoc:16,gap:5,floor:14}, IL:{aoc:17,gap:5,floor:13}, MA:{aoc:16,gap:3,floor:13},
  MI:{aoc:16,gap:3,floor:13}, NV:{aoc:16,gap:2,floor:14}, NJ:{aoc:16,gap:4,floor:13},
  NM:{aoc:17,gap:4,floor:13}, NY:{aoc:17,gap:4,floor:13}, NC:{aoc:16,gap:4,floor:13},
  OH:{aoc:16,gap:3,floor:13}, OR:{aoc:18,gap:3,floor:15}, PA:{aoc:16,gap:4,floor:13},
  TX:{aoc:17,gap:3,floor:14}, VA:{aoc:18,gap:3,floor:15}, WA:{aoc:16,gap:2,floor:14},
};
const STATE_NAMES = {
  AL:'Alabama',AK:'Alaska',AZ:'Arizona',CA:'California',CO:'Colorado',CT:'Connecticut',
  DC:'Washington, D.C.',FL:'Florida',GA:'Georgia',HI:'Hawaii',IL:'Illinois',MA:'Massachusetts',
  MI:'Michigan',NV:'Nevada',NJ:'New Jersey',NM:'New Mexico',NY:'New York',NC:'North Carolina',
  OH:'Ohio',OR:'Oregon',PA:'Pennsylvania',TX:'Texas',VA:'Virginia',WA:'Washington',
};
const DEFAULT_LAW = { aoc:16, gap:4, floor:13 };
// Fractional age in years: whole years since birth + days-into-current-year / 365.
// "now" is pinned to 2026-07-03 in the prototype.
const fmtAge = (x) => (x == null ? '' : x.toFixed(1));   // age shown to one decimal ("to the day")
vals.myTooYoung = myAge != null && myAge < 14;           // hard minimum age 14.0
vals.myIsMinor = myAge != null && myAge >= 14 && myAge < 18;
vals.acctLegalShown = myAge != null && !!stateCode;
vals.legalRangeText = (myRange && myRange.min != null)
  ? (myRange.max >= 99 ? myRange.min + ' and older' : myRange.min + '–' + myRange.max)
  : '';
vals.obDobChange = (e) => this.setState({ dob: e.target.value });
vals.obStateChange = (e) => this.setState({ myState: e.target.value });
vals.obStateOptions = Object.keys(STATE_NAMES).map((c) => ({ code: c, name: STATE_NAMES[c], sel: stateCode === c }));
```

Pairing legality: legal when both ≥ state age-of-consent, OR the younger partner is at/above
the state `floor` and the age gap ≤ the state close-in-age `gap`.

---

## 4. Security — `pfIsSecurity` (lines 2273–2320)

Inner column: `padding:56px 24px 30px; gap:13px`.

- Back link (onClick `pfClose`): `arrow_back_ios_new` 18px + **"Profile"**.
- Title: **"Security"** — Lora 26px weight 500 `#2C3229`.

- Card 1 (white, radius 20px, shadow, overflow hidden). Rows:
  `display:flex;align-items:center;gap:12px;padding:14px 18px`; dividers
  `height:1px;background:#EEF0E9;margin-left:50px`. Row title 14.5px weight 600 `#2C3229`;
  sub 12px `#848A7E`; leading icon 21px.

  1. Icon `familiar_face_and_zone` `#5E7B60` — **"Face ID / fingerprint"** /
     **"Unlocks the app, signs attestations"** — trailing status **"On"** (12.5px weight 700
     `#55875D`).
  2. Icon `pin` `#5E7B60` — **"Backup PIN"** / **"For when biometrics can't read"** —
     trailing button **"Change"** (onClick `cpOpenFn`; 12px weight 700 `#5E7B60` on `#E7EEE4`,
     radius 12px, padding 5px 12px). (Row itself also has `cursor:pointer`.)
  3. Icon `lock_person` `#BE5747` — **"Duress PIN"** / sub `{{ duressSub }}` — trailing button
     `{{ duressAction }}` (onClick `duOpenFn`; 12px weight 700 `#BE5747` on `#F9E9E5`,
     radius 12px, padding 5px 12px).

     ```js
     vals.duressSub = s.duSet ? 'On · a decoy code that silently alerts Neighbor 911'
                              : 'Off · set a decoy code for forced unlocks';
     vals.duressAction = s.duSet ? 'Change' : 'Set up';
     ```

  4. Icon `lock_clock` `#5E7B60` — **"Journal auto-lock"** / **"Re-locks after 2 minutes away"**
     — trailing status **"On"** (12.5px weight 700 `#55875D`).
  5. Icon `key` `#5E7B60` — **"Signing keys"** / sub in monospace
     (`font-family:ui-monospace,Menlo,monospace`): **"enclave 4F2A…9C1D · created May 1"**.
     No trailing control.

- Card 2 — Safety net (white, radius 20px, shadow, overflow hidden):
  - Section header: **"Safety net"** — 12px weight 700 `#848A7E`, letter-spacing .06em,
    uppercase, `padding:14px 18px 4px`.
  - Row (gap 12px, padding 12px 18px): icon `contact_emergency` 21px `#BE5747` —
    **"Trusted contact"** / sub `{{ tcRowSub }}` (12px `#848A7E` line-height 1.4) — trailing
    button `{{ tcAction }}` (onClick `tcOpenFn`; 12px weight 700 `#BE5747` on `#F9E9E5`,
    radius 12px, padding 5px 12px).

    ```js
    vals.tcRowSub = s.tcSet
      ? 'Maya Chen · sister · linked on Neighbor 911'
      : s.tcInvited
      ? 'Maya Chen · waiting to link on Neighbor 911'
      : 'Off — add someone alerted if you raise an alarm';
    vals.tcAction = s.tcSet ? 'Edit' : s.tcInvited ? 'Linking' : 'Add';
    ```

- Card 3 — Active devices (white, radius 20px, padding 15px 18px, shadow):
  - Header: **"Active devices"** — uppercase header style, margin-bottom 8px.
  - Row (gap 10px): icon `smartphone` 19px `#5E7B60`; **"This phone"** (13.5px `#2C3229`,
    flex:1); trailing **"Active now"** (12px weight 600 `#55875D`).

---

## 5. Privacy & legal — `pfIsPrivacy` (lines 2322–2373)

Inner column: `padding:56px 24px 30px; gap:13px`.

- Back link → **"Profile"**; title **"Privacy & legal"** — Lora 26px weight 500 `#2C3229`.

- Dark summary card: `background:#26302A;border-radius:18px;padding:14px 16px`. Text 12.5px
  `#CBD4C9` line-height 1.6, with lead-in bolded in `#8FBE97`:

  > **The recording rule, in one line:** nothing is ever recorded in any mode — only a conflict that goes yellow or red seals a short clip, and it auto-deletes in 30 days.

- Optional consents card (white, radius 20px, shadow, overflow hidden):
  - Header: **"Optional consents"** — uppercase header style, `padding:14px 18px 4px`.
  - Toggle rows (`padding:12px 18px`, gap 12px; title 14px weight 600 `#2C3229`; sub 12px
    `#848A7E`); divider `margin-left:18px`.
    1. **"Anonymous research stats"** / **"Counts only — never content, never identities"** —
       switch onClick `pcResearchTap`.
    2. **"Crash reports"** / **"Technical logs only, scrubbed of content"** — switch onClick
       `pcCrashTap`.
  - Switch anatomy: track `width:46px;height:28px;border-radius:14px;
    background:{{ …Bg }};transition:background .2s`; knob `position:absolute;top:2px;
    left:{{ …X }};width:24px;height:24px;border-radius:50%;background:#fff;
    box-shadow:0 1px 3px rgba(0,0,0,.2);transition:left .2s`.

  ```js
  const tg = (on) => ({ bg: on ? SP : '#D5D9CF', x: on ? '20px' : '2px' });
  const pcR = tg(!!s.pcResearch), pcC = tg(s.pcCrash == null ? true : s.pcCrash);
  vals.pcResearchBg = pcR.bg; vals.pcResearchX = pcR.x;
  vals.pcResearchTap = () => this.setState((p) => ({ pcResearch: !p.pcResearch }));
  vals.pcCrashBg = pcC.bg; vals.pcCrashX = pcC.x;
  vals.pcCrashTap = () => this.setState((p) => ({ pcCrash: !(p.pcCrash == null ? true : p.pcCrash) }));
  ```

  Defaults: research **off**, crash reports **on**. On-track `#5E7B60`, off-track `#D5D9CF`;
  knob left 20px (on) / 2px (off).

- Agreements card (white, radius 20px, shadow, overflow hidden):
  - Header: **"Your agreements · accepted May 1"** — uppercase header style,
    `padding:14px 18px 6px`.
  - Row 1 (onClick `legalOpenTos`): icon `description` 21px `#5E7B60` — **"Terms of Service"**
    (14.5px weight 600 `#2C3229`) / **"Version 2.0 · read the full text"** (12px `#848A7E`) —
    trailing `chevron_right` 20px `#AEB5A8`.
  - Divider (`margin-left:50px`).
  - Row 2 (onClick `legalOpenPrivacy`): icon `policy` — **"Privacy Policy"** /
    **"Version 2.0 · read the full text"** — trailing chevron.

  ```js
  vals.legalOpenTos = set({ legalDoc: 'tos' });
  vals.legalOpenPrivacy = set({ legalDoc: 'privacy' });
  ```

- Data card (white, radius 20px, shadow, overflow hidden), rows `padding:14px 18px`, gap 12px,
  divider `margin-left:50px`:
  - Row 1 (onClick `dexOpenFn`): icon `download` 21px `#5E7B60` — **"Export my data"** /
    **"Everything, encrypted, yours"** — trailing `chevron_right`.
  - Row 2 (onClick `delOpenFn`): icon `delete_forever` 21px `#BE5747` —
    **"Delete everything"** (title colored `#BE5747`) /
    **"Journal, records, keys — gone for good"** — trailing `chevron_right`.

---

## 6. Preferences — `pfIsPrefs` (lines 2375–2399)

Inner column: `padding:56px 24px 30px; gap:13px`.

- Back link → **"Profile"**; title **"Preferences"** — Lora 26px weight 500 `#2C3229`.

- Card 1 (white, radius 20px, shadow, overflow hidden); value rows are
  `display:flex;justify-content:space-between;align-items:center;padding:14px 18px;
  cursor:pointer` with title 14px weight 600 `#2C3229` and value 13.5px `#848A7E`;
  dividers `margin-left:18px`:
  - **"Language"** (onClick `prLangTap`) → `{{ prLangVal }} ›`
  - Static block (padding 12px 18px): **"Spoken-cue detection"** → **"English only"**, plus
    description (12px `#9AA79B` line-height 1.45, margin-top 3px, padding-right 40px):

    > Listening recognises spoken safewords in English. For any other language, use Silent · non-verbal mode to steer by tap.

  - **"Coach voice"** (onClick `prCoachTap`) → `{{ prCoachVal }} ›`

- Card 2 — Reminders (white, radius 20px, shadow, overflow hidden):
  - Header: **"Reminders"** — uppercase header style, `padding:14px 18px 4px`.
  - **"Morning-after check-in"** (onClick `prMaTimeTap`, padding 12px 18px) → `{{ prMaTimeVal }} ›`
  - **"Drill nudge"** (onClick `prDrillTap`) → `{{ prDrillVal }} ›`
  - **"Notification privacy"** (onClick `prNotifTap`) → `{{ prNotifVal }} ›` (value
    right-aligned, `max-width:180px`)

- Footer note (11.5px `#848A7E` line-height 1.5, padding 0 4px):

  > Every Safer Yes notification is worded so it means nothing to someone glancing at your lock screen.

Preference cycling state (lines 6568–6580) — tapping a row cycles to the next option;
index defaults to 0:

```js
const PREF_OPTS = {
  prLang: ['English', 'Español', 'Français', 'Deutsch', '日本語'],
  prCoach: ['Calm · quiet', 'Warm · clear', 'Direct · firm'],
  prMaTime: ['10 AM', '9 AM', 'Noon', '8 PM', 'Off'],
  prDrill: ['Every 3 months', 'Monthly', 'Every 6 months', 'Off'],
  prNotif: ['Discreet — no content on lock screen', 'Standard — show a neutral title', 'Silent — no alerts'],
};
for (const key of Object.keys(PREF_OPTS)) {
  const opts = PREF_OPTS[key];
  const cur = s[key] != null ? s[key] : 0;
  vals[key + 'Val'] = opts[cur];
  vals[key + 'Tap'] = () => this.setState((p) => ({ [key]: ((p[key] != null ? p[key] : 0) + 1) % opts.length }));
}
```

---

## 7. Send feedback — `pfIsFeedback` (lines 2401–2429)

Inner column: `padding:56px 24px 30px; gap:13px`. Two sub-states: `fbNotSent` (default) /
`fbSent`.

### 7.1 Compose (`fbNotSent`)

- Back link → **"Profile"**; title **"Send feedback"** — Lora 26px weight 500.
- Category chips (row gap 9px; each `flex:1;text-align:center;font-size:13px;font-weight:700;
  border-radius:14px;padding:11px 2px`): **"Bug"** (`fbBugTap`), **"Idea"** (`fbIdeaTap`),
  **"Other"** (`fbOtherTap`). Selected: white on `#5E7B60`; unselected: `#5E7B60` on `#E7EEE4`.
- Input: placeholder **"What's on your mind?"** — `background:#fff;border:1.5px solid #E8EBE3;
  border-radius:16px;padding:15px 16px;font-family:'Albert Sans',sans-serif;font-size:14px;
  color:#2C3229;outline:none`; value `fbText`, onChange `fbTextChange`.
- Note (11.5px `#848A7E` line-height 1.5):

  > Goes to the team with your app version and device model — never your journal, records, or partner info.

- Spacer `flex:1`, then Send button (onClick `fbSend`): **"Send"** — centered 14.5px weight 700
  white on `{{ fbSendBg }}`, radius 16px, padding 14px.

```js
for (const k of ['Bug', 'Idea', 'Other']) {
  const c = chip(s.fbCat === k);
  vals['fb' + k + 'Bg'] = c.bg; vals['fb' + k + 'Color'] = c.color;
  vals['fb' + k + 'Tap'] = set({ fbCat: k });
}
vals.fbText = s.fbText || '';
vals.fbTextChange = (e) => this.setState({ fbText: e.target.value });
vals.fbSendBg = (s.fbCat && (s.fbText || '').length > 2) ? SP : SDIS;
vals.fbSend = () => { if (this.state.fbCat && (this.state.fbText || '').length > 2) this.setState({ fbSent: true }); };
vals.fbSent = !!s.fbSent;
vals.fbNotSent = !s.fbSent;
```

Send is enabled only when a category is chosen AND text length > 2 (`#5E7B60` vs disabled
`#C2C8BC`).

### 7.2 Sent (`fbSent`)

- Centered column (spacers `flex:1` above and below, gap 14px):
  - 76×76 circle `#E7EEE4` with icon `mark_email_read` 34px `#55875D` FILL 1.
  - **"Sent — thank you"** — Lora 24px weight 500 `#2C3229`.
  - **"Every note gets read — your ideas often ship."** — 13.5px `#848A7E` line-height 1.55,
    padding 0 14px.
- Done button (onClick `pfClose`): **"Done"** — centered 14.5px weight 700 `#5E7B60` on
  `#E7EEE4`, radius 16px, padding 14px.

---

## 8. About & open-source licenses — `pfIsAbout` (lines 2431–2458)

Inner column: `padding:56px 24px 30px; gap:13px`.

- Back link → **"Profile"**.
- App identity block (centered column, gap 6px, padding 8px 0):
  - App icon: 70×70, radius 20px, bg `#5E7B60`, icon `favorite` 36px white FILL 1.
  - **"Safer Yes"** — Lora 22px `#2C3229`, margin-top 4px.
  - **"Version 2.0 (128) · © 2026 Lifesaver Labs PBC"** — 12.5px `#848A7E`.

- Facts card (white, radius 20px, shadow, overflow hidden); rows
  `justify-content:space-between;padding:14px 18px`; label 13.5px `#848A7E`; value 13.5px
  weight 600 `#2C3229`; dividers `margin-left:18px`:
  - **"Made by"** → **"Lifesaver Labs PBC"**
  - **"Protected by"** → **"US Patent 12,347,301"**
  - **"License"** → **"Proprietary · all rights reserved"**

- Open-source card (white, radius 20px, shadow, overflow hidden):
  - Header: **"Open-source licenses"** — uppercase header style, `padding:14px 18px 4px`.
  - Rows (`padding:11px 18px;cursor:pointer`; name 13.5px `#2C3229`; license 12px `#848A7E`):
    - **"Flutter"** → **"BSD-3 ›"**
    - **"sherpa-onnx"** → **"Apache-2.0 ›"**
    - **"SQLCipher"** → **"BSD ›"**
    - **"All 214 packages"** → **"›"** (onClick `pkgOpenFn` → `set({ pkgOpen: true })`)

  Full package list used by the "All packages" screen (`vals.pkgList`, lines 7068–7073):
  Flutter (BSD-3), sherpa-onnx (Apache-2.0), SQLCipher (BSD), onnxruntime (MIT),
  flutter_bloc (MIT), provider (MIT), flutter_secure_storage (BSD-3), geolocator (MIT),
  flutter_local_notifications (BSD-3), cryptography (Apache-2.0), flutter_blue_plus (BSD-3),
  lottie (Apache-2.0).

- Footer (11.5px `#848A7E`, centered, line-height 1.6, with explicit `<br>`):

  > Building the consent infrastructure that should<br>have existed decades ago.

---

## 9. Plan & billing — `pfIsPlan` (lines 2460–2539)

Inner column: `padding:56px 24px 30px; gap:14px`.

- Back link → **"Profile"**; title **"Plan & billing"** — Lora 26px weight 500 `#2C3229`.

Plan state model (lines 4842–4845, 6518–6523):

```js
const defaultPlan = scenario === 'new' ? 'none' : scenario === 'covered' ? 'secondary' : 'primary';
const defaultPaired = scenario !== 'new';
const curPlan = s.plan || defaultPlan;
const paired = s.pl == null ? defaultPaired : s.pl;
…
const plan = curPlan; // primary | secondary | none | lapsed
const plLinked = paired;
// Billing cadence — the subscriber is on exactly ONE of these at a time.
const billCycle = s.billCycle || 'annual'; // annual | monthly
const billIsAnnual = billCycle === 'annual';
const billIsMonthly = billCycle === 'monthly';
```

### 9.1 Plan status card (line 2465)

- Card: `background:#5E7B60;border-radius:22px;padding:18px 20px;color:#fff`.
- Header row (space-between, gap 9px): left group (gap 9px) — icon `verified_user` 22px white
  FILL 1 + `{{ planTitle }}` (16px weight 700). Right (only when `planIsPrimary`): pill
  `{{ planCycleLabel }}` — 11px weight 700 white on `rgba(255,255,255,.18)`, radius 20px,
  padding 4px 10px, `white-space:nowrap`.
- Role line: `{{ planRole }}` — 13px `rgba(255,255,255,.85)`, margin-top 6px, line-height 1.5.
- Divider: 1px `rgba(255,255,255,.2)`, margin 13px 0.
- Price line: `{{ planPriceLine }}` — 13px `rgba(255,255,255,.92)`.

Verbatim demo strings (lines 6526, 6545–6557):

```js
vals.planCycleLabel = billIsAnnual ? 'Annual Plan' : 'Monthly Subscription';
vals.planTitle = plan === 'primary' ? 'Safer Yes Plus · Couples'
  : plan === 'secondary' ? 'Safer Yes Plus · Couples'
  : plan === 'lapsed' ? 'Free coverage ended'
  : 'No active plan';
vals.planRole = plan === 'primary' ? (s.trialActive ? 'Free trial — 6 days left' : 'You’re the primary subscriber')
  : plan === 'secondary' ? 'Covered under ' + (plLinked ? 'Sam' : 'your partner') + '’s plan — free'
  : plan === 'lapsed' ? 'Your relationship coverage has ended'
  : 'Start a plan to use Safer Yes';
const primaryPrice = billIsAnnual ? '$18 / year · renews Jul 2027' : '$3 / month · renews Aug 2';
const primaryTrialPrice = billIsAnnual ? 'Free until Jul 9, then $18 / year' : 'Free until Jul 9, then $3 / month';
vals.planPriceLine = plan === 'primary' ? (s.trialActive ? primaryTrialPrice : primaryPrice)
  : plan === 'secondary' ? '$0 — your partner covers the couple'
  : '$18 / year, or $3 / month';
```

### 9.2 Billing cadence switch — primary only (line 2476, `sc-if planIsPrimary`)

- Section header: **"Billing"** — uppercase header style, margin-bottom 8px.
- Two option cards side-by-side (row gap 10px, each `flex:1;border-radius:16px;
  padding:13px 14px;cursor:pointer`):

  **Annual card** (onClick `billSetAnnual`, `position:relative`):
  - Badge (absolute, top 11px right 11px): **"SAVE 50%"** — bg `#5E7B60`, white, 9.5px
    weight 800, letter-spacing .03em, radius 8px, padding 2px 7px.
  - Radio icon `{{ billAnnualIcon }}` 21px `{{ billAnnualIconColor }}` FILL 1.
  - **"Annual Plan"** — 14.5px weight 700 `#2C3229`, margin-top 6px.
  - Price: **"$18"** in Lora 20px `#2C3229` + suffix `<span>` **" / year"** in Albert Sans 12px
    `#848A7E`; margin-top 2px.
  - **"Just $1.50 a month"** — 11px `#5E7B60` weight 600, margin-top 2px.

  **Monthly card** (onClick `billSetMonthly`):
  - Radio icon `{{ billMonthlyIcon }}` 21px `{{ billMonthlyIconColor }}` FILL 1.
  - **"Monthly"** — 14.5px weight 700 `#2C3229`, margin-top 6px.
  - Price: **"$3"** Lora 20px + **" / month"** Albert Sans 12px `#848A7E`.
  - **"Billed every month"** — 11px `#848A7E`, margin-top 2px.

- Note under cards: `{{ billSwitchNote }}` — 11.5px `#848A7E` line-height 1.5,
  padding 9px 2px 0.

Selection styling & copy (lines 6527–6540):

```js
const selBorder = '2px solid #5E7B60', unBorder = '1.5px solid #E4E8DE';
vals.billAnnualBorder = billIsAnnual ? selBorder : unBorder;
vals.billMonthlyBorder = billIsMonthly ? selBorder : unBorder;
vals.billAnnualBg = billIsAnnual ? '#EEF3EB' : '#fff';
vals.billMonthlyBg = billIsMonthly ? '#EEF3EB' : '#fff';
vals.billAnnualIcon = billIsAnnual ? 'radio_button_checked' : 'radio_button_unchecked';
vals.billMonthlyIcon = billIsMonthly ? 'radio_button_checked' : 'radio_button_unchecked';
vals.billAnnualIconColor = billIsAnnual ? '#5E7B60' : '#B7BEAE';
vals.billMonthlyIconColor = billIsMonthly ? '#5E7B60' : '#B7BEAE';
vals.billSetAnnual = set({ billCycle: 'annual' });
vals.billSetMonthly = set({ billCycle: 'monthly' });
vals.billSwitchNote = billIsAnnual
  ? 'You’re on the Annual Plan — $18 charged once a year. You can switch to monthly; it takes effect at your next renewal.'
  : 'You’re on the Monthly Subscription — $3 charged each month. Switch to annual to save 50% ($18/yr vs $36).';
```

### 9.3 Partner coverage — primary view (line 2499, `sc-if planIsPrimary`)

- Section header: **"Who’s covered"** — uppercase header style, margin-bottom 8px.
- Coverage card: white, radius 18px, padding 14px 16px, shadow, row gap 12px:
  - Avatar: 44×44 circle, `background:{{ planCoverBg }}`, white, weight 600, 17px —
    `{{ planCoverLetter }}`.
  - `{{ planCoverName }}` — 15px weight 600 `#2C3229`; `{{ planCoverSub }}` — 12px `#848A7E`
    line-height 1.45, margin-top 1px.
  - Trailing (only when `plOn`, i.e. partner linked): icon `check_circle` 22px `#55875D` FILL 1.
- Coverage promise card: `background:#EDE3CF;border-radius:14px;padding:12px 15px;
  font-size:12px;color:#6C6249;line-height:1.55`:

  > One subscription protects both partners. If you separate, {{ planCoverName }} keeps Safer Yes free for 30 days, then can start their own plan — no one is ever locked out of their own safety.

```js
vals.planCoverName = plLinked ? 'Sam Rivera' : 'No partner linked';
vals.planCoverSub = plLinked ? 'Covered under your plan — free while you’re linked'
  : 'Your next partner joins free the moment you link';
vals.planCoverLetter = plLinked ? 'S' : '+';
vals.planCoverBg = plLinked ? '#C79A4B' : '#C2C8BC';
```

### 9.4 Secondary view (line 2512, `sc-if planIsSecondary`)

- Card: `background:#E7EEE4;border-radius:16px;padding:14px 16px;` flex gap 11px; icon
  `favorite` 21px `#5E7B60` FILL 1 (margin-top 1px); text 13px `#3E4A3F` line-height 1.55:

  > You’re covered free under Sam’s Couples plan. If you ever separate, you can start your own subscription to keep protecting yourself with a next partner.

- Outline button (onClick `planStartOwn`): **"Start my own plan instead"** — centered 14px
  weight 700 `#5E7B60`, `border:1.5px solid #5E7B60`, radius 16px, padding 13px.

### 9.5 Lapsed view (line 2521, `sc-if planIsLapsed` — post-separation secondary)

- Card: `background:#F6E5E1;border-radius:16px;padding:14px 16px;` flex gap 11px; icon
  `schedule` 21px `#BE5747` (not filled, margin-top 1px); text 13px `#6A423B` line-height 1.55:

  > Your free coverage from your last relationship has ended. Start your own Couples plan to keep using Safer Yes — and to enfold a future partner.

- Filled button (onClick `planStartOwn`): **"Start my subscription — $18/yr"** — centered
  14.5px weight 700 white on `#5E7B60`, radius 16px, padding 14px.

`vals.planStartOwn = set({ plan: 'primary' });`

### 9.6 Billing links card (lines 2530–2536, all plan states)

White card, radius 18px, shadow, overflow hidden; rows `justify-content:space-between;
padding:14px 18px;cursor:pointer`; dividers `margin-left:18px`:

- **"Payment method"** (onClick `pmtOpen`) → trailing text **"•••• 4821 ›"** (13px `#848A7E`)
- **"Billing history"** (onClick `bhOpen`) → trailing `chevron_right` 19px `#AEB5A8`
- **"Redeem a partner-app bundle"** (onClick `bnOpen`) → trailing `chevron_right`

Then spacer `flex:1`.

---

## 10. Billing history — `bhOn` (lines 2544–2567)

Full-screen overlay: `position:absolute;inset:0;background:#F5F6F0;z-index:14;overflow-y:auto`;
inner column `padding:56px 24px 30px; gap:14px`.

```js
vals.bhOn = !!s.bhOpen;
vals.bhOpen = set({ bhOpen: true });
vals.bhClose = set({ bhOpen: false });
```

- Back link (onClick `bhClose`): `arrow_back_ios_new` 18px + **"Plan & billing"**.
- Title: **"Billing history"** — Lora 26px weight 500 `#2C3229`.
- Sub: **"Safer Yes Plus · Couples — one charge covers both partners."** — 13px `#6C7264`
  line-height 1.55.
- Receipts card (white, radius 18px, shadow, overflow hidden). Rows (`sc-for bhRows as r`):
  `display:flex;align-items:center;gap:12px;padding:15px 16px;border-bottom:1px solid #EEF0E9`:
  - Leading tile: 38×38, radius 10px, bg `#F1F3EC`, icon `receipt_long` 20px `#5E7B60`.
  - `{{ r.amt }}` — 14px weight 600 `#2C3229`; `{{ r.date }} · {{ r.desc }}` — 12px `#848A7E`,
    margin-top 1px.
  - Badge `{{ r.badge }}` — 11px weight 700, `color:{{ r.badgeFg }};background:{{ r.badgeBg }};
    border-radius:9px;padding:3px 9px`.
- Footer row (centered, gap 7px, padding 4px): icon `lock` 16px `#848A7E` +
  **"Receipts are stored on your device · tap any charge for a PDF"** — 11.5px `#848A7E`.
- Spacer `flex:1`.

Demo data verbatim (lines 6586–6590):

```js
vals.bhRows = [
  { date: 'Jul 28, 2026', desc: 'Safer Yes Plus · Couples — annual', amt: '$18.00', paid: true },
  { date: 'Jul 28, 2025', desc: 'Safer Yes Plus · Couples — annual', amt: '$18.00', paid: true },
  { date: 'Jul 28, 2024', desc: 'Safer Yes Plus · first year', amt: '$18.00', paid: true },
].map((r) => ({ date: r.date, desc: r.desc, amt: r.amt, badge: 'Paid', badgeBg: '#E7EEE4', badgeFg: '#55875D' }));
```

---

## 11. Payment method — `pmtOn` (lines 2569–2588)

Full-screen overlay: bg `#F5F6F0`, `z-index:14`; inner column `padding:56px 24px 30px; gap:14px`.

```js
vals.pmtOn = !!s.pmtOpen;
vals.pmtOpen = set({ pmtOpen: true });
vals.pmtClose = set({ pmtOpen: false });
```

- Back link (onClick `pmtClose`): **"Plan & billing"**.
- Title: **"Payment method"** — Lora 26px weight 500.
- Card-on-file row (white, radius 18px, padding 16px, shadow, gap 13px):
  - Card art: 46×32, radius 7px, `background:linear-gradient(135deg,#5E7B60,#3E5540)`.
  - **"Visa ending 4821"** — 15px weight 600 `#2C3229`; **"Expires 09/28"** — 12px `#848A7E`,
    margin-top 1px.
  - Trailing icon `check_circle` 22px `#55875D` FILL 1.
- Actions card (white, radius 18px, shadow, overflow hidden); rows `gap:11px;
  padding:14px 16px;cursor:pointer`; first row has `border-bottom:1px solid #EEF0E9`:
  - Icon `add_card` 21px `#5E7B60` — **"Add a card"** (14px `#2C3229`)
  - Icon `account_balance_wallet` 21px `#5E7B60` — **"Apple Pay / Google Pay"**
- Note (11.5px `#848A7E` line-height 1.55, padding 0 2px):

  > Billing is handled by the App Store or Google Play — Safer Yes never sees your full card number.

- Spacer `flex:1`.

---

## 12. Partner-app bundle redemption — `bnOn` (lines 2590–2610)

Full-screen overlay: bg `#F5F6F0`, `z-index:14`; inner column `padding:56px 24px 30px; gap:14px`.

```js
vals.bnOn = !!s.bnOpen;
vals.bnOpen = set({ bnOpen: true, bnCode: '', bnTried: false });
vals.bnClose = set({ bnOpen: false });
vals.bnCode = s.bnCode || '';
vals.bnCodeChange = (e) => this.setState({ bnCode: e.target.value, bnTried: false });
vals.bnCheckBg = (s.bnCode || '').trim() ? SP : SDIS;
vals.bnCheck = () => { if ((this.state.bnCode || '').trim()) this.setState({ bnTried: true }); };
vals.bnTried = !!s.bnTried;
```

- Back link (onClick `bnClose`): **"Plan & billing"**.
- Icon tile: 52×52, radius 14px, bg `#E7EEE4`, icon `redeem` 26px `#5E7B60` FILL 1.
- Title: **"Partner-app bundle"** — Lora 25px weight 500 `#2C3229`, line-height 1.2.
- Body (14px `#3C4237` line-height 1.6):

  > Some dating apps include Safer Yes Plus free with membership. If yours does, enter the code from your membership to unlock it — no charge, for as long as your membership is active.

- Code input: placeholder **"Enter your membership code"** — `background:#fff;
  border:1.5px solid #E8EBE3;border-radius:16px;padding:15px 16px;
  font-family:ui-monospace,Menlo,monospace;font-size:15px;letter-spacing:.06em;color:#2C3229;
  outline:none;text-transform:uppercase`; value `bnCode`, onChange `bnCodeChange`.
- Redeem button (onClick `bnCheck`): **"Redeem"** — centered 14.5px weight 700 white on
  `{{ bnCheckBg }}` (`#5E7B60` enabled / `#C2C8BC` disabled), radius 16px, padding 14px.
- Result card (`sc-if bnTried` — always the "no partnerships yet" outcome in the prototype):
  `background:#EDE3CF;border-radius:16px;padding:14px 16px;` flex gap 11px; icon
  `hourglass_empty` 21px `#8A6A2C` (margin-top 1px); text 13px `#6C6249` line-height 1.55:

  > No partnered apps yet. Safer Yes hasn't teamed up with any dating apps so far — but we hope to. When a partner comes on board, their members' codes will unlock Safer Yes Plus free right here.

- Spacer `flex:1`, then footer (11.5px `#848A7E` line-height 1.55, centered, padding 0 8px):

  > A bundle covers you the same as a paid plan — including enfolding a partner in your couples license.

---

## 13. Voice re-record (full re-enrollment) — `rrOn` (lines 2612–2637)

Full-screen dark overlay: `position:absolute;inset:0;background:#232B24;z-index:16;
overflow-y:auto`; inner column `padding:56px 26px 32px; gap:14px; align-items:center;
text-align:center`.

```js
vals.rrOn = !!s.rrOpen;
vals.rrOpen = set({ rrOpen: true, rrVoice: 0 });
vals.rrClose = set({ rrOpen: false, rrVoice: 0 });
const rrVoice = s.rrVoice || 0;
vals.rrVoiceList = [0, 1, 2].map((i) => ({ barBg: i < rrVoice ? '#55875D' : (i === rrVoice ? '#5E7B60' : '#D4D9CE') }));
vals.rrRec = () => this.setState((p) => ({ rrVoice: Math.min(3, (p.rrVoice || 0) + 1) }));
vals.rrDone = rrVoice >= 3;
vals.rrIncomplete = rrVoice < 3;
vals.rrMic = rrVoice >= 3 ? 'verified' : 'mic';
const rrYellow = s.cwYellow || 'Yellow';
const rrRed = s.cwRed || 'Red light';
vals.rrPhrase = rrVoice === 0 ? '“Safeword, safeword”'
  : rrVoice === 1 ? '“' + rrYellow + '”'
  : rrVoice === 2 ? '“' + rrRed + '”'
  : 'All three re-captured';
vals.rrBtnLabel = rrVoice === 0 ? 'Hold to record' : 'Record next phrase';
```

- Back link (onClick `rrClose`, `align-self:flex-start`): `arrow_back_ios_new` 18px + text
  **"Voice check"** — `color:#9BB59E;font-size:14px;font-weight:600`.
- Title: **"Re-record your voiceprint"** — Lora 25px weight 500 white, line-height 1.18.
- Sub (13.5px `#AEB5A8` line-height 1.55, padding 0 4px):

  > Start fresh — this replaces your old voiceprint entirely. Record all three phrases in the room you usually use.

- Progress bars (row gap 9px, margin 4px 0; `sc-for rrVoiceList as v`): each
  `width:44px;height:6px;border-radius:3px;background:{{ v.barBg }}`. Colors: completed
  `#55875D`, current `#5E7B60`, upcoming `#D4D9CE`.
- Mic circle: 150×150, `background:rgba(255,255,255,.08)`, margin 6px 0; center icon
  `{{ rrMic }}` (`mic` → `verified` when done) 64px `#8FBE97` FILL 1.
- Phrase line: `{{ rrPhrase }}` — 16px weight 600 white. Sequence:
  `“Safeword, safeword”` → `“Yellow”` (or the user's custom yellow word) → `“Red light”`
  (or custom red word) → `All three re-captured`.
- Spacer `flex:1;min-height:6px`.
- While `rrIncomplete`: record button (onClick `rrRec`): `{{ rrBtnLabel }}` (**"Hold to
  record"** first, then **"Record next phrase"**) — full-width, centered 15px weight 700
  `#26302A` on `#fff`, radius 16px, padding 15px.
- When `rrDone`: button (onClick `rrClose`): **"Voiceprint replaced — done"** — full-width,
  15px weight 700 `#26302A` on `#8FBE97`, radius 16px, padding 15px.

---

## 14. Account field editor — `edOn` (lines 2639–2657)

Full-screen overlay: bg `#F5F6F0`, `z-index:17`, column layout,
`padding:56px 24px 26px; gap:14px` (no scroll wrapper).

```js
const edField = s.edField || '';
vals.edOn = !!edField;
vals.edIsName = edField === 'name';
vals.edIsPro = edField === 'pronouns';
vals.edLabel = edField === 'name' ? 'Name' : 'Pronouns';
vals.edDraft = s.edDraft != null ? s.edDraft : (edField === 'name' ? acctName : acctPro);
vals.edOpenName = () => this.setState({ edField: 'name', edDraft: this.state.acctName || 'Jess Chen' });
vals.edOpenPro = () => this.setState({ edField: 'pronouns', edDraft: this.state.acctPro || 'she / her' });
vals.edClose = set({ edField: '', edDraft: null });
vals.edChange = (e) => this.setState({ edDraft: e.target.value });
vals.edSaveBg = (s.edDraft != null && s.edDraft.trim()) ? SP : SDIS;
vals.edSave = () => {
  const t = (this.state.edDraft || '').trim();
  if (!t) return;
  this.setState((p) => (p.edField === 'name' ? { acctName: t, edField: '', edDraft: null }
                                             : { acctPro: t, edField: '', edDraft: null }));
};
vals.edProChips = ['she / her', 'he / him', 'they / them', 'she / they', 'he / they']
  .map((w) => ({ w, tap: () => this.setState({ edDraft: w }) }));
```

- Header row (space-between):
  - Cancel link (onClick `edClose`): `arrow_back_ios_new` 18px + **"Cancel"** — `#5E7B60`
    14px weight 600.
  - Save button (onClick `edSave`): **"Save"** — 14px weight 700 white on `{{ edSaveBg }}`
    (`#5E7B60` / disabled `#C2C8BC`), radius 12px, padding 8px 16px.
- Title: `{{ edLabel }}` (**"Name"** or **"Pronouns"**) — Lora 24px weight 500 `#2C3229`.
- Input: value `edDraft`, onChange `edChange` — `background:#fff;border:1.5px solid #E8EBE3;
  border-radius:16px;padding:15px 16px;font-family:'Albert Sans',sans-serif;font-size:16px;
  color:#2C3229;outline:none`.
- Pronoun chips (only when `edIsPro`; row `gap:8px;flex-wrap:wrap`): chips **"she / her"**,
  **"he / him"**, **"they / them"**, **"she / they"**, **"he / they"** — each 13px weight 600
  `#5E7B60` on `#E7EEE4`, radius 12px, padding 9px 13px; tapping sets `edDraft` to the chip
  text.
- Footer note (11.5px `#848A7E` line-height 1.5, padding 0 2px):

  > Only ever shown to a linked partner — never publicly.

---

## 15. Delete account confirm — `delOn` / `delDone` (lines 2659–2682)

### 15.1 Confirmation sheet (`delOn`)

Scrim: `position:absolute;inset:0;background:rgba(30,34,28,.55);z-index:18;` column,
`justify-content:flex-end`.
Sheet: `background:#F5F6F0;border-radius:26px 26px 0 0;padding:26px 24px 30px;` column
gap 13px, `text-align:center`.

```js
vals.delOn = !!s.delOpen;
vals.delOpenFn = set({ delOpen: true, delArmed: false });
vals.delClose = set({ delOpen: false, delArmed: false });
vals.delArmed = !!s.delArmed;
vals.delUnarmed = !s.delArmed;
vals.delArm = set({ delArmed: true });
vals.delDone = !!s.delDone;
vals.delConfirm = set({ delOpen: false, delArmed: false, delDone: true });
```

- Icon disc: 54×54 circle `#F2E1DD`, centered, icon `delete_forever` 27px `#BE5747` FILL 1.
- Title: **"Delete your account?"** — Lora 22px weight 500 `#2C3229`.
- Body (13px `#6C7264` line-height 1.6, padding 0 4px):

  > This erases your profile, journal, voiceprint, and signing keys from this phone and our servers. It can't be undone. Sealed records you share with Sam stay on Sam's phone unless they delete them too.

- Two-step arming:
  - Step 1 (`delUnarmed`, default): outline button (onClick `delArm`):
    **"I understand — continue"** — 14.5px weight 700 `#BE5747`,
    `border:1.5px solid #BE5747`, radius 16px, padding 14px, margin-top 4px.
  - Step 2 (`delArmed`): filled button (onClick `bioDelAcct` — routes through the biometric
    gate, §17): **"Yes, permanently delete everything"** — 14.5px weight 700 white on
    `#BE5747`, radius 16px, padding 14px, margin-top 4px.
- Dismiss link (onClick `delClose`): **"Keep my account"** — 13.5px weight 600 `#848A7E`,
  padding 4px.

### 15.2 Deleted end-state (`delDone`)

Full-screen: `background:#2C3229;z-index:19;` centered column, gap 14px, padding 0 40px,
text centered.

- Icon `waving_hand` 48px `#9BB59E` FILL 1.
- **"Your account is deleted"** — Lora 24px weight 500 white.
- **"Everything on this phone is gone. Take care of yourself — you're always welcome back."**
  — 13.5px `rgba(255,255,255,.8)` line-height 1.6.

(Reached only after `delArm` → `bioDelAcct` → biometric/PIN success → `delConfirm`.)

---

## 16. Change PIN — `cpOn` (lines 2684–2716)

Full-screen overlay: bg `#F5F6F0`, `z-index:17`, scrollable; inner column
`padding:52px 26px 30px; gap:13px; align-items:center`.

```js
vals.cpOn = !!s.cpOpen;
vals.cpOpenFn = set({ cpOpen: true, cpPin: 0, cpDone: false });
vals.cpClose = set({ cpOpen: false, cpPin: 0, cpDone: false });
const cpPin = s.cpPin || 0;
vals.cpDots = [0, 1, 2, 3].map((i) => ({ dotBg: i < cpPin ? '#5E7B60' : 'transparent' }));
vals.cpKeys = ['1','2','3','4','5','6','7','8','9','','0','del'].map((k) => ({
  num: (k === 'del' || k === '') ? '' : k,
  glyph: k === 'del' ? 'backspace' : '',
  bg: k === '' ? 'transparent' : '#fff',
  cursor: k === '' ? 'default' : 'pointer',
  press: k === 'del'
    ? () => this.setState((p) => ({ cpPin: Math.max(0, (p.cpPin || 0) - 1) }))
    : k === '' ? () => {}
      : () => this.setState((p) => {
          const n = Math.min(4, (p.cpPin || 0) + 1);
          return n >= 4 ? { cpPin: n, cpDone: true } : { cpPin: n };
        }),
}));
vals.cpDone = !!s.cpDone;
vals.cpEntering = !s.cpDone;
```

- Back link (onClick `cpClose`, `align-self:flex-start`): `arrow_back_ios_new` + **"Security"**.

### 16.1 Entry state (`cpEntering`, default)

- Title: **"Choose a new PIN"** — Lora 24px weight 500 `#2C3229`, centered, margin-top 6px.
- Sub: **"Four digits"** — 13px `#848A7E`, centered.
- PIN dots (row gap 15px, margin 8px 0 4px; `sc-for cpDots`): 15×15 circles,
  `background:{{ d.dotBg }};border:1.5px solid #5E7B60` (filled `#5E7B60` per digit entered,
  otherwise transparent).
- Keypad: `display:grid;grid-template-columns:repeat(3,68px);gap:12px;margin-top:4px`.
  Keys (`sc-for cpKeys`): `height:58px;border-radius:16px;background:{{ k.bg }};
  display:grid;place-items:center;cursor:{{ k.cursor }}`. Digit glyph: Albert Sans 23px
  weight 600 `#2C3229`; backspace key uses Material icon `backspace` 23px `#2C3229`.
  Layout order: `1 2 3 / 4 5 6 / 7 8 9 / (blank) 0 del` — blank cell is transparent and inert.
- Entering the 4th digit sets `cpDone: true` automatically (no confirm-repeat step in the
  prototype).

### 16.2 Done state (`cpDone`)

- Spacer `flex:1`; 78×78 circle `#E7EEE4` with icon `check_circle` 36px `#55875D` FILL 1.
- **"New PIN set"** — Lora 23px weight 500 `#2C3229`.
- **"Use it whenever Face ID or fingerprint can't read."** — 13px `#848A7E` line-height 1.5,
  centered.
- Spacer `flex:1`; Done button (onClick `cpClose`): **"Done"** — full-width, centered 15px
  weight 700 white on `#5E7B60`, radius 16px, padding 15px.

---

## 17. Biometric confirmation gate — `bioOn` (lines 2718–2765)

Purpose (prototype comment): *"So we know the phone's owner — not whoever is holding it —
pressed the button. Face ID / fingerprint with a backup-PIN fallback."*

Scrim: `position:absolute;inset:0;background:rgba(24,28,22,.72);z-index:30;` column,
`justify-content:flex-end`.
Sheet: `background:#F5F6F0;border-radius:26px 26px 0 0;padding:24px 24px 30px;` column
gap 13px, `text-align:center`.

State machine (lines 7078–7158): `bioAct` (which action is gated) ×
`bioPhase` ∈ `prompt | scanning | success | pin`.

```js
this._bioActs = {
  imSafe: vals.stImSafe,        // clear safety check-in
  end: vals.end3,               // end session
  standDown: vals.sosStandConfirm,
  unlink: vals.pvUnlink,
  signout: vals.soConfirm,
  delAcct: vals.delConfirm,
  jDelAll: vals.jmDoDelete,
};
const bioLabels = {
  imSafe: 'Clear the safety check-in',
  end: 'End this session',
  standDown: 'Call off the alarm',
  unlink: 'Unlink this partner',
  signout: 'Sign out of Safer Yes',
  delAcct: 'Delete your account',
  jDelAll: 'Delete all shared records',
};
const bioSubs = {
  imSafe: "Clearing a safety check-in stops the alert to your trusted contact — so only you can silence it, not someone holding your phone.",
  end: 'Ending a session turns off your protection. Only the phone owner can do that.',
  standDown: "Calling off an alarm needs to be you — so it can't be cancelled under pressure by someone else.",
  unlink: "Unlinking is permanent and clears your shared coverage. Confirm it's you.",
  signout: "Confirm it's you before signing out.",
  delAcct: 'This erases everything on this phone. Confirm it really is you.',
  jDelAll: "Confirm it's you before permanently deleting these records.",
};
const openBio = (key) => () => this.setState({ bioAct: key, bioPhase: 'prompt', bioPinN: 0 });
vals.bioImSafe = openBio('imSafe');
vals.bioEnd = openBio('end');
vals.bioStandDown = openBio('standDown');
vals.bioUnlink = openBio('unlink');
vals.bioSignout = openBio('signout');
vals.bioDelAcct = openBio('delAcct');
vals.bioJDelAll = openBio('jDelAll');

vals.bioOn = !!s.bioAct;
vals.bioPrompt = !!s.bioAct && (s.bioPhase || 'prompt') === 'prompt';
vals.bioScanning = s.bioPhase === 'scanning';
vals.bioSuccess = s.bioPhase === 'success';
vals.bioPin = s.bioPhase === 'pin';
vals.bioLabel = bioLabels[s.bioAct] || '';
vals.bioSub = bioSubs[s.bioAct] || "Confirm it's you before this happens.";

const runBioAct = () => {
  const act = this._bioActs[this.state.bioAct];
  this.setState({ bioAct: null, bioPhase: 'prompt', bioPinN: 0 });
  if (act) act();
};
vals.bioScan = () => {
  this.setState({ bioPhase: 'scanning' });
  setTimeout(() => {
    if (this.state.bioPhase !== 'scanning') return;
    this.setState({ bioPhase: 'success' });
    setTimeout(() => { if (this.state.bioPhase === 'success') runBioAct(); }, 560);
  }, 1000);
};
vals.bioUsePin = () => this.setState({ bioPhase: 'pin', bioPinN: 0 });
vals.bioCancel = () => this.setState({ bioAct: null, bioPhase: 'prompt', bioPinN: 0 });
```

Timings: scan simulation 1000 ms → success state → 560 ms → run the gated action and close.
PIN path: 4th digit → 140 ms → success → 560 ms → run action.

### 17.1 Prompt phase (`bioPrompt`, default)

- Icon disc: 74×74 circle `#E7EEE4` (margin `2px auto 0`), icon `familiar_face_and_zone`
  38px `#5E7B60` FILL 1.
- Title: **"Verify it's you"** — Lora 22px weight 500 `#2C3229`.
- Sub: `{{ bioSub }}` — 13.5px `#5A6152` line-height 1.55, padding 0 8px. (Fallback copy:
  **"Confirm it's you before this happens."**)
- Action banner: `background:#EDF1E9;border-radius:14px;padding:11px 14px;` centered row
  gap 9px; icon `shield_person` 19px `#5E7B60`; `{{ bioLabel }}` — 12.5px weight 700 `#3C4237`.
- Verify button (onClick `bioScan`): icon `fingerprint` 20px + **"Verify with Face ID"** —
  centered row gap 8px, 15px weight 700 white on `#5E7B60`, radius 16px, padding 15px,
  margin-top 2px.
- Link (onClick `bioUsePin`): **"Use backup PIN instead"** — 13.5px weight 700 `#5E7B60`,
  padding 4px.
- Link (onClick `bioCancel`): **"Cancel"** — 13px weight 600 `#848A7E`, padding 2px.

### 17.2 Scanning phase (`bioScanning`)

- Icon disc: 96×96 circle `#E7EEE4`, margin `10px auto 0`,
  `animation:bioPulse 1s ease-in-out infinite`; icon `familiar_face_and_zone` 48px `#5E7B60`
  FILL 1.
- **"Verifying…"** — Lora 20px weight 500 `#2C3229`, margin-top 8px.
- **"Hold still"** — 13px `#848A7E`, margin-bottom 8px.

### 17.3 Success phase (`bioSuccess`)

- Icon disc: 96×96 circle `#DCEBDD`, margin `10px auto 0`; icon `check_circle` 52px `#55875D`
  FILL 1.
- **"Verified"** — Lora 20px weight 500 `#2C3229`, margin 8px 0.

### 17.4 PIN fallback phase (`bioPin`)

- Title: **"Enter your PIN"** — Lora 21px weight 500 `#2C3229`, margin-top 2px.
- Sub: **"To confirm: {{ bioLabel }}"** — 12.5px `#848A7E`.
- PIN dots (centered row gap 15px, margin 10px 0 2px): 15×15 circles,
  `background:{{ d.dotBg }};border:1.5px solid #5E7B60` (fill `#5E7B60`).
- Keypad: `grid-template-columns:repeat(3,68px);gap:12px;justify-content:center;
  margin:4px auto 0`; keys 56px tall, radius 16px, bg `#fff` (blank cell transparent);
  digits Albert Sans 22px weight 600 `#2C3229`; `backspace` icon 22px. Layout:
  `1 2 3 / 4 5 6 / 7 8 9 / (blank) 0 backspace`.
- Cancel link (onClick `bioCancel`): **"Cancel"** — 13px weight 600 `#848A7E`, padding 6px,
  margin-top 6px.

---

## 18. Duress PIN setup — `duOn` (lines 2767–2819)

Full-screen overlay: bg `#F5F6F0`, `z-index:18`, scrollable; inner column
`padding:52px 26px 30px; gap:14px`.

```js
vals.duOn = !!s.duOpen;
vals.duOpenFn = set({ duOpen: true, duStage: 0, duPin: 0 });
vals.duClose = set({ duOpen: false, duStage: 0, duPin: 0 });
vals.duStart = set({ duStage: 1, duPin: 0 });
vals.duIsIntro = (s.duStage || 0) === 0;
vals.duIsEnter = (s.duStage || 0) === 1;
vals.duIsDone = (s.duStage || 0) === 2;
const duPin = s.duPin || 0;
vals.duDots = [0, 1, 2, 3].map((i) => ({ dotBg: i < duPin ? '#BE5747' : 'transparent' }));
vals.duKeys = ['1','2','3','4','5','6','7','8','9','','0','del'].map((k) => ({
  // identical construction to cpKeys, except completing the 4th digit does:
  // n >= 4 ? { duPin: n, duStage: 2, duSet: true } : { duPin: n }
}));
vals.duSet = !!s.duSet;
vals.duRemove = set({ duSet: false, duOpen: false, duStage: 0, duPin: 0 });
```

Stages: `duStage` 0 = intro, 1 = enter PIN, 2 = done.

- Back link (onClick `duClose`): `arrow_back_ios_new` + **"Security"**.

### 18.1 Intro (`duIsIntro`, default)

- Icon disc: 64×64 circle `#F4DED8`, margin-top 4px; icon `lock_person` 30px `#BE5747` FILL 1.
- Title: **"A PIN that quietly gets help"** — Lora 25px weight 500 `#2C3229`, line-height 1.2.
- Body (14px `#3C4237` line-height 1.6), verbatim with bold:

  > If someone forces you to unlock your phone, enter your **duress PIN** instead of your real one. The app opens and looks completely normal — but a silent Neighbor 911 alert goes out with your location. No sound, no screen change, nothing the other person can see.

- Bullets card (white, radius 16px, `padding:4px 16px`, shadow). Each row: flex gap 11px,
  padding 12px 0, `border-bottom:1px solid #EEF0E9` (last row none); icon 19px `#5E7B60`
  (margin-top 1px); text 12.5px `#4A5142` line-height 1.5:
  - `visibility_off` — **"Opens the real app so nothing looks off"**
  - `notifications_active` — **"Silently alerts Neighbor 911 with your safe-place location"**
  - `key_off` — **"Must be different from your unlock and backup PINs"**
- Spacer `flex:1`.
- CTA (onClick `duStart`): **"Choose a duress PIN"** — centered 15px weight 700 white on
  `#BE5747`, radius 16px, padding 15px.
- If already set (`sc-if duSet`): link (onClick `duRemove`): **"Turn off duress PIN"** —
  centered 13.5px weight 700 `#848A7E`, padding 6px.

### 18.2 Enter (`duIsEnter`)

Centered column (gap 13px, margin-top 6px):

- Title: **"Choose a duress PIN"** — Lora 24px weight 500 `#2C3229`, centered.
- Sub (13px `#848A7E`, centered, line-height 1.45):

  > Four digits, different from your normal PIN. Pick something you'll remember under stress.

- PIN dots (row gap 15px, margin 6px 0 2px): 15×15 circles,
  `background:{{ d.dotBg }};border:1.5px solid #BE5747` — fill color `#BE5747` (red, unlike
  the green backup-PIN dots).
- Keypad: `grid-template-columns:repeat(3,68px);gap:12px`; keys 58px tall, radius 16px,
  bg `#fff`; digits Albert Sans 23px weight 600 `#2C3229`; `backspace` glyph 23px. The 4th
  digit sets `{ duStage: 2, duSet: true }`.

### 18.3 Done (`duIsDone`)

- Spacer `flex:1`; icon disc 78×78 circle `#F4DED8` (self-centered), icon `verified_user`
  36px `#BE5747` FILL 1.
- **"Duress PIN set"** — Lora 23px weight 500 `#2C3229`, centered.
- Body (13px `#5A6152` line-height 1.55, centered, padding 0 6px):

  > Enter it any time you're forced to unlock. Help arrives quietly — the phone gives nothing away.

- Spacer `flex:1`; Done button (onClick `duClose`): **"Done"** — centered 15px weight 700
  white on `#5E7B60`, radius 16px, padding 15px.

---

## 19. Trusted contact setup — `tcOn` (lines 2821–2904)

Full-screen overlay: bg `#F5F6F0`, `z-index:18`, scrollable; inner column
`padding:52px 26px 30px; gap:14px`.

Design intent (prototype comments): *"Trusted contact — a personal safety net, alerted on an
alarm. Matters because in a red the partner may be the threat, so partner + dispatch isn't
always enough."* And: *"Trusted contact rides on Neighbor 911: invite → they install & set
up → they accept the link → connected. Only then can a critical alert cut through their
phone's silent/DND to wake them at 2am."*

```js
vals.tcOn = !!s.tcOpen;
vals.tcOpenFn = set({ tcOpen: true });
vals.tcClose = set({ tcOpen: false });
vals.tcSet = !!s.tcSet;
vals.tcInviteFn = set({ tcInvited: true, tcSet: false, tcResent: false });
vals.tcResend = set({ tcResent: true });
vals.tcResent = !!s.tcResent;
vals.tcCheckLink = set({ tcSet: true, tcInvited: false, tcOnWake: true, tcOnAlarm: true, tcOnRed: true });
vals.tcRemove = set({ tcSet: false, tcInvited: false, tcResent: false, tcOpen: false });
vals.tcPending = !!s.tcInvited && !s.tcSet;
vals.tcOnAlarm = s.tcOnAlarm !== false;
vals.tcOnRed = s.tcOnRed !== false;
vals.tcOnWake = s.tcOnWake !== false;
vals.tcOffAlarm = s.tcOnAlarm === false;
vals.tcOffRed = s.tcOnRed === false;
vals.tcOffWake = s.tcOnWake === false;
vals.tcUnset = !s.tcSet && !s.tcInvited;
vals.tcToggleAlarm = () => this.setState((p) => ({ tcOnAlarm: p.tcOnAlarm === false }));
vals.tcToggleRed = () => this.setState((p) => ({ tcOnRed: p.tcOnRed === false }));
vals.tcToggleWake = () => this.setState((p) => ({ tcOnWake: p.tcOnWake === false }));
vals.tcName = 'Maya Chen';
vals.tcFirst = 'Maya';
vals.tcRel = 'sister';
vals.tcPhone = '(•••) •••-4471';
// SOS integration
vals.tcSosShow = s.tcSet && s.tcOnAlarm !== false;
vals.tcSosLine = 'Maya (sister) also gets a critical alert with your location.';
```

Demo contact: **Maya Chen · sister · (•••) •••-4471**, avatar initial **"M"**.

Three sub-states: `tcUnset` (default) / `tcPending` / `tcSet`.

Shared header (all states):

- Back link (onClick `tcClose`): `arrow_back_ios_new` + **"Security"**.
- Icon disc: 64×64 circle `#F4DED8`, margin-top 4px; icon `contact_emergency` 30px `#BE5747`
  (not filled).
- Title: **"Someone in your corner"** — Lora 25px weight 500 `#2C3229`, line-height 1.2.
- Body (14px `#3C4237` line-height 1.6), verbatim with italic/bold:

  > Your partner and nearby neighbors aren't always enough — sometimes the person you need help *from* is the one in the room. Your trusted contact links to you **through Neighbor 911**, so the moment you raise an alarm they get a critical alert that cuts through silent mode and Do Not Disturb — loud enough to wake them at 2am — with your live location.

### 19.1 Linked state (`tcSet`)

- Contact card: white, radius 18px, padding 16px, shadow, row gap 13px:
  - Avatar: 48×48 circle `#8FA891`, white weight 600 19px — **"M"**.
  - **"{{ tcName }}"** (Maya Chen) — Lora 18px weight 500 `#2C3229`;
    **"{{ tcRel }} · {{ tcPhone }}"** (sister · (•••) •••-4471) — 12.5px `#848A7E`.
  - Linked pill: inline-flex gap 4px, margin-top 4px, bg `#E7EEE4`, radius 20px,
    padding 2px 9px; icon `hub` 13px `#3E7A46` FILL 1 + **"Linked on Neighbor 911"** —
    10.5px weight 700 `#3E7A46`.
  - Trailing icon `verified` 20px `#55875D` FILL 1.

- Toggles card (white, radius 18px, shadow, overflow hidden). Rows: flex gap 12px,
  padding 14px 16px, cursor pointer; title 14px weight 600 `#2C3229`, sub 12px `#848A7E`
  line-height 1.4; dividers `margin-left:16px`. Toggle icons: on = `toggle_on` 30px `#55875D`
  FILL 1; off = `toggle_off` 30px `#C2C8BC`.
  1. (onClick `tcToggleWake`) **"Wake them with a critical alert"** /
     **"Breaks through silent & Do Not Disturb on {{ tcFirst }}'s phone — even at 2am"**
  2. (onClick `tcToggleAlarm`) **"Alert them when I raise an alarm"** /
     **"Sends your live location and “I've raised an alarm on Safer Yes”"**
  3. (onClick `tcToggleRed`) **"Alert them if a session ends on red"** /
     **"Only if you don't tap “I'm safe” within a few minutes"**

  All three default to on (`!== false` semantics).

- Privacy card: `background:#E7EEE4;border-radius:14px;padding:12px 15px;` flex gap 9px;
  icon `lock` 19px `#5E7B60` FILL 1 (margin-top 1px); text 12px `#3E4A3F` line-height 1.5:

  > Alerts route through Neighbor 911. {{ tcFirst }} only ever receives an alarm and your location — never your journal, your clips, your partner's name, or anything about consent.

- Spacer `flex:1`.
- Done button (onClick `tcClose`): **"Done"** — centered 15px weight 700 white on `#5E7B60`,
  radius 16px, padding 15px.
- Link (onClick `tcRemove`): **"Unlink trusted contact"** — centered 13.5px weight 700
  `#848A7E`, padding 6px.

### 19.2 Pending state (`tcPending` = invited but not yet linked)

- Contact card: same layout as linked, but avatar bg `#D8C08A` (amber), no trailing
  `verified` icon, and the pill is: bg `#FBEFD8`, icon `hourglass_top` 13px `#B07D25`
  (not filled) + **"Waiting to link"** — 10.5px weight 700 `#B07D25`.

- Checklist card (white, radius 16px, `padding:4px 16px`, shadow):
  - Header: **"For {{ tcFirst }} to finish linking"** — 11px weight 800 `#B07D25`,
    letter-spacing .05em, uppercase, `padding:12px 0 4px`.
  - Rows (flex gap 11px, padding 11px 0, `border-bottom:1px solid #EEF0E9`, last none);
    icons 19px `#C1902F` (margin-top 1px); text 13px `#3C4237` line-height 1.5:
    - `download` — "**Install Neighbor 911** (free) — the invite you sent has the link."
    - `settings_suggest` — "**Finish Neighbor 911 setup** and allow critical alerts — that's what lets a wakeup reach them in silent mode."
    - `link` — "**Accept your link request** in Neighbor 911 to connect to your account."

- SMS notice card: `background:#FBEFD8;border-radius:14px;padding:12px 15px;` flex gap 9px;
  icon `sms` 19px `#B07D25`; text 12px `#6B531A` line-height 1.5:

  > We texted {{ tcFirst }} a link to install Neighbor 911 and connect to you. Until they accept, they can't receive your alerts.

- Resent confirmation (`sc-if tcResent`): centered row gap 7px, `color:#3E7A46;
  font-size:12.5px;font-weight:600`; icon `check_circle` 17px `#55875D`;
  text **"Invite re-sent to {{ tcFirst }}"**.

- Spacer `flex:1`.
- Primary button (onClick `tcCheckLink`): **"Check link status"** — centered 15px weight 700
  white on `#5E7B60`, radius 16px, padding 15px. (In the prototype this immediately completes
  the link and enables all three toggles.)
- Button row (gap 9px):
  - (onClick `tcResend`) **"Resend invite"** — flex:1, 13px weight 700 `#5E7B60` on `#E7EEE4`,
    radius 13px, padding 12px.
  - (onClick `tcRemove`) **"Choose someone else"** — flex:1, 13px weight 700 `#848A7E` on
    `#F0F1EC`, radius 13px, padding 12px.

### 19.3 Unset state (`tcUnset`, default)

- How-it-works card (white, radius 16px, `padding:4px 16px`, shadow). Rows: flex gap 11px,
  padding 12px 0, `border-bottom:1px solid #EEF0E9` (last row has one too per markup — rows
  1–3 have borders, row 4 does not); icons 19px `#5E7B60` (margin-top 1px); text 13px
  `#3C4237` line-height 1.5:
  - `person_check` — **"Pick someone who'd pick up at 2am — a sibling, a close friend, a parent."**
  - `system_update` — "They install **Neighbor 911** (free) and set it up — that's what lets an alert wake them."
  - `link` — **"You send a link invite from here; once they accept, your accounts are connected."**
  - `visibility_off` — **"They see nothing unless you raise an alarm — then a critical alert and your location."**
- Spacer `flex:1`.
- CTA (onClick `tcInviteFn`): **"Choose a trusted contact"** — centered 15px weight 700 white
  on `#BE5747`, radius 16px, padding 15px.
- Link (onClick `tcClose`): **"Not now"** — centered 13.5px weight 700 `#848A7E`, padding 6px.

---

## Appendix — quick color index for these screens

| Hex | Use |
|---|---|
| `#F5F6F0` | Screen background (light) |
| `#2C3229` | Primary ink; also account-deleted screen bg |
| `#232B24` | Voice re-record dark bg |
| `#26302A` | Privacy "recording rule" dark card; re-record button ink |
| `#5E7B60` | Primary sage (buttons, links, selected chips, plan card bg) |
| `#E7EEE4` | Sage tint (chip off-state, secondary buttons, success discs) |
| `#55875D` | Success green (statuses, check icons, toggles on) |
| `#8FBE97` / `#9BB59E` | Light greens on dark backgrounds |
| `#3E7A46` / `#3E6B45` | Deep green (linked pill, capture chips) |
| `#BE5747` | Alert red (duress, delete, trusted-contact CTAs) |
| `#F9E9E5` / `#F4DED8` / `#F2E1DD` / `#F6E5E1` | Red tints (chips, discs, lapsed card) |
| `#6A423B` | Lapsed card ink |
| `#C79A4B` | Partner (Sam) avatar gold |
| `#D8C08A` | Pending-contact avatar amber |
| `#B07D25` / `#C1902F` / `#8A6A2C` / `#8A6D1F` / `#6B531A` | Ambers (pending, bundle, capture-needed) |
| `#FBEFD8` / `#F6E9C9` / `#EDE3CF` / `#FCF6E8` | Amber tint cards/chips |
| `#6C6249` | Amber card ink (coverage promise, bundle result) |
| `#848A7E` | Secondary text |
| `#6C7264` / `#5A6152` / `#3C4237` / `#3E4A3F` / `#4A5142` | Body text greens/grays |
| `#9AA093` / `#9AA79B` / `#7C836F` / `#4C6650` | Tertiary notes |
| `#AEB5A8` | Placeholder icons/chevrons |
| `#C2C8BC` (SDIS) | Disabled buttons, toggle-off icon |
| `#C4CBBD` | Dashed add-border; disabled save |
| `#D5D9CF` / `#D4D9CE` | Switch off-track; inactive progress bars |
| `#EEF0E9` | Dividers; muted cards |
| `#E8EBE3` / `#E3E7DD` / `#E4E8DE` / `#E3E9DD` / `#EAD9AE` | Input/card borders |
| `#EEF3EB` / `#EEF3EA` / `#F1F3EC` / `#F4F7F1` / `#EDF1E9` / `#F0F1EC` | Selected/tint fills |
| `#EAF0E5` / `#DCEBD9` / `#DCEBDD` | Capture chips; verified disc |
| `#CBD2C2` | Inactive radio-dot border |
| `#B7BEAE` | Unselected radio icon |
| `#8FA891` | Linked-contact avatar |
| `#3E5540` | Card-art gradient end |
