import 'package:flutter/material.dart';

String letterGrade(int grade) {
  if (grade >= 106 && grade <= 110) return 'O+';
  if (grade >= 101 && grade <= 105) return 'O';
  if (grade >= 97 && grade <= 100) return 'A+';
  if (grade >= 93 && grade <= 96) return 'A';
  if (grade >= 90 && grade <= 92) return 'A-';
  if (grade >= 87 && grade <= 89) return 'B+';
  if (grade >= 83 && grade <= 86) return 'B';
  if (grade >= 80 && grade <= 82) return 'B-';
  if (grade >= 77 && grade <= 79) return 'C+';
  if (grade >= 73 && grade <= 76) return 'C';
  if (grade >= 70 && grade <= 72) return 'C-';
  if (grade >= 67 && grade <= 69) return 'D+';
  if (grade >= 63 && grade <= 66) return 'D';
  if (grade >= 60 && grade <= 62) return 'D-';
  if (grade >= 0 && grade <= 59) return 'F';
  return 'Invalid';
}

List<Color> getGradientForGrade(int grade) {
  if (grade >= 90)
    return [Colors.green.shade400, Colors.green.shade700]; // A or better
  if (grade >= 85)
    return [Colors.lime.shade300, Colors.yellow.shade600]; // B+
  if (grade >= 80)
    return [Colors.yellow.shade300, Colors.orange.shade400]; // B
  return [Colors.red.shade300, Colors.red.shade700]; // B- or below
}
