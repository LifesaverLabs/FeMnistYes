# Handoff: Safer Yes — Consent & Safety Mobile App

## Overview
Safer Yes is a consent-management and personal-safety mobile app. It helps two partners establish clear, ongoing consent before and during intimacy, provides hands-free safeword/wake-word protection during a session, and gives a private, on-device record afterward. It also handles the harder paths — a red "stop" mid-session, morning-after check-ins, and survivor support/referral flows.

This bundle is the **full app prototype**: onboarding, five bottom-tab surfaces (Home, Partner, Safety, Journal, Profile), and ~40 modal/overlay flows layered on top.

## About the Design Files
The file in this bundle (`Safer Yes App.dc.html`) is a **design reference created in HTML** — a working prototype that shows the intended look, copy, and behavior. It is **not production code to copy directly.**

It is authored as a "Design Component" (a lightweight HTML+JS component format) with all styling written inline and all interaction driven by a single JavaScript state class. Treat it as the **pixel- and behavior-source-of-truth**, not as a codebase to lift.

**Your task:** recreate these designs in the target codebase's existing environment. Per the project's `CLAUDE.md`, that target is a **Flutter** app (Dart, Bloc/Provider state, encrypted SQLite via SQLCipher, `flutter_wake_word`/`sherpa_onnx` for listening, Firebase auth). Rebuild each screen as Flutter widgets using the app's established patterns — do not port the HTML/JS. Where this prototype and the existing Flutter app disagree on a pattern, the existing app's conventions win; use this prototype for the *visual and interaction design*.

## Fidelity
**High-fidelity (hifi).** Final colors, typography, spacing, copy, and interactions are all here and should be matched closely. Exact hex values, the type scale, and the component patterns below are authoritative. The one thing that is *not* real is the data — it's a single hard-coded scenario ("Jess" paired with "Sam") used to demonstrate every state.

---

## Global design system

### Frame & layout
- Device canvas: **390 × 844** (iPhone 12/13/14 logical size), `border-radius: 34px`, background `#F5F6F0`.
- Tab surfaces scroll inside `top:0; bottom:84px` (the bottom nav is 84px tall and fixed).
- Standard content padding on tab screens: `64px 24–26px 120px` (top clears the status bar area; bottom clears the nav).
- Overlay/modal screens: `position:absolute; inset:0`, own background, `overflow-y:auto`, padding `56px 24px 30px`, entered via a back-chevron row at top.
- Bottom sheets: anchored `left/right/bottom:0`, `border-radius:26px 26px 0 0`, a 38×4px grabber bar at top, scrim `rgba(30,38,30,.45–.5)`.
- Z-index ladder (low→high): tab content → sheets (10) → flows (12–13) → sub-flows/support (14) → note history/panel (16–17) → bond arc (18) → bond cert / account-deleted (19) → bond rules (20) → onboarding (30).

### Color tokens
| Token | Hex | Use |
|---|---|---|
| Sage (primary) | `#5E7B60` | primary buttons, active nav, links, icons |
| Sage deep | `#55875D` / `#3E7A46` | "all clear" / success green, verified |
| Sage tint | `#E7EEE4` | primary-tint fills, chips, icon wells |
| Sage tint 2 | `#EEF0E9` / `#F2F4EF` | subtle fills, dividers |
| Ink (text) | `#2C3229` | primary text / headings |
| Ink 2 | `#3E4A3F` / `#3C4237` | secondary body text |
| Muted | `#848A7E` | captions, metadata |
| Muted light | `#AEB5A8` / `#C2C8BC` | disabled, chevrons, placeholder |
| Canvas | `#F5F6F0` | app & screen background |
| Sheet canvas | `#FAFBF7` | bottom sheets |
| Card | `#FFFFFF` | cards (shadow `0 1px 4px rgba(44,50,41,.05)`) |
| Desk (outside frame) | `#EAE9E2` | page behind the phone |
| Gold (bond/milestone) | `#C79A4B`, gradient `#F0DCA8→#C79A4B` | Bedroom Bond, certificates, "past partner" tags |
| Gold tint | `#F3EAD3` / `#EDE3CF` / `#FBF3E2` | caution/advisory panels, warm callouts |
| Gold text | `#8A6A2C` / `#B07D1E` / `#C1902F` | text on gold tints |
| Dark green (immersive) | `#232B24`, `#26302A`, `#2C3229` | listening screen, training, cert backdrop, dark cards |
| Alert red | `#BE5747` / `#B5564A` | destructive actions, "stop", revoke |
| Red tint | `#F2E1DD` / `#F3E0DC` / `#3A2422` | red-stop screen, delete confirmations |
| Red text | `#E89A8B` / `#C99B93` | text/icons on red backgrounds |
| Info blue | `#3F6FA8` / `#2E4A6B`, tint `#EAF1FA` | booked-appointment / informational accents |

### Typography
- **Lora** (serif), weights 400/500/600 — all headings, screen titles, certificate text, quoted prompts. Screen titles are typically `font-size:26–28px; font-weight:500`.
- **Albert Sans** (sans), weights 400/500/600/700 — all body, UI labels, buttons, captions. This is the base `font-family` on the frame.
- **Material Symbols Rounded** (variable icon font, `opsz,wght,FILL,GRAD@20..48,300..600,0..1,0`) — every icon. Filled variants set inline via `font-variation-settings:'FILL' 1`.
- Common sizes: overline/label `11–13px` weight 700, uppercase, `letter-spacing:.06em`, muted; body `13–14.5px`; captions `11.5–12.5px`; button text `14–14.5px` weight 700.

### Component patterns
- **Card:** white, `border-radius:18–22px`, padding `~15px 18px`, shadow `0 1px 4px rgba(44,50,41,.05)`.
- **Primary button:** full-width, sage `#5E7B60`, white text 700, `border-radius:15–16px`, padding `14px`, centered. Disabled = desaturated tint (e.g. `#E2C9C3` for a destructive-disabled).
- **Secondary/tertiary button:** sage text on `#E7EEE4`, or plain sage text link.
- **Chip / segmented option:** pill or `border-radius:13–14px`; selected = sage fill + white text (or tinted fill + colored text + 1.5px border); unselected = white + muted text + `#E4E8DE` border.
- **Advisory / caution panel:** gold tint (`#F3EAD3`/`#FBF3E2`) with a leading Material icon and `#6C6249`/`#8A6A2C` text.
- **Privacy reassurance panel:** dark `#26302A` card with light `#CBD4C9` text — used to state on-device/encryption guarantees.
- **List row:** icon well (44×44, `border-radius:12px`, `#E7EEE4`) + title/subtitle stack + trailing chevron.
- **Back row (overlay header):** `arrow_back_ios_new` (18px) + label, sage, weight 600.

### Iconography note
Icons are Material Symbols glyph names (e.g. `verified`, `front_hand`, `workspace_premium`, `travel_explore`, `bookmark_added`). In Flutter, map these to the equivalent `Icons.*` / a Material Symbols font, or the app's existing icon set. No custom SVG icons are used.

### Assets
- **Fonts:** Lora + Albert Sans (Google Fonts), Material Symbols Rounded. No custom font files.
- **QR codes:** generated at runtime via the `qrcode-generator` JS lib on the pairing screen. In Flutter, use a QR package (e.g. `qr_flutter`).
- **No raster image assets** — every visual is CSS/type/icon. Avatars are colored circles with an initial (Jess = sage `#5E7B60` "J"; Sam = gold `#C79A4B` "S").
- **Motion:** keyframes defined in `<style>` — `swPulse`/`swBreathe` (listening orb), `swFlashPulse` (red alert flash), `swAmbient` (ambient dot), `swSpin` (loading spinner), `swWave` (audio bars), `bioPulse` (biometric ring).

---

## Screen inventory

Screens are grouped by area. Each overlay is gated by a state flag (in parentheses) and entered/exited via the handlers noted under **State management**. The HTML is the exact layout reference for each.

### Onboarding (first run) — `obOn`, z-30
Welcome → set safewords → enroll voice → set PIN → biometrics → permissions → "You're all set". Also `Solo age gate` sheet for unpaired/solo use.

### Bottom tabs
- **Home** (`isHome`) — dated greeting, primary "Start a Safer Yes" entry, prep-consent status, closeness dial entry, quick safety access.
- **Partner** (`isPartner`) — pairing status/QR, ground rules, birth control ("Five Nines"), STI conversation, and the **Bedroom Bond** card (locked / ready-to-certify / certified states).
- **Safety** (`isSafety`) — emergency style settings, consent pulse, SOS configuration.
- **Journal** (`isJournal`) — **locked** state (`locked`, Face ID/PIN unlock) and **unlocked** list (`unlocked`): score-trend chart with current partner, saved **Bond milestone** card (gold, taps back to the certificate), session entries grouped by month, reflection prompt, "Manage entries".
- **Profile** (`isProfile`) — account, plan/subscription, places, privacy, sign-out.

### Pairing & devices
- **Device pairing** (`pv`: `menu`/`qr`/`bump`/`match`/`done`/`confirm`/`license`/`licensepick`) — connect two phones via QR or phone-bump (secure-enclave key exchange, works offline), driver-license age verification, and unlink/disconnect. On Home/Partner the paired-vs-unlinked card toggles on `paired`.

### Session flows
- **Start sheet** (`sheet`) — bottom sheet to choose session type (quick / standard / full); VPN/network notice (`vpnOn`).
- **Standard check-in** (`std3`, steps in `stdStep`) and **Full check-in** (`ful3`, steps in `fulStep`) — multi-step consent flows; each ends with "Begin listening now" or "Save for later" (prep).
- **Prepped-consent** Home card (`prep3`) — a saved, still-valid check-in with countdown; **Fresh re-sign** (`fresh3`) — one biometric re-sign before a prepped start.
- **Closeness sheet** (`dial3`) — "Lately, I'd like…" intimacy-pace dial (More / Same / Less).
- **Listening live score** (`session` true; live vs stopped via `ls7Stopped`) — immersive dark screen, pulsing orb, live letter-grade score, silent/non-verbal mode, consent-pulse toggle, per-speaker demo controls.
- **Red stop** (`ls7Stopped`) — safeword triggered; everything halts, a sealed clip is retained, exits to "end quietly" or SOS.
- **Cooling-down training** (`train3`, steps in `t8*`) — dark guided wind-down after a stop.
- **Safeword practice** (`pwOpen2`) — dark practice screen to rehearse the red/yellow words.
- **Voice check** (`vcOpen2`) — enrollment/verification menu for speaker ID.

### Morning-after & support
- **Morning after** (`ma3`) — post-session check-in form + score reveal.
- Support referrals: **Counselor** (`maSupIsCounselor`), **Report to police** (`maSupIsPolice`), **You may not be alone** survivor matching (`maSupIsSurvivor`), **Just record it** (`maSupIsRecord`).

### Partner health & consent
- **Ground rules** editor (`grOn`) + info screens (`Why no choking`, `Why we suggest no anal`).
- **Birth control — Five Nines** (`detailBC`).
- **STI conversation** (`stiOpen2`) — multi-step: intro → your status (private) → verify from records → sharing level → talk prompts → **mutual satisfaction gate** (each partner confirms they're satisfied with what they saw, or flags "more testing first", which holds the topic open) → seal/finish.
- **Shared health status** (`hsOn`) — partner-facing view of disclosed results at each party's chosen sharing level.
- **STI panel finder** (`panelOn`) — low-cost testing options / booking.
- **Consent pulse** settings (`cpScreenOn`).

### Bedroom Bond
- **Bond arc** (`bondOpen`) — the five-night progress arc and "certify" action.
- **Bond certificate** (`bondCert`) — the awarded certificate; "Keep in journal" (saves the milestone; button flips to "Saved to journal"), "Done", "Revoke this bond", plus sever/revoke confirmation.
- **Bond rules** (`bondRules`) — how the green-night count works and how a bond is severed (a red stop or unlink severs it; the count restarts from zero).

### Journal detail & privacy
- **Journal detail** (`jdOpen2`), **Private note** composer (`jnOn`) + **Note history** (`jnRevOn`), **Sealed clip player** (`clipPlayer`), **Manage entries** partner-scoped bulk delete (`jmOpen2`).

### Safety
- **Emergency style** (`es3`, view in `es7View`: `settings`/`drill`) — tune how SOS behaves; includes a practice **drill** (`ds7` step).
- **SOS** — floating red SOS button on every tab; **SOS choice** sheet (`sos`), **SOS alerted** confirmation (`sosAlerted`), **SOS post-send crisis tips** (`sosTips`).
- **Trusted contact** setup (`tcOn`).
- **Consent pulse** settings (`cpScreenOn`).

### Profile / account
- **Profile detail** (`pfOpen2`) is a router over sub-views (`pfView`): **Account** (`pfIsAccount`), **Security** (`pfIsSecurity`), **Privacy** (`pfIsPrivacy`), **Places** (`pfIsPlaces`), **Preferences** (`pfIsPrefs`), **Plan** (`pfIsPlan`), **Feedback** (`pfIsFeedback`), **About** (`pfIsAbout`).
- **Billing history** (`bhOn`), **Payment method** (`pmtOn`), **Partner bundle** redemption (`bnOn`).
- **Sign-out** confirm sheet (`signOut`).
- **Delete account** confirmation (biometric-armed) → **Account deleted** (`delDone`).

### Shared / reusable
- **Verify it's you** (`bioOn`) — a reusable biometric bottom-sheet gate that arms sensitive actions (unlink, delete account, prepped re-sign). It runs a callback on success — model it as a single reusable Flutter widget/route.
- **Solo age gate** (`soloGate`) — age attestation sheet before an unpaired/solo session.

---

## Interactions & behavior (key rules)
- **Navigation:** bottom-tab state (`tab`) plus a stack of boolean/string flags for overlays. Overlays render `position:absolute; inset:0` above the current tab and are dismissed by their close handler.
- **Bedroom Bond lifecycle:**
  - Certified only when all requirements are met (`allMet`) → `bondCertified` + shows certificate.
  - "Keep in journal" sets `bondJournaled` → a gold milestone card appears at the top of the Journal; tapping it reopens the certificate (jumps to Partner tab).
  - A **red stop** during a session severs a certified bond and resets the green count to 0 (`bondSeverCause:'red'`). **Revoke** and **unlink** also sever it. All of these reset `bondJournaled`.
- **STI mutual-satisfaction gate:** the topic cannot complete until *both* partners tap "satisfied". Either tapping "more testing first" holds the topic open and routes to the panel finder; the copy names who wants more testing.
- **Journal privacy:** journal is locked by default; unlock via Face ID/PIN (`unlocked`). Auto-re-locks after 2 minutes away. Everything is stated as on-device/encrypted, never posted or scored externally.
- **Session scoring:** morning-after produces a letter grade (A+, A, B…) blended from check-in + session cues + both partners' morning answers; feeds the Journal score trend.
- **Motion:** the listening orb breathes (`swBreathe`/`swPulse`), the red stop flashes (`swFlashPulse`), spinners use `swSpin`, audio bars use `swWave`, the biometric ring pulses (`bioPulse`). Keep durations/easings from the `@keyframes`.

## State management (how the prototype models it — adapt to Flutter Bloc/Provider)
All state lives in one class as a flat state object. Notable fields:
- Navigation: `tab` (`home|partner|safety|journal|profile`), plus per-overlay flags (`bondOpen`, `bondCert`, `bondRules`, `stiOpen2`, `grOn`, `detailBC`, `ma3`, `startSheet`, `pfOpen2`, `obOn`, …) and step strings (`sti`, `std`, `ful`, etc.).
- Pairing/session: `paired`, `session`, `ls7*` (listening/stop/blocked state), `spk` (current speaker), `sos`.
- Bond: `bondCertified`, `bondJournaled`, `bondGreens` (0–5), `bondDrill`, `bondSevered`, `bondSeverCause`.
- STI: `sti` (step), `satYou`/`satSam` (`''|yes|more`), `lt` (last-tested), `cel` (celibate-since), sharing level, verification state.
- Journal: `unlocked`, `jDelPartners` (bulk-deleted partners), `jd`/`jn`/`jnRev`/`clipPlayer`.
- Account: `plan`, deletion flow flags.

In Flutter, model each area as its own Cubit/Bloc (the app already uses `LocationCubit`, `OnboardingCubit`, plus Bloc for emergency/consent). The severance side-effects (red-stop → reset bond) belong in the session/emergency bloc.

## Screenshots
The `screenshots/` folder has rendered captures of the main screens and flows (each is the full 390×844 phone frame). Use them as the quick visual index; the live HTML is the exact reference for anything not shown (multi-step states, scroll content below the fold).

1. `01-home.png` — Home tab
2. `02-partner.png` — Partner tab (paired with Sam; Bedroom Bond card)
3. `03-safety.png` — Safety tab
4. `04-journal.png` — Journal tab, unlocked (score trend + entries)
5. `05-profile.png` — Profile tab
6. `06-start-sheet.png` — Start-a-session sheet
7. `07-listening-live-score.png` — live listening screen
8. `08-red-stop.png` — safeword-triggered red stop
9. `09-morning-after.png` — morning-after check-in
10. `10-closeness-dial.png` — closeness dial sheet
11. `11-sti-conversation.png` — STI conversation intro
12. `12-bond-certificate.png` — Bedroom Bond certificate
13. `13-device-pairing.png` — device pairing menu
14. `14-emergency-style.png` — emergency style settings
15. `15-onboarding.png` — onboarding carousel

> Not every one of the ~45 screens is screenshotted — the list above is the main set. Open the HTML to see the rest and every intermediate step.

## Files
- `Safer Yes App.dc.html` — the complete prototype (all screens and logic). Open it in a browser to click through every flow. This is the definitive visual + behavioral reference.
- `support.js` — runtime needed to open the prototype in a browser (sits next to the HTML; not app code to port).
- `screenshots/` — rendered PNGs of the main screens (see above).
