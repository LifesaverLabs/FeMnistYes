# Design Spec 03 — Ground Rules, Birth Control (Five Nines), Journal Detail & Records

Source: `design/saferyes-mobile/Safer Yes App.dc.html`, lines 1532–2093 (markup) plus the
backing state/logic (lines ~4834–7112) for every binding referenced in that range.
This is a verbatim transcription for the Flutter rebuild — copy, colors, spacing, icons,
conditionals, state mutations, and demo data are all exact.

Conventions used below:
- Fonts: **Lora** (serif, display headings) and **Albert Sans** (sans, everything else; it is
  the app-wide default). Icons are **Material Symbols Rounded**; "FILL 1" means
  `font-variation-settings:'FILL' 1` (filled glyph).
- Named palette constants from the prototype JS:
  `SP = '#5E7B60'` (primary sage), `SPT = '#E7EEE4'` (primary tint), `SGRAY = '#9BA295'`,
  `SGO = '#55875D'` (go green), `SDIS = '#C2C8BC'` (disabled).
- `set({...})` in handlers is the prototype helper `const set = (patch) => () => this.setState(patch);`
- Screen background everywhere (unless stated): `#F5F6F0`. Bottom sheets use scrim
  `rgba(30,34,28,.5)` and a sheet panel `#F5F6F0` with `border-radius:26px 26px 0 0`.
- All screens are absolutely positioned overlays (`position:absolute; inset:0`) stacked by z-index.

---

## 1. Ground rules editor (`grOn`) — HTML 1532–1649

Overlay: `data-screen-label="Ground rules"`, background `#F5F6F0`, `z-index:14`, `overflow-y:auto`.
Visible when `grOn` (state flag `s.grOn`). Internally it has four mutually exclusive views driven
by `grView` (state `s.grView`, default `'edit'`):

- `grIsEdit` = `grView === 'edit'`
- `grIsSent` = `grView === 'sent'`
- `grIsInfoChoking` = `grView === 'infoChoking'`
- `grIsInfoAnal` = `grView === 'infoAnal'`

### 1.1 Edit view (`grIsEdit`, default true)

Container: `min-height:100%; padding:56px 24px 30px; display:flex; flex-direction:column; gap:13px`.

1. **Back row** — onClick `grClose`. Row: `display:flex; align-items:center; gap:6px; color:#5E7B60; font-size:14px; font-weight:600; cursor:pointer`. Icon `arrow_back_ios_new` at 18px, then text:
   > Back
2. **Title** — Lora, 26px, weight 500, `#2C3229`:
   > Ground rules
3. **Subtitle** — 13px, `#848A7E`, line-height 1.55:
   > Yours together, not one person's. Any change — adding or removing — only takes effect after Sam confirms it on their phone.
4. **Rules card** — `background:#fff; border-radius:20px; box-shadow:0 1px 4px rgba(44,50,41,.05); overflow:hidden`. For each rule `r` in `grEditList` (placeholder count 3), a row:
   `display:flex; gap:12px; align-items:center; padding:14px 16px; border-bottom:1px solid #EEF0E9`
   - Leading diamond bullet: `width:8px; height:8px; border-radius:2px; background:#5E7B60; transform:rotate(45deg); flex:none`
   - Rule text `{{ r.t }}`: `flex:1; font-size:14px; color:#2C3229`
   - Trailing delete icon `close` (20px, `#C2C8BC`, cursor pointer) — onClick `r.del`.
5. **Add-rule row** — `display:flex; gap:9px`:
   - `<input>` bound `value={{ grNew }}`, onChange `grNewChange`, placeholder:
     > Add a rule, in your own words

     Style: `flex:1; background:#fff; border:1.5px solid #E8EBE3; border-radius:14px; padding:12px 14px; font-family:'Albert Sans'; font-size:13.5px; color:#2C3229; outline:none`.
   - Add button — onClick `grAdd`: `display:grid; place-items:center; width:46px; background:#5E7B60; border-radius:14px`, icon `add` 22px white.
6. **Suggestions section**:
   - Label (12px, weight 700, `#848A7E`, letter-spacing .06em, uppercase, margin-bottom 8px):
     > Rules other couples use
   - Chip wrap: `display:flex; flex-wrap:wrap; gap:8px`. For each `sg` in `grSuggList` (placeholder count 4), chip onClick `sg.tap`:
     `display:flex; align-items:center; gap:6px; font-size:12.5px; font-weight:600; color:#5E7B60; background:#E7EEE4; border-radius:12px; padding:8px 13px; cursor:pointer` containing `{{ sg.t }}`.
     - If `sg.hasInfo` (default false): trailing icon `info` (16px, `#8A6A2C`) — onClick `sg.info` (calls `e.stopPropagation()` so the chip-tap doesn't also fire).
7. **Tip line** — 11.5px, `#848A7E`, line-height 1.5:
   > Keep them short and sayable — a rule you can quote out loud at midnight is a rule that works.
8. Flexible spacer (`flex:1`).
9. **Primary button** — onClick `grSend`: centered, 14.5px, weight 700, white text, `background:{{ grSendBg }}` (SP `#5E7B60` when `grDirty`, else SDIS `#C2C8BC`), `border-radius:16px; padding:14px`:
   > Send changes to Sam

### 1.2 Sent view (`grIsSent`)

Container: `min-height:100%; padding:56px 26px 30px; flex column; gap:15px; text-align:center`.

1. Spacer (`flex:1`).
2. Icon disc: 80×80, circle, `background:#E7EEE4`, centered; icon `send` 36px `#5E7B60` FILL 1.
3. Title — Lora 25px weight 500 `#2C3229`:
   > Sent to Sam
4. Body — 13.5px `#848A7E` line-height 1.6, `padding:0 6px`:
   > The current rules stay in force until Sam confirms on their phone. Rules are a two-signature document — neither of you can change them alone.
5. Spacer (`flex:1`).
6. **Demo block** — `border-top:1px dashed #D4D9CE; padding-top:12px`:
   - Label: 10px weight 700 `#AEB5A8` letter-spacing .08em uppercase, margin-bottom 8px:
     > Demo
   - Outline button — onClick `grSamConfirm`: centered, 13.5px weight 700 `#5E7B60`, `border:1.5px solid #5E7B60; border-radius:16px; padding:12px`:
     > Simulate Sam confirming
7. Text button — onClick `grClose`: centered, 13px weight 600 `#848A7E`, padding 4px:
   > Close — Sam can confirm later

### 1.3 "Why no choking" info view (`grIsInfoChoking`) — `data-screen-label="Why no choking"`

Container: `min-height:100%; padding:56px 24px 34px; flex column; gap:14px`.

1. Back row — onClick `grInfoBack` (same style as 1.1 back row), icon `arrow_back_ios_new` 18px, text:
   > Ground rules
2. Header row — `display:flex; align-items:center; gap:11px`:
   - Disc 46×46 circle `background:#F2E1DD`, icon `do_not_disturb_on` 24px `#BE5747` FILL 1.
   - Title — Lora 24px weight 500 `#2C3229` line-height 1.15:
     > Why choking is always a no
3. Lede — 14.5px `#3C4237` line-height 1.62:
   > Choking — any pressure on the neck — is the single most dangerous thing people do in bed, and the app treats it as a hard line, not a preference.
4. **Reasons card** — `background:#fff; border-radius:18px; padding:4px 18px; box-shadow:0 1px 4px rgba(44,50,41,.05)`. Three rows, each `display:flex; gap:13px; align-items:flex-start; padding:14px 0`, first two with `border-bottom:1px solid #EEF0E9`. Row icons are 21px `#BE5747`, `margin-top:1px`. Titles: 14px weight 600 `#2C3229` margin-bottom 2px. Bodies: 13px `#6C7264` line-height 1.55.
   - Icon `timer` — **It can kill in seconds, not minutes**
     > Enough pressure to close the blood vessels in the neck can cause blackout in about ten seconds and death within minutes — with no reliable warning in the moment.
   - Icon `visibility_off` — **The damage is often invisible**
     > Strangulation can injure the airway, blood vessels, and brain with no marks on the skin. Harm — including a stroke — can arrive hours or days later.
   - Icon `block` — **Consent can't make it safe**
     > Unlike other limits, this isn't a matter of taste. There's no technique that makes pressure on the neck reliably safe, so Safer Yes recommends every couple rule it out.
5. Footnote — 12px `#848A7E` line-height 1.55, `padding:0 2px`:
   > If choking is something you're drawn to, that's worth talking through with a knowledgeable clinician or educator — not improvising in the moment.
6. Spacer `flex:1; min-height:8px`.
7. Primary button — onClick `grAddChoking`: centered, 14.5px weight 700 white on `#5E7B60`, radius 16px, padding 14px:
   > Add “No choking” to our rules
8. Text button — onClick `grInfoBack`: centered 13px weight 600 `#848A7E` padding 2px:
   > Back

### 1.4 "Why we suggest no anal" info view (`grIsInfoAnal`) — `data-screen-label="Why we suggest no anal"`

Identical layout skeleton to 1.3, with these differences: header disc `background:#EFE6D6`, icon `info` 24px `#8A6A2C` FILL 1; card row icons are `#8A6A2C`.

1. Back row — onClick `grInfoBack`:
   > Ground rules
2. Title — Lora 24px weight 500:
   > Why we suggest ruling out anal
3. Lede — 14.5px `#3C4237` lh 1.62:
   > This one is a strong recommendation, not an absolute — the choice is yours. Here's the reasoning behind offering it, especially for different-sex couples.
4. Reasons card (same card styles as 1.3):
   - Icon `sentiment_stressed` — **It's frequently painful**
     > The area has no natural lubrication and a tight ring of muscle, so for many people — especially without a lot of preparation — it ranges from uncomfortable to genuinely painful.
   - Icon `wc` — **The upside isn't symmetrical**
     > For men the prostate can make it pleasurable. Women don't have a prostate, so for a woman with a male partner there's real potential for pain without the corresponding source of pleasure — the risk and reward don't balance.
   - Icon `health_and_safety` — **Higher physical risk**
     > Delicate tissue tears more easily, which raises the chance of injury and of passing STIs. If you do choose it, going slow, using plenty of lubricant, and a condom all matter.
5. Footnote — 12px `#848A7E`:
   > Bodies and preferences differ. If you both want it and it feels good, that's your call — this rule is here so no one feels pushed into it.
6. Spacer; then primary button — onClick `grAddAnal`:
   > Add “No anal sex” to our rules
7. Text button — onClick `grInfoBack`:
   > Back

### 1.5 Ground rules — state & logic (verbatim, HTML 6633–6687)

```js
// Ground rules — two-signature document; edits only land after Sam confirms
const GR_DEF = ['Condoms, every time', 'Check in before anything new', '“Yellow” means pause, no questions'];
const grRules = s.grRules || GR_DEF;
const grStamp = s.grStamp || 'May 12';
vals.grRowSub = s.grAwait
  ? 'Change sent — waiting for Sam'
  : grRules.length + ' rules · confirmed ' + grStamp;
vals.grFlowSub = grRules.length + ' of them, as you agreed on ' + grStamp + '.';
vals.grList = grRules.map((t) => ({ t }));
vals.grEditList = grRules.map((t, i) => ({
  t,
  del: () => this.setState((p) => ({ grRules: (p.grRules || GR_DEF).filter((_, j) => j !== i), grDirty: true })),
}));
vals.grOn = !!s.grOn;
vals.grOpen2 = set({ grOn: true, grView: 'edit' });
vals.grClose = () => this.setState((p) => ({ grOn: false, grNew: '', grAwait: p.grView === 'sent' ? true : p.grAwait, grView: 'edit' }));
const grView = s.grView || 'edit';
vals.grIsEdit = grView === 'edit';
vals.grIsSent = grView === 'sent';
vals.grNew = s.grNew || '';
vals.grNewChange = (e) => this.setState({ grNew: e.target.value });
vals.grAdd = () => {
  const t = (this.state.grNew || '').trim();
  if (!t) return;
  this.setState((p) => ({ grRules: (p.grRules || GR_DEF).concat(t), grNew: '', grDirty: true }));
};
// Suggestions are sex-pair aware: "No choking" for every couple;
// "No anal sex" offered to different-sex (female+male) pairings.
const grMySex = s.mySex || 'female';
const grSamSex = s.samSex || 'male';
const grDiffSex = (grMySex === 'female' && grSamSex === 'male') || (grMySex === 'male' && grSamSex === 'female');
const GR_SUGG = ['No choking']
  .concat(grDiffSex ? ['No anal sex'] : [])
  .concat(['Phones stay out of reach', 'No photos, ever', 'Nothing new without a sober yes']);
const grAddRule = (sg) => this.setState((p) => {
  const cur = p.grRules || GR_DEF;
  return cur.includes(sg) ? { grView: 'edit' } : { grRules: cur.concat(sg), grDirty: true, grView: 'edit' };
});
vals.grSuggList = GR_SUGG.map((sg) => ({
  t: sg,
  hasInfo: sg === 'No choking' || sg === 'No anal sex',
  info: (e) => {
    if (e && e.stopPropagation) e.stopPropagation();
    this.setState({ grView: sg === 'No choking' ? 'infoChoking' : 'infoAnal' });
  },
  tap: () => grAddRule(sg),
}));
vals.grIsInfoChoking = grView === 'infoChoking';
vals.grIsInfoAnal = grView === 'infoAnal';
vals.grInfoBack = set({ grView: 'edit' });
vals.grAddChoking = () => grAddRule('No choking');
vals.grAddAnal = () => grAddRule('No anal sex');
vals.grSendBg = s.grDirty ? SP : SDIS;
vals.grSend = () => { if (this.state.grDirty) this.setState({ grView: 'sent' }); };
vals.grSamConfirm = set({ grOn: false, grView: 'edit', grDirty: false, grAwait: false, grStamp: 'today', grNew: '' });
```

**Demo data**: default rules are the 3 in `GR_DEF` above; last confirmed stamp "May 12".
Suggestion chips for the demo female+male pairing: `No choking` (info), `No anal sex` (info),
`Phones stay out of reach`, `No photos, ever`, `Nothing new without a sober yes`.
Behavioral notes: adding an already-present suggestion just returns to edit view without duplicating;
closing after "sent" sets `grAwait:true` (elsewhere renders "Change sent — waiting for Sam");
simulating Sam's confirm resets dirty/await and sets the stamp to `'today'`.

---

## 2. Fresh re-sign before a prepped start (`fresh3`) — HTML 1651–1666

Overlay: `data-screen-label="Fresh re-sign"`, background `#F5F6F0`, `z-index:13`,
`flex column; gap:14px; padding:52px 24px 30px; text-align:center`. Shown when `s.fresh3`
(set by `prep3Begin = set({ fresh3: true })`).

1. Spacer `flex:1`.
2. Icon disc: 76×76 circle `#E7EEE4`, centered; icon `fingerprint` 34px `#5E7B60` FILL 1.
3. Title — Lora 24px weight 500 `#2C3229`:
   > Still clear?
4. Body — 13.5px `#848A7E` lh 1.55:
   > It's been a while since you prepped. One fresh signature confirms nobody's had alcohol or drugs since — then listening begins.
5. Spacer `flex:1`.
6. Primary button — onClick `prep3FreshSign`: centered flex row (gap 8px), 14.5px weight 700 white on `#5E7B60`, radius 16px, padding 14px, leading icon `fingerprint` 20px:
   > Re-sign — Face ID / fingerprint
7. Text button — onClick `prep3NotTonight`: 13px weight 600 `#848A7E` padding 6px:
   > Not tonight after all

State mutations (verbatim, HTML 5402–5409):

```js
vals.fresh3 = !!s.fresh3;
vals.prep3Begin = set({ fresh3: true });
vals.prep3FreshSign = () => this.setState((p) => ({ fresh3: false, prep3: false, session: true, sessionKind: 'Prepped earlier · re-signed just now', ...this._armAt(p) }));
vals.prep3NotTonight = set({ fresh3: false, prep3: false });
```

Re-signing launches a live session with `sessionKind` = "Prepped earlier · re-signed just now"
(`_armAt` stamps the session start time — defined outside this spec's range).

---

## 3. Birth control — Five Nines (`detailBC`) — HTML 1668–1777

Overlay: `data-screen-label="Birth control Five Nines"`, background `#F5F6F0`, `z-index:11`,
`overflow-y:auto`. Inner: `padding:56px 24px 40px; flex column; gap:14px`.

### 3.1 Header

1. Back row — onClick `closeBC` (standard back-row style), icon `arrow_back_ios_new` 18px:
   > Partner
2. Title — Lora 26px weight 500 `#2C3229`:
   > Birth control

   Subtitle — 13px `#848A7E` margin-top 3px lh 1.5:
   > Layers multiply. Two good layers beat one perfect one — aim for five nines of care.

### 3.2 Mode segmented control

Container: `display:flex; background:#E7EEE4; border-radius:14px; padding:3px`. Three equal
segments, each: `flex:1; text-align:center; font-size:12.5px; font-weight:700; border-radius:11px; padding:8px 0`.
Selected segment: background SP `#5E7B60`, color `#fff`; unselected: background `transparent`, color `#848A7E`.

| Segment | onClick | Label |
|---|---|---|
| `modePreventTap` | `set({ bcMode: 'prevent' })` | Preventing |
| `modeTtcTap` | `set({ bcMode: 'ttc' })` | Trying |
| `modeNaTap` | `set({ bcMode: 'na' })` | Doesn't apply |

`bcMode` defaults to `'prevent'` (initial state: `detailBC:false, bcSel:[], bcMode:'prevent'`).

### 3.3 Auto-complete banner (`bcAuto`, default false)

Shown when the pairing's sexes carry no pregnancy risk (`bcAuto = !pregRisk(mySex, samSex)`,
`pregRisk = (a,b) => (a==='female'&&b==='male')||(a==='male'&&b==='female')`; demo default
female+male so banner is hidden). `background:#E7EEE4; border-radius:16px; padding:12px 15px; flex row gap:10px align-center`;
icon `check_circle` 20px `#55875D` FILL 1; text 12.5px `#3E4A3F` lh 1.5:
> Based on the sexes on your two profiles, pregnancy isn't a risk for this pairing — this topic completed itself. If that's not right, fix it in Profile → Account.

### 3.4 Preventing view (`bcPrevent`, default true)

**Dark stats card** — `background:#26302A; border-radius:20px; padding:18px`:
- Top row (`flex; align-items:baseline; justify-content:space-between`):
  - Label 12px weight 700 `#AEB5A8` letter-spacing .06em uppercase:
    > Together, over 12 years
  - Nines label `{{ bcNinesLabel }}` — 13px weight 700, color `{{ bcNinesColorG }}` (`#8FBE97` when nines ≥ 5, else `#AFC8B2`).
- Number row (margin-top 8px, baseline, gap 8px):
  - `{{ bcPer10k }}` — Lora 34px `#fff`
  - caption 12.5px `#AEB5A8`:
    > surprises per 10,000 couples · {{ bcReliability }} reliable
- Meter track: `height:7px; border-radius:4px; background:rgba(255,255,255,.14); margin-top:12px; overflow:hidden`;
  fill: `width:{{ bcMeterW }}; height:100%; border-radius:4px; background:{{ bcMeterColorG }}; transition:width .3s`
  (fill color SGO `#55875D` when nines ≥ 5, else `#8FBE97`).
- Scale row under meter (space-between, margin-top 5px), 10px labels `#848A7E`:
  `0` `9` `99` `999` `9999` and final `99999` in weight 700 `#8FBE97`.
- Verdict `{{ bcVerdict }}` — 12.5px `#CBD4C9` margin-top 10px lh 1.5.

**Method groups** — each group has a section label (12px, weight 700, `#848A7E`,
letter-spacing .06em, uppercase, `margin:2px 2px -6px`) followed by a two-card row
(`display:flex; gap:10px`). Each method card: `flex:1; border-radius:16px; padding:12px 14px; cursor:pointer;`
`background:{{ m<Id>BgG }}` (SPT `#E7EEE4` selected / `#fff` unselected);
`border:1.5px solid {{ m<Id>BorderG }}` (SP `#5E7B60` selected / `#E8EBE3` unselected).
Card contents: icon 19px FILL 1, color `{{ m<Id>ColorG }}` (SP selected / SDIS `#C2C8BC` unselected),
glyph `{{ m<Id>Icon }}` (`check_circle` selected / `add_circle` unselected);
name 13.5px weight 600 `#2C3229` margin-top 4px; rate line 11px `#848A7E`.

| Section label | Card (onClick) | Name | Rate line |
|---|---|---|---|
| Hormonal — pick one | `mImplantTap` | Implant | 10 per 10k / yr |
| | `mPillTap` | Pill / ring / patch | 700 per 10k / yr |
| IUD — pick one | `mIudhTap` | Hormonal IUD | 20 per 10k / yr |
| | `mIudcTap` | Copper IUD | 80 per 10k / yr |
| Barrier &amp; cycle awareness | `mCondomTap` | Condoms | 1,300 per 10k / yr |
| | `mRingTap` | Smart ring + tracking | 200 per 10k / yr |
| Extra layers — up to two | `mWithdrawalTap` | Withdrawal | 2,000 per 10k / yr |
| | `mSpermicideTap` | Spermicide | 2,800 per 10k / yr |

(Note: the card label is "Smart ring + tracking" but the METHODS data label — used in the saved
summary string — is "Smart ring + cycle tracking".)

Footnote — 11.5px `#848A7E` lh 1.5 `padding:0 2px`:
> Rates are typical-use failures per 10,000 couples per year. Independent layers multiply: condoms alone are 87% reliable over a year — condoms + hormonal IUD are 99.997%.

### 3.5 Trying view (`bcTtc`)

Card `background:#E7EEE4; border-radius:20px; padding:18px`:
- Title — Lora 18px `#33502F`:
  > Trying to conceive
- Body — 13px `#4A5D44` margin-top 6px lh 1.55:
  > Wonderful. Safer Yes swaps prevention check-ins for cycle care — fertile-window awareness, and gentle reminders that consent matters just as much when you're trying.

### 3.6 Doesn't-apply view (`bcNa`)

Card `background:#EDE3CF; border-radius:20px; padding:18px`:
- Title — Lora 18px `#4A4636`:
  > Doesn't apply to us
- Body — 13px `#4A4636` margin-top 6px lh 1.55:
  > Pregnancy isn't a concern for your pairing. This topic completes automatically — you can change it anytime if things change.

### 3.7 Save button

onClick `saveBC` — `margin-top:4px; text-align:center; font-size:15px; font-weight:700; color:#fff; background:{{ bcSaveBgG }}; border-radius:18px; padding:15px`:
> Save our plan

Enabled color SP `#5E7B60` when `mode !== 'prevent' || selFs.length > 0`, else SDIS `#C2C8BC`.

### 3.8 Birth control — state & math (verbatim, HTML 4909–5023)

```js
vals.detailBC = s.detailBC;
vals.openBC = set({ detailBC: true });
vals.closeBC = set({ detailBC: false });
const METHODS = [
  { id: 'implant', group: 'hormonal', label: 'Implant', f: 10 },
  { id: 'pill', group: 'hormonal', label: 'Pill / ring / patch', f: 700 },
  { id: 'iudh', group: 'iud', label: 'Hormonal IUD', f: 20 },
  { id: 'iudc', group: 'iud', label: 'Copper IUD', f: 80 },
  { id: 'condom', group: 'barrier', label: 'Condoms', f: 1300 },
  { id: 'ring', group: 'fam', label: 'Smart ring + cycle tracking', f: 200 },
  { id: 'withdrawal', group: 'supp', label: 'Withdrawal', f: 2000 },
  { id: 'spermicide', group: 'supp', label: 'Spermicide', f: 2800 },
];
const bcSel = s.bcSel || [];
for (const m of METHODS) {
  const on = bcSel.includes(m.id);
  const K = cap(m.id);
  vals['m' + K + 'BorderG'] = on ? SP : '#E8EBE3';
  vals['m' + K + 'BgG'] = on ? SPT : '#fff';
  vals['m' + K + 'ColorG'] = on ? SP : SDIS;
  vals['m' + K + 'Icon'] = on ? 'check_circle' : 'add_circle';
  vals['m' + K + 'Tap'] = () => {
    this.setState((p) => {
      let sel = (p.bcSel || []).slice();
      if (sel.includes(m.id)) return { bcSel: sel.filter((x) => x !== m.id) };
      if (m.group === 'supp') {
        const supp = sel.filter((x) => METHODS.find((mm) => mm.id === x).group === 'supp');
        if (supp.length >= 2) sel = sel.filter((x) => x !== supp[0]);
      } else {
        sel = sel.filter((x) => METHODS.find((mm) => mm.id === x).group !== m.group);
      }
      if (m.id === 'iudh') sel = sel.filter((x) => METHODS.find((mm) => mm.id === x).group !== 'hormonal');
      if (m.group === 'hormonal') sel = sel.filter((x) => x !== 'iudh');
      return { bcSel: sel.concat(m.id) };
    });
  };
}
const mode = s.bcMode || 'prevent';
for (const k of ['prevent', 'ttc', 'na']) {
  vals['mode' + cap(k) + 'BgG'] = mode === k ? SP : 'transparent';
  vals['mode' + cap(k) + 'ColorG'] = mode === k ? '#fff' : '#848A7E';
  vals['mode' + cap(k) + 'Tap'] = set({ bcMode: k });
}
vals.bcPrevent = mode === 'prevent';
vals.bcTtc = mode === 'ttc';
vals.bcNa = mode === 'na';
// Five Nines math: annual failure = product of per-method fractions;
// f12 = 1-(1-f)^12; five nines = <1 surprise per 10,000 over 12 years.
const selFs = METHODS.filter((m) => bcSel.includes(m.id)).map((m) => m.f / 10000);
const fAnnual = selFs.length === 0 ? 0.85 : selFs.reduce((a, f) => a * f, 1);
const f12 = 1 - Math.pow(1 - Math.min(fAnnual, 0.9999), 12);
const per10k = f12 * 10000;
const nines = f12 > 0 ? Math.max(0, Math.floor(-Math.log10(f12))) : 7;
vals.bcPer10k = per10k < 1 ? '<1' : Math.round(per10k).toLocaleString();
vals.bcReliability = (100 - f12 * 100).toFixed(Math.max(2, Math.min(nines + 1, 5))) + '%';
const nineNames = ['No nines yet', 'One nine', 'Two nines', 'Three nines', 'Four nines'];
vals.bcNinesLabel = nines >= 5 ? 'Five nines ★' : nineNames[Math.min(nines, 4)];
vals.bcMeterW = Math.min(nines, 5) / 5 * 100 + '%';
vals.bcNinesColorG = nines >= 5 ? '#8FBE97' : '#AFC8B2';
vals.bcMeterColorG = nines >= 5 ? SGO : '#8FBE97';
vals.bcSaveBgG = (mode !== 'prevent' || selFs.length > 0) ? SP : SDIS;
vals.bcVerdict = selFs.length === 0
  ? 'No layers yet. With no method, typical couples see ~8,500 pregnancies per 10,000 in a year.'
  : nines >= 5
    ? 'Five nines of care — fewer than 1 surprise per 10,000 couples over 12 years.'
    : 'Layers multiply. Add another independent layer to climb toward five nines.';
vals.saveBC = () => {
  const st = this.state;
  const md = st.bcMode || 'prevent';
  const sel2 = (st.bcSel || []);
  if (md === 'ttc') this.setState({ detailBC: false, bcDone: true, bcSummary: 'Trying to conceive — cycle care instead of prevention' });
  else if (md === 'na') this.setState({ detailBC: false, bcDone: true, bcSummary: "Doesn't apply to us" });
  else if (sel2.length) {
    const labs = METHODS.filter((m) => sel2.includes(m.id)).map((m) => m.label);
    this.setState({ detailBC: false, bcDone: true, bcSummary: labs.join(' + ') + ' · ' + (nines >= 5 ? 'five nines ★' : (100 - f12 * 100).toFixed(2) + '% together') });
  } else this.setState({ detailBC: false });
};
vals.bcDone = s.bcDone;
vals.bcSummary = s.bcSummary || '';

// Orientation- and sex-aware birth control. Orientation is identity;
// what actually decides pregnancy risk is the SEXES of the two
// profiles in the pairing — so a bisexual user gets the birth-control
// topic with one partner and not with another, automatically.
const orient = s.orient || 'straight';
// ... (orStraight/orGay/orLesbian/orBi chips — Profile screen, out of this range)
const mySex = s.mySex || 'female';
const samSex = s.samSex || 'male';
const pregRisk = (a, b) => (a === 'female' && b === 'male') || (a === 'male' && b === 'female');
// sxFemale/sxMale + psFemale/psMale taps set mySex/samSex and recompute
// bcMode: pregRisk(...) ? 'prevent' : 'na'
const bcAuto = !pregRisk(mySex, samSex);
vals.bcAuto = bcAuto;
vals.bcAutoRow = bcAuto && !s.bcDone;
vals.bcNotDone = !s.bcDone && !bcAuto;
```

**Selection rules to replicate**: tapping a selected card deselects it. Non-`supp` groups are
radio-style (selecting replaces any same-group selection). `supp` (extra layers) allows two;
adding a third evicts the oldest. Hormonal IUD and the hormonal group are mutually exclusive
in both directions. **Demo defaults**: mode `prevent`, no selections → card shows
`8,500` surprises per 10k over 12 years… actually with no layers `fAnnual = 0.85`,
`f12 ≈ 1` → per10k ≈ **10,000**, label "No nines yet", verdict "No layers yet. …".

---

## 4. Journal entry detail (`jdOpen2`) — HTML 1779–1909

Overlay: `data-screen-label="Journal detail"`, `#F5F6F0`, `z-index:13`, `overflow-y:auto`.
Inner: `min-height:100%; padding:56px 24px 30px; flex column; gap:13px`.

Driven by `s.jd` (`''` closed, `'yellow'`, or `'clear'`):

```js
const jd = s.jd || '';
vals.jdOpen2 = !!jd;
vals.jdIsYellow = jd === 'yellow';
vals.jdIsClear = jd === 'clear';
vals.jdOpenClear = set({ jd: 'clear' });
vals.jdOpenYellow = set({ jd: 'yellow' });
vals.jdClose = set({ jd: '' });
```

Back row — onClick `jdClose` (standard style), icon `arrow_back_ios_new` 18px:
> Journal

### 4.1 Yellow entry variant (`jdIsYellow`, placeholder default true)

**Header row** (`flex; align-items:baseline; justify-content:space-between`):
- Title — Lora 24px weight 500 `#2C3229`:
  > Sun, Jun 22 · with Sam
- Pill — 11px weight 700 `#C1902F` on `#F3EAD3`, radius 10px, padding 3px 9px:
  > Practice

**Final score card** — `#fff; border-radius:20px; padding:16px 18px; shadow 0 1px 4px rgba(44,50,41,.05)`:
- Header row: label "Final score" (12px weight 700 `#848A7E` ls .06em uppercase) vs grade — Lora 30px `#C1902F`:
  > A−
- Divider `height:1px; background:#EEF0E9; margin:11px 0`.
- Three rows (`flex space-between; padding:4px 0`; left 13px `#2C3229`; right 13px weight 700):
  | Left | Right (color) |
  |---|---|
  | Check-in | A+ · signed on both phones (`#55875D`) |
  | Session | A− · one yellow, recovered (`#C1902F`) |
  | Morning after | You A · Sam A (`#55875D`) |

**Timeline card** — same card style; label "Timeline" (same label style, margin-bottom 10px).
Rows: `flex; gap:11px; padding:4px 0`; time 12px `#848A7E` width 64px flex:none; event 13px `#2C3229`.
The yellow row's time is `#C1902F` weight 700.
| Time | Event |
|---|---|
| 10:41 PM | Standard check-in started |
| 10:43 PM | Both green · listening began |
| **11:12 PM** | “Yellow” — Jess · paused, cooled down 4 min |
| 11:16 PM | Resumed after check-in · both green |
| 11:58 PM | Ended together |

**Sealed clip card** — `background:#F3EAD3; border-radius:18px; padding:14px 16px`:
- Header row (flex gap 9px align-center): icon `mic` 20px `#8A6A2C` FILL 1; then:
  - 13.5px weight 700 `#4A4636`:
    > 30-sec clip from the yellow
  - 11.5px `#8A6A2C` margin-top 1px:
    > Sealed &amp; encrypted · auto-deletes Jul 22
- **Replay row** (`clipReplayable` = `clipState !== 'gone'`, default true) — onClick `clipPlayOpen`:
  `flex row gap:10px; margin-top:11px; background:#fff; border-radius:12px; padding:10px 12px`:
  - Play disc 32×32 circle `#8A6A2C`, icon `play_arrow` 19px white FILL 1.
  - Text: 13px weight 700 `#4A4636`:
    > Play the sealed clip

    sub 11px `#8A6A2C`: `{{ clipPlayLine }}` — `'For your eyes — or a trusted professional’s'`
    when `clipPlays === 0`, else `'Opened ' + clipPlays + '× · Sam notified each time'`.
  - Trailing `chevron_right` 18px `#B99B57`.
- **Clip state row** — exactly one of four (`clipState`: `idle | kept | delSent | gone`, default `idle`):
  - `clipIdle` (default): two buttons `flex gap:9px; margin-top:11px`, each `flex:1; text-align:center; font-size:12.5px; font-weight:700; border-radius:12px; padding:10px; background:#fff`:
    - onClick `clipKeep` (`#4A4636`): **Keep past Jul 22**
    - onClick `clipDelStart` (`#BE5747`): **Delete now**
  - `clipKept`: same two-button row; left is a static status chip `background:#F0E6CE; color:#4A4636`: **Kept — no auto-delete**; right onClick `clipDelStart` (`#BE5747`, `#fff` bg): **Delete**
  - `clipDelSent`: white rounded box (`margin-top:11px; padding:11px 13px; border-radius:12px`):
    - Row: icon `hourglass_top` 19px `#8A6A2C` + 12px `#6C7264`:
      > Delete requested — waiting for Sam to confirm.
    - Demo button — onClick `clipSamConfirm`: centered 11.5px weight 700 `#8A6A2C`, `border:1px solid #E0CFA6; border-radius:10px; padding:8px; margin-top:9px`:
      > Demo · simulate Sam confirming
  - `clipGone`: white rounded box, row: icon `delete_forever` 19px `#6C7264` + 12px `#6C7264`:
    > Deleted on both phones — nothing remains.
- Footer note — 10.5px `#8A6A2C` margin-top 8px lh 1.45:
  > Deleting needs both of you — either can start it, the other confirms on their phone.

### 4.2 Clear entry variant (`jdIsClear`)

**Header row**: title Lora 24px weight 500:
> Sat, Jun 28 · with Sam

Pill — 11px weight 700 `#5E7B60` on `#E7EEE4`:
> Standard

**Final score card** (same styles), grade Lora 30px `#55875D`:
> A+

| Left | Right (all `#55875D`) |
|---|---|
| Check-in | A+ · signed on both phones |
| Session | A++ · two ovations |
| Morning after | You A+ · Sam A+ |

**Timeline card**:
| Time | Event |
|---|---|
| 9:02 PM | Standard check-in started |
| 9:04 PM | Both green · listening began |
| 10:37 PM | Ended together |

**Nothing-recorded row** — centered flex (gap 8px, padding 2px): 8×8 dot circle `#55875D`,
then 12.5px `#848A7E`:
> Nothing was recorded — no yellows, no reds, no clips

### 4.3 Private-note section (both variants)

- **Note card** (`jdHasNote` — true when the current entry's note text is non-empty; the demo seed
  gives the *yellow* entry a note, the clear entry none) — onClick `jnOpen`:
  `#fff; border-radius:18px; padding:14px 16px; shadow`:
  - Header row space-between (margin-bottom 6px): label 11px weight 700 `#848A7E` ls .06em uppercase:
    > Your private note

    trailing icon `edit` 17px `#AEB5A8`.
  - Body `{{ jdNoteText }}` — 13.5px `#3C4237` lh 1.55, `white-space:pre-wrap`.
  - Meta row — 10.5px `#AEB5A8` margin-top 9px, flex gap 5px, icon `schedule` 13px, text `{{ jdNoteMeta }}`
    = `'Written ' + fmtTs(createdAt)` plus `' · last edited ' + fmtTs(updatedAt)` when edited.
    Demo: **Written Jun 22, 11:41 PM · last edited Jun 24, 8:06 AM**.
- **Version-history row** (`jdNoteHasRevs`) — onClick `jnRevOpen`:
  `flex row gap:9px; #fff; border-radius:14px; padding:11px 14px; shadow`:
  icon `history` 18px `#8A6A2C`; label `{{ jdNoteRevLabel }}` 12.5px weight 600 `#5C5340`;
  trailing `chevron_right` 18px `#B99B57`.
  - Label when a note exists: `'Version history · N earlier version(s)'` (demo: **Version history · 2 earlier versions**).
  - Label when the note was deleted: `'A deleted note’s N earlier version(s) is/are still sealed here'`.
- **Add/edit row** (always shown) — onClick `jnOpen`: `background:#E7EEE4; border-radius:18px; padding:13px 16px; flex row gap:10px`;
  icon `edit_note` 20px `#5E7B60`; label 13px weight 600 `#5E7B60` = `{{ jdNoteRowLabel }}`:
  - With note: > Edit your private note
  - Without: > Add a private note — only you ever see it
- **Shared banner** (`jdShared` = entry is with Sam and Sam not bulk-deleted; placeholder default true) —
  `flex gap:9px align-start; background:#EDF1EA; border-radius:14px; padding:12px 14px; margin-top:2px`;
  icon `sync_alt` 18px `#5E7B60`; text 11.5px `#4A5A44` lh 1.5:
  > This session's record is **shared and reconciled with Sam** — you both hold an identical copy. Your private note above is the exception: it's never shared.

  ("shared and reconciled with Sam" is bold `<b>`.)
- Spacer `flex:1`; footer — 10.5px `#AEB5A8` centered lh 1.5:
  > Entry sealed with cryptographic hashes · tamper-evident · on this phone only

### 4.4 Journal demo data model (verbatim, HTML 5850–5859)

```js
const jDeleted = s.jDelPartners || [];
const allJ = [
  { id: 'j1', partner: 'Sam', month: 'June 2026', date: 'Sat, Jun 28', kind: 'Standard', kindColor: '#5E7B60', kindBg: '#E7EEE4', dots: ['#55875D', '#55875D', '#55875D'], statusColor: '#55875D', statusText: 'All clear', statusNote: '· nothing recorded', jd: 'clear' },
  { id: 'j2', partner: 'Sam', month: 'June 2026', date: 'Sun, Jun 22', kind: 'Practice', kindColor: '#C1902F', kindBg: '#F3EAD3', dots: ['#55875D', '#C1902F', '#55875D'], statusColor: '#C1902F', statusText: 'One yellow', statusNote: '· 30-sec clip saved, deletes Jul 22', jd: 'yellow' },
  { id: 'j3', partner: 'Alex', month: 'January 2026', date: 'Sat, Jan 18', kind: 'Standard', kindColor: '#5E7B60', kindBg: '#E7EEE4', dots: ['#55875D', '#55875D', '#55875D'], statusColor: '#55875D', statusText: 'All clear', statusNote: '· nothing recorded', jd: 'clear' },
  { id: 'j4', partner: 'Alex', month: 'December 2025', date: 'Fri, Dec 20', kind: 'Standard', kindColor: '#5E7B60', kindBg: '#E7EEE4', dots: ['#55875D', '#55875D', '#55875D'], statusColor: '#55875D', statusText: 'All clear', statusNote: '· nothing recorded', jd: 'clear' },
  { id: 'j5', partner: 'Alex', month: 'December 2025', date: 'Sun, Dec 7', kind: 'Practice', kindColor: '#C1902F', kindBg: '#F3EAD3', dots: ['#55875D', '#C1902F', '#55875D'], statusColor: '#C1902F', statusText: 'One yellow', statusNote: '· clip already expired', jd: 'yellow' },
];
const jCountOf = (n) => allJ.filter((e) => e.partner === n).length;
const jLabelOf = (n) => { const c = jCountOf(n); return c + (c === 1 ? ' entry' : ' entries'); };
```

---

## 5. Private note composer (`jnOn`) — HTML 1911–1932

Overlay inside journal detail: `data-screen-label="Private note"`, `#F5F6F0`, `z-index:16`,
`flex column; padding:56px 24px 26px; gap:14px`.

1. **Top bar** (space-between):
   - Left — onClick `jnClose` (standard back-row style), icon `arrow_back_ios_new` 18px:
     > Cancel
   - Right — onClick `jnSave`: 14px weight 700 white, `background:{{ jnSaveBg }}` (SP when the draft
     trims non-empty, else SDIS), `border-radius:12px; padding:8px 16px`:
     > Save
2. **Title** — Lora 24px weight 500 `#2C3229`:
   > A private note
3. **Privacy banner** — `flex gap:7px align-center; background:#E7EEE4; border-radius:12px; padding:9px 13px`;
   icon `lock` 18px `#5E7B60`; text 12px `#4A5A44` lh 1.45:
   > Only you ever see this. It stays on this phone, inside the sealed entry — Sam can't read it.
4. **Evidence banner** — `flex gap:7px align-start; background:#F3EAD3; border-radius:12px; padding:9px 13px`;
   icon `history_edu` 18px `#8A6A2C` margin-top 1px; text 11.5px `#5C5340` lh 1.45:
   > Each version you save is timestamped and kept — tamper-evident — in this entry's history until you delete the whole entry. That way it can stand as evidence if you ever need to report a consent problem.
5. **Textarea** — bound `value={{ jnDraft }}`, onChange `jnChange`, placeholder:
   > What do you want to remember about this night — in your own words?

   Style: `flex:1; background:#fff; border:1.5px solid #E8EBE3; border-radius:16px; padding:15px 16px; font-family:'Albert Sans'; font-size:14.5px; line-height:1.6; color:#2C3229; outline:none; resize:none`.
6. **Delete link** (only when `jdHasNote`) — onClick `jnDelete`: centered 13px weight 600 `#BE5747` padding 2px:
   > Delete this note

### 5.1 Note state & logic (verbatim, HTML 5944–6019)

```js
// Private note — one note per entry, on this phone only.
// Every saved version is timestamped and kept (tamper-evident) as revision
// history until the whole entry is deleted, so it can serve as evidence if a
// consent problem ever needs reporting. Notes are NEVER shared with a partner.
const fmtTs = (ms) => {
  if (!ms) return '';
  const d = new Date(ms);
  const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getMonth()];
  let h = d.getHours(); const m = d.getMinutes();
  const ap = h >= 12 ? 'PM' : 'AM'; h = h % 12; if (h === 0) h = 12;
  return mo + ' ' + d.getDate() + ', ' + h + ':' + (m < 10 ? '0' + m : m) + ' ' + ap;
};
const noteSeed = {
  yellow: {
    text: 'Talked it all the way through the next morning. Sam heard me, owned it, and we agreed on a signal for next time. I feel respected — and safer with them, not less.',
    createdAt: Date.parse('2026-06-22T23:41:00'),
    updatedAt: Date.parse('2026-06-24T08:06:00'),
    revisions: [
      { text: 'Still shaken. I said yellow around 11 and it took a beat for things to actually stop. Need to talk to Sam tomorrow.', at: Date.parse('2026-06-22T23:41:00') },
      { text: 'Talked a little. Better, but I’m still turning it over. Want to be clear with them about the pause.', at: Date.parse('2026-06-23T09:15:00') },
    ],
  },
};
const jNotes = s.jNotes || noteSeed;
const noteObj = jNotes[jd] || null;
const noteText = noteObj && noteObj.text ? noteObj.text : '';
const noteRevs = noteObj && noteObj.revisions ? noteObj.revisions : [];
vals.jdHasNote = !!noteText;
vals.jdNoteText = noteText;
vals.jdNoteMeta = noteObj
  ? ('Written ' + fmtTs(noteObj.createdAt) + (noteObj.updatedAt && noteObj.updatedAt !== noteObj.createdAt ? ' · last edited ' + fmtTs(noteObj.updatedAt) : ''))
  : '';
vals.jdNoteHasRevs = noteRevs.length > 0;
vals.jdNoteRevLabel = noteText
  ? ('Version history · ' + noteRevs.length + ' earlier ' + (noteRevs.length === 1 ? 'version' : 'versions'))
  : ('A deleted note’s ' + noteRevs.length + ' earlier ' + (noteRevs.length === 1 ? 'version is' : 'versions are') + ' still sealed here');
vals.jdNoteRowLabel = noteText ? 'Edit your private note' : 'Add a private note — only you ever see it';
vals.jnOn = !!s.jnOn;
vals.jnDraft = s.jnDraft != null ? s.jnDraft : noteText;
vals.jnOpen = () => this.setState((p) => {
  const n = (p.jNotes || noteSeed)[p.jd];
  return { jnOn: true, jnDraft: n && n.text ? n.text : '' };
});
vals.jnClose = set({ jnOn: false, jnDraft: null });
vals.jnChange = (e) => this.setState({ jnDraft: e.target.value });
vals.jnSaveBg = (s.jnDraft != null && s.jnDraft.trim()) ? SP : SDIS;
vals.jnSave = () => {
  const t = (this.state.jnDraft || '').trim();
  if (!t) return;
  this.setState((p) => {
    const notes = Object.assign({}, p.jNotes || noteSeed);
    const prev = notes[p.jd];
    const now = Date.now();
    if (!prev) {
      notes[p.jd] = { text: t, createdAt: now, updatedAt: now, revisions: [] };
    } else if (prev.text !== t) {
      const revisions = (prev.revisions || []).concat(prev.text ? [{ text: prev.text, at: prev.updatedAt || prev.createdAt }] : []);
      notes[p.jd] = { text: t, createdAt: prev.createdAt || now, updatedAt: now, revisions: revisions };
    } else {
      notes[p.jd] = prev;
    }
    return { jNotes: notes, jnOn: false, jnDraft: null };
  });
};
// Deleting clears the visible note but retains its revision record with the
// entry (evidence) until the entry itself is deleted.
vals.jnDelete = () => this.setState((p) => {
  const notes = Object.assign({}, p.jNotes || noteSeed);
  const prev = notes[p.jd];
  if (prev) {
    const now = Date.now();
    const revisions = (prev.revisions || []).concat(prev.text ? [{ text: prev.text, at: prev.updatedAt || prev.createdAt }] : []);
    notes[p.jd] = { text: '', createdAt: prev.createdAt, updatedAt: now, revisions: revisions, deleted: true };
  }
  return { jNotes: notes, jnOn: false, jnDraft: null };
});
```

---

## 6. Private note — version history (`jnRevOn`) — HTML 1934–1955

Overlay: `data-screen-label="Note history"`, `#F5F6F0`, `z-index:17`, `overflow-y:auto`.
Inner: `min-height:100%; padding:56px 24px 26px; flex column; gap:13px`.

1. Back row — onClick `jnRevClose`, icon `arrow_back_ios_new` 18px:
   > Back
2. Title — Lora 24px weight 500 `#2C3229`:
   > Note history
3. **Evidence banner** — `flex gap:8px align-start; background:#F3EAD3; border-radius:14px; padding:12px 14px`;
   icon `verified_user` 19px `#8A6A2C` margin-top 1px; text 12px `#5C5340` lh 1.5:
   > Every saved version is kept here, timestamped and tamper-evident, until you delete the whole entry. Nobody else can see it — but it's here for you if you ever need to report a consent problem.
4. **Version cards** — for each `r` in `jnRevList` (placeholder count 3):
   `#fff; border-radius:16px; padding:14px 16px; shadow`:
   - Header row space-between (margin-bottom 7px):
     - Tag pill `{{ r.tag }}` — 10px weight 800, color `{{ r.tagColor }}`, background `{{ r.tagBg }}`, radius 8px, padding 3px 9px, ls .04em, uppercase.
     - Timestamp `{{ r.at }}` — 11px `#AEB5A8`.
   - Body `{{ r.text }}` — 13px, color `{{ r.textColor }}`, lh 1.55, `white-space:pre-wrap`.

List construction (verbatim, HTML 6021–6035):

```js
vals.jnRevOn = !!s.jnRev;
vals.jnRevOpen = set({ jnRev: true });
vals.jnRevClose = set({ jnRev: false });
const revItems = [];
if (noteObj) {
  if (noteObj.text) {
    revItems.push({ text: noteObj.text, at: fmtTs(noteObj.updatedAt), tag: 'Current', tagBg: '#E7EEE4', tagColor: '#3E7A46', textColor: '#2C3229' });
  } else {
    revItems.push({ text: 'You deleted this note on ' + fmtTs(noteObj.updatedAt) + '. Its earlier versions stay sealed with the entry.', at: fmtTs(noteObj.updatedAt), tag: 'Deleted', tagBg: '#F2E1DD', tagColor: '#BE5747', textColor: '#8A6A2C' });
  }
  noteRevs.slice().reverse().forEach((r) => {
    revItems.push({ text: r.text, at: fmtTs(r.at), tag: 'Earlier', tagBg: '#EDEFE8', tagColor: '#848A7E', textColor: '#3C4237' });
  });
}
vals.jnRevList = revItems;
```

**Demo render (yellow entry)** — three cards, newest first:
1. **CURRENT** (green pill `#3E7A46` on `#E7EEE4`) · Jun 24, 8:06 AM — "Talked it all the way through the next morning. Sam heard me, owned it, and we agreed on a signal for next time. I feel respected — and safer with them, not less."
2. **EARLIER** (`#848A7E` on `#EDEFE8`) · Jun 23, 9:15 AM — "Talked a little. Better, but I’m still turning it over. Want to be clear with them about the pause."
3. **EARLIER** · Jun 22, 11:41 PM — "Still shaken. I said yellow around 11 and it took a beat for things to actually stop. Need to talk to Sam tomorrow."

---

## 7. Clip delete — both-partner confirm (`clipDelOn`) — HTML 1957–1968

Bottom sheet: scrim `rgba(30,34,28,.5)` `z-index:17`, sheet `#F5F6F0; border-radius:26px 26px 0 0; padding:26px 24px 30px; flex column; gap:13px; text-align:center`.

1. Icon disc — 52×52 circle `#F2E1DD` centered; icon `delete` 26px `#BE5747` FILL 1.
2. Title — Lora 22px weight 500 `#2C3229`:
   > Delete the sealed clip?
3. Body — 13px `#6C7264` lh 1.6 `padding:0 6px`:
   > This is evidence you both hold. To protect either of you, deleting it takes both signatures — Sam will get a request to confirm on their phone. It's gone from both phones only once you both agree.
4. Destructive button — onClick `clipDelSend`: centered 14.5px weight 700 white on `#BE5747`, radius 16px, padding 14px, margin-top 4px:
   > Request deletion
5. Text button — onClick `clipDelCancel`: 13.5px weight 600 `#848A7E` padding 4px:
   > Keep it

Clip state machine (verbatim, HTML 6047–6065):

```js
// Sealed clip — keep is unilateral, deleting needs both partners
const clip = s.clipState || 'idle'; // idle | kept | delSent | gone
vals.clipIdle = clip === 'idle';
vals.clipKept = clip === 'kept';
vals.clipGone = clip === 'gone';
vals.clipDelSent = clip === 'delSent';
vals.clipStatusLine = clip === 'kept'
  ? 'Kept — no auto-delete. Either of you can still remove it.'
  : clip === 'delSent'
    ? 'Delete requested — waiting for Sam to confirm on their phone'
    : clip === 'gone'
      ? 'Deleted on both phones · nothing remains'
      : 'Sealed & encrypted · auto-deletes Jul 22';
vals.clipKeep = set({ clipState: 'kept' });
vals.clipDelStart = set({ clipDel: true });
vals.clipDelOn = !!s.clipDel;
vals.clipDelCancel = set({ clipDel: false });
vals.clipDelSend = set({ clipDel: false, clipState: 'delSent' });
vals.clipSamConfirm = set({ clipState: 'gone', clipDel: false });
```

(`clipStatusLine` feeds the journal-list row outside this range; the detail card's header
sub-line is the static "Sealed &amp; encrypted · auto-deletes Jul 22".)

---

## 8. Replay the sealed clip — access covenant (`clipPlayCov`) — HTML 1970–1992

Bottom sheet: scrim `rgba(30,34,28,.5)` `z-index:18`, sheet `#F5F6F0; radius 26px 26px 0 0; padding:22px 22px 28px; flex column; gap:12px`.

1. Grab handle — `width:38px; height:4px; border-radius:2px; background:#D4D9CE; margin:0 auto 2px`.
2. Icon tile — 50×50, `border-radius:14px; background:#F3EAD3`, centered; icon `hearing` 26px `#8A6A2C` FILL 1.
3. Title — Lora 22px weight 500 `#2C3229` lh 1.2:
   > Before you play it
4. Body — 13px `#6C7264` lh 1.6:
   > This 30-second clip is sealed evidence you both hold. Replaying it is your right — it comes with a promise about how you'll use it.
5. **Covenant card** — `#fff; border-radius:16px; padding:2px 15px; shadow`. Three rows
   (`flex gap:11px align-start; padding:12px 0`, first two with bottom border `#EEF0E9`);
   icons 20px `#5E7B60` margin-top 1px; text 12.5px `#3E4A3F` lh 1.5:
   - Icon `groups`:
     > I'll only play this for people I trust in confidence — a counselor, lawyer, doctor, or someone close in my inner circle.
   - Icon `block`:
     > I won't post it, screen-record it, or copy it to embarrass, expose, or pressure anyone.
   - Icon `visibility`:
     > Each time I open it is logged to the sealed record, and Sam is notified that I replayed it.
6. **Exception banner** — `flex gap:10px align-start; background:#EAF0E6; border-radius:14px; padding:12px 14px`;
   icon `gavel` 20px `#3E7A46` FILL 1 margin-top 1px; text 12px `#33502F` lh 1.5 ("One exception:" bold; "Title IX" uses a non-breaking space):
   > **One exception:** you may copy or hand over the clip to report a crime or a code-of-conduct violation — to police, a Title IX or HR office, a lawyer, or another proper authority. Safety and accountability come first.
7. **Agree toggle** — onClick `clipCovToggle`: `flex gap:10px align-center; padding:2px`;
   icon `{{ clipCovIcon }}` 24px color `{{ clipCovColor }}` (`check_circle` `#5E7B60` when agreed / `radio_button_unchecked` `#B7BEAE` when not);
   label 13.5px weight 600 `#2C3229`:
   > I understand and agree
8. **Unlock button** — onClick `clipPlayStart`: centered flex (gap 8px), 14.5px weight 700 white,
   `background:{{ clipPlayBtnBg }}` (`#8A6A2C` agreed / `#D9CDB0` not), radius 16px, padding 14px;
   leading icon `fingerprint` 19px:
   > Unlock &amp; play
9. Text button — onClick `clipPlayCancel`: 13.5px weight 600 `#848A7E` padding 2px:
   > Not now

Logic (verbatim, HTML 6067–6084):

```js
// Sealed clip — replay under an access covenant, each open logged + partner notified
const clipPlays = s.clipPlays || 0;
vals.clipReplayable = clip !== 'gone';
vals.clipPlayLine = clipPlays === 0
  ? 'For your eyes — or a trusted professional’s'
  : 'Opened ' + clipPlays + '× · Sam notified each time';
vals.clipPlayOpen = set({ clipCov: true, clipCovAgree: false });
vals.clipPlayCov = !!s.clipCov;
vals.clipPlayCancel = set({ clipCov: false });
const covAgree = !!s.clipCovAgree;
vals.clipCovToggle = set({ clipCovAgree: !covAgree });
vals.clipCovIcon = covAgree ? 'check_circle' : 'radio_button_unchecked';
vals.clipCovColor = covAgree ? '#5E7B60' : '#B7BEAE';
vals.clipPlayBtnBg = covAgree ? '#8A6A2C' : '#D9CDB0';
vals.clipPlayStart = () => {
  if (!this.state.clipCovAgree) return;
  this.setState({ clipCov: false, clipPlayerOn: true, clipPlaying: true, clipPlays: (this.state.clipPlays || 0) + 1 });
};
```

Note: the agree checkbox resets to unchecked every time the sheet opens, and each unlock
increments the persistent `clipPlays` counter (used in `clipPlayLine` and `clipLoggedLine`).
Playback starts immediately on unlock (`clipPlaying: true`).

---

## 9. Sealed clip player (`clipPlayer`) — HTML 1994–2011

Full-screen dark overlay: `data-screen-label="Clip player"`, background `#232B24`, `z-index:18`,
`flex column; padding:56px 26px 30px`.

1. Back row — onClick `clipPlayDone`: flex gap 6px, color `#AEB5A8`, 14px weight 600; icon `arrow_back_ios_new` 18px:
   > Done
2. **Center block** — `flex:1; flex column; align/justify center; gap:7px; text-align:center`:
   - Eyebrow — 11px weight 700 `#8FBE97` ls .12em uppercase:
     > Sealed clip · the yellow
   - Title — Lora 24px weight 500 `#fff`:
     > 11:12 PM · Jun 22
   - Sub — 12px `#AEB5A8`:
     > “Yellow” — Jess · 30 seconds
   - **Waveform** `{{ clipWave }}` — container `flex; align-items:center; gap:3px; height:64px; margin:20px 0 8px`.
     42 bars, each `width:3px; border-radius:2px; height: (8 + round(|sin(i*1.7+0.6)|*46))px; transform-origin:center`.
     Playing: `background:#E8CE9A`, animation `swWave 0.9s ease-in-out (i*0.05)s infinite`
     where `@keyframes swWave{0%,100%{transform:scaleY(.35)}50%{transform:scaleY(1)}}`.
     Paused: `background:rgba(232,206,154,.4)`, no animation.
   - Time row — `width:230px; space-between; font-size:11px; color:#7E877D`:
     left `{{ clipElapsed }}` (`'0:11'` while playing, `'0:00'` paused), right `0:30`.
   - **Play/pause disc** — onClick `clipPlayToggle`: 72×72 circle `background:#E8CE9A`,
     margin-top 16px, `box-shadow:0 8px 24px rgba(232,206,154,.28)`;
     glyph `{{ clipPlayGlyph }}` (`pause` playing / `play_arrow` paused) 38px `#3A2F18` FILL 1.
3. **Footer stack** — `flex column; gap:8px`; two rows each
   `flex gap:8px align-start; background:rgba(255,255,255,.06); border-radius:12px; padding:11px 14px`,
   text 11.5px `#CBD4C9` lh 1.45:
   - Icon `lock` 18px `#8FBE97`:
     > Decrypted in memory on this phone only — never re-recorded, streamed, or exported.
   - Icon `visibility` 18px `#E8CE9A`: `{{ clipLoggedLine }}` =
     `'Opened ' + clipPlays + '× · logged Jul 3 · Sam has been notified.'`
     (demo after first unlock: **Opened 1× · logged Jul 3 · Sam has been notified.**)

Handlers: `clipPlayToggle = set({ clipPlaying: !clipPlaying })`;
`clipPlayDone = set({ clipPlayerOn: false, clipPlaying: false })`.

---

## 10. Manage journal entries — partner-scoped bulk delete (`jmOpen2`) — HTML 2015–2044

Overlay: `data-screen-label="Manage entries"`, `#F5F6F0`, `z-index:14`, `overflow-y:auto`.
Inner: `min-height:100%; padding:56px 24px 30px; flex column; gap:14px`.

1. Back row — onClick `jmClose`, icon `arrow_back_ios_new` 18px:
   > Journal
2. Title — Lora 26px weight 500 `#2C3229`:
   > Manage entries
3. Subtitle — 13px `#848A7E` lh 1.55 `margin-top:-6px`:
   > Your journal is grouped by the partner each session was with. You can permanently remove everything tied to a past partner — the entries stay only on this phone, so once deleted they're gone.
4. **Toast** (`jmToastOn`) — `flex gap:9px align-center; background:#E7EEE4; border-radius:14px; padding:12px 15px`;
   icon `check_circle` 19px `#55875D` FILL 1; text 13px `#3E4A3F` lh 1.45 = `{{ jmToast }}`
   (e.g. **Deleted all entries with Alex.**).
5. **Partner cards** — for each `p` in `jPartners` (placeholder count 2):
   `#fff; border-radius:20px; padding:16px 18px; shadow; flex column; gap:12px`:
   - Identity row (flex gap 12px align-center):
     - Avatar — 42×42 circle, `background:{{ p.avBg }}`, `color:{{ p.avColor }}`, centered initial,
       weight 600, 17px.
     - Name block: name 15.5px weight 600 `#2C3229` + tag pill (10px weight 700,
       `color:{{ p.tagColor }}`, `background:{{ p.tagBg }}`, radius 8px, padding 2px 7px, ls .02em);
       sub-line 12.5px `#848A7E` margin-top 2px = `{{ p.sub }}`.
   - If `p.deletable`: delete button — onClick `p.del`:
     `flex center gap:7px; font-size:13px; font-weight:700; color:#BE5747; background:#FBEEEB; border-radius:13px; padding:11px`;
     leading icon `delete_forever` 18px:
     > Delete all entries with {{ p.name }}
   - If `p.current`: info line — 11.5px `#AEB5A8` lh 1.45, flex gap 6px, leading icon `info` 15px `#AEB5A8`:
     > This is your current partner. Unlink them first to remove their history.

**Demo partner cards** (from `allJ`, current partner is Sam):
- **Sam** — avatar `#5E7B60` bg / `#fff` letter "S"; tag **CURRENT** (`#55875D` on `#E7EEE4`);
  sub "2 entries · linked now"; shows the current-partner info line (no delete button).
- **Alex** — avatar `#D8DDD0` bg / `#5E6B54` letter "A"; tag **PAST** (`#8A6A2C` on `#F3EAD3`);
  sub "3 entries · no longer linked"; shows "Delete all entries with Alex".

Logic (verbatim, HTML 5903–5942):

```js
vals.jmOpen2 = !!s.jmOpen;
vals.jmOpen = set({ jmOpen: true, jmToast: '', jmConfirm: '', jmAck: false });
vals.jmClose = set({ jmOpen: false, jmConfirm: '', jmAck: false, jmToast: '' });
const partnerNames = [];
for (const e of allJ) if (!partnerNames.includes(e.partner)) partnerNames.push(e.partner);
vals.jPartners = partnerNames.filter((n) => !jDeleted.includes(n)).map((n) => {
  const current = n === 'Sam';
  return {
    name: n,
    initial: n.charAt(0),
    current,
    deletable: !current,
    avBg: current ? '#5E7B60' : '#D8DDD0',
    avColor: current ? '#fff' : '#5E6B54',
    tag: current ? 'CURRENT' : 'PAST',
    tagColor: current ? '#55875D' : '#8A6A2C',
    tagBg: current ? '#E7EEE4' : '#F3EAD3',
    sub: jLabelOf(n) + (current ? ' · linked now' : ' · no longer linked'),
    del: set({ jmConfirm: n, jmAck: false }),
  };
});
const cName = s.jmConfirm || '';
vals.jmConfirmOn = !!cName;
vals.jmConfirmName = cName;
vals.jmConfirmClose = set({ jmConfirm: '', jmAck: false });
vals.jmConfirmCountLabel = cName ? jLabelOf(cName) : '';
vals.jmAck = !!s.jmAck;
vals.jmAckToggle = () => this.setState((p) => ({ jmAck: !p.jmAck }));
vals.jmAckIcon = s.jmAck ? 'check_box' : 'check_box_outline_blank';
vals.jmAckColor = s.jmAck ? '#5E7B60' : '#AEB5A8';
vals.jmAckFill = s.jmAck ? 1 : 0;
vals.jmConfirmBtnBg = s.jmAck ? '#BE5747' : '#E2C9C3';
vals.jmConfirmBtnLabel = cName ? 'Delete ' + jLabelOf(cName) : 'Delete';
vals.jmDoDelete = () => {
  if (!this.state.jmAck) return;
  this.setState((p) => ({ jDelPartners: [...(p.jDelPartners || []), p.jmConfirm], jmConfirm: '', jmAck: false, jmToast: 'Deleted all entries with ' + p.jmConfirm + '.' }));
};
vals.jmToast = s.jmToast || '';
vals.jmToastOn = !!s.jmToast;
```

### 10.1 Confirm partner delete sheet (`jmConfirmOn`) — HTML 2046–2064

Bottom sheet within Manage entries: scrim `rgba(30,34,28,.5)` `z-index:15`; sheet
`#F5F6F0; radius 26px 26px 0 0; padding:26px 24px 30px; flex column; gap:14px`.

1. Icon disc — 52×52 circle `#F2E1DD` centered; icon `delete_forever` 26px `#BE5747` FILL 1.
2. Title — Lora 22px weight 500 `#2C3229` centered:
   > Delete everything with {{ jmConfirmName }}?
3. Body — 13px `#6C7264` lh 1.6:
   > This permanently removes all {{ jmConfirmCountLabel }} from your time with {{ jmConfirmName }}, including:

   (Demo for Alex: "…all 3 entries from your time with Alex, including:")
4. **What-gets-deleted card** — `flex column; gap:9px; background:#fff; border-radius:16px; padding:15px 16px`.
   Rows `flex gap:10px align-start`; icons 18px `#BE5747` margin-top 1px; text 13px `#3C4237` lh 1.45:
   - Icon `grading`:
     > Every session's final score, check-in and timeline
   - Icon `edit_note`:
     > Any private notes you wrote on those entries
   - Icon `graphic_eq`:
     > Any clips those sessions sealed, and their trend in your score history
5. **Warning banner** — 12.5px `#8A6A2C` lh 1.5 on `#F3EAD3`, radius 12px, padding 11px 14px
   ("This can't be undone." bold):
   > **This can't be undone.** These entries live only on this phone — there's no backup to restore from.
6. **Ack checkbox** — onClick `jmAckToggle`: `flex gap:11px align-center; padding:2px`;
   icon `{{ jmAckIcon }}` 24px, color `{{ jmAckColor }}`, `FILL {{ jmAckFill }}`
   (`check_box` `#5E7B60` FILL 1 checked / `check_box_outline_blank` `#AEB5A8` FILL 0 unchecked);
   label 13px `#2C3229` lh 1.4:
   > I understand these entries will be permanently deleted.
7. **Delete button** — onClick `bioJDelAll`: centered 14.5px weight 700 white,
   `background:{{ jmConfirmBtnBg }}` (`#BE5747` acked / `#E2C9C3` not), radius 16px, padding 14px;
   label `{{ jmConfirmBtnLabel }}` (demo: **Delete 3 entries**).
8. Text button — onClick `jmConfirmClose`: 13.5px weight 600 `#848A7E` padding 2px:
   > Keep them

**Biometric gate**: the delete button routes through the app-wide biometric confirmation
overlay rather than deleting directly (HTML 7078–7112):

```js
vals.bioJDelAll = openBio('jDelAll');           // openBio = (key) => () => this.setState({ bioAct: key, bioPhase: 'prompt', bioPinN: 0 });
this._bioActs.jDelAll = vals.jmDoDelete;        // runs after successful biometric
bioLabels.jDelAll = 'Delete all shared records';
bioSubs.jDelAll  = "Confirm it's you before permanently deleting these records.";
```

`jmDoDelete` itself is still guarded by `jmAck` (returns without deleting if unchecked). On
success it appends the partner to `jDelPartners`, closes the sheet, resets the ack, and sets
toast `'Deleted all entries with <name>.'` — which also removes that partner's entries from
the journal list, trend, and partner cards (all derived from `jDelPartners`).

---

## 11. Shared-record reconciliation explainer (`jSyncOn`) — HTML 2068–2092

Bottom sheet: scrim `rgba(30,34,28,.5)` `z-index:15`; sheet `#F5F6F0; radius 26px 26px 0 0; padding:22px 22px 28px; flex column; gap:13px`.

1. Grab handle — `38×4px; radius 2px; background:#D4D9CE; margin:0 auto 2px`.
2. **Header row** (flex gap 11px align-center):
   - Icon tile — 46×46, `border-radius:13px; background:#E7EEE4`, centered; icon `cloud_done` 25px `#3E7A46` FILL 1.
   - Title `{{ jSyncTitle }}` — Lora 21px weight 500 `#2C3229` lh 1.2 =
     `paired ? 'In sync with Sam' : 'Your private records'` (demo: **In sync with Sam**);
     sub 12px `#848A7E` margin-top 2px:
     > Last reconciled just now
3. Body — 13px `#6C7264` lh 1.6:
   > Your shared relationship record is mirrored between both phones and reconciled after every session, so you each keep a complete, matching copy — even if one of you reinstalls or loses a phone.
4. **"Shared & reconciled" card** — `#fff; border-radius:16px; padding:4px 16px; shadow`:
   - Section label — 11px weight 800 `#3E7A46` ls .05em uppercase, `padding:12px 0 4px`:
     > Shared &amp; reconciled
   - Rows (`flex gap:10px align-start; padding:8px 0`, first two bottom-bordered `#EEF0E9`);
     icons 18px `#5E7B60` margin-top 1px; text 12.5px `#3C4237` lh 1.5:
     - Icon `grading`:
       > Each session's final score, check-in and green/yellow/red timeline
     - Icon `gavel`:
       > The ground rules you agreed to, and any sealed clip a conflict saved
     - Icon `handshake`:
       > Signatures on the clear-headed check — both of you hold proof
5. **"Never shared" card** — same card style:
   - Section label — 11px weight 800 `#848A7E` ls .05em uppercase:
     > Never shared
   - Rows (same row style); icons 18px `#BE5747`:
     - Icon `edit_note`:
       > Your private notes and their version history — yours alone, on this phone
     - Icon `person_off`:
       > Anything from before or after your time together, or with any other partner
6. Primary button — onClick `jSyncClose`: centered 14.5px weight 700 white on `#5E7B60`,
   radius 16px, padding 14px, margin-top 2px:
   > Got it

Logic (verbatim, HTML 6037–6045):

```js
// Shared-record reconciliation — session data is mirrored & reconciled with
// the current partner so both hold an identical copy; private notes and any
// other-partner history are excluded.
const jdWithSam = jd === 'yellow' || jd === 'clear';
vals.jdShared = jdWithSam && !jDeleted.includes('Sam');
vals.jSyncOn = !!s.jSync;
vals.jSyncOpen = set({ jSync: true });
vals.jSyncClose = set({ jSync: false });
vals.jSyncChipShown = !jDeleted.includes('Sam');
```

---

## Appendix — state flags introduced in this range (with defaults)

| Flag | Default | Meaning |
|---|---|---|
| `grOn` | false | Ground rules editor overlay visible |
| `grView` | `'edit'` | `edit \| sent \| infoChoking \| infoAnal` |
| `grRules` | `GR_DEF` (3 rules) | Current rule list |
| `grNew` | `''` | Add-rule input draft |
| `grDirty` | false | Unsent changes exist (enables Send) |
| `grAwait` | false | Sent, awaiting Sam's confirm |
| `grStamp` | `'May 12'` | Last-confirmed date label (`'today'` after demo confirm) |
| `fresh3` | false | Fresh re-sign screen visible |
| `detailBC` | false | Birth-control screen visible |
| `bcMode` | `'prevent'` | `prevent \| ttc \| na` (auto-set by sex pickers) |
| `bcSel` | `[]` | Selected method ids |
| `bcDone` / `bcSummary` | false / `''` | Topic completed + summary line |
| `jd` | `''` | Open journal entry: `'' \| 'yellow' \| 'clear'` |
| `jNotes` | `noteSeed` | Per-entry notes `{text, createdAt, updatedAt, revisions[], deleted?}` |
| `jnOn` / `jnDraft` | false / null | Composer open / draft text |
| `jnRev` | false | Note history open |
| `clipState` | `'idle'` | `idle \| kept \| delSent \| gone` |
| `clipDel` | false | Delete-confirm sheet open |
| `clipCov` / `clipCovAgree` | false / false | Covenant sheet open / agreed |
| `clipPlayerOn` / `clipPlaying` | false / false | Player open / playing |
| `clipPlays` | 0 | Lifetime replay count (logged, partner notified) |
| `jmOpen` | false | Manage entries visible |
| `jmConfirm` | `''` | Partner name pending delete ('' = sheet closed) |
| `jmAck` | false | Delete acknowledgement checked |
| `jmToast` | `''` | Success toast text |
| `jDelPartners` | `[]` | Partners whose entries were bulk-deleted |
| `jSync` | false | Reconciliation explainer sheet open |
