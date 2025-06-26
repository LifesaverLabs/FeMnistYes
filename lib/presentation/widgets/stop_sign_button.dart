// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:math' as math;

import 'package:flutter/material.dart';

class StopSignButton extends StatelessWidget {
  final String actionText;
  final String descriptionText;
  final VoidCallback onPressed;

  const StopSignButton({
    super.key,
    required this.actionText,
    required this.descriptionText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 110,
        width: 110,
        decoration: ShapeDecoration(
          shape: const RoundedPolygonBorder(sides: 8, cornerRadius: 8),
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
}

class RoundedPolygonBorder extends ShapeBorder {
  final int sides;
  final double cornerRadius;

  const RoundedPolygonBorder({required this.sides, this.cornerRadius = 10});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = Path();
    final center = rect.center;
    final radius = rect.shortestSide / 2;
    final angle = 2 * math.pi / sides;
    final rotation = angle / 2; // flat-top

    final points = List.generate(sides, (i) {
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
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect, textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}
}
