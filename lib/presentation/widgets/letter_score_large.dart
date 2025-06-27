// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/utilities/scores.dart';

class LetterScoreLarge extends StatefulWidget {
  const LetterScoreLarge({required this.score, super.key});
  final int score;

  @override
  State<LetterScoreLarge> createState() => _LetterScoreLargeState();
}

class _LetterScoreLargeState extends State<LetterScoreLarge> {
  @override
  Widget build(final BuildContext context) => Column(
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
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.shade200, Colors.blue.shade800],
                  center: const Alignment(-0.2, -0.3),
                  radius: 0.95,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.25 * 255).round()),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            Text(
              letterScore(widget.score),
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 0.9, // Shrinks vertical space above/below
                leadingDistribution: TextLeadingDistribution.even,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.black38,
                    offset: Offset(0, 4),
                  ),
                  Shadow(
                    blurRadius: 2,
                    color: Colors.white24,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          widget.score.toString(),
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
}
