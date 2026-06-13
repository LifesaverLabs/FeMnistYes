# RFC NNNN: <short title>

- **Author(s):**
- **Date:**
- **Status:** Draft | Design review | Code review | Ethics review | Accepted | Declined
- **Division:** Hedonist Libertine (or propose a new division)

> Read [`README.md`](README.md) first. Every section below is required.
> An RFC with an empty coercion/abuse analysis is not reviewable.

## 1. Motivation

What experience does this protocol enable, and for whom? Why does it belong
in Safeword rather than outside it?

## 2. Protocol definition

Precisely what happens, step by step — the states, the participants, and how
a session under this protocol differs from a standard two-person session.

## 3. Consent model

- How is consent obtained from **every** participant?
- How is it **revoked** mid-session, and what happens when it is?
- How is it **verified** (not merely asserted)?
- How does this interact with the **conservative-mixture rule**? (It may not
  weaken it.)

## 4. Coercion & abuse analysis  *(required — RFCs without this are not reviewed)*

- How could a bad actor misuse this protocol to pressure, coerce, isolate,
  or surveil a partner?
- What does the design do to make each of those harder, not easier?
- What is the failure mode if one participant withdraws consent and another
  ignores it?

## 5. Data model

New entities/fields, where they are stored, and their privacy boundaries.
State explicitly what, if anything, leaves the device, and why the cloud
relay / BLE advertisement boundaries from APP-306/APP-307 still hold.

## 6. UI & copy

Screens, dialogs, and copy (warm, brief, honest — per the project's tone
standard). How is each participant's status shown honestly, including
staleness and who-sees-what?

## 7. Test plan

Unit/widget/integration coverage, with explicit cases for the consent
revocation and abuse paths from sections 3 and 4.

## 8. Open questions
