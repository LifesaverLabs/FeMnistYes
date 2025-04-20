import 'dart:math' as Math;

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
          shape: const PolygonBorder(sides: 8, borderRadius: 10),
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
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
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

class PolygonBorder extends ShapeBorder {
  final int sides;
  final double borderRadius;

  const PolygonBorder({required this.sides, this.borderRadius = 0});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final radius = rect.shortestSide / 2;
    final angle = 2 * Math.pi / sides;
    final rotation = angle / 2; // Rotate by half an angle to flat-top

    final path = Path();
    final center = rect.center;

    for (int i = 0; i < sides; i++) {
      final x = center.dx + radius * Math.cos(i * angle + rotation);
      final y = center.dy + radius * Math.sin(i * angle + rotation);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}
  
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    // TODO: implement getInnerPath
    throw UnimplementedError();
  }
}
