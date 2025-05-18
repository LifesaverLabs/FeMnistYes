import 'package:flutter/material.dart';

class ConsentScoreValidator {
  static String? validateScore(String? value, int maxScore, String consentMode) {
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
        case 'Instant Bystander':
          return 'Score can not exceed $maxScore.\n\nTo give or get a higher score, try Healthy Consent or Quick Consent next time.';
        case 'Quick Consent':
          return 'Score can not exceed $maxScore.\n\nTo give or get a higher score, try Healthy Consent next time.';
        case 'Healthy Consent':
          return "Score can not exceed $maxScore.\n\nThat's the very highest score possible in any mode.";
        default:
          return 'Score cannot exceed $maxScore.';
      }
    }
    return null;
  }
}
