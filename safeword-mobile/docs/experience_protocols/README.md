# Experience Protocols — Community Contribution

Safeword's experience divisions (Conservative · Safe Harbor · Open Waters ·
Hedonist Libertine) describe how wide a range of intimacy a couple's Ground
Rules admit. The widest division, **Hedonist Libertine**, reserves space for
protocols Safeword does **not** ship — most notably protocols for **mutually
consented nonmonogamy and polyamory**.

This directory is where those protocols are proposed, reviewed, and (if
accepted) specified before any code is written. The reservation is
deliberate: the design problem is hard and the ethics are serious, so the
project invites the community to help rather than ship something unconsidered.

## What is and isn't built

- **Built:** the division spectrum, the conservative-mixture rule (a session
  always runs at the most conservative of the two partners' divisions), and
  Ground Rules gating by division.
- **Not built:** any nonmonogamy/polyamory session mechanics, multi-partner
  data model, matching, or discovery. The Libertine division shows a card
  pointing here; that is the entire surface today.

## The three review gates

Every proposed protocol must pass all three, in order, before implementation:

1. **Design review** — does it fit Safeword's UX architecture and the
   honest, both-party, warmth-plus-honesty patterns the app is built on?
2. **Code review** — standard engineering review of the implementation PR
   that follows an accepted RFC.
3. **Ethics review** — an explicit coercion-and-abuse analysis. A protocol
   may **never** weaken the conservative-mixture rule, the double-opt-in
   patterns, or any partner's ability to set and keep firm boundaries.
   Consent must be mutual, revocable, and verifiable.

## Governance

Lifesaver Labs PBC holds final approval. An accepted RFC always precedes an
implementation PR — no protocol logic is merged from an RFC alone.

**Ethics reviewers:** David Clayman (inventor) is the sole named ethics
reviewer at this time. Additional reviewers will be recruited before the
first community RFC is accepted; this document will name them when they are.
Until then, RFCs may be submitted and will receive design feedback, but none
will be *accepted* (gate 3 cannot yet be satisfied by a panel).

## How to propose a protocol

1. Copy [`RFC_TEMPLATE.md`](RFC_TEMPLATE.md) to
   `docs/experience_protocols/rfc/NNNN-short-title.md` (next free number).
2. Fill every section honestly — especially the coercion/abuse analysis.
3. Open a pull request. Expect design-review feedback first; code and ethics
   review follow only once design is sound.
