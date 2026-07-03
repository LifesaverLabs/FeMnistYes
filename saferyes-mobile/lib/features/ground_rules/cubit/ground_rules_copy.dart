// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the ground-rules editor.
/// Sources: docs/design_specs/03_rules_bc_journal.md §1 and
/// docs/design_specs/07_state_and_behavior.md §4.19.
library;

/// `GR_DEF` — the default agreed rules.
const List<String> grDefaultRules = [
  'Condoms, every time',
  'Check in before anything new',
  '“Yellow” means pause, no questions',
];

/// Default confirmation stamp.
const String grDefaultStamp = 'May 12';

/// Stamp written when Sam confirms a change.
const String grStampToday = 'today';

/// Row sub while a change is awaiting Sam.
const String grAwaitingRowSub = 'Change sent — waiting for Sam';

// ── Suggestions (sex-pair aware, spec 07 §4.19) ─────────────────────────────

const String grSuggestChoking = 'No choking';
const String grSuggestAnal = 'No anal sex';
const String grSuggestPhones = 'Phones stay out of reach';
const String grSuggestPhotos = 'No photos, ever';
const String grSuggestSober = 'Nothing new without a sober yes';

// ── Edit view (spec 03 §1.1) ────────────────────────────────────────────────

const String grTitle = 'Ground rules';
const String grSubtitle =
    "Yours together, not one person's. Any change — adding or removing — "
    'only takes effect after Sam confirms it on their phone.';
const String grAddPlaceholder = 'Add a rule, in your own words';
const String grSuggestionsLabel = 'Rules other couples use';
const String grTipLine =
    'Keep them short and sayable — a rule you can quote out loud at midnight '
    'is a rule that works.';
const String grSendCta = 'Send changes to Sam';

// ── Sent view (spec 03 §1.2) ────────────────────────────────────────────────

const String grSentTitle = 'Sent to Sam';
const String grSentBody =
    'The current rules stay in force until Sam confirms on their phone. '
    'Rules are a two-signature document — neither of you can change them alone.';
const String grSentSimulateCta = 'Simulate Sam confirming';
const String grSentCloseCta = 'Close — Sam can confirm later';

// ── "Why no choking" info view (spec 03 §1.3) ───────────────────────────────

const String grInfoChokingTitle = 'Why choking is always a no';
const String grInfoChokingLede =
    'Choking — any pressure on the neck — is the single most dangerous thing '
    'people do in bed, and the app treats it as a hard line, not a preference.';
const String grInfoChokingReason1Title = 'It can kill in seconds, not minutes';
const String grInfoChokingReason1Body =
    'Enough pressure to close the blood vessels in the neck can cause '
    'blackout in about ten seconds and death within minutes — with no '
    'reliable warning in the moment.';
const String grInfoChokingReason2Title = 'The damage is often invisible';
const String grInfoChokingReason2Body =
    'Strangulation can injure the airway, blood vessels, and brain with no '
    'marks on the skin. Harm — including a stroke — can arrive hours or days '
    'later.';
const String grInfoChokingReason3Title = "Consent can't make it safe";
const String grInfoChokingReason3Body =
    "Unlike other limits, this isn't a matter of taste. There's no technique "
    'that makes pressure on the neck reliably safe, so Safer Yes recommends '
    'every couple rule it out.';
const String grInfoChokingFootnote =
    "If choking is something you're drawn to, that's worth talking through "
    'with a knowledgeable clinician or educator — not improvising in the '
    'moment.';
const String grInfoChokingAddCta = 'Add “No choking” to our rules';

// ── "Why we suggest no anal" info view (spec 03 §1.4) ───────────────────────

const String grInfoAnalTitle = 'Why we suggest ruling out anal';
const String grInfoAnalLede =
    'This one is a strong recommendation, not an absolute — the choice is '
    "yours. Here's the reasoning behind offering it, especially for "
    'different-sex couples.';
const String grInfoAnalReason1Title = "It's frequently painful";
const String grInfoAnalReason1Body =
    'The area has no natural lubrication and a tight ring of muscle, so for '
    'many people — especially without a lot of preparation — it ranges from '
    'uncomfortable to genuinely painful.';
const String grInfoAnalReason2Title = "The upside isn't symmetrical";
const String grInfoAnalReason2Body =
    "For men the prostate can make it pleasurable. Women don't have a "
    "prostate, so for a woman with a male partner there's real potential for "
    'pain without the corresponding source of pleasure — the risk and reward '
    "don't balance.";
const String grInfoAnalReason3Title = 'Higher physical risk';
const String grInfoAnalReason3Body =
    'Delicate tissue tears more easily, which raises the chance of injury '
    'and of passing STIs. If you do choose it, going slow, using plenty of '
    'lubricant, and a condom all matter.';
const String grInfoAnalFootnote =
    'Bodies and preferences differ. If you both want it and it feels good, '
    "that's your call — this rule is here so no one feels pushed into it.";
const String grInfoAnalAddCta = 'Add “No anal sex” to our rules';
