// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Project imports:
import 'package:safeword/models/experience_preferences.dart';

/// What to show the couple when their divisions become known to each
/// other (PRD FR-2.2, the disclosure moment). Pure and copy-bearing so
/// the wording is unit-tested; the warm, brief tone is David's standard.
class DivisionDisclosure {
  const DivisionDisclosure({
    required this.mine,
    required this.theirs,
    required this.partnerName,
  });

  final ExperienceDivision mine;
  final ExperienceDivision theirs;

  /// Partner display name for the copy; "your partner" when blank.
  final String partnerName;

  String get _them => partnerName.trim().isEmpty ? 'Your partner' : partnerName;

  /// The division the couple's sessions run at — the cozier of the two.
  ExperienceDivision get effective =>
      ExperienceDivision.mostConservative(mine, theirs);

  bool get matches => mine == theirs;

  /// Card/dialog headline.
  String get headline =>
      matches ? 'You two match!' : 'You picked different lanes';

  /// One- or two-line body. Differing pairs name both lanes, the
  /// effective one, and a nudge to talk; matching pairs just celebrate.
  String get body {
    if (matches) {
      return "You're both ${mine.displayName}. Easy.";
    }
    return '$_them: ${theirs.displayName}. You: ${mine.displayName}. '
        'Together: ${effective.displayName} — the cozier pick wins. '
        "Good chat to have while you're this close.";
  }
}
