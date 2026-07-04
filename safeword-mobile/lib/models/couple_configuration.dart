// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// A partner's pronoun set, parsed from the free-text field on the partner
/// profile ("she/her", "they/them", …). Unrecognized or empty input falls
/// back to they/them so copy is always grammatical and never misgenders by
/// guessing (APP-307 FR-3.2).
class Pronouns {
  const Pronouns({
    required this.subject,
    required this.object,
    required this.possessive,
  });

  /// Neutral default used whenever pronouns are unknown.
  static const Pronouns theyThem = Pronouns(
    subject: 'they',
    object: 'them',
    possessive: 'their',
  );

  static const Pronouns sheHer = Pronouns(
    subject: 'she',
    object: 'her',
    possessive: 'her',
  );

  static const Pronouns heHim = Pronouns(
    subject: 'he',
    object: 'him',
    possessive: 'his',
  );

  final String subject;
  final String object;
  final String possessive;

  /// Parses common forms. Matches on the subject token before the slash so
  /// "she/her", "She / Her", and a bare "she" all resolve; anything else
  /// is they/them.
  static Pronouns parse(final String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return theyThem;
    }
    final first = raw.trim().toLowerCase().split(RegExp(r'[\s/]+')).first;
    switch (first) {
      case 'she':
        return sheHer;
      case 'he':
        return heHim;
      case 'they':
        return theyThem;
      default:
        return theyThem;
    }
  }

  String _cap(final String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// Fills a template's pronoun tokens: {they} {them} {their} and their
  /// capitalized forms {They} {Them} {Their}.
  String fill(final String template) => template
      .replaceAll('{they}', subject)
      .replaceAll('{them}', object)
      .replaceAll('{their}', possessive)
      .replaceAll('{They}', _cap(subject))
      .replaceAll('{Them}', _cap(object))
      .replaceAll('{Their}', _cap(possessive));
}

/// The couple's display configuration, derived from the user and partner
/// profiles (APP-307 FR-3.1/3.2). Drives the greeting, the couple avatars,
/// and pronoun-aware copy — replacing the hardcoded Adam/Eve placeholders.
///
/// Adam & Eve remain Safeword's referee mascots (a brand element); this
/// resolver governs how the *couple* is named and addressed, not the
/// referees.
class CoupleConfiguration {
  const CoupleConfiguration({
    required this.userName,
    required this.partnerName,
    required this.partnerPronouns,
  });

  /// Builds from raw profile values, applying friendly fallbacks so copy
  /// is never blank. [partnerName] is null when no partner is linked.
  factory CoupleConfiguration.of({
    final String? userDisplayName,
    final String? partnerDisplayName,
    final String? partnerPronounsRaw,
  }) => CoupleConfiguration(
    userName: (userDisplayName == null || userDisplayName.trim().isEmpty)
        ? 'you'
        : userDisplayName.trim(),
    partnerName:
        (partnerDisplayName == null || partnerDisplayName.trim().isEmpty)
        ? null
        : partnerDisplayName.trim(),
    partnerPronouns: Pronouns.parse(partnerPronounsRaw),
  );

  /// User's own display name, or "you" when unknown.
  final String userName;

  /// Partner's display name, or null when no partner is linked.
  final String? partnerName;
  final Pronouns partnerPronouns;

  bool get hasPartner => partnerName != null;

  /// Greeting headline — the user's name, never a placeholder.
  String get greetingName => userName;

  /// How to refer to the partner in copy, falling back to "your partner".
  String get partnerLabel => partnerName ?? 'your partner';

  /// Fills partner-pronoun tokens in [template] (see [Pronouns.fill]).
  String aboutPartner(final String template) => partnerPronouns.fill(template);
}
