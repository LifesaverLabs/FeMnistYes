import 'package:flutter/material.dart';
import 'package:saferyes/utilities/grades.dart';


class LetterGradeLarge extends StatefulWidget {
  final int grade;
  const LetterGradeLarge({super.key, required this.grade});

  @override
  State<LetterGradeLarge> createState() => _LetterGradeLargeState();
}

class _LetterGradeLargeState extends State<LetterGradeLarge> {
  @override
  Widget build(BuildContext context) {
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
              letterGrade(widget.grade),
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
