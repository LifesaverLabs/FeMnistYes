// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Whether the birth-control consent topic applies to a couple, and the
/// scoring when it doesn't (APP-307 FR-3.3, decided "infer, but editable").
///
/// The app infers a default from the two recorded genders, but the couple
/// can override it either way on the topic — the inference is a starting
/// suggestion, never a locked judgment. When the topic doesn't apply it
/// auto-completes: it credits its full points so grade maxima stay
/// comparable across couples (everyone can still reach the top), and no
/// couple is asked to configure something irrelevant to them.
class BirthControlRelevance {
  BirthControlRelevance._();

  /// Where the couple's override is stored in the topic's config data.
  static const String overrideKey = 'pregnancyNotAConcern';

  /// The inferred default for "pregnancy isn't a concern for this couple":
  /// true only when both genders are known, equal, and binary (both women
  /// or both men). Everything else — unknown, differing, or non-binary —
  /// infers that it IS a concern, the safe default that keeps the topic
  /// in play. This inference is a suggestion the couple can override; it
  /// deliberately does not model trans/intersex nuance, which is why it is
  /// always editable.
  static bool inferredNotAConcern({
    final String? userGender,
    final String? partnerGender,
  }) {
    if (userGender == null || partnerGender == null) {
      return false;
    }
    final a = userGender.toUpperCase();
    final b = partnerGender.toUpperCase();
    const binary = {'MALE', 'FEMALE'};
    return a == b && binary.contains(a);
  }

  /// The couple's effective answer: the stored override when present,
  /// otherwise the inferred default.
  static bool notAConcern({
    required final Map<String, dynamic> topicConfigData,
    final String? userGender,
    final String? partnerGender,
  }) {
    final override = topicConfigData[overrideKey];
    if (override is bool) {
      return override;
    }
    return inferredNotAConcern(
      userGender: userGender,
      partnerGender: partnerGender,
    );
  }

  /// Adds the birth-control topic's full contribution when it auto-
  /// completes (not a concern) and wasn't otherwise configured — so an
  /// inapplicable topic never costs a couple points, and maxima stay
  /// comparable.
  static int scoreWithAutoComplete({
    required final int configuredScore,
    required final int topicContribution,
    required final bool notAConcern,
    required final bool alreadyConfigured,
  }) {
    if (notAConcern && !alreadyConfigured) {
      return configuredScore + topicContribution;
    }
    return configuredScore;
  }
}
