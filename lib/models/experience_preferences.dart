// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// The experience-division spectrum (PRD §3): how wide a range of
/// sexuality the user's Ground Rules should admit. Each division is a
/// strict superset of the one before it — the widening admits kinds of
/// intimacy that are less vanilla (more emotionally or physically
/// demanding, acquired-taste, or less likely to work out), not a
/// judgment of recklessness in either direction.
enum ExperienceDivision {
  /// The vanilla/strawberry core.
  conservative(
    'conservative',
    'Conservative',
    'The timeless classics — the well-loved core that almost every '
        'couple calls home.',
  ),

  /// Core plus gentle extensions; everything well-charted.
  centripetal(
    'centripetal',
    'Safe Harbor',
    'Everything in Conservative, plus gentle new waters to explore '
        'together — charted, cozy, and free of surprises.',
  ),

  /// Wider range, including demanding territory.
  liberal(
    'liberal',
    'Open Waters',
    'Room to roam — a wider world of intimacy, including adventures '
        'that ask a little more courage, or a little time to learn to '
        'love.',
  ),

  /// The widest range the app will represent; carries the community
  /// protocol extension point (PRD §3.4).
  libertine(
    'libertine',
    'Hedonist Libertine',
    'The widest horizon Safeword charts. What lies beyond — including '
        'mutually consented nonmonogamy — is open for the community to '
        'design together.',
  );

  const ExperienceDivision(this.wire, this.displayName, this.definition);

  /// Value stored in the database and sent over the sealed channel.
  final String wire;
  final String displayName;

  /// One-paragraph honest definition shown wherever the division is
  /// chosen (PRD FR-1.2).
  final String definition;

  /// Whether this division admits content gated at [minimum].
  bool admits(final ExperienceDivision minimum) => index >= minimum.index;

  /// The conservative-mixture rule (PRD §3.2): a session always operates
  /// at the most conservative of the two partners' divisions. A missing
  /// partner division resolves to [conservative] — absence of
  /// information narrows, never widens.
  static ExperienceDivision mostConservative(
    final ExperienceDivision mine,
    final ExperienceDivision? partners,
  ) {
    final theirs = partners ?? ExperienceDivision.conservative;
    return mine.index <= theirs.index ? mine : theirs;
  }

  /// Parses a wire value; unknown input resolves to [conservative]
  /// (fail toward the narrow end, mirroring [mostConservative]).
  static ExperienceDivision fromWire(final String? wire) =>
      ExperienceDivision.values.firstWhere(
        (final d) => d.wire == wire,
        orElse: () => ExperienceDivision.conservative,
      );

  /// Parses a wire value, or null when nothing was stored — for partner
  /// divisions, where "never disclosed" must stay distinguishable from
  /// "disclosed conservative".
  static ExperienceDivision? fromWireOrNull(final String? wire) {
    if (wire == null) {
      return null;
    }
    for (final d in ExperienceDivision.values) {
      if (d.wire == wire) {
        return d;
      }
    }
    return null;
  }
}

/// Sexual orientation, optional and self-described (PRD §4.1). Stored
/// locally only; never leaves the device except by the user's deliberate
/// disclosure. [undisclosed] is the default and is honored everywhere —
/// every derived experience falls back to today's behavior.
enum Orientation {
  heterosexual('heterosexual', 'Heterosexual'),
  gay('gay', 'Gay'),
  lesbian('lesbian', 'Lesbian'),
  bisexual('bisexual', 'Bisexual'),
  pansexual('pansexual', 'Pansexual'),
  asexual('asexual', 'Asexual'),
  queer('queer', 'Queer'),
  other('other', 'Other'),
  undisclosed('undisclosed', 'Prefer not to say');

  const Orientation(this.wire, this.displayName);

  /// Value stored in the database.
  final String wire;
  final String displayName;

  /// Parses a wire value; unknown or absent input resolves to
  /// [undisclosed].
  static Orientation fromWire(final String? wire) => Orientation.values
      .firstWhere((final o) => o.wire == wire, orElse: () => undisclosed);
}
