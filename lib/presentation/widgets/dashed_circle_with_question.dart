// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

class DashedCircleWithQuestion extends StatelessWidget {
  const DashedCircleWithQuestion({super.key, this.radius = 30});
  final double radius;

  @override
  Widget build(final BuildContext context) => SizedBox(
    width: radius * 2,
    height: radius * 2,
    child: Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          size: Size(radius * 2, radius * 2),
          painter: DashedCirclePainter(),
        ),
        const Icon(Icons.question_mark, size: 24),
      ],
    ),
  );
}

class DashedCirclePainter extends CustomPainter {
  @override
  void paint(final Canvas canvas, final Size size) {
    const dashLength = 5;
    const gapLength = 5;
    final Paint paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final radius = size.width / 2;
    final center = Offset(radius, radius);

    final circumference = 2 * pi * radius;
    final dashCount = (circumference / (dashLength + gapLength)).floor();
    final angleStep = 2 * pi / dashCount;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * angleStep;
      final x1 = center.dx + radius * cos(startAngle);
      final y1 = center.dy + radius * sin(startAngle);
      final x2 =
          center.dx +
          radius *
              cos(
                startAngle + angleStep * dashLength / (dashLength + gapLength),
              );
      final y2 =
          center.dy +
          radius *
              sin(
                startAngle + angleStep * dashLength / (dashLength + gapLength),
              );
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(final CustomPainter oldDelegate) => false;
}
