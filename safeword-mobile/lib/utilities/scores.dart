// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// ignore_for_file: always_put_control_body_on_new_line

// Flutter imports:
import 'package:flutter/material.dart';

String letterScore(final int score) {
  if (score >= 106 && score <= 110) return 'O+';
  if (score >= 101 && score <= 105) return 'O';
  if (score >= 97 && score <= 100) return 'A+';
  if (score >= 93 && score <= 96) return 'A';
  if (score >= 90 && score <= 92) return 'A-';
  if (score >= 87 && score <= 89) return 'B+';
  if (score >= 83 && score <= 86) return 'B';
  if (score >= 80 && score <= 82) return 'B-';
  if (score >= 77 && score <= 79) return 'C+';
  if (score >= 73 && score <= 76) return 'C';
  if (score >= 70 && score <= 72) return 'C-';
  if (score >= 67 && score <= 69) return 'D+';
  if (score >= 63 && score <= 66) return 'D';
  if (score >= 60 && score <= 62) return 'D-';
  if (score >= 0 && score <= 59) return 'F';
  return 'Invalid';
}

List<Color> getGradientForScore(final int score) {
  if (score >= 90) {
    return [Colors.green.shade400, Colors.green.shade700]; // A or better
  }
  if (score >= 85) {
    return [Colors.lime.shade300, Colors.yellow.shade600]; // B+
  }
  if (score >= 80) {
    return [Colors.yellow.shade300, Colors.orange.shade400]; // B
  }
  return [Colors.red.shade300, Colors.red.shade700]; // B- or below
}

// Alias for letterScore to match expected method name
String getLetterGrade(final int score) => letterScore(score);
