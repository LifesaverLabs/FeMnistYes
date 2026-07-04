# COMPLIANCE.md — health-data privacy readiness

> **This is not legal advice and not a compliance certification.** Compliance is
> a legal determination, and much of it is *operational* (a breach-response plan,
> a designated privacy contact, vendor agreements, records retention) — not code.
> STI/sexual-health status is among the most sensitive data categories there is,
> and Washington's My Health My Data Act carries a **private right of action**, so
> **a privacy attorney must review and sign off before launch.** This file maps
> each requirement to (a) what the app already does, (b) what code we've added,
> and (c) what remains for legal/operations.

Laws in scope (US): **Washington My Health My Data Act (MHMDA, RCW 19.373)**, the
**FTC Health Breach Notification Rule (HBNR, eff. 2024‑07‑29)**, and comparable
state laws (**California CMIA/CPRA**, Nevada SB370, Connecticut/Oregon health-data
amendments). HIPAA does **not** apply — a consumer-authorized app is generally
neither a covered entity nor a business associate; these consumer-privacy laws
fill that gap.

Why the app is in scope: it now draws health data from **multiple sources** (Apple
Health / Health Connect clinical records, user input, partner sync), which makes it
a likely "vendor of personal health records" under the HBNR, and it processes
"consumer health data" (including location) under MHMDA.

---

## Architectural strengths (already true — a strong foundation)

- **On-device only.** Consent, journal, session, and health-records data live in a
  **SQLCipher-encrypted** drift database and never sync to a cloud. Couple data
  moves **phone-to-phone over encrypted (AES-GCM/ECDH) BLE**, not a server.
- **Encryption at rest + in transit.** This matters for the HBNR: the Rule targets
  breaches of **_unsecured_** PHR data. Data encrypted per NIST guidance is
  "secured," so a lost/stolen phone (encrypted DB) is far less likely to be a
  reportable breach. Keep this posture.
- **No sale, no analytics, no ads, no third-party SDKs receiving health data.**
  MHMDA's sale-authorization regime and the "bind downstream vendors" duty are
  largely moot because nothing leaves the device to a vendor.
- **Consumer deletion** exists (journal entries, relationship history, delete
  account & all data — biometric-gated).
- **Tamper-evident audit ledger** (hash-chained, device-key-signed) supports
  proof of consent + a record of disclosures.

---

## Requirement → status map

### MHMDA — consent (cornerstone)
- **Required:** a *separate, opt-in, specific, informed, freely-given* consent
  before **collecting** consumer health data, and a **separate and distinct**
  consent before **sharing** it. Not bundled into general terms.
- **CODE ADDED:** `ConsumerHealthConsentRepository` records a **collect** consent
  and a distinct **share** consent, each timestamped + withdrawable, in the
  encrypted store. Consent is **versioned by a SHA-256 of the disclosed material**
  (`ConsumerHealthConsentTerms` = the data categories + the disclosure copy), so
  any substantive change **auto-invalidates prior consent and forces re-consent**
  — no manual version bump, and the version can't drift from what the consumer is
  shown. The STI health-records read is **gated** on collect consent
  (`StiCubit.connectHealthRecords` no longer reads without it). Sharing STI status
  with a partner is gated on share consent.
- **LEGAL TODO:** the exact consent-screen wording (must name the data categories,
  purposes, and that it's separate from the T&C) — provide the copy; wire it into
  the consent step widget (`ConsumerHealthConsentGate`, scaffolded, marked TODO).

### MHMDA — standalone consumer health data privacy policy
- **Required:** a **standalone** consumer-health-data privacy policy (separate
  from the general policy) listing categories collected, sources, purposes,
  recipients, and consumer rights, linked where data is collected.
- **CODE:** the Profile → Privacy screen exists; **a standalone Consumer Health
  Data Privacy Policy screen still needs to be added** with the required sections.
- **LEGAL TODO:** author the policy text (this is a legal document).

### MHMDA / CPRA — consumer rights (access, withdraw, delete)
- **Required:** confirm collection, access the data, **withdraw consent**, and
  **delete**.
- **CODE ADDED:** `withdrawHealthConsent()` + `deleteCollectedHealthData()` on the
  STI flow (clears the imported panels + records the withdrawal). Access/confirm:
  the panel summary shows what's on file; the **audit-ledger export** (Profile →
  Privacy) provides the access/portability record.
- **CODE TODO:** a dedicated "Your health data" view (confirm + access + delete in
  one place) and app-wide withdraw for every health-data category, not just STI.

### MHMDA — no geofencing around health facilities
- **Required:** no geofence within 2,000 ft of an in-person health-service
  location to identify/track consumers or send health-related messages.
- **STATUS:** the app captures **user-entered safe places** and the **current
  location for a 911 dispatch the user triggers** — it does **not** geofence
  health facilities. **Verify no future location feature does**, and document it.

### MHMDA — sale of consumer health data
- **Required:** unlawful to sell without a **separate written+signed
  authorization** (specific content; retain 6 years).
- **STATUS:** the app **never sells** health data. Keep it that way; no
  authorization form is needed unless that changes. State the no-sale commitment
  in the policy.

### FTC Health Breach Notification Rule
- **Required (operational):** on a breach of **unsecured** PHR identifiable health
  info — including **unauthorized *disclosure*,** not just hacks — notify affected
  individuals + the FTC (and media for 500+) **within 60 days**, naming the third
  parties that received data and the data types involved.
- **CODE SUPPORT:** encryption-at-rest/in-transit (reduces "unsecured" exposure);
  the audit ledger records disclosures (partner mirroring) so affected users +
  data types are identifiable.
- **OPERATIONAL TODO (not code):** a written breach-response plan, notification
  templates, the 60-day process, and FTC/media contacts. **Legal/ops must own
  this.**

---

## What only legal / operations can do (not code)
1. Author the **standalone consumer-health-data privacy policy** + the health-data
   **consent-screen copy** (category-specific, separate from T&C).
2. Stand up the **FTC HBNR breach-response process** (60-day notification, FTC +
   media, templates, discovery procedures).
3. Designate a **privacy contact**, retention schedule (incl. **6-year** MHMDA
   sale-authorization retention *if* selling is ever added), and data-map/records
   of processing.
4. **Google Play** medical-records access declarations and **Apple** health-data
   review requirements (both forbid using health data for ads).
5. If CommonHealth is ever wired: the **CARIN code of conduct** + their data-use
   agreement (the Health Connect path avoids this).
6. **Attorney review + sign-off** across MHMDA, HBNR, CPRA/CMIA, and any other
   states you launch in.

*Maintained by the build agent alongside the health-records feature; update as
requirements or code change.*
