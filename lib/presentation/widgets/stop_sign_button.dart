// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:math' as math;

// Flutter imports:
import 'package:flutter/material.dart';

class StopSignButton extends StatelessWidget {
  const StopSignButton({
    required this.actionText,
    required this.descriptionText,
    required this.onPressed,
    super.key,
  });
  final String actionText;
  final String descriptionText;
  final VoidCallback onPressed;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onPressed,
    child: Container(
      height: 110,
      width: 110,
      decoration: const ShapeDecoration(
        shape: RoundedPolygonBorder(sides: 8, cornerRadius: 8),
        color: Colors.red,
      ),
      padding: const EdgeInsets.all(8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              actionText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              descriptionText,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
      ),
    ),
  );
}

class RoundedPolygonBorder extends ShapeBorder {
  const RoundedPolygonBorder({required this.sides, this.cornerRadius = 10});
  final int sides;
  final double cornerRadius;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(final double t) => this;

  @override
  Path getOuterPath(final Rect rect, {final TextDirection? textDirection}) {
    final path = Path();
    final center = rect.center;
    final radius = rect.shortestSide / 2;
    final angle = 2 * math.pi / sides;
    final rotation = angle / 2; // flat-top

    final points = List.generate(sides, (final i) {
      final x = center.dx + radius * math.cos(i * angle + rotation);
      final y = center.dy + radius * math.sin(i * angle + rotation);
      return Offset(x, y);
    });

    for (int i = 0; i < sides; i++) {
      final current = points[i];
      final next = points[(i + 1) % sides];
      final prev = points[(i - 1 + sides) % sides];

      final offsetToPrev = (current - prev).direction;
      final offsetToNext = (next - current).direction;

      final start = current - Offset.fromDirection(offsetToPrev, cornerRadius);
      final end = current + Offset.fromDirection(offsetToNext, cornerRadius);

      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }

      path.quadraticBezierTo(current.dx, current.dy, end.dx, end.dy);
    }

    path.close();
    return path;
  }

  @override
  Path getInnerPath(final Rect rect, {final TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(
    final Canvas canvas,
    final Rect rect, {
    final TextDirection? textDirection,
  }) {}
}
