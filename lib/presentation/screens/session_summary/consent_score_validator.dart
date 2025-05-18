import 'package:flutter/material.dart';

class ConsentScoreValidator {
  static String? validateScore(String? value, int maxScore) {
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
      return 'Score cannot exceed $maxScore.';
    }
    return null;
  }
}
