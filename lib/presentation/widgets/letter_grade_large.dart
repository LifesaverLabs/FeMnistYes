import 'package:flutter/material.dart';

class LetterGradeLarge extends StatefulWidget {
  final int grade;
  const LetterGradeLarge({super.key, required this.grade});

  @override
  State<LetterGradeLarge> createState() => _LetterGradeLargeState();
}

class _LetterGradeLargeState extends State<LetterGradeLarge> {
  @override
  Widget build(BuildContext context) {
    String letterGrade = switch (widget.grade) {
      >= 106 && <= 110 => 'O+',
      >= 101 && <= 105 => 'AA+',
      >= 97 && <= 100 => 'A+',
      >= 93 && <= 96 => 'A',
      >= 90 && <= 92 => 'A-',
      >= 87 && <= 89 => 'B+',
      >= 83 && <= 86 => 'B',
      >= 80 && <= 82 => 'B-',
      >= 77 && <= 79 => 'C+',
      >= 73 && <= 76 => 'C',
      >= 70 && <= 72 => 'C-',
      >= 67 && <= 69 => 'D+',
      >= 63 && <= 66 => 'D',
      >= 60 && <= 62 => 'D-',
      >= 0 && <= 59 => 'F',
      _ => 'Invalid grade',
    };

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: Text(
        letterGrade,
        style: TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
