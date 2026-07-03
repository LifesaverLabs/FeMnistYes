// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Verbatim user-facing copy for the ground-rules editor.
/// Sources: docs/design_specs/03_rules_bc_journal.md §1 and
/// docs/design_specs/07_state_and_behavior.md §4.19.
library;

/// The default agreed rules.
const List<String> groundRulesDefaultRules = [
  'Condoms, every time',
  'Check in before anything new',
  '“Yellow” means pause, no questions',
];

/// Default confirmation stamp.
const String groundRulesDefaultStamp = 'May 12';

/// Stamp written when the partner confirms a change.
const String groundRulesStampToday = 'today';

/// Row sub while a change is awaiting the partner.
const String groundRulesAwaitingRowSub =
    'Change sent — waiting for your partner';

// ── Suggestions (sex-pair aware, spec 07 §4.19) ─────────────────────────────

const String groundRulesSuggestChoking = 'No choking';
const String groundRulesSuggestAnal = 'No anal sex';
const String groundRulesSuggestPhones = 'Phones stay out of reach';
const String groundRulesSuggestPhotos = 'No photos, ever';
const String groundRulesSuggestSober = 'Nothing new without a sober yes';

// ── Edit view (spec 03 §1.1) ────────────────────────────────────────────────

const String groundRulesTitle = 'Ground rules';
const String groundRulesSubtitle =
    "Yours together, not one person's. Any change — adding or removing — "
    'only takes effect after your partner confirms it on their phone.';
const String groundRulesAddPlaceholder = 'Add a rule, in your own words';
const String groundRulesSuggestionsLabel = 'Rules other couples use';
const String groundRulesTipLine =
    'Keep them short and sayable — a rule you can quote out loud at midnight '
    'is a rule that works.';
const String groundRulesSendCta = 'Send changes to your partner';

// ── Sent view (spec 03 §1.2) ────────────────────────────────────────────────

const String groundRulesSentTitle = 'Sent to your partner';
const String groundRulesSentBody =
    'The current rules stay in force until your partner confirms on their '
    'phone. Rules are a two-signature document — neither of you can change '
    'them alone.';
const String groundRulesSentSimulateCta = 'Simulate your partner confirming';
const String groundRulesSentCloseCta =
    'Close — your partner can confirm later';

// ── "Why no choking" info view (spec 03 §1.3) ───────────────────────────────

const String groundRulesInfoChokingTitle = 'Why choking is always a no';
const String groundRulesInfoChokingLede =
    'Choking — any pressure on the neck — is the single most dangerous thing '
    'people do in bed, and the app treats it as a hard line, not a preference.';
const String groundRulesInfoChokingReason1Title =
    'It can kill in seconds, not minutes';
const String groundRulesInfoChokingReason1Body =
    'Enough pressure to close the blood vessels in the neck can cause '
    'blackout in about ten seconds and death within minutes — with no '
    'reliable warning in the moment.';
const String groundRulesInfoChokingReason2Title =
    'The damage is often invisible';
const String groundRulesInfoChokingReason2Body =
    'Strangulation can injure the airway, blood vessels, and brain with no '
    'marks on the skin. Harm — including a stroke — can arrive hours or days '
    'later.';
const String groundRulesInfoChokingReason3Title = "Consent can't make it safe";
const String groundRulesInfoChokingReason3Body =
    "Unlike other limits, this isn't a matter of taste. There's no technique "
    'that makes pressure on the neck reliably safe, so Safer Yes recommends '
    'every couple rule it out.';
const String groundRulesInfoChokingFootnote =
    "If choking is something you're drawn to, that's worth talking through "
    'with a knowledgeable clinician or educator — not improvising in the '
    'moment.';
const String groundRulesInfoChokingAddCta = 'Add “No choking” to our rules';

// ── "Why we suggest no anal" info view (spec 03 §1.4) ───────────────────────

const String groundRulesInfoAnalTitle = 'Why we suggest ruling out anal';
const String groundRulesInfoAnalLede =
    'This one is a strong recommendation, not an absolute — the choice is '
    "yours. Here's the reasoning behind offering it, especially for "
    'different-sex couples.';
const String groundRulesInfoAnalReason1Title = "It's frequently painful";
const String groundRulesInfoAnalReason1Body =
    'The area has no natural lubrication and a tight ring of muscle, so for '
    'many people — especially without a lot of preparation — it ranges from '
    'uncomfortable to genuinely painful.';
const String groundRulesInfoAnalReason2Title = "The upside isn't symmetrical";
const String groundRulesInfoAnalReason2Body =
    "For men the prostate can make it pleasurable. Women don't have a "
    "prostate, so for a woman with a male partner there's real potential for "
    'pain without the corresponding source of pleasure — the risk and reward '
    "don't balance.";
const String groundRulesInfoAnalReason3Title = 'Higher physical risk';
const String groundRulesInfoAnalReason3Body =
    'Delicate tissue tears more easily, which raises the chance of injury '
    'and of passing STIs. If you do choose it, going slow, using plenty of '
    'lubricant, and a condom all matter.';
const String groundRulesInfoAnalFootnote =
    'Bodies and preferences differ. If you both want it and it feels good, '
    "that's your call — this rule is here so no one feels pushed into it.";
const String groundRulesInfoAnalAddCta = 'Add “No anal sex” to our rules';
