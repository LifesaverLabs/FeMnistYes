// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The single home for the app's fabricated demo partner.
///
/// Safer Yes is meant to be used by two paired devices: the partner's identity
/// (name, initial, attested date of birth) arrives over the encrypted pairing
/// channel from the *other* device's exchanged profile card. None of that is
/// hard-coded in the app.
///
/// For a standalone, single-device demo — screenshots, a walkthrough, local
/// development without a second emulator — the app still needs *something* to
/// stand in for a linked partner. That stand-in lives here, and only here:
///
///   * a GENERIC partner (no fabricated person, no real name), and
///   * the handful of seed collections listed under "Demo seed inventory"
///     below, each tagged in its own file with `// DEMO SEED`.
///
/// To run pairing-only against a real partner on another device/emulator,
/// delete this file and the `// DEMO SEED` blocks it points to; the app then
/// shows an unlinked state until a real pairing supplies the partner.
///
/// Demo seed inventory (grep `DEMO SEED` to find each):
///   * lib/features/journal/models/journal_entry.dart — seeded session history
///   * lib/features/journal/models/score_trend.dart    — seeded score trend
///   * lib/features/places/models/place.dart           — the shared place
library;

/// Display name for the generic demo partner. A real pairing replaces this
/// with the partner's own name from their exchanged card.
const String kDemoPartnerName = 'Partner';

/// Avatar initial for the generic demo partner.
const String kDemoPartnerInitial = 'P';

/// Avatar background color for the generic demo partner (terracotta).
const int kDemoPartnerColor = 0xFFA76B4F;

/// Label for a previous (no-longer-linked) partner in seeded history. Kept
/// deliberately anonymous — past partners are never named.
const String kDemoPreviousPartnerName = 'a previous partner';

/// Date of birth attested on the demo partner's exchanged profile card. Only
/// used to demonstrate the pairing legality check on a single device; a real
/// pairing carries the partner's own attested date of birth instead.
const String kDemoPartnerAttestedDob = '1998-09-14';

/// Human-readable form of [kDemoPartnerAttestedDob] for the confirm-partner
/// screen ("Born Sep 14, 1998 · …").
const String kDemoPartnerAttestedDobLong = 'Sep 14, 1998';
