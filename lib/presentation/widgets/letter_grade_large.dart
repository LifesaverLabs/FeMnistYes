import 'package:flutter/material.dart';

List<Color> getGradientForGrade(int grade) {
  if (grade >= 90)
    return [Colors.green.shade400, Colors.green.shade700]; // A or better
  if (grade >= 85)
    return [Colors.lime.shade300, Colors.yellow.shade600]; // B+
  if (grade >= 80)
    return [Colors.yellow.shade300, Colors.orange.shade400]; // B
  return [Colors.red.shade300, Colors.red.shade700]; // B- or below
}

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
      >= 101 && <= 105 => 'O',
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

    return Column(
      children: [
        Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Container(
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
            ),
            Text(
              letterGrade,
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 0.9, // Shrinks vertical space above/below
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Text(
          widget.grade.toString(),
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
