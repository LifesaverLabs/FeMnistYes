# PRD: Experience Divisions & Couple Configuration

**Status**: Draft for review
**Author**: David Clayman (with Claude)
**Date**: 2026-06-10
**Related**: `docs/prd_partner_device_pairing_integration.md`,
`docs/prd_partner_proximity_feature.md`

---

## 1. Executive Summary

Safeword today assumes one couple: heterosexual, binary-gendered, and
vanilla. The referee personas are hardcoded Adam (blue) and Eve (pink), the
home screen greets every user "Welcome Back, Adam!", session routes carry
`partner1Name: 'Adam', partner2Name: 'Eve'` as literals, and the consent
topics (birth control among them) are offered and scored identically for
every pair. Gender and pronouns are collected at onboarding and then never
used.

This PRD adds two connected capabilities:

1. **Couple configuration** — capture the user's sexual orientation
   (optional) and the partner's gender/pronouns, and derive the experience
   from the *pair*: referee personas, user-facing copy, and which consent
   topics are relevant and scored.

2. **Experience divisions** — a four-step spectrum each user selects at
   onboarding describing how wide a range of sexuality their Ground Rules
   should admit. Each division is a superset of the one before it. When
   partners pair, their divisions are disclosed to each other and the
   session always operates at the **most conservative of the two** — the
   mixture biases conservative, never liberal.

The most permissive division additionally carries an explicit, documented
**community extension point** for mutually-consented nonmonogamy and
polyamory protocols: no such protocols are engineered here, but the
division reserves the space and the repository defines the contribution
bar (design review, code review, ethics review).

### Goals

- No couple encounters a persona, pronoun, or consent topic that assumes
  they are someone else.
- Every session's Ground Rules reflect the most conservative of the two
  partners' divisions, automatically and visibly.
- Orientation and division are first-class, revisitable preferences — set
  at onboarding, changeable in Settings.
- The nonmonogamy/polyamory design space is opened to community
  contribution without shipping any of it.

### Success Metrics

- 0 hardcoded persona names or gendered placeholders in session flows.
- 100% of paired sessions show the effective division and whose setting it
  is (audience-honesty pattern).
- Birth-control topic relevance follows couple configuration; score maxima
  adjust accordingly (see Open Questions).
- ≥1 community protocol RFC submitted within 6 months of release (leading
  indicator that the extension point is legible).

### Non-Goals

- Engineering nonmonogamy or polyamory session protocols (community RFC
  territory; three-gate review required).
- Matching, discovery, or any multi-partner session mechanics.
- Changing the four consent modes (Complete / Healthy / Ground Rules /
  Blitz) — divisions gate *rule templates within* Ground Rules, not modes.

---

## 2. User Stories

- As a lesbian user, I want the referees, examples, and consent topics to
  reflect my relationship, so the app doesn't read as built for someone
  else. (US-1)
- As a user with conservative boundaries, I want certainty that pairing
  with a more permissive partner can never widen my Ground Rules — only
  narrow theirs. (US-2)
- As a more permissive user, I want to see my partner's division at
  pairing time and have a prompted conversation about the difference,
  rather than discovering it mid-session. (US-3)
- As a user whose preferences change, I want to revise my orientation and
  division in Settings, with the same effect as if I'd chosen differently
  at onboarding. (US-4)
- As a community contributor, I want a documented path to propose a
  nonmonogamy protocol — what to design, what reviews it must pass, who
  decides. (US-5)
- As a privacy-conscious user, I want orientation and division to stay on
  my device except when deliberately disclosed to my paired partner over
  the encrypted channel. (US-6)

---

## 3. The Experience Division Spectrum

### 3.1 Semantics

Each division admits every kind of sexuality the previous division admits,
plus more. The widening is not a judgment of riskiness as recklessness;
later divisions admit kinds of intimacy that are less vanilla — more
emotionally or physically demanding, acquired-taste, or less likely to
work out — with the libertine division as the boundary of what the app
will represent at all.

| # | Wire name      | Display name       | Admits |
|---|----------------|--------------------|--------|
| 0 | `conservative` | Conservative       | The vanilla/strawberry core. |
| 1 | `centripetal`  | Safe Harbor        | Core plus gentle extensions; everything well-charted. |
| 2 | `liberal`      | Open Waters        | Wider range, including emotionally or physically demanding territory. |
| 3 | `libertine`    | Hedonist Libertine | The widest range the app will represent; carries the community extension point (§3.4). |

Display names approved 2026-06-10 (David). Wire names and ordinals are
fixed by this PRD.

### 3.2 The conservative-mixture rule (keystone)

```
effectiveDivision = min(myDivision, partnerDivision)
```

- Computed wherever Ground Rules templates are offered.
- A missing/unknown partner division resolves to `conservative` (index 0)
  — absence of information narrows, never widens.
- The UI always discloses the resolution using the audience-honesty
  pattern established in APP-306: *"Session rules: Safe Harbor — Alex's
  setting."*
- There is **no override**. A couple wanting wider rules changes a
  member's own division in Settings; the session never exceeds the most
  conservative member's standing choice.

This mirrors the app's existing both-party mechanics (double opt-in
proximity, two-party recording consent) and is deliberately asymmetric:
conservative preferences are load-bearing; permissive ones are capped.

### 3.3 Ground Rules integration

The Ground Rules screen already separates immutable rules from changeable
ones. Divisions act one level above:

- Each changeable rule template gains a `minimumDivision` ordinal.
- The Ground Rules screen offers only templates with
  `minimumDivision <= effectiveDivision`.
- Immutable rules remain immutable at every division.
- Existing rule templates are all classified `conservative` at migration
  time (no behavior change for existing couples until templates are
  deliberately tiered).

### 3.4 The community extension point (Libertine division)

The `libertine` division ships with only its superset rule templates. It
additionally renders a **Community Protocols card**:

> Some horizons are still being charted. Protocols for mutually consented
> nonmonogamy and polyamory aren't built into Safeword yet — this division
> keeps a seat warm for them. If you'd love to help design them, proposals
> are welcome as pull requests; each one is reviewed for design, code, and
> ethics before it sails.

The card links to `docs/experience_protocols/README.md`, created by this
PRD, containing:

- The RFC template: motivation, protocol definition, consent model, abuse
  and coercion analysis, data model, UI copy, test plan.
- The three review gates: **design review** (UX architecture fit),
  **code review** (standard), **ethics review** (named reviewers;
  explicit coercion/abuse analysis required; the conservative-mixture
  rule may never be weakened by a protocol).
- Governance: Lifesaver Labs PBC holds final approval; an accepted RFC
  precedes any implementation PR.

No enum value, schema field, or code path beyond the card and docs is
reserved for specific protocols.

---

## 4. Couple Configuration

### 4.1 Captured data

- **User** (onboarding step + Settings): `orientation` — optional enum
  `{heterosexual, gay, lesbian, bisexual, pansexual, asexual, queer,
  other, undisclosed}`; default `undisclosed`. Gender and pronouns already
  exist on the user.
- **Partner** (partner creation/edit): `gender` (same enum as user) and
  `preferred_pronouns` (exists today) become visible, optional fields on
  the create/edit dialogs.

### 4.2 Derived experience

A pure resolver (`CoupleConfiguration.of(user, partner)`) derives:

- **Personas**: referee pair names/colors. Adam & Eve remain the default
  skin; pairs where that framing is wrong get neutral or matched personas.
  All hardcoded `'Adam'`/`'Eve'` literals (consent_home_screen greeting
  and route arguments, sobriety check args, avatars) route through the
  resolver.
- **Copy**: pronoun substitution in session and education copy.
- **Topic relevance**: each Set-up Consent topic gains a relevance
  predicate over the couple configuration. First concrete case: the
  birth-control topic for couples where pregnancy is not possible.
  **Decided (David, 2026-06-10): an irrelevant topic auto-completes** —
  it contributes its full score without requiring configuration, so
  maxima stay comparable across couples (everyone can reach 120) and no
  couple is penalized for a topic that does not apply to them. The topic
  card renders in a celebratory completed state rather than
  disappearing, preserving transparency about what was credited. Copy
  direction (warm, fun, brief — per David's tone standard): e.g.
  *"Free points — not your homework ✓"*; never clinical phrasing like
  "not applicable", never wordy.

Unknown/undisclosed values resolve to today's defaults — disclosure is
always optional and the app degrades to current behavior.

---

## 5. Functional Requirements

### Phase 1 — Capture & storage

- **FR-1.1** Onboarding gains one combined step after Personal Details:
  "Your experience" — orientation selector (optional, undisclosed
  default) and division selector (required, default `conservative`;
  the default biases conservative per §3.2).
- **FR-1.2** Each division option shows a one-paragraph honest definition
  (§3.1 semantics, not euphemism).
- **FR-1.3** Settings gains a **Preferences** section (building out the
  existing stub) where orientation and division are revisitable; changes
  take effect immediately and propagate per FR-2.x.
- **FR-1.4** Partner create/edit dialogs expose partner gender and
  pronouns (optional).
- **FR-1.5** Schema (migration 020, idempotent per the golden rule):
  `users.orientation TEXT`, `users.experience_division TEXT NOT NULL
  DEFAULT 'conservative'`, `partners.gender TEXT`,
  `partners.stated_division TEXT`, `partners.division_verified INTEGER
  NOT NULL DEFAULT 0`, `partners.division_disclosed_at TEXT`.

### Phase 2 — Disclosure at pairing & the conservative mixture

- **FR-2.1** During QR pairing, each side sends its division over the
  sealed channel (new `division_sync` message type, or a field on
  `status_sync`). Received values store as `stated_division` with
  `division_verified = 1`. The division is **never** carried in the BLE
  advertisement or QR payload — advertisements broadcast to everyone in
  radio range; disclosure happens only inside the encrypted channel.
- **FR-2.2** **Disclosure timing (decided 2026-06-10): self-preview
  before, mutual disclosure immediately after.**
  - *Before pairing*: the pairing screen shows the user their **own**
    division ("Sharing when you pair: Safe Harbor · change in
    Settings"). No partner-facing display, no added dialog before the
    QR scanner.
  - *On completion*, when divisions differ, both phones show the
    **disclosure moment**: each partner's division by name, the effective
    (more conservative) division, and a short, fun conversation starter —
    e.g. *"Alex: Safe Harbor. You: Open Waters. Together: Safe Harbor —
    the cozier pick wins. Good chat to have while you're this close."*
    Equal divisions get one happy line: *"You two match: Open Waters."*
  - *Rationale*: a division shown to the partner before the bond exists
    acts as an admission gate and invites performative selection;
    disclosed seconds later it frames as "what shapes our rules." The
    conservative-mixture rule makes deferral safe — late discovery can
    never widen the conservative partner's rules. (An alternative —
    partner-facing display on the QR screen plus a pre-scan dialog — was
    considered and declined for ceremony friction and open-air
    disclosure before the encrypted channel exists.)
- **FR-2.3** For partners without the app, the user may record the
  partner's stated division on the partner profile; it stores with
  `division_verified = 0` and the UI labels it "as told to you" wherever
  shown.
- **FR-2.4** Ground Rules offers only templates admitted by
  `effectiveDivision` (§3.3) and shows the honesty line (whose setting
  capped the session).
- **FR-2.5** A division change in Settings re-syncs over BLE at next
  connection and triggers the disclosure moment again if the difference
  changed.

### Phase 3 — Couple configuration applied

- **FR-3.1** Persona resolver replaces all hardcoded Adam/Eve literals;
  greeting uses the user's actual display name.
- **FR-3.2** Pronoun substitution utility applied to session copy.
- **FR-3.3** Topic relevance predicates; birth-control topic follows
  couple configuration (scoring treatment per §9 decision).
- **FR-3.4** Libertine division renders the Community Protocols card;
  `docs/experience_protocols/README.md` and RFC template land in-repo.
- **FR-3.5** LearnMore placeholder gains the divisions explainer page
  (first real education content).

---

## 6. Technical Requirements

- **Models**: `ExperienceDivision` ordered enum (wire + display +
  one-paragraph definition + `min()` helper); `Orientation` enum;
  `CoupleConfiguration` pure resolver — all unit-testable without I/O.
- **Migration 020**: columns per FR-1.5; idempotent PRAGMA guards;
  `database_config.dart` 19→20; build_runner regen.
- **BLE**: `division_sync` over the existing sealed channel via
  `PartnerMessageCodec` (new `PartnerMessageType`); staleness rules as for
  `green_status`.
- **Privacy boundaries**: orientation and division are **never** written
  to the cloud relay document (not even encrypted — no relay feature needs
  them), never logged, never in analytics events. Disclosure to the
  partner happens only over the sealed BLE channel or by the user's
  manual entry.
- **Repository pattern**: extend `PartnerDeviceRepository`/user repo with
  typed accessors; **typed `Variable` binds for all nullable writes**
  (the sqflite_sqlcipher null-bind lesson from APP-306).
- **Testing** (test-first per CLAUDE.md): enum ordering + min-rule matrix;
  resolver matrix over orientation × gender pairs incl. undisclosed;
  migration 020 idempotency; division_sync round-trip over fake
  transports; disclosure-moment widget tests (differ vs equal); Ground
  Rules template gating; topic-relevance predicates.

---

## 7. Non-Functional Requirements

- **Privacy**: §6 boundaries; History/audit entries reference divisions by
  effective value only where needed for session records.
- **Safety**: the conservative-mixture rule is enforced in the service
  layer, not the UI — no screen can construct a session above the
  effective division.
- **Accessibility**: division selectors are text-first (no color-only
  meaning); definitions written at a general reading level.
- **Tone**: definitions are honest and non-judgmental in both directions —
  conservative is not "limited," libertine is not "reckless."
- **i18n-readiness**: persona/copy substitution goes through one resolver
  so future localization has a single seam.

---

## 8. Implementation Plan

- **Phase 1** ✅ DONE (capture & storage): migration 020, enums/resolver,
  onboarding step, Settings Preferences, partner dialog fields. Commits
  0995dde, 6b30243, efb7a89, 59573dc.
- **Phase 2** ✅ DONE (disclosure & mixture): division_sync, pairing
  disclosure moment, conservative-mixture rule, Ground Rules gating.
  Commit ea4e943.
- **Phase 3** ✅ DONE (couple configuration applied): CoupleConfiguration
  persona/pronoun resolver (greeting + avatars de-placeholdered),
  birth-control relevance + auto-complete scoring (infer-but-editable),
  community protocols card + docs/experience_protocols/, LearnMore
  divisions explainer. Commits a49dad6, 8026a7d, ac1742e.

Each phase is independently shippable; Phase 2 depends on Phase 1; Phase 3
on Phase 1 only.

**Birth-control auto-complete:** ✅ wired into live scoring (commit
a0810c6). David's decision (2026-06-13): full credit (25 pts) when
pregnancy isn't a concern, editable override on the topic card.

**Ground Rules rule-tiering:** ✅ implemented (commit 28a2f24). Tiers,
approved by David 2026-06-13:
- dirty talk → Safe Harbor
- soft spanking → Open Waters
- soft slapping → Open Waters
- cum in mouth → Open Waters
- anal play → Open Waters for a gay **male** couple; Hedonist Libertine
  for lesbian, heterosexual, or unknown couples (orientation-conditional
  via `maleCoupleMinimumDivision`).

**Remaining wiring (deferred):** the Ground Rules launch still defaults
`effectiveDivision = conservative` and `maleCouple = false` (the safe,
stricter case) until the consent flow passes the couple's resolved
division and gender composition into the screen — the same
launch-path-data deferral as `effectiveDivision`. The model + gating +
tiers are complete and tested.

---

## 9. Decisions Log (was: Open Questions)

All resolved 2026-06-10 with David Clayman:

1. **Division display names**: Conservative / Safe Harbor / Open Waters /
   Hedonist Libertine. Approved.
2. **Score maxima under topic relevance**: irrelevant topics
   **auto-complete** — full score credited, maxima stay comparable across
   couples, card renders in a "not applicable to you two" completed state
   (§4.2).
3. **Onboarding placement**: asked at onboarding. No catch-up flow needed
   — there are no existing users to migrate.
4. **Ethics reviewers**: David Clayman (inventor) is the sole named
   reviewer initially; additional reviewers will be recruited before the
   first community RFC is accepted. The `docs/experience_protocols/`
   governance doc states this plainly rather than implying a panel that
   does not exist yet.
5. **Disclosure timing**: self-preview before pairing, mutual disclosure
   immediately after (FR-2.2, with rationale and the declined
   alternative). Post-pairing persistent visibility: the partner's
   division appears at **Ground Rules time and in the disclosure
   moment**, not as a persistent badge on the partner profile —
   persistent display risks status-labeling a partner; the rules screen
   is where the value is load-bearing.
