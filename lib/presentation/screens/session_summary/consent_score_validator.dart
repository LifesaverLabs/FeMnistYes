// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.
import 'package:steadyyes/models/mode_stats.dart';

class ConsentScoreValidator {
  static String? validateScore(
    final String? value,
    final int maxScore,
    final String consentMode,
  ) {
    if (value == null || value.isEmpty) {
      return 'Please enter a score.';
    }
    final intScore = int.tryParse(value);
    if (intScore == null) {
      return 'Please enter a valid number.';
    }
    if (intScore < 0) {
      return 'Score cannot be negative.';
    }
    if (intScore > maxScore) {
      switch (consentMode) {
        case 'Fast Bystander':
          return 'Score can not exceed $maxScore.\n\nTo give or get a higher score, try Complete Consent or Healthy Consent next time, where you can get up to ${modeStatsMap['Complete Consent']?.maxScore} or ${modeStatsMap['Healthy Consent']?.maxScore}, respectively.';
        case 'Complete Consent':
          return 'Score can not exceed $maxScore.\n\nTo give or get a higher score, try Healthy Consent next time, where you can get up to ${modeStatsMap['Healthy Consent']?.maxScore}.';
        case 'Healthy Consent':
          return "Score can not exceed $maxScore.\n\nThat's the very highest score possible in any mode.";
        default:
          return 'Score cannot exceed $maxScore.';
      }
    }
    return null;
  }
}
