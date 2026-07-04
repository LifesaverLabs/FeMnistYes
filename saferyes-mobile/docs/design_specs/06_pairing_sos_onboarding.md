# Design Spec 06 — Partner Pairing, SOS Overlays, Onboarding / First Run, Legal Viewer

Source: `design/saferyes-mobile/Safer Yes App.dc.html`, lines 3854–4697 (markup) plus the
corresponding logic in the `text/x-dc` script (handler/getter definitions transcribed verbatim
below). Screenshots: `design/saferyes-mobile/screenshots/13-device-pairing.png`,
`15-onboarding.png`.

This is a faithful transcription. All copy is VERBATIM (including em-dashes, curly quotes,
and `·` middots). All colors are exact hex. Icons are Material Symbols Rounded names.
Typography: **Lora, serif** for display/headline text; **Albert Sans, sans-serif** for
everything else (the app default); `ui-monospace, Menlo, monospace` where noted.

---

## 0. Shared context (state, constants, scenario)

The prototype is one React-style component (`DCLogic`). `set(patch)` is
`const set = (patch) => () => this.setState(patch);` — i.e. every `set({...})` handler below is
a click handler that applies that exact state patch.

Shared color constants (verbatim):

```js
const SP = '#5E7B60', SPT = '#E7EEE4', SGRAY = '#9BA295', SGO = '#55875D', SDIS = '#C2C8BC';
```

Account scenario prop (drives plan/pairing defaults across everything below):

```js
// new: fresh install, no plan, unpaired · subscriber: active paid Couples plan
// covered: linked & covered free under partner's plan
const scenario = this.props.scenario || 'subscriber';
const defaultPlan = scenario === 'new' ? 'none' : scenario === 'covered' ? 'secondary' : 'primary';
const defaultPaired = scenario !== 'new';
const curPlan = s.plan || defaultPlan;
const paired = s.pl == null ? defaultPaired : s.pl;
const platform = this.props.platform || 'ios';
// Trial gate is only needed when there is no active coverage yet.
const trialNeeded = curPlan === 'none' || curPlan === 'lapsed';
```

Preview props default: `platform` default `'android'` (options `ios`/`android`),
`scenario` default `'subscriber'` (options `subscriber`/`new`/`covered`); preview 470×980.

Partner-linked helper values used by pairing UI:

```js
const pl = paired;
vals.plOn = pl;
vals.plOff = !pl;
vals.plSub = pl ? 'Linked · phone paired' : 'Not linked — tap to pair';
vals.plMenuStatus = pl ? 'Connected · keys exchanged May 3' : 'Waiting to pair';
vals.plMenuColor = pl ? '#55875D' : '#C1902F';
// After an unlink the old partner's identity clears immediately —
// the only residue is how long you've been single.
vals.pvDevName = pl ? "Sam's phone" : 'Your next partner’s phone';
vals.pvDevLetter = pl ? 'S' : '+';
vals.pvDevBg = pl ? '#C79A4B' : '#C2C8BC';
```

Age / legality engine (used by identity step and pairing match screen):

```js
const STATE_NAMES = {
  AL:'Alabama',AK:'Alaska',AZ:'Arizona',CA:'California',CO:'Colorado',CT:'Connecticut',
  DC:'Washington, D.C.',FL:'Florida',GA:'Georgia',HI:'Hawaii',IL:'Illinois',MA:'Massachusetts',
  MI:'Michigan',NV:'Nevada',NJ:'New Jersey',NM:'New Mexico',NY:'New York',NC:'North Carolina',
  OH:'Ohio',OR:'Oregon',PA:'Pennsylvania',TX:'Texas',VA:'Virginia',WA:'Washington',
};
const DEFAULT_LAW = { aoc:16, gap:4, floor:13 };
// Fractional age in years: whole years since birth + days-into-current-year / 365.
const ageFromDob = (iso) => { /* computes fractional age against fixed "now" = 2026-07-03 */ };
const fmtAge = (x) => (x == null ? '' : x.toFixed(1));
const law = LEGAL[stateCode] || DEFAULT_LAW;
const pairLegal = (a, b) => {
  if (a == null || b == null) return null;
  if (a >= law.aoc && b >= law.aoc) return true;
  const lo = Math.min(a, b);
  return lo >= law.floor && Math.abs(a - b) <= law.gap;
};
const myAge = ageFromDob(s.dob);
vals.myTooYoung = myAge != null && myAge < 14;   // hard minimum: 14.0
vals.myIsMinor = myAge != null && myAge >= 14 && myAge < 18;
vals.legalRangeText = (myRange && myRange.min != null)
  ? (myRange.max >= 99 ? myRange.min + ' and older' : myRange.min + '–' + myRange.max)
  : '';
this._pairLegal = pairLegal; this._ageFromDob = ageFromDob; this._myAge = myAge;
this._stateName = STATE_NAMES[stateCode] || 'your state';
```

Sex / orientation chip handlers (defined once, reused by onboarding identity step):

```js
const orient = s.orient || 'straight';
for (const k of ['Straight', 'Gay', 'Lesbian', 'Bi']) {
  const on = orient === k.toLowerCase();
  vals['or' + k + 'Bg'] = on ? SP : SPT;        // #5E7B60 selected / #E7EEE4 idle
  vals['or' + k + 'Color'] = on ? '#fff' : SP;
  vals['or' + k + 'Tap'] = set({ orient: k.toLowerCase() });
}
const mySex = s.mySex || 'female';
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
}
```

Biometric confirmation gate (sensitive actions route through it):

```js
const openBio = (key) => () => this.setState({ bioAct: key, bioPhase: 'prompt', bioPinN: 0 });
vals.bioStandDown = openBio('standDown');   // on success runs vals.sosStandConfirm
vals.bioUnlink = openBio('unlink');         // on success runs vals.pvUnlink
// labels: standDown: 'Call off the alarm' · unlink: 'Unlink this partner'
// subs:   standDown: "Calling off an alarm needs to be you — so it can't be cancelled under pressure by someone else."
//         unlink:    "Unlinking is permanent and clears your shared coverage. Confirm it's you."
```

---

## 1. Partner pairing overlay (`pv`)

Full-screen overlay. Root:

```html
<sc-if value="{{ pvOpen }}">
<div data-screen-label="Partner pairing"
     style="position:absolute;inset:0;background:#F5F6F0;z-index:13;overflow-y:auto">
```

State logic (verbatim):

```js
// Partner pairing — QR / bump connect, and unlink
const pv = s.pv || '';
for (const st of ['menu', 'qr', 'bump', 'match', 'done', 'confirm', 'license', 'licensepick']) vals['pvIs' + cap(st)] = pv === st;
vals.pvOpen = !!pv;
vals.pairOpen = set({ pv: 'menu' });
vals.pairClose = set({ pv: '' });
vals.pvQr = set({ pv: 'qr' });
vals.pvBump = set({ pv: 'bump' });
// Scan/bump completes the handshake — show the received partner card for confirmation
// BEFORE committing the link, so you never silently pair with the wrong nearby device.
vals.pvPaired = set({ pv: 'match' });
vals.pvMatchReject = set({ pv: 'menu' });
```

Views (flags): `pvIsMenu`, `pvIsQr`, `pvIsBump`, `pvIsMatch`, `pvIsDone`, `pvIsConfirm`,
`pvIsLicense`, `pvIsLicensepick`.

### 1.1 `pvIsMenu` — Device pairing menu

Container: `min-height:100%; padding:56px 24px 30px; display:flex; flex-direction:column; gap:14px`.

- Back row — `onClick={{ pairClose }}`; `display:flex;align-items:center;gap:6px; color:#5E7B60;
  font-size:14px;font-weight:600;cursor:pointer`; icon `arrow_back_ios_new` (Material Symbols
  Rounded, 18px); label text: **Partner**
- Title: **Device pairing** — Lora serif, 26px, weight 500, `#2C3229`
- Device card: `background:#fff;border-radius:20px;padding:16px 18px;
  box-shadow:0 1px 4px rgba(44,50,41,.05);display:flex;align-items:center;gap:12px`
  - Avatar circle 44×44, `border-radius:50%`, `background:{{ pvDevBg }}` (`#C79A4B` when paired,
    `#C2C8BC` when not), white text, weight 600, 17px, letter `{{ pvDevLetter }}` (`S` / `+`)
  - Name `{{ pvDevName }}` — 15px, weight 600, `#2C3229` (**Sam's phone** / **Your next partner’s phone**)
  - Status `{{ plMenuStatus }}` — 12.5px, weight 600, color `{{ plMenuColor }}`, margin-top 1px
    (**Connected · keys exchanged May 3** in `#55875D` / **Waiting to pair** in `#C1902F`)
- Explainer — 12.5px, `#848A7E`, line-height 1.55:
  > Pairing exchanges secure-enclave keys between your phones — it's what lets both devices listen, sign, and referee together. Two ways to do it, both offline:
- QR option card — `onClick={{ pvQr }}`; `background:#fff;border:1.5px solid #E8EBE3;
  border-radius:18px;padding:15px 16px;cursor:pointer;display:flex;gap:12px;align-items:center`
  - Icon `qr_code_2` 24px `#5E7B60`
  - Title **QR code** — 14.5px, weight 700, `#2C3229`
  - Sub **One phone shows, the other scans — works anywhere** — 12px, `#848A7E`, margin-top 1px
  - Trailing `chevron_right` 20px `#AEB5A8`
- Bump option card — `onClick={{ pvBump }}`; same card style
  - Icon `smartphone` 24px `#C79A4B`
  - Title **Phone bump** · Sub **Hold the phones back-to-back for two seconds**
  - Trailing `chevron_right` 20px `#AEB5A8`
- Flexible spacer (`flex:1`)
- Only when `plOn`: unlink button — `onClick={{ pvConfirm }}` (→ `set({ pv: 'confirm' })`);
  `text-align:center;font-size:14px;font-weight:700;color:#BE5747;background:#F9E9E5;
  border-radius:16px;padding:14px;cursor:pointer`; label: **Unlink Sam — disconnect devices**

### 1.2 `pvIsQr` — Show QR

Container: `padding:56px 24px 30px; flex column; gap:14px; text-align:center`.

- Back row — `onClick={{ pairOpen }}`; icon `arrow_back_ios_new` 18px; label: **Pairing**
  (same style as above, `#5E7B60` 14px w600)
- Title: **Sam scans this** — Lora, 24px, weight 500, `#2C3229`
- QR placeholder: 220×220, `margin:6px auto 0`,
  `background:repeating-linear-gradient(45deg,#EEF0E9,#EEF0E9 8px,#F7F8F3 8px,#F7F8F3 16px)`,
  `border:2px dashed #C2C8BC;border-radius:20px;display:grid;place-items:center`
  - Inner text, `ui-monospace,Menlo,monospace`, 11px, `#848A7E`, line-height 1.5:
    **[ pairing QR code ]**<br>**rotates every 60s**
- Explainer — 12.5px, `#848A7E`, line-height 1.55, padding `0 12px`:
  > The code carries a one-time key — it's useless after one scan or one minute, whichever comes first.
- Text link (no handler bound in prototype): **Scan Sam's code instead** — centered, 13px,
  weight 600, `#5E7B60`, cursor pointer
- Spacer (`flex:1`)
- Primary button — `onClick={{ pvPaired }}` (→ `set({ pv: 'match' })`); centered, 14.5px,
  weight 700, white on `#5E7B60`, radius 16px, padding 14px; label: **Simulate scan — pair**

### 1.3 `pvIsBump` — Bump to pair

Container: same as QR view (`padding:56px 24px 30px; gap:14px; text-align:center`).

- Back row — `onClick={{ pairOpen }}`; **Pairing**
- Title: **Bump to pair** — Lora, 24px, w500, `#2C3229`
- Phone illustration: row `display:flex;justify-content:center;align-items:center;gap:10px;margin-top:10px`
  - Phone 1: 54×96, `border-radius:12px;background:#5E7B60;transform:rotate(-8deg)`
  - Phone 2: 54×96, `border-radius:12px;background:#C79A4B;transform:rotate(8deg)`
- Explainer — 13.5px, `#848A7E`, line-height 1.6, padding `0 14px`:
  > Hold the phones back-to-back for two seconds. They exchange keys over an encrypted local link — no internet, nothing leaves the room.
- Spacer
- Primary button — `onClick={{ pvPaired }}`; same style as 1.2; label: **Simulate bump — pair**

### 1.4 `pvIsMatch` — Confirm partner (`data-screen-label="Confirm partner"`)

Container: `padding:56px 24px 30px; flex column; gap:14px`.

- Back row — `onClick={{ pvMatchReject }}` (→ `set({ pv: 'menu' })`); icon
  `arrow_back_ios_new`; label **Pairing**
- Header column (centered, gap 5px, margin-top 2px):
  - Badge row — `color:#55875D;font-size:12.5px;font-weight:700`, icon `link` 18px with
    `font-variation-settings:'FILL' 1`; text: **Keys exchanged**
  - Title: **Is this who's<br>in the room?** — Lora, 25px, w500, `#2C3229`, line-height 1.2
- Sub — 13.5px, `#6C7264`, lh 1.55, centered, padding `0 6px`:
  > Their phone sent this profile card. Confirm it's the person you mean to link with — this is how their name enters your app.
- Profile card — `background:#fff;border-radius:20px;padding:20px 18px;
  box-shadow:0 1px 4px rgba(44,50,41,.05); flex column; align-items:center; gap:8px; margin-top:2px`
  - Avatar 70×70 circle, `#C79A4B`, white **S**, weight 600, 28px
  - Name: **Sam Rivera** — Lora, 22px, w500, `#2C3229`
  - Pronouns: **they / them** — 13px, `#848A7E`
  - Chip 1: `background:#E7EEE4;border-radius:12px;padding:6px 12px;margin-top:4px`, icon
    `verified_user` 16px `#5E7B60`; text 12px w600 `#3E4A3F`: **New signing key · verified this device**
  - Chip 2: `background:#F1F3EC;border-radius:12px;padding:6px 12px`, icon `cake` 16px
    `#8A6A2C`; text 12px w600 `#5A6152`: `{{ samAttestLine }}` =
    `'Born Sep 14, 1998 · attested age ' + fmtAge(samAttAge)` (with
    `const samAttAge = this._ageFromDob('1998-09-14');`)
  - Chip 3: `background:#E7EEE4;border-radius:12px;padding:6px 12px`, icon `graphic_eq` 16px
    `#5E7B60`; text 12px w600 `#3E4A3F`: **Agreed to conflict recording (yellow / red)**
- Safety-number card — `background:#EDE3CF;border-radius:16px;padding:13px 15px`
  - Header row (gap 8, mb 6): icon `fingerprint` 18px `#8A6A2C`; label 12px w700 `#6C6249`,
    `letter-spacing:.04em`, uppercase: **Safety number**
  - Code — `ui-monospace,Menlo,monospace`, 14px, `#4A4636`, `letter-spacing:.08em`, centered:
    **4F2A · 9C1D · 7K2P**
  - Note — 11.5px, `#6C6249`, lh 1.5, margin-top 7px:
    > This code shows on both phones. If they match, no one intercepted the link — a quick glance is enough.
- Legality banner (exactly one of three, from `matchLegal`):
  - `matchIllegal`: `background:#F6E1DC;border-radius:16px;padding:13px 15px; flex gap:9px
    align-items:flex-start`; icon `gavel` 19px `#BE5747` (margin-top 1px); text 12.5px `#7A3A30`
    lh 1.5 = `{{ matchLegalNote }}`
  - `matchLegal`: `background:#E7EEE4;border-radius:16px;padding:11px 14px`; icon
    `verified_user` 18px `#55875D`; text 12px `#3E4A3F` lh 1.5 = `{{ matchLegalNote }}`
  - `matchUnknown`: `background:#F4EAD4;border-radius:16px;padding:11px 14px`; icon `info` 18px
    `#8A6A2C`; text 12px `#6C6249` lh 1.5 = `{{ matchLegalNote }}`
- Spacer (`flex:1;min-height:6px`)
- If `matchIllegal`: disabled button (no onClick) — centered, 14.5px w700, `color:#C08A80`,
  `background:#F2E4E1`, radius 16, padding 14, `cursor:not-allowed`; label:
  **Can’t link — outside legal range**
- If `matchCanConfirm`: primary button — `onClick={{ pvMatchConfirm }}`; white on `#5E7B60`,
  radius 16, padding 14, 14.5px w700; label: **Yes — this is Sam**
- Cancel link — `onClick={{ pvMatchReject }}`; centered, 13px w600, `#BE5747`, padding 4px:
  **That's not them — cancel**

Match legality logic (verbatim):

```js
// Partner's attested birthdate travels in the exchanged profile card.
// Sam Rivera's card attests DOB 1998-09-14.
const samAttAge = this._ageFromDob('1998-09-14');
vals.samAttestLine = 'Born Sep 14, 1998 · attested age ' + fmtAge(samAttAge);
// Legality of THIS pairing under my state's law. Null when my own age
// isn't on file yet (older account) — then we can't judge, so we don't block.
const matchLegal = this._myAge == null ? null : this._pairLegal(this._myAge, samAttAge);
vals.matchLegalKnown = matchLegal != null;
vals.matchLegal = matchLegal === true;
vals.matchIllegal = matchLegal === false;
vals.matchUnknown = matchLegal == null;
// Confirm is allowed when legal, or when we can't judge (no DOB on file yet).
vals.matchCanConfirm = matchLegal !== false;
vals.matchLegalNote = matchLegal === true
  ? 'This pairing is within the legal range for ' + this._stateName + '.'
  : matchLegal === false
    ? 'This pairing isn’t legal under ' + this._stateName + ' law (their attested age of ' + fmtAge(samAttAge) + ' is outside your legal peer range). Safer Yes can’t link you.'
    : 'Add your date of birth in Preferences so Safer Yes can confirm this link is legal where you live.';
// Confirming the identity is what actually commits the pairing.
vals.pvMatchConfirm = () => this.setState((p) => {
  if (matchLegal === false) return {}; // illegal pairing — cannot link
  const cp = p.plan || defaultPlan;
  const needs = cp === 'none' || cp === 'lapsed';
  // Fresh user: link is made; the couple decides who pays at the trial gate.
  if (p.obResume && needs) return { pl: true, pv: '', onboard: true, ob: 'trial', obResume: false };
  // Already covered by partner: nothing to buy — finish onboarding.
  if (p.obResume && cp === 'secondary') return { pl: true, pv: '', onboard: true, ob: 'done', obResume: false };
  // Existing subscriber (or standalone re-pair): enfold partner under the plan.
  return { pl: true, pv: 'license' };
});
```

### 1.5 `pvIsLicense` — Couples license (`data-screen-label="Couples license"`)

Container: `padding:56px 24px 30px; flex column; gap:14px`.

- Icon tile: 56×56, `border-radius:16px;background:#E7EEE4;display:grid;place-items:center`;
  icon `verified_user` 28px `#5E7B60`, `FILL 1`
- Title: **One subscription<br>covers you both** — Lora, 25px, w500, `#2C3229`, lh 1.2
- Body — 14px, `#3C4237`, lh 1.6:
  > Your Safer Yes Plus plan is a **couples license**. Bring Sam under it and they're protected free — no second subscription, for as long as you're together.
  (the words "couples license" are `<b>`)
- Sam card — `background:#fff;border-radius:18px;padding:15px 16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05); flex gap:12px align-items:center`
  - Avatar 44×44 circle `#C79A4B`, white **S** w600 17px, `flex:none`
  - Name **Sam Rivera** 15px w600 `#2C3229`; sub **Joins free · $0** 12.5px `#55875D` w600, mt 1px
  - Trailing icon `add_circle` 22px `#55875D`
- Note card — `background:#EDE3CF;border-radius:14px;padding:11px 14px`; 12px `#6C6249` lh 1.55:
  > If you ever separate, Sam keeps Safer Yes free for 30 days, then can start their own plan — so no one is ever locked out of their own safety.
- Spacer (`flex:1;min-height:6px`)
- Primary button — `onClick={{ pvLicenseConfirm }}` = `set({ plan: 'primary', pv: 'done' })`;
  white on `#5E7B60`, 14.5px w700, radius 16, padding 14; label: **Enfold Sam in my plan**
- Text link — `onClick={{ pvToLicensePick }}` = `set({ pv: 'licensepick' })`; centered 13px
  w600 `#5E7B60`, padding 4px: **Sam already has a subscription?**

### 1.6 `pvIsLicensepick` — Choose primary (`data-screen-label="Choose primary"`)

Container: `padding:56px 24px 30px; flex column; gap:14px`.

- Back row — `onClick={{ pvLicenseBack }}` = `set({ pv: 'license' })`; icon
  `arrow_back_ios_new` 18px; label **Back**
- Title: **You both have a plan** — Lora, 25px, w500, `#2C3229`, lh 1.2
- Body — 14px `#3C4237` lh 1.6:
  > No need to pay twice. Keep one subscription active for the two of you — the other pauses at no charge and resumes automatically if you ever separate.
- Option card A (pre-highlighted) — `onClick={{ pvPickMe }}` = `set({ plan: 'primary', pv: 'done' })`;
  `background:#fff;border:2px solid #5E7B60;border-radius:18px;padding:15px 16px; flex gap:12px
  align-items:center`
  - Avatar 44×44 circle `#5E7B60`, white **J** w600 17px
  - Title **Keep my plan active** 15px w600 `#2C3229`; sub
    **You stay primary · Sam’s plan pauses, free** 12.5px `#848A7E`, mt 1px
- Option card B — `onClick={{ pvPickPartner }}` = `set({ plan: 'secondary', pv: 'done' })`;
  `border:1.5px solid #E8EBE3` (otherwise same card style)
  - Avatar 44×44 circle `#C79A4B`, white **S**
  - Title **Let Sam’s plan cover us**; sub **Sam stays primary · your plan pauses, free**
- Footnote — 11.5px `#848A7E` lh 1.55, padding `0 2px`:
  > Whoever pauses can restart their own subscription anytime — instantly if you separate.

### 1.7 `pvIsDone` — Paired and ready

Container: `padding:56px 24px 30px; flex column; gap:15px; text-align:center`. Spacer above
and below content (`flex:1`).

- Success circle: 80×80, `border-radius:50%;background:#E7EEE4`, centered; icon
  `check_circle` 38px `#55875D` `FILL 1`
- Title: **Paired and ready** — Lora, 26px, w500, `#2C3229`
- Body — 13.5px `#848A7E` lh 1.6, padding `0 8px`:
  > Keys exchanged and sealed in both secure enclaves. Both phones now listen, sign, and referee together — and either of you can unlink at any time, no questions asked.
- Coverage card — `background:#E7EEE4;border-radius:14px;padding:11px 14px`; 12.5px `#3E4A3F`
  lh 1.55, `flex gap:9px align-items:flex-start; text-align:left`; icon `verified_user` 19px
  `#5E7B60` `FILL 1`; text `{{ pvDoneCoverage }}`:
  ```js
  vals.pvDoneCoverage = planNow === 'secondary'
    ? 'Sam’s Couples plan now covers you both — you won’t be charged while you’re linked.'
    : 'Your Couples plan now covers you both — Sam is protected free for as long as you’re linked.';
  ```
- Done button — `onClick={{ pvDoneClose }}`; white on `#5E7B60`, 14.5px w700, radius 16,
  padding 14; label: **Done**
  ```js
  vals.pvDoneClose = () => this.setState((p) => {
    if (!p.obResume) return { pv: '', onboard: false };
    const cp = p.plan || defaultPlan;
    const needs = cp === 'none' || cp === 'lapsed';
    return { pv: '', onboard: true, ob: needs ? 'trial' : 'done', obResume: false };
  });
  ```

### 1.8 `pvIsConfirm` — Unlink confirmation

Container: `padding:56px 24px 30px; flex column; gap:14px`.

- Back row — `onClick={{ pairOpen }}` (→ `set({ pv: 'menu' })`); icon `arrow_back_ios_new`;
  label **Back**
- Title: **Unlink Sam?** — Lora, 25px, w500, `#2C3229`, lh 1.25
- Body — 13.5px `#848A7E` lh 1.6:
  > Either of you can do this, anytime, without the other's approval — a connection you can't leave isn't consent.
- "What happens" card — `background:#fff;border-radius:18px;padding:14px 16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05)`
  - Header: **What happens** — 12px w700 `#848A7E`, `letter-spacing:.06em`, uppercase, mb 8px
  - Rows (`flex gap:10px align-items:center; padding:5px 0`; icons 18px; text 13px `#2C3229`):
    1. `key_off` `#BE5747` — **Pairing keys revoked on both phones, immediately**
    2. `inventory_2` `#848A7E` — **Consent topics archive — restored if you re-pair**
    3. `lock` `#5E7B60` — **Your journal stays yours, on your phone**
    4. `notifications_off` `#848A7E` — **Sam is notified it happened — never why**
    5. `verified_user` `#5E7B60` (align-items:flex-start, icon margin-top 1px, text lh 1.4) —
       `{{ pvUnlinkLicenseLine }}`:
       ```js
       vals.pvUnlinkLicenseLine = planNow === 'secondary'
         ? 'Your free coverage continues 30 days — then you can start your own plan'
         : 'Sam keeps Safer Yes free for 30 days, then can start their own plan';
       ```
- Spacer
- Unlink button — `onClick={{ bioUnlink }}` (opens biometric gate; on success runs `pvUnlink`);
  centered, 14.5px w700, white on `#BE5747`, radius 16, padding 14; label: **Unlink**
  ```js
  // Unlinking clears partner + coverage; a secondary account reverts to needing its own plan
  vals.pvUnlink = () => this.setState((p) => ({
    pl: false, pv: 'menu',
    plan: p.plan === 'secondary' ? 'lapsed' : p.plan,
    // Unlinking severs the bond — it lives between the two of you.
    bondCertified: false, bondJournaled: false, bondGreens: 0, bondDrill: false, bondSevered: false,
  }));
  ```
- Keep link — `onClick={{ pairOpen }}`; centered 13px w600 `#848A7E`, padding 4px:
  **Keep the pairing**

---

## 2. SOS overlays

SOS state machine (verbatim):

```js
vals.sosChoice = s.sos === 1;
vals.sosAlerted = s.sos === 2;
vals.sosTips = s.sos === 3;
vals.openSos = set({ sos: 1 });
vals.closeSos = set({ sos: 0 });
vals.sosQuiet = set({ sos: 2 });
vals.sosSend = set({ sos: 3 });
vals.sosAlertedBack = set({ sos: 2 });
// SOS stand-down / false-alarm recovery
vals.sosStand = s.sos === 4;
vals.sosStoodDown = s.sos === 5;
vals.sosStandAsk = set({ sos: 4 });
vals.sosStandConfirm = set({ sos: 5 });   // reached only via biometric gate (bioStandDown)
vals.sosStandKeep = set({ sos: 2 });
vals.sosStandDone = set({ sos: 0 });
```

Trusted-contact line (shared by choice/alerted/stood-down):

```js
vals.tcSosShow = s.tcSet && s.tcOnAlarm !== false;
vals.tcSosLine = 'Maya (sister) also gets a critical alert with your location.';
```

VPN + active-place data (shared):

```js
const vpn = !!s.vpnOn;
vals.vpnOn = vpn;
vals.vpnClear = set({ vpnOn: false });
vals.hasActivePlace = !!active;                       // initial state: activePlaceId: 'p1'
vals.activePlaceDispatch = active ? dispatchLine(active) : '';
vals.activePlaceEntry = active ? (active.entry || '') : '';
vals.activePlaceCross = active ? (active.cross || '') : '';
vals.activePlaceAccText = activeCs && activeCs.done ? ('On-site GPS fix · ±' + activeCs.acc + ' m') : 'Approximate — no on-site capture yet';
```

### 2.1 `sosChoice` — SOS choice sheet (`data-screen-label="SOS choice"`)

Overlay: `position:absolute;inset:0;z-index:14`. Scrim: `onClick={{ closeSos }}`,
`background:rgba(30,38,30,.55)`. Sheet: `position:absolute;left:16px;right:16px;bottom:24px;
background:#fff;border-radius:24px;padding:22px`.

- Title: **Get help now** — Lora, 21px, w500, `#2C3229`, centered
- If `vpnOn`: VPN warning card — `background:#FBEDE9;border:1px solid #E9C4BB;
  border-radius:14px;padding:11px 13px;margin-top:12px; flex gap:9px align-items:flex-start;
  text-align:left`; icon `vpn_lock` 19px `#BE5747` (mt 1px)
  - Heading: **VPN is on — fix your location** — 12.5px w700 `#A5412F`
  - Body: **Turn off your VPN so 911 gets your real position.** — 11.5px `#9A5C50` lh 1.4, mt 1px
  - Button — `onClick={{ vpnClear }}`; `margin-top:7px;display:inline-block; font-size:11.5px;
    font-weight:700;color:#fff;background:#BE5747;border-radius:10px;padding:6px 12px`;
    label: **I've turned it off**
- If `hasActivePlace`: dispatch card — `background:#F4F7F1;border-radius:14px;
  padding:12px 13px;margin-top:12px;text-align:left`
  - Eyebrow row: 10px w800 `#5E7B60`, `letter-spacing:.05em`, uppercase, `flex gap:5px`;
    icon `my_location` 14px; text: **Dispatch will get**
  - `{{ activePlaceDispatch }}` — 13px w700 `#2C3229`, mt 4px
  - `{{ activePlaceEntry }}` — 11.5px `#6C7264` lh 1.45, mt 3px
  - If `activePlaceCross`: **Near {{ activePlaceCross }}** — 11.5px `#9AA093`, mt 2px
  - Accuracy row: `flex gap:5px mt:7px`; 10.5px w700 `#5E7B60`; icon `gps_fixed` 13px;
    text `{{ activePlaceAccText }}`
- If `noActivePlace`: fallback line — 13px `#848A7E`, centered, mt 8px, lh 1.45:
  > Sharing your GPS location. Add a safe place for exact indoor directions.
- If `tcSosShow`: trusted-contact card — `background:#F4F7F1;border-radius:14px;
  padding:10px 13px;margin-top:10px; flex gap:9px align-items:center; text-align:left`;
  icon `contact_emergency` 18px `#5E7B60`; text 12px `#3E4A3F` lh 1.4 = `{{ tcSosLine }}`
- Primary button — `onClick={{ sosQuiet }}`; `margin-top:16px`; centered, 15px w700, white on
  `#BE5747`, radius 18, padding 15; label: **Alert Neighbor 911 quietly**
- Secondary button — `onClick={{ sosQuiet }}` (same handler in prototype); `margin-top:10px`;
  centered 15px w700 `#2C3229` on `#EEF0E9`, radius 18, padding 15; label: **Call 911**
- Cancel — `onClick={{ closeSos }}`; centered 14px w600 `#848A7E`, `padding:14px 0 0`:
  **Cancel**

### 2.2 `sosAlerted` — Help being activated (`data-screen-label="SOS alerted"`)

Full-screen: `position:absolute;inset:0;background:#BE5747;z-index:15; flex column; centered;
gap:14px; padding:0 40px; text-align:center`.

- Icon `emergency_share` 52px `#fff` `FILL 1`
- Title: **Help is being activated** — Lora, 25px, w500, `#fff`
- Body — 14px, `rgba(255,255,255,.88)`, lh 1.5:
  > Nearby neighbors with coverage are being activated. A 911 text with your location is precomposed — **you must tap Send to reach 911.** Stay where you are if it's safe.
  ("you must tap Send to reach 911." is `<b>`)
- If `tcSosShow`: pill — `flex gap:8px; background:rgba(255,255,255,.14);border-radius:12px;
  padding:10px 13px`; icon `contact_emergency` 18px `#fff`; text 12.5px `#fff` lh 1.4,
  text-align left: **Maya (sister) has been texted your location.**
- Send button — `onClick={{ sosSend }}` (→ `set({ sos: 3 })`); `margin-top:14px`; 14px w700,
  `color:#BE5747;background:#fff;border-radius:16px;padding:13px 26px; flex gap:8px`;
  icon `sms` 19px; label: **Send the 911 text now**
- Cancel button — `onClick={{ sosStandAsk }}` (→ `set({ sos: 4 })`); 13.5px w700 `#fff`,
  `border:1.5px solid rgba(255,255,255,.5);border-radius:16px;padding:12px 24px`; label:
  **Cancel alarm — I'm safe**

### 2.3 `sosTips` — Post-send crisis tips (`data-screen-label="SOS tips"`)

Full-screen: `position:absolute;inset:0;background:#3A2422;z-index:15;overflow-y:auto`.
Inner: `min-height:100%; padding:60px 22px 30px; flex column; gap:14px`.

- Header (centered column, gap 8px):
  - Circle 52×52, `background:rgba(122,180,130,.22)`; icon `mark_chat_read` 28px `#8FCB97` `FILL 1`
  - Title: **911 text sent** — Lora, 24px, w500, `#fff`
  - Sub — 13.5px, `rgba(255,255,255,.72)`, lh 1.5, padding `0 8px`:
    > Help is on the way and your location is shared. Take these steps while you wait — your safety comes first.
- Divider: `height:1px;background:rgba(255,255,255,.12);margin:2px 0`
- Tip cards (column, gap 11px). Each card:
  `background:rgba(255,255,255,.07);border-radius:16px;padding:15px 16px; flex gap:13px
  align-items:flex-start`; leading icon 23px `#E8B4A6` (`flex:none`, mt 1px); title 15px w700
  `#fff`; body 13px `rgba(255,255,255,.72)` lh 1.5 mt 2px.
  1. `door_open` — **Put distance between you**
     > If you safely can, move to a room that locks, or step outside toward other people or light. Don't corner yourself.
  2. `volume_down` — **Keep it calm if you can't leave**
     > If they're still nearby, don't argue or accuse — keep your voice low and buy time. Getting out safely matters more than being right.
  3. `smartphone` — **Keep your phone on you**
     > Leave it unlocked and stay reachable — 911 may call back, and your live location keeps updating for responders.
  4. `no_meals` — **Try not to wash up yet**
     > If you were assaulted, waiting to shower, change, brush your teeth or wash clothes preserves evidence for later — and leave the sheets and bedding untouched until police and a nurse have collected evidence. Only if you're safe. This is your choice, not a requirement.
  5. `group` — **Reach someone you trust**
     > When it's safe, get a friend or family member to come be with you. You don't have to handle the next few hours alone.
- RAINN card — `background:rgba(143,203,151,.12);border:1px solid rgba(143,203,151,.28);
  border-radius:16px;padding:15px 16px;margin-top:2px`
  - Eyebrow: **Free, confidential, 24/7** — 12px w700 `#8FCB97`, `letter-spacing:.05em`, uppercase
  - Title: **Sexual Assault Hotline (RAINN)** — 14.5px w700 `#fff`, mt 5px
  - Body — 13px `rgba(255,255,255,.72)` lh 1.5 mt 2px:
    > Trained counselors can talk you through what to do next — reporting, a forensic exam, or just being heard.
  - Button row (`flex gap:9px; margin-top:11px`):
    - **Call 800-656-4673** — `flex:1`, centered, 13.5px w700, `color:#3A2422;background:#8FCB97;
      border-radius:13px;padding:11px` (no handler bound in prototype)
    - **Chat online** — `flex:1`, centered, 13.5px w700 `#fff`,
      `border:1.5px solid rgba(255,255,255,.35);border-radius:13px;padding:11px` (no handler)
- Call button — `onClick={{ sosAlertedBack }}` (→ `set({ sos: 2 })`); centered 14px w700 white
  on `#BE5747`, radius 16, padding 14, mt 4px; label: **Call 911 directly**
- Close link — `onClick={{ sosStandAsk }}`; centered 13.5px w700 `rgba(255,255,255,.66)`,
  padding 8px: **I'm safe now — close**

### 2.4 `sosStand` — Stand-down confirm sheet (`data-screen-label="Stand down confirm"`)

Overlay `z-index:16`; scrim `onClick={{ sosStandKeep }}`, `background:rgba(30,38,30,.6)`.
Sheet: `left:16px;right:16px;bottom:24px;background:#fff;border-radius:24px;padding:22px`.

- Icon circle 54×54, `#E7EEE4`, centered (`margin:0 auto`); icon `shield_person` 27px
  `#55875D` `FILL 1`
- Title: **Call it a false alarm?** — Lora, 21px, w500, `#2C3229`, centered, mt 10px
- Body — 13px `#5A6152` lh 1.55, centered, mt 6px:
  > We'll tell the Neighbor 911 responders — and the 911 dispatcher if you texted them — that you're safe and no one needs to come. Only do this if you're truly okay.
- Confirm button — `onClick={{ bioStandDown }}` (biometric gate → on success
  `sosStandConfirm` = `set({ sos: 5 })`); mt 16px; centered 15px w700 white on `#5E7B60`,
  radius 18, padding 15; label: **Yes — I'm safe, send stand-down**
- Keep button — `onClick={{ sosStandKeep }}` (→ `set({ sos: 2 })`); mt 10px; centered 14.5px
  w700 `#BE5747` on `#F9E9E5`, radius 18, padding 14; label: **No — keep the alarm active**

### 2.5 `sosStoodDown` — Stood down (`data-screen-label="Stood down"`)

Full-screen: `background:#3E5A43;z-index:16; flex column; centered; gap:14px;
padding:0 40px; text-align:center`.

- Circle 76×76, `background:rgba(143,190,151,.25)`; icon `check_circle` 38px `#B9E0BF` `FILL 1`
- Title: **Stand-down sent** — Lora, 25px, w500, `#fff`
- Body — 14px `rgba(255,255,255,.85)` lh 1.55:
  > Responders were told it was a false alarm and that you're safe. Nobody is being dispatched. If anything changes, you can raise SOS again in one tap.
- Status rows (column, gap 8px, `width:100%`, mt 4px). Each row:
  `flex gap:9px align-items:center; background:rgba(255,255,255,.1);border-radius:12px;
  padding:10px 13px;text-align:left`; icon 18px `#B9E0BF`; text 12.5px `#EAF2EB`:
  1. `groups` — **Neighbor 911 responders notified · stood down**
  2. `sms` — **911 dispatcher told, if a text was sent**
  3. (only if `tcSosShow`) `contact_emergency` — **Maya (sister) sent an all-clear**
- Done button — `onClick={{ sosStandDone }}` (→ `set({ sos: 0 })`); mt 12px; 14.5px w700
  `color:#3E5A43;background:#fff;border-radius:16px;padding:13px 30px`; label: **Done**

---

## 3. Onboarding / first run (`obOn`)

Root:

```html
<sc-if value="{{ obOn }}">
<div data-screen-label="Onboarding"
     style="position:absolute;inset:0;z-index:30;background:#F5F6F0;overflow-y:auto">
  <div style="min-height:100%;box-sizing:border-box;display:flex;flex-direction:column">
```

Step machine (verbatim):

```js
const OB_STEPS = ['welcome', 'account', 'how', 'perms', 'lock', 'words', 'voice', 'pair', 'trial', 'done'];
const ob = s.ob || 'welcome';
vals.obOn = !!s.onboard;
vals.obStart = set({ onboard: true, ob: 'welcome', wp: 0 });
vals.obFinish = set({ onboard: false, ob: 'welcome' });
for (const st of OB_STEPS) vals['obIs' + cap(st)] = ob === st;   // obIsWelcome … obIsDone
const obIdx = OB_STEPS.indexOf(ob);
// progress dots span the setup steps: account..trial
vals.obProgList = ['account', 'how', 'perms', 'lock', 'words', 'voice', 'pair', 'trial'].map((st) => ({
  barBg: OB_STEPS.indexOf(ob) >= OB_STEPS.indexOf(st) ? '#5E7B60' : '#D4D9CE',
}));
vals.obShowProg = obIdx >= 1 && obIdx <= 8;
const obGo = (st) => set({ ob: st });
vals.obToAccount = obGo('account');
vals.obToHow = obGo('how');
vals.obToLock = obGo('lock');
vals.obToWords = obGo('words');
vals.obToVoice = obGo('voice');
vals.obToPair = set({ ob: 'pair', opq: 'ask' });
vals.obToTrial = set({ ob: trialNeeded ? 'trial' : 'done' });
vals.obToDone = obGo('done');
```

### 3.0 Progress bar (`obShowProg`, steps account…trial)

```html
<div style="display:flex;gap:6px;justify-content:center;padding:52px 0 0">
  <!-- 8 bars, one per setup step -->
  <div style="width:22px;height:4px;border-radius:2px;background:{{ p.barBg }}"></div>
</div>
```
Bar fill: `#5E7B60` for current-or-completed step, `#D4D9CE` otherwise.

### 3.1 `obIsWelcome` — Welcome carousel (wp 0–4)

Layout: `flex:1` column.

**Top bar** — `flex; align-items:center; justify-content:space-between; padding:46px 24px 0;
min-height:22px`:
- Back — `onClick={{ wpBack }}`; `visibility:{{ wpBackVis }}` (`visible` when `wp > 0`, else
  `hidden`); `flex gap:2px; color:#5E7B60; font-size:14px; font-weight:600`; icon
  `chevron_left` 20px; label **Back**
- Skip — `onClick={{ wpSkip }}` (→ `set({ ob: 'account' })`); `color:#9AA093;font-size:14px;
  font-weight:600`; label **Skip**

**Page area** — `flex:1; flex column; justify-content:center; padding:10px 30px;
text-align:center; align-items:center`. Every page is a centered column with `gap:15px` and a
78×78 circle (`border-radius:50%;background:#E7EEE4`) holding a 38px `#5E7B60` `FILL 1` icon;
title is Lora 31px w500 `#2C3229` lh 1.14; body is 14.5px `#6C7264` lh 1.55.

**wp0** — icon `favorite`
- Title: **More closeness,<br>less guessing**
- Body: Safer Yes helps you read each other. A shared closeness dial and green-light cues let
  you each signal **"I'd welcome more"** — so you stop guessing whether tonight's a yes.
  (the quoted phrase is a span `color:#4C6650;font-weight:600`)
- Chip row (`flex gap:8px; margin-top:6px`):
  - **More** — `background:#5E7B60;color:#fff;font-size:13px;font-weight:700;
    padding:8px 16px;border-radius:999px`
  - **Same** — `background:#fff;color:#6C7264;font-size:13px;font-weight:600;
    padding:8px 16px;border-radius:999px;border:1px solid #E1E5DB`
  - **Less** — same idle chip style as Same
- Caption: **A signal, never a demand.** — 12px `#9AA093`

**wp1** — icon `health_and_safety`
- Title: **Health, handled once**
- Body:
  > Have the STI conversation once — guided and private — and confirm birth control together. Then it's done, and nothing's nagging at the back of either mind.
- Two rows (`width:100%; column gap:9px; margin-top:4px`), each
  `background:#fff;border-radius:14px;padding:12px 15px; flex gap:11px align-items:center;
  text-align:left`; icon `check_circle` 21px `#55875D` `FILL 1`; text 13.5px w600 `#2C3229`:
  1. **STI status** `· shared privately` (suffix span `font-weight:500;color:#9AA093`)
  2. **Birth control** `· confirmed together` (same suffix style)

**wp2** — icon `record_voice_over`
- Title: **One word stops<br>everything**
- Body:
  > Pick a safeword together. Both phones listen for it, hands-free — say it and everything pauses instantly. No reaching for a phone, no explaining.
- Waveform (`flex gap:3px; height:34px; margin-top:2px`; bars `width:4px;border-radius:2px`):
  heights/colors 12px `#CBD2C4`, 22px `#B4BFAC`, 32px `#5E7B60`, 18px `#B4BFAC`,
  26px `#8AA189`, 10px `#CBD2C4`
- Pill: `background:#FBEAE7;color:#B5473A;font-size:13px;font-weight:700;padding:8px 16px;
  border-radius:999px; flex gap:7px`; icon `front_hand` 17px `FILL 1`; text:
  **"Red" → everything stops**

**wp3** — icon `handshake`
- Title: **Consent that's clear —<br>and shared**
- Body:
  > Green, yellow, red — you always know where you both stand. Each night becomes a record you both sign, and neither of you can change it alone.
- Legend (`flex gap:16px; margin-top:6px`; each item column, gap 6px; dot 16×16 circle;
  label 11.5px `#6C7264` w600): **Green** `#5E9B63`, **Yellow** `#E0A83E`, **Red** `#C4584A`
- Footer row (`flex gap:7px; margin-top:2px`): icon `verified` 16px `#5E7B60`; text 12px
  `#9AA093`: **Signed by both phones.**

**wp4** — icon `shield`
- Title: **Private, with<br>a backstop**
- Body:
  > It listens only for your words, on-device — green nights leave no recording at all. And if a night ever turns, a red safeword can call for help and seal what happened.
- Chips (`flex gap:8px; flex-wrap:wrap; justify-content:center; margin-top:4px`; each
  `background:#E7EEE4;color:#4C6650;font-size:12.5px;font-weight:600;padding:8px 14px;
  border-radius:999px; flex gap:6px`; icons 16px):
  - `lock` **On-device**
  - `mic_off` **Nothing recorded on green**

**Bottom nav** — `padding:0 30px 34px; column; align-items:center; gap:16px`:
- Dots row (`flex gap:7px`), 5 dots, each
  `width:{{ d.w }};height:7px;border-radius:4px;background:{{ d.bg }};
  transition:width .25s,background .25s`:
  ```js
  vals.wpDots = Array.from({ length: WP_TOTAL }, (_, i) => ({
    w: i === wp ? '22px' : '7px',
    bg: i === wp ? '#5E7B60' : '#CBD2C4',
  }));
  ```
- Primary button — `onClick={{ wpNext }}`; `width:100%`, centered, 15px w700, white on
  `#5E7B60`, radius 16, padding 15; label `{{ wpBtnLabel }}` = **Next** (pages 0–3) /
  **Get started** (page 4):
  ```js
  const WP_TOTAL = 5;
  const wp = Math.min(s.wp || 0, WP_TOTAL - 1);
  vals.wpBack = () => this.setState((p) => ({ wp: Math.max(0, (p.wp || 0) - 1) }));
  vals.wpNext = () => {
    if (wp >= WP_TOTAL - 1) this.setState({ ob: 'account' });
    else this.setState((p) => ({ wp: Math.min(WP_TOTAL - 1, (p.wp || 0) + 1) }));
  };
  vals.wpBtnLabel = wp >= WP_TOTAL - 1 ? 'Get started' : 'Next';
  ```
- Text link — `onClick={{ obToAccount }}`; 13.5px w600 `#848A7E`:
  **I already have an account**

### 3.2 `obIsAccount` — Account creation (sub-states `obAcct`: pick / email / identity)

Container: `flex:1; column; padding:30px 26px 34px; gap:14px`.

```js
vals.obAcctIsPick = !s.obAcct || s.obAcct === 'pick';
vals.obAcctIsEmail = s.obAcct === 'email';
vals.obAcctIsIdentity = s.obAcct === 'identity';
```

#### 3.2.1 PICK — choose a sign-in method (`obAcctIsPick`)

- Icon tile 56×56, radius 16, `#E7EEE4`; icon `account_circle` 28px `#5E7B60` `FILL 1`
- Title: **Create your account** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Body — 13.5px `#6C7264` lh 1.55:
  > This is how Safer Yes knows who you are — your name signs every consent record. A linked partner sees your name and what the two of you share in-session; nothing here is public.
- Buttons column (gap 10px, mt 4px), each `flex; centered; gap:10px; border-radius:16px;
  padding:15px; cursor:pointer`:
  1. `onClick={{ obAcctApple }}` — `background:#111`; icon `phone_iphone` 22px `#fff`;
     text 15px w600 `#fff`: **Continue with Apple**
  2. `onClick={{ obAcctGoogle }}` — `background:#fff;border:1.5px solid #E1E5DB;
     box-shadow:0 1px 4px rgba(44,50,41,.05)`; icon `g_translate` 22px `#4285F4`; text 15px
     w600 `#2C3229`: **Continue with Google**
  3. `onClick={{ obAcctEmailOpen }}` — same white style; icon `mail` 22px `#5E7B60`; text:
     **Sign up with email**
- Key note card — `background:#E7EEE4;border-radius:14px;padding:11px 14px; flex gap:9px
  align-items:flex-start; margin-top:2px`; icon `key` 19px `#5E7B60` mt 1px; text 12px
  `#3E4A3F` lh 1.5:
  > Signing in creates a private key inside this phone's secure enclave — that's what makes a record provably yours and unforgeable.
- Spacer (`flex:1;min-height:8px`)
- ToS checkbox row — `onClick={{ tosToggle }}`; `flex gap:10px align-items:flex-start;
  background:{{ tosBoxBg }};border:1.5px solid {{ tosBoxBorder }};border-radius:14px;
  padding:12px 14px;cursor:pointer`
  - Checkbox icon `{{ tosCheckIcon }}` 22px, color `{{ tosCheckColor }}`, `margin-top:-1px`
  - Text — 12.5px `#3E4A3F` lh 1.55: I have read and agree to the **Terms of Service** and
    **Privacy Policy**. — both links are spans `font-weight:700;color:#5E7B60;
    text-decoration:underline` with `onClick={{ legalOpenTosStop }}` /
    `{{ legalOpenPrivacyStop }}`
- Footnote — 11px `#9AA093` lh 1.5, centered, padding `0 6px`:
  > Your name and email are never shown to anyone but a partner you choose to link.

Logic (verbatim):

```js
// Provider sign-in returns a name + email; keypair is minted in the enclave.
// Then we collect the identity facts consent + legality actually depend on.
const signIn = (name, email) => () => { if (!s.tosAgree) { this.setState({ tosNudge: true }); return; } this.setState({ acctName: name, acctEmail: email, obAcct: 'identity' }); };
vals.obAcctApple = signIn('Jess Chen', 'jess@icloud.com');
vals.obAcctGoogle = signIn('Jess Chen', 'jess@gmail.com');
// Terms & Privacy acceptance (explicit, required to continue)
vals.tosToggle = () => this.setState((p) => ({ tosAgree: !p.tosAgree, tosNudge: false }));
vals.tosCheckIcon = s.tosAgree ? 'check_box' : 'check_box_outline_blank';
vals.tosCheckColor = s.tosAgree ? '#5E7B60' : (s.tosNudge ? '#BE5747' : '#AEB5A8');
vals.tosBoxBg = s.tosNudge && !s.tosAgree ? '#FBEDE9' : '#fff';
vals.tosBoxBorder = s.tosNudge && !s.tosAgree ? '#E9C4BB' : '#E8EBE3';
vals.obAcctEmailOpen = () => { if (!s.tosAgree) { this.setState({ tosNudge: true }); return; } this.setState({ obAcct: 'email' }); };
```

(Note: tapping any sign-in method without agreeing to ToS sets `tosNudge:true`, which turns the
checkbox row red — bg `#FBEDE9`, border `#E9C4BB`, check icon `#BE5747` — instead of proceeding.)

#### 3.2.2 EMAIL — name + email entry (`obAcctIsEmail`)

- Back row — `onClick={{ obAcctEmailBack }}` = `set({ obAcct: 'pick' })`; icon
  `arrow_back_ios_new` 18px; label **Back** (`#5E7B60` 14px w600)
- Title: **Your details** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Body — 13.5px `#6C7264` lh 1.55:
  > Just a name and email. The name is what a linked partner sees and what signs your records.
- Field 1 (wrapper `margin-top:4px`):
  - Label **Name** — 12px w700 `#848A7E`, `letter-spacing:.04em`, uppercase, mb 7px
  - `<input value={{ obNameInput }} onChange={{ obNameChange }} placeholder="First and last">`
    — `width:100%; background:#fff;border:1.5px solid #E8EBE3;border-radius:16px;
    padding:15px 16px; font-family:Lora,serif; font-size:17px; color:#2C3229; outline:none`
    (note: the name input renders in **Lora**)
- Field 2:
  - Label **Email** (same label style)
  - `<input value={{ obEmailInput }} onChange={{ obEmailChange }} placeholder="you@example.com">`
    — same box style but default sans font, `font-size:16px`
- Spacer
- Submit — `onClick={{ obAcctEmailDone }}`; centered 15px w700 white on `{{ obAcctEmailBg }}`
  (`#5E7B60` when valid, `#C2C8BC` disabled), radius 16, padding 15; label: **Create account**

```js
vals.obNameChange = (e) => this.setState({ obNameInput: e.target.value });
vals.obEmailChange = (e) => this.setState({ obEmailInput: e.target.value });
const obEmailReady = (s.obNameInput || '').trim().length > 1 && /.+@.+\..+/.test(s.obEmailInput || '');
vals.obAcctEmailBg = obEmailReady ? SP : SDIS;
vals.obAcctEmailDone = () => { if (!obEmailReady) return; this.setState({ acctName: (this.state.obNameInput || '').trim(), acctEmail: (this.state.obEmailInput || '').trim(), obAcct: 'identity' }); };
```

#### 3.2.3 IDENTITY — birthdate, state, sex, orientation (`obAcctIsIdentity`)

- Icon tile 56×56, radius 16, `#E7EEE4`; icon `badge` 28px `#5E7B60` `FILL 1`
- Title: **A few things about you** — Lora, 25px, w500, `#2C3229`, lh 1.18
- Body — 13px `#6C7264` lh 1.55:
  > These decide two things only: whether pregnancy is a risk for a pairing, and whether a link is legal where you are. Never shown to anyone but a partner you link.
- **Date of birth** field (wrapper `margin-top:2px`): label style = 12px w700 `#848A7E`
  ls .04em uppercase mb 7px; `<input type="date" value={{ myDob }} onChange={{ obDobChange }}
  max="2026-07-03">` — white box, `border:1.5px solid #E8EBE3;border-radius:16px;
  padding:14px 16px;font-size:16px;color:#2C3229`
- **Home state** field: label **Home state** with inline non-caps suffix
  `· your default — the law that applies is wherever you are together`
  (span `text-transform:none;letter-spacing:0;font-weight:500`);
  `<select onChange={{ obStateChange }} value={{ myStateCode }}>` — same box style plus
  `appearance:none`; first option: **Choose your state…** (`value=""`), then one option per
  `STATE_NAMES` entry (24 states listed in §0)
- **Your sex** field: label **Your sex** with suffix `· for birth-control logic`;
  two buttons in `flex gap:8px`, each `flex:1; centered; 13px w700; border-radius:14px;
  padding:12px 2px`:
  - **Female** — `onClick={{ sxFemaleTap }}`; color `{{ sxFemaleColor }}` bg `{{ sxFemaleBg }}`
  - **Male** — `onClick={{ sxMaleTap }}`; color `{{ sxMaleColor }}` bg `{{ sxMaleBg }}`
  - Selected: white on `#5E7B60`; idle: `#5E7B60` on `#E7EEE4` (see §0 sx logic — also flips
    `bcMode` by pregnancy risk)
- **Orientation** field: label **Orientation**; four buttons in `flex gap:7px`, each
  `flex:1; centered; 12px w700; border-radius:12px; padding:11px 2px`:
  **Straight** (`orStraightTap`), **Gay** (`orGayTap`), **Lesbian** (`orLesbianTap`),
  **Bi / other** (`orBiTap`). Same selected/idle palette as sex buttons (see §0 or logic).
- If `myTooYoung` (age < 14): blocking card — `background:#F6E5E1;border-radius:14px;
  padding:14px 15px; flex gap:10px align-items:flex-start`; icon `block` 21px `#BE5747` mt 1px
  - Heading: **You’re too young for Safer Yes** — 14px w700 `#8A3F33`, mb 2px
  - Body — 12.5px `#7A4A42` lh 1.5:
    > Safer Yes is only for people 14 and older. Please come back when you’re old enough.
- If `myIsMinor` (14 ≤ age < 18): two cards:
  1. `background:#F4EAD4;border-radius:14px;padding:12px 14px`; icon `shield_person` 19px
     `#8A6A2C` mt 1px; text 12px `#6C6249` lh 1.5 = `{{ obIdMinorNote }}`:
     ```js
     vals.obIdMinorNote = 'You’re under 18. Safer Yes will keep you protected but limit linking to a legal peer range for ' + (STATE_NAMES[stateCode] || 'your state') + ' — ' + (vals.legalRangeText || '') + '.';
     ```
  2. `background:#E7EEE4;border-radius:14px;padding:12px 14px`; icon `family_restroom` 19px
     `#5E7B60` `FILL 1` mt 1px; text 12px `#3E4A3F` lh 1.5 = `{{ obIdGuardianNote }}`:
     ```js
     vals.obIdGuardianNote = 'Because you’re under 18, we strongly encourage you to only be intimate when a parent or legal guardian knows about and supports your choices — and to use Safer Yes with their permission.';
     ```
- Footnote — 11px `#9AA093` lh 1.5, padding `0 2px`:
  > Your home state is a starting point — the law that actually applies is the state you’re physically in when you become intimate. Ranges use each state’s age-of-consent and close-in-age rules. Guidance built into the app — not legal advice.
- Spacer
- Continue — `onClick={{ obIdContinue }}`; centered 15px w700 white on `{{ obIdBg }}`,
  radius 16, padding 15; label `{{ obIdBtnLabel }}`:
  ```js
  vals.obDobChange = (e) => this.setState({ dob: e.target.value });
  vals.obStateChange = (e) => this.setState({ myState: e.target.value });
  const idReady = !!s.dob && ageFromDob(s.dob) != null && !!s.myState && !!s.mySex && !(myAge != null && myAge < 14);
  vals.obIdBg = idReady ? SP : SDIS;
  vals.obIdContinue = () => { if (!idReady) return; this.setState({ ob: 'how' }); };
  vals.obIdBtnLabel = vals.myTooYoung ? 'Too young for Safer Yes' : 'Continue';
  ```

### 3.3 `obIsHow` — How Safer Yes works (recording-consent gate)

Container: `flex:1; column; padding:30px 26px 34px; gap:15px`.

- Title: **How Safer Yes works** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Cards (column gap 12px, mt 4px), each `background:#fff;border-radius:18px;padding:15px 16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05); flex gap:13px align-items:flex-start`; icon 24px
  `#5E7B60` `FILL 1` mt 1px; title 15px w600 `#2C3229`; body 13px `#6C7264` lh 1.55 mt 2px:
  1. `hearing` — **It listens only for your words**
     > On both phones, on-device. It's waiting for a safeword — not transcribing your night.
  2. `lock` — **Nothing is recorded — unless**
     > Audio is only ever sealed if a safeword drops the night into yellow or red. Green nights leave no recording at all.
  3. `groups` — **You both hold the keys**
     > Records are signed by both phones. Neither of you can change or delete them alone.
- Spacer (`flex:1;min-height:12px`)
- Recording-consent checkbox — `onClick={{ recConsentToggle }}`; `background:#fff;
  border:1.5px solid #E8EBE3;border-radius:16px;padding:13px 15px; flex gap:10px
  align-items:flex-start;cursor:pointer`; icon `{{ recCheckIcon }}` 23px
  color `{{ recCheckColor }}` mt 1px; text 12.5px `#3E4A3F` lh 1.5:
  > I agree that if a safeword drops the night to **yellow or red**, **conflict-recording audio is sealed and signed by both phones**. Nothing is recorded at any other time. This recording consent is part of the **Terms of Service** and applies to both partners.
  (bold spans as marked)
- Continue — `onClick={{ obToPerms }}`; centered 15px w700 white on `{{ obToPermsBg }}`,
  radius 16, padding 15; label: **Continue**

```js
vals.obToPerms = () => { if (!this.state.recConsent) return; this.setState({ ob: 'perms' }); };
vals.recConsentToggle = () => this.setState((p) => ({ recConsent: !p.recConsent }));
vals.recCheckIcon = s.recConsent ? 'check_box' : 'check_box_outline_blank';
vals.recCheckColor = s.recConsent ? '#5E7B60' : '#AEB5A8';
vals.obToPermsBg = s.recConsent ? SP : SDIS;
```

### 3.4 `obIsPerms` — Permissions

Container: `flex:1; column; padding:30px 26px 34px; gap:14px`.

- Title: **A few permissions** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Body — 13.5px `#6C7264` lh 1.55:
  > Safer Yes needs these to do its job. You can change them anytime in Settings.
- Permission list card — `background:#fff;border-radius:18px;
  box-shadow:0 1px 4px rgba(44,50,41,.05);overflow:hidden;margin-top:2px`. Rows:
  `flex gap:13px align-items:center; padding:15px 16px; cursor:pointer`; leading icon 23px
  `#5E7B60`; title 14.5px w600 `#2C3229`; sub 12px `#848A7E` lh 1.45; trailing status icon
  24px `FILL 1`. Rows 1–2 have `border-bottom:1px solid #EEF0E9`.
  1. `onClick={{ pmMicTap }}` — icon `mic`; **Microphone** —
     **To hear your safewords. Audio stays on-device.** — trailing `{{ pmMicIcon }}` in
     `{{ pmMicColor }}`
  2. `onClick={{ pmBtTap }}` — icon `bluetooth`; **Bluetooth** —
     **To pair with your partner's phone and a Bystander button.** — trailing `{{ pmBtIcon }}`
  3. `onClick={{ pmNotifTap }}` — icon `notifications`; **Notifications** `· optional`
     (suffix span `font-weight:500;color:#AEB5A8`) — **Check-in reminders and drill nudges.**
     — trailing `{{ pmNotifIcon }}`
- Spacer
- Continue — `onClick={{ obToLock }}` = `set({ ob: 'lock' })`; centered 15px w700 white on
  `{{ pmPermsBg }}`, radius 16, padding 15; label: **Continue**

```js
vals.pmMicTap = set({ pmMic: true });
vals.pmBtTap = set({ pmBt: true });
vals.pmNotifTap = set({ pmNotif: true });
vals.pmPermsBg = (s.pmMic && s.pmBt) ? SP : SDIS;    // notifications NOT required
vals.pmMicColor = s.pmMic ? '#55875D' : '#C2C8BC';
vals.pmMicIcon = s.pmMic ? 'check_circle' : 'add_circle';
vals.pmBtColor = s.pmBt ? '#55875D' : '#C2C8BC';
vals.pmBtIcon = s.pmBt ? 'check_circle' : 'add_circle';
vals.pmNotifColor = s.pmNotif ? '#55875D' : '#C2C8BC';
vals.pmNotifIcon = s.pmNotif ? 'check_circle' : 'add_circle';
```

(Note: `obToLock` is a plain `set` — the prototype does not hard-block Continue, but the button
shows disabled color `#C2C8BC` until mic + bluetooth are granted.)

### 3.5 `obIsLock` — Set a PIN (+ biometrics opt-in)

Container: `flex:1; column; padding:26px 26px 30px; gap:13px; align-items:center`.

- Title: **Set a PIN** — Lora, 26px, w500, `#2C3229`, centered, lh 1.18
- Body — 13.5px `#6C7264` lh 1.5, centered, padding `0 6px`:
  > This locks your journal and settings. Choose four digits.
- PIN dots row (`flex gap:15px; margin:6px 0 2px`): 4 dots, each 15×15 circle,
  `background:{{ d.dotBg }};border:1.5px solid #5E7B60`
  (`dotBg`: `#5E7B60` filled / `transparent` empty)
- Keypad: `display:grid;grid-template-columns:repeat(3,68px);gap:12px;margin-top:4px`.
  Keys `['1','2','3','4','5','6','7','8','9','','0','del']`; each key
  `height:58px;border-radius:16px;background:{{ k.bg }};display:grid;place-items:center;
  cursor:{{ k.cursor }}` containing a Material Symbols glyph span (23px `#2C3229` `FILL 0`,
  used only for `del` → `backspace`) and a digit span (**Albert Sans**, 23px, w600, `#2C3229`).
  ```js
  const obPin = s.obPin || 0;
  vals.obPinDots = [0, 1, 2, 3].map((i) => ({ dotBg: i < obPin ? '#5E7B60' : 'transparent' }));
  vals.obPinKeys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'].map((k) => ({
    num: (k === 'del' || k === '') ? '' : k,
    glyph: k === 'del' ? 'backspace' : '',
    bg: k === '' ? 'transparent' : '#fff',
    cursor: (k === '') ? 'default' : 'pointer',
    press: k === 'del'
      ? () => this.setState((p) => ({ obPin: Math.max(0, (p.obPin || 0) - 1) }))
      : k === ''
        ? () => {}
        : () => this.setState((p) => ({ obPin: Math.min(4, (p.obPin || 0) + 1) })),
  }));
  vals.obPinSet = obPin >= 4;
  ```
- Once `obPinSet` (4 digits entered): biometrics row — `onClick={{ obBioTap }}` =
  `set({ obBio: true })`; `width:100%; background:#fff;border-radius:16px;padding:14px 16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05); flex gap:12px align-items:center; margin-top:4px`
  - Icon `familiar_face_and_zone` 24px `#5E7B60`
  - Title: **Also unlock with Face ID / fingerprint** — 14px w600 `#2C3229`
  - Sub `{{ obBioSub }}` — 12px `#848A7E`: **Enabled** (on) / **Faster than typing your PIN** (off)
  - Trailing icon `{{ obBioCheckIcon }}` 22px `FILL 1` in `{{ obBioCheck }}`:
    `check_circle` `#55875D` (on) / `radio_button_unchecked` `#C2C8BC` (off)
- Spacer (`flex:1;min-height:6px`)
- Continue — `onClick={{ obToWords }}` = `set({ ob: 'words' })`; `width:100%`, centered 15px
  w700 white on `{{ obLockBg }}` (`obPin >= 4 ? SP : SDIS`), radius 16, padding 15; label:
  **Continue**

### 3.6 `obIsWords` — Choose your safewords

Container: `flex:1; column; padding:30px 26px 34px; gap:14px`.

- Title: **Choose your safewords** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Body — 13.5px `#6C7264` lh 1.55:
  > Two words: one to slow down, one to stop everything. Pick a starting point — you can change them anytime, together.
- **Slow down** group (wrapper mt 4px):
  - Header row (`flex gap:7px; mb 8px`): dot 9×9 circle `#C1902F`; label **Slow down** —
    12.5px w700 `#8A6A2C`, ls .04em, uppercase
  - Chips (`flex gap:9px; flex-wrap:wrap`): options **Yellow**, **Pause**, **Slow down**.
    Each chip: `onClick={{ w.tap }}` (= `set({ obYellow: w })`); 14px w600,
    `border-radius:13px;padding:10px 16px;border:1.5px solid {{ w.bd }};
    color:{{ w.fg }};background:{{ w.bg }}`
- **Stop everything** group (wrapper mt 6px):
  - Header row: dot 9×9 `#BE5747`; label **Stop everything** — 12.5px w700 `#BE5747`,
    ls .04em, uppercase
  - Chips: options **Red light**, **Mayday**, **Stop now**; `onClick` = `set({ obRed: w })`
- Tip card — `background:#EDE3CF;border-radius:14px;padding:11px 14px`; 12px `#6C6249`
  lh 1.5, mt 2px:
  > Pick words you'd never say in the moment by accident — distinct from pet names or dirty talk.
- Spacer
- Continue — `onClick={{ obToVoice }}` = `set({ ob: 'voice' })`; centered 15px w700 white on
  `#5E7B60`, radius 16, padding 15; label: **Continue**

Chip palettes (verbatim):

```js
const obYellow = s.obYellow || 'Yellow';
const obRed = s.obRed || 'Red light';
const chipYellow = (on) => ({ fg: on ? '#8A6A2C' : '#6C7264', bg: on ? '#F3EAD3' : '#fff', bd: on ? '#DCC489' : '#E8EBE3' });
const chipRed = (on) => ({ fg: on ? '#BE5747' : '#6C7264', bg: on ? '#F6E5E1' : '#fff', bd: on ? '#E3B3AB' : '#E8EBE3' });
vals.obYellowList = ['Yellow', 'Pause', 'Slow down'].map((w) => Object.assign({ w, tap: set({ obYellow: w }) }, chipYellow(w === obYellow)));
vals.obRedList = ['Red light', 'Mayday', 'Stop now'].map((w) => Object.assign({ w, tap: set({ obRed: w }) }, chipRed(w === obRed)));
```

### 3.7 `obIsVoice` — Teach it your voice (voiceprint enrollment)

Container: `flex:1; column; padding:28px 26px 32px; gap:14px; align-items:center;
text-align:center`.

- Title: **Teach it your voice** — Lora, 26px, w500, `#2C3229`, lh 1.18
- Body — 13.5px `#6C7264` lh 1.55, padding `0 4px`:
  > So a safeword counts only when **you** say it — not a movie, not someone else. Record three short phrases.
  ("you" is `<b>`)
- Progress bars (`flex gap:9px; margin:4px 0`): 3 bars, each 44×6,
  `border-radius:3px;background:{{ v.barBg }}` — done `#55875D`, current `#5E7B60`,
  pending `#D4D9CE`
- Mic circle: 150×150, `border-radius:50%;background:#E7EEE4`, centered, `margin:6px 0`;
  icon `{{ obVoiceMic }}` 64px `#5E7B60` `FILL 1` (`mic` while recording, `verified` when done)
- Phrase — `{{ obVoicePhrase }}` — 16px w600 `#2C3229`
- Spacer (`flex:1;min-height:6px`)
- If `obVoiceIncomplete`: record button — `onClick={{ obVoiceRec }}`; full-width, centered
  15px w700 white on `#5E7B60`, radius 16, padding 15; label `{{ obVoiceBtnLabel }}`
- If `obVoiceDone`: continue button — `onClick={{ obToPair }}` =
  `set({ ob: 'pair', opq: 'ask' })`; full-width white on `#55875D`; label:
  **Voiceprint ready — continue**

```js
const obVoice = s.obVoice || 0;
vals.obVoiceList = [0, 1, 2].map((i) => ({ barBg: i < obVoice ? '#55875D' : (i === obVoice ? '#5E7B60' : '#D4D9CE') }));
vals.obVoiceRec = () => this.setState((p) => ({ obVoice: Math.min(3, (p.obVoice || 0) + 1) }));
vals.obVoiceDone = obVoice >= 3;
vals.obVoiceIncomplete = obVoice < 3;
vals.obVoiceMic = obVoice >= 3 ? 'verified' : 'mic';
vals.obVoicePhrase = obVoice === 0 ? '“Safeword, safeword”'
  : obVoice === 1 ? '“' + obYellow + '”'
  : obVoice === 2 ? '“' + obRed + '”'
  : 'All three captured';
vals.obVoiceBtnLabel = obVoice >= 3 ? 'Voiceprint ready' : (obVoice === 0 ? 'Hold to record' : 'Record next phrase');
```

### 3.8 `obIsPair` — Connect your partner (sub-states `opq`: ask / has / needs)

Container: `flex:1; column; padding:30px 26px 34px; gap:14px`.
Title (all sub-states): **Connect your partner** — Lora, 26px, w500, `#2C3229`, lh 1.18.

```js
vals.opqIsAsk = !s.opq || s.opq === 'ask';
vals.opqIsHas = s.opq === 'has';
vals.opqIsNeeds = s.opq === 'needs';
vals.opqSetHas = set({ opq: 'has' });
vals.opqSetNeeds = set({ opq: 'needs' });
vals.opqBack = set({ opq: 'ask' });
```

#### 3.8.1 ASK — is the partner set up yet? (`opqIsAsk`)

- Body — 13.5px `#6C7264` lh 1.55:
  > Safer Yes only works once both phones are paired and listening together. Is your partner set up?
- Card A — `onClick={{ opqSetHas }}`; `background:#fff;border-radius:18px;
  box-shadow:0 1px 4px rgba(44,50,41,.05);padding:16px; flex gap:13px align-items:center;
  margin-top:2px`
  - Icon tile 42×42, radius 12, `#E7EEE4`; icon `how_to_reg` 23px `#5E7B60` `FILL 1`
  - Title: **Yes — they have Safer Yes** — 14.5px w600 `#2C3229`
  - Sub: **They're here, set up to this step** — 12px `#848A7E`
  - Trailing `chevron_right` 20px `#AEB5A8`
- Card B — `onClick={{ opqSetNeeds }}`; same card style
  - Icon tile 42×42, radius 12, `#EDE3CF`; icon `download` 23px `#8A6A2C`
  - Title: **Not yet — they need the app**
  - Sub: **Send them a link to install & set up**
  - Trailing `chevron_right`
- Spacer
- Skip link — `onClick={{ obToTrial }}` = `set({ ob: trialNeeded ? 'trial' : 'done' })`;
  centered 14px w600 `#848A7E`, padding 6px: **Skip for now — I'll pair later**

#### 3.8.2 HAS — pick a pairing method (`opqIsHas`)

- Body — 13.5px `#6C7264` lh 1.55:
  > Great — get face to face and pick a way to exchange keys. Both work offline.
- Method list card — `background:#fff;border-radius:18px;
  box-shadow:0 1px 4px rgba(44,50,41,.05);overflow:hidden;margin-top:2px`
  - Row 1 — `onClick={{ obPairQr }}`; `flex gap:13px align-items:center; padding:16px;
    border-bottom:1px solid #EEF0E9`
    - Icon tile 42×42 radius 12 `#E7EEE4`; icon `qr_code_2` 23px `#5E7B60`
    - **Scan a QR code** — 14.5px w600 `#2C3229`; sub **Show yours, or scan theirs — face to face**
      — 12px `#848A7E`; trailing `chevron_right` 20px `#AEB5A8`
  - Row 2 — `onClick={{ obPairBump }}`; same, no border
    - Icon `wifi_tethering` 23px `#5E7B60`
    - **Bump phones**; sub **Hold your phones together to pair over Bluetooth**
- Spacer
- Back link — `onClick={{ opqBack }}`; centered 14px w600 `#5E7B60`, padding 6px: **Back**

```js
// From onboarding, the pair options drop into the real pairing experience
vals.obPairQr = set({ onboard: false, pv: 'qr', obResume: true });
vals.obPairBump = set({ onboard: false, pv: 'bump', obResume: true });
```

(These exit onboarding into the pairing overlay of §1; `obResume:true` makes `pvMatchConfirm`
/ `pvDoneClose` return to onboarding at the `trial` or `done` step — see §1.4/§1.7.)

#### 3.8.3 NEEDS — install QR for the partner's phone (`opqIsNeeds`)

- Body — 13.5px `#6C7264` lh 1.5:
  > Have your partner point their camera at this code to install Safer Yes — then they run setup up to this same step, and you'll finish pairing together.
- QR card — `background:#fff;border-radius:20px;box-shadow:0 1px 4px rgba(44,50,41,.05);
  padding:18px; column; align-items:center; gap:12px; margin-top:2px`
  - If `qrReady`: `{{ qrImgEl }}` — a real generated QR:
    ```js
    vals.qrImgEl = s.qrGet
      ? React.createElement('img', { src: s.qrGet, alt: 'Install Safer Yes', width: 188, height: 188, style: { width: 188, height: 188, imageRendering: 'pixelated', borderRadius: 8 } })
      : null;
    // generated by _makeQr(): window.qrcode(0, 'M'); addData('https://get.safeword.app');
    // createDataURL(6, 8); retries every 250ms up to 40 tries
    ```
  - If `qrPending`: placeholder 188×188, radius 8, `background:#F2F3EE`, centered icon
    `qr_code_2` 34px `#C2C8BC`
  - Caption row (`flex gap:7px`): icon `smartphone` 18px `#5E7B60`; text 12px `#6C7264` lh 1.4,
    centered: **Opens the App Store on iPhone,<br>Google Play on Android — automatically**
- Divider with label: two `flex:1;height:1px;background:#E1E5DB` lines around text
  **Not in the same room?** — 12px `#9AA093` w600
- Share button — `onClick={{ qrShare }}`; `flex; centered; gap:9px; background:#fff;
  border:1.5px solid #5E7B60;border-radius:16px;padding:13px`; icon `ios_share` 20px
  `#5E7B60`; text 14.5px w700 `#5E7B60`: **Share invite link**
  ```js
  vals.qrShare = () => {
    const url = 'https://get.safeword.app/j/JESS-7K2P';
    const text = 'I’m setting up Safer Yes so we can look out for each other. Install it and run setup to the pairing step, then we’ll link up: ' + url;
    if (typeof navigator !== 'undefined' && navigator.share) {
      navigator.share({ title: 'Join me on Safer Yes', text, url }).catch(() => {});
    } else {
      try { navigator.clipboard.writeText(url); } catch (e) { /* ignore */ }
      this.setState({ inviteCopied: true });
      setTimeout(() => this.setState({ inviteCopied: false }), 1800);
    }
  };
  ```
- Fine print — 11.5px `#9AA093` lh 1.45, centered:
  > Sends your personalized link — {{ inviteLink }} — through Messages, WhatsApp, or any app. It installs Safer Yes and pre-fills your pairing invite.
  where `vals.inviteLink = 'get.safeword.app/j/JESS-7K2P';`
- If `inviteCopied` (transient, 1800 ms): **Invite link copied to clipboard** — centered,
  12.5px `#5E7B60` w700
- Waiting card — `background:#E7EEE4;border-radius:14px;padding:11px 14px; flex gap:9px
  align-items:center`; icon `radar` 19px `#5E7B60` with
  `animation:swAmbient 1.8s ease-in-out infinite`; text 12.5px `#3E4A3F` lh 1.45:
  **Waiting for your partner to reach this step…**
- Spacer
- Primary — `onClick={{ opqSetHas }}`; centered 15px w700 white on `#5E7B60`, radius 16,
  padding 14; label: **They're ready — pair now**
- Back — `onClick={{ opqBack }}`; centered 14px w600 `#848A7E`, padding 2px: **Back**

### 3.9 `obIsTrial` — 7 days free (subscription gate)

Container: `flex:1; column; padding:26px 26px 30px; gap:13px`.

- Header (centered column, gap 9px):
  - Circle 64×64 `#E7EEE4`; icon `verified_user` 32px `#5E7B60` `FILL 1`
  - Title: **7 days free** — Lora, 27px, w500, `#2C3229`, lh 1.14
  - Body — 13.5px `#6C7264` lh 1.55:
    > Try all of Safer Yes — the closeness dial, hands-free listening, shared consent, and your locked journal. One subscription covers you both.
- Benefits card — `background:#fff;border-radius:18px;padding:15px 16px;
  box-shadow:0 1px 4px rgba(44,50,41,.05); column gap:12px`. Rows: `flex gap:11px
  align-items:flex-start`; icon `check_circle` 20px `#55875D` `FILL 1`; text 13.5px `#2C3229`
  lh 1.45:
  1. Full Safer Yes for **both** of you
  2. Free for 7 days, then **$18 / year** ($3 / mo)
  3. Cancel anytime before **Jul 9** — no charge
- Spacer (`flex:1;min-height:6px`)
- Then exactly one of three plan branches:

**`trialPlanSecondary`** (covered under partner's plan):
- Card — `background:#E7EEE4;border-radius:16px;padding:13px 15px; flex gap:11px
  align-items:flex-start`; icon `favorite` 21px `#5E7B60` `FILL 1` mt 1px; text 13px
  `#3E4A3F` lh 1.55:
  > Sam is starting the plan. You’re covered **free** while you’re linked — nothing to pay.
- Continue — `onClick={{ obTrialContinue }}` = `set({ ob: 'done' })`; white on `#5E7B60`,
  15px w700, radius 16, padding 15: **Continue**

**`trialPlanHave`** (already primary):
- Same card style; icon `verified_user` 21px `#5E7B60` `FILL 1`:
  > Safer Yes Plus is already active for the two of you — nothing to set up here.
- Continue — `onClick={{ obTrialContinue }}`: **Continue**

**`trialPlanChoose`** (`plan === 'none' || 'lapsed'`):
- If `trialIsApple` (platform ≠ android): subscribe button — `onClick={{ obTrialSubscribe }}`;
  `flex; centered; gap:10px; background:#1A1A1A;border-radius:16px;padding:14px`; inline Apple
  logo SVG (16×18, fill `#fff`); text block, left-aligned, lh 1.1:
  - **Start 7-day free trial** — 15px w700 `#fff`
  - **Subscribe with the App Store** — 11px `rgba(255,255,255,.6)`, mt 2px
- If `trialIsGoogle` (platform = android): same button with Google Play triangle SVG
  (17×19; fills `#00D0FF`, `#FFCE00`, `#FF3D44`, `#00F076`); sub-label:
  **Subscribe with Google Play**
- Fine print — 11.5px `#9AA093` lh 1.5, centered, padding `0 4px` = `{{ trialFinePrint }}`:
  `'Billed through ' + storeName + ' when your 7 days end. Cancel anytime before Jul 9 and you won’t be charged.'`
  (`storeName` = `'Google Play'` / `'the App Store'`)
- If `trialShowPartnerOpt` (paired and choosing): link — `onClick={{ obTrialPartner }}`;
  centered 13.5px w600 `#5E7B60`, padding 2px: **Sam is subscribing instead**

```js
vals.trialIsApple = platform !== 'android';
vals.trialIsGoogle = platform === 'android';
vals.trialPlanSecondary = trialPlan === 'secondary';
vals.trialPlanChoose = trialPlan === 'none' || trialPlan === 'lapsed';
vals.trialPlanHave = trialPlan === 'primary';
vals.trialShowPartnerOpt = !!paired && (trialPlan === 'none' || trialPlan === 'lapsed');
vals.obTrialSubscribe = set({ plan: 'primary', trialActive: true, ob: 'done' });
vals.obTrialContinue = obGo('done');
vals.obTrialPartner = set({ plan: 'secondary', ob: 'done' });
```

### 3.10 `obIsDone` — You're all set

Container: `flex:1; column; padding:0 30px 34px; text-align:center; align-items:center;
justify-content:center; gap:16px`.

- Circle 84×84 `#E7EEE4`; icon `check_circle` 42px `#55875D` `FILL 1`
- Title: **You're all set** — Lora, 30px, w500, `#2C3229`, lh 1.15
- Body — 15px `#6C7264` lh 1.6, padding `0 4px`:
  > Your words are set, your voice is enrolled, and your journal is locked. Start a Safer Yes whenever you're ready.
- Trial-status card — `background:#E7EEE4;border-radius:14px;padding:11px 15px`; 12.5px
  `#3E4A3F` lh 1.5, `flex gap:9px align-items:center; text-align:left`; icon `verified_user`
  20px `#5E7B60` `FILL 1`; text `{{ obDoneTrialLine }}`:
  ```js
  vals.obDoneTrialLine = trialPlan === 'secondary'
    ? 'You’re covered free under your partner’s plan — no charge while you’re linked.'
    : (s.trialActive
        ? 'Your 7-day free trial has started — we’ll remind you before it renews on Jul 9.'
        : 'Safer Yes Plus is active for the two of you.');
  ```
- Spacer (`flex:1;max-height:40px`)
- Finish button — `onClick={{ obFinish }}` = `set({ onboard: false, ob: 'welcome' })`;
  full-width, centered, 15px w700 white on `#5E7B60`, radius 16, padding 15; label:
  **Enter Safer Yes**

---

## 4. Legal document viewer (`legalDocOn`) — Terms of Service / Privacy Policy

Root: `data-screen-label="Legal document"`; `position:absolute;inset:0;background:#F5F6F0;
z-index:30;overflow-y:auto`. Inner: `min-height:100%; padding:56px 24px 34px; column; gap:14px`.

```js
vals.legalOpenTos = set({ legalDoc: 'tos' });
vals.legalOpenPrivacy = set({ legalDoc: 'privacy' });
vals.legalOpenTosStop = (e) => { if (e) e.stopPropagation(); this.setState({ legalDoc: 'tos' }); };
vals.legalOpenPrivacyStop = (e) => { if (e) e.stopPropagation(); this.setState({ legalDoc: 'privacy' }); };
vals.legalClose = set({ legalDoc: '' });
vals.legalDocOn = !!s.legalDoc;
vals.legalIsTos = s.legalDoc === 'tos';
vals.legalIsPrivacy = s.legalDoc === 'privacy';
vals.legalTitle = s.legalDoc === 'privacy' ? 'Privacy Policy' : 'Terms of Service';
```

Common chrome:
- Back row — `onClick={{ legalClose }}`; icon `arrow_back_ios_new` 18px; label **Back**
  (`#5E7B60`, 14px, w600)
- Title `{{ legalTitle }}` — Lora, 27px, w500, `#2C3229`, lh 1.15
- Badge row (`flex gap:8px; flex-wrap:wrap`):
  - **Version 2.0** — 11.5px w600 `#5E7B60` on `#E7EEE4`, `border-radius:20px;padding:5px 12px`
  - **Effective May 1, 2026** — 11.5px w600 `#848A7E` on `#EEF0E9`, same pill
- Footer (both docs) — 11.5px `#9AA093` lh 1.5, centered, `padding:4px 6px 0`:
  > Guidance built into the app — not legal advice. Questions? Contact privacy@saferyes.app

Section typography (both docs): heading 15px w700 `#2C3229` mb 4px; body 13.5px `#5A6152`
lh 1.6; sections stacked `column gap:15px; margin-top:2px`. Dark callout card at top:
`background:#26302A;border-radius:16px;padding:14px 16px`; text 12.5px `#CBD4C9` lh 1.6.

### 4.1 Terms of Service (`legalIsTos`)

Dark callout:
> Safer Yes is a consent and safety tool for intimate partners. It is not legal advice, not medical advice, and not an emergency service. In a crisis, contact your local emergency number directly.

Sections (headings + body verbatim):

1. **1. Accepting these terms** — By creating an account or using Safer Yes, you agree to these Terms of Service and to our Privacy Policy. If you do not agree, do not use the app.
2. **2. Who can use it** — You must be at least 14 years old. If you are under 18, you may use Safer Yes only within a legal peer age range for your jurisdiction, and we strongly encourage you to do so with a parent or legal guardian who is aware of and supports your choices. You are responsible for confirming that any intimacy is lawful where you are physically located.
3. **3. What Safer Yes does** — The app listens on-device for spoken safewords, lets partners share a closeness signal and ground rules, and can seal a short signed record if a moment turns to caution (yellow) or stop (red). It is a communication aid — it does not make decisions for you and does not replace real consent between people.
4. **4. The recording rule** — Nothing is recorded in any mode unless a safeword drops a session to yellow or red. Only then is a short conflict clip sealed, signed by both phones, and auto-deleted after 30 days unless you preserve it. By linking, both partners consent to this narrow, event-triggered recording as a condition of use.
5. **5. Emergencies & 911** — Safer Yes can pre-compose a 911 text or dial and, where available, alert nearby responders through Neighbor 911 — but it never contacts anyone on its own. You must press send or place the call yourself. Do not rely on the app as your only means of getting help.
6. **6. Subscriptions & billing** — Safer Yes Plus is billed through your Apple or Google account at the price shown at purchase ($18/year or $3/month). A free trial requires at least one partner to hold an active subscription. Subscriptions renew automatically until cancelled in your app-store account; manage or cancel there.
7. **7. Acceptable use** — Do not use Safer Yes to coerce, surveil, or harm anyone, to fabricate records, or to circumvent another person's choices. Records are meant to reflect genuine, mutual consent. Misuse may result in termination.
8. **8. Intellectual property** — Safer Yes and its underlying methods are proprietary and protected by patent and other rights. All rights reserved. These terms grant you a personal, non-transferable licence to use the app — not to copy, reverse-engineer, or resell it.
9. **9. Disclaimers & liability** — The app is provided "as is," without warranty of any kind. To the fullest extent permitted by law, we are not liable for outcomes arising from your use of, or inability to use, the app. Nothing here limits rights that cannot be waived under applicable law.
10. **10. Changes & termination** — We may update these terms; we will ask you to re-accept material changes. You may stop using Safer Yes and delete your data at any time from Privacy & legal.

Cross-link card — `onClick={{ legalOpenPrivacy }}`; `background:#fff;
border:1.5px solid #E8EBE3;border-radius:14px;padding:13px 15px; flex align-items:center;
gap:10px; margin-top:4px`; icon `policy` 20px `#5E7B60`; text 13.5px w600 `#2C3229`
(**Read the Privacy Policy**); trailing `chevron_right` 20px `#AEB5A8`.

### 4.2 Privacy Policy (`legalIsPrivacy`)

Dark callout:
> Your intimate life is yours. Safer Yes is built to know as little as possible: processing happens on your phone, and there is no recording at all unless a safeword drops a session to yellow or red.

Sections:

1. **What we collect** — Your name and email (to identify your account and sign records), your birthdate, sex, orientation, and home state (used only for pregnancy-risk and legality logic), and the consent records you and a partner create together. That's it.
2. **Processing happens on-device** — Safeword listening and voice matching run entirely on your phone. Your microphone audio is never streamed to us or stored, and green sessions leave no recording of any kind.
3. **What a linked partner sees** — Only a partner you choose to link with can see your name, your sex and orientation, your ground rules and closeness signal, your birth-control and STI-conversation status, and records the two of you make. Your email, exact birthdate, and precise data are never shown to them or to anyone else, and nothing is ever public.
4. **The recording rule** — A short audio clip is sealed only when a safeword drops a session to yellow or red. It is end-to-end encrypted, signed by both phones, held for 30 days, and then auto-deleted unless you preserve it to report a crime or code violation.
5. **Encryption & sync** — Your database is encrypted on your device (SQLCipher). Records shared with a partner sync end-to-end encrypted; we cannot read their contents. Signing keys live in your phone's secure enclave and never leave it.
6. **Optional consents** — Anonymous research stats and crash reports are off unless you turn them on, and even then carry counts and technical logs only — never content, never identities. You can change these any time in Privacy & legal.
7. **Third parties** — Billing is handled by Apple or Google under their own privacy terms. If you choose to send a 911 text or trigger Neighbor 911, that information goes to emergency responders at your direction. We do not sell your data — ever.
8. **Your control & retention** — You can export everything, delete entries from a past partner, or delete your entire account and keys at any time from Privacy & legal. Deletion is permanent.
9. **Minors** — Safer Yes is not for anyone under 14. For users aged 14–17 we apply extra protections and encourage guardian involvement, and we do not knowingly collect more than the minimum described above.

Cross-link card — `onClick={{ legalOpenTos }}`; same style; icon `description` 20px
`#5E7B60`; text: **Read the Terms of Service**; trailing `chevron_right`.

---

## Appendix A — Icon inventory (Material Symbols Rounded, this range)

`arrow_back_ios_new`, `chevron_right`, `chevron_left`, `qr_code_2`, `smartphone`,
`verified_user` (FILL 1 in tiles/badges), `add_circle`, `link` (FILL 1), `cake`,
`graphic_eq`, `fingerprint`, `gavel`, `info`, `check_circle` (FILL 1), `key_off`,
`inventory_2`, `lock`, `notifications_off`, `vpn_lock`, `my_location`, `gps_fixed`,
`contact_emergency`, `emergency_share` (FILL 1), `sms`, `mark_chat_read` (FILL 1),
`door_open`, `volume_down`, `no_meals`, `group`, `shield_person` (FILL 1 in stand-down),
`groups`, `favorite` (FILL 1), `health_and_safety` (FILL 1), `record_voice_over` (FILL 1),
`front_hand` (FILL 1), `handshake` (FILL 1), `verified`, `shield` (FILL 1), `mic_off`,
`account_circle` (FILL 1), `phone_iphone`, `g_translate`, `mail`, `key`, `badge` (FILL 1),
`block`, `family_restroom` (FILL 1), `hearing` (FILL 1), `mic`, `bluetooth`,
`notifications`, `backspace`, `familiar_face_and_zone`, `radio_button_unchecked`,
`check_box`, `check_box_outline_blank`, `how_to_reg` (FILL 1), `download`,
`wifi_tethering`, `ios_share`, `radar` (animated `swAmbient 1.8s ease-in-out infinite`),
`policy`, `description`.

## Appendix B — Color inventory (this range)

Backgrounds: `#F5F6F0` (screen), `#fff` (cards), `#E7EEE4` (sage tint), `#EEF0E9`,
`#F4F7F1`, `#F1F3EC`, `#F2F3EE`, `#EDE3CF` (sand note), `#F4EAD4` (amber note),
`#F3EAD3` (yellow chip on), `#F6E5E1` / `#F6E1DC` (red notes), `#F9E9E5` (red button tint),
`#FBEDE9` (red nudge), `#FBEAE7` (red pill), `#F2E4E1` (disabled red button), `#26302A`
(legal callout), `#3A2422` (SOS tips screen), `#BE5747` (SOS alerted screen), `#3E5A43`
(stood-down screen), `#111` / `#1A1A1A` (store buttons), scrims `rgba(30,38,30,.55)` and
`rgba(30,38,30,.6)`.
Primary/action: `#5E7B60` (SP), `#55875D` (SGO), `#C2C8BC` (SDIS), `#E7EEE4` (SPT),
`#BE5747` (destructive/SOS), `#C79A4B` (Sam gold), `#4285F4` (Google).
Text: `#2C3229` (ink), `#3C4237`, `#3E4A3F`, `#5A6152`, `#6C7264`, `#848A7E`, `#9AA093`,
`#AEB5A8`, `#6C6249`, `#8A6A2C`, `#C1902F` (amber), `#A5412F`, `#9A5C50`, `#7A3A30`,
`#8A3F33`, `#7A4A42`, `#C08A80`, `#4A4636`, `#4C6650`, `#B5473A`.
SOS-tips accents: `#E8B4A6` (icons), `#8FCB97` (green accent), `rgba(255,255,255,.72/.85/.88)`.
Stood-down accents: `#B9E0BF`, `#EAF2EB`, `rgba(143,190,151,.25)`, `rgba(255,255,255,.1)`.
Misc: `#E8EBE3`, `#E1E5DB` (borders), `#E9C4BB`, `#DCC489`, `#E3B3AB` (chip/nudge borders),
`#D4D9CE`, `#CBD2C4`, `#B4BFAC`, `#8AA189` (progress/waveform), `#5E9B63`, `#E0A83E`,
`#C4584A` (traffic-light legend).
