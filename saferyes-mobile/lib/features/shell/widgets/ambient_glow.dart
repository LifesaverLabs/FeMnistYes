// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The live consent color the ambient glow breathes in (spec 02 §1.14).
enum AmbientColor { green, yellow }

/// The soft, continuously-breathing edge glow that rings the whole screen in
/// the current consent color during a live session (spec 02 §1.14 —
/// `AMB = { green:'#9CF0A8', yellow:'#FFCB4F' }`, keyed: stopped → none,
/// caution → yellow, else green).
///
/// It is a full-bleed `Positioned.fill` overlay painted with a [CustomPainter]
/// that reads the real canvas size, so the ring hugs the actual screen edge on
/// a phone of ANY dimension or aspect ratio — never a fixed box that would
/// fall off-screen on a taller/wider device. `null` [color] paints nothing.
class AmbientGlow extends StatefulWidget {
  const AmbientGlow({required this.color, super.key});

  final AmbientColor? color;

  @override
  State<AmbientGlow> createState() => _AmbientGlowState();
}

class _AmbientGlowState extends State<AmbientGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const Map<AmbientColor, Color> _colors = <AmbientColor, Color>{
    AmbientColor.green: Color(0xFF9CF0A8),
    AmbientColor.yellow: Color(0xFFFFCB4F),
  };

  // Breathing periods per the spec: green 4 s, yellow 2.6 s.
  static const Map<AmbientColor, Duration> _periods = <AmbientColor, Duration>{
    AmbientColor.green: Duration(milliseconds: 4000),
    AmbientColor.yellow: Duration(milliseconds: 2600),
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addListener(_repaint);
    _syncToColor();
  }

  void _repaint() => setState(() {});

  /// Drives the infinite ease-in-out breath at the color's period, or stops
  /// (and clears) when there's no glow.
  void _syncToColor() {
    final AmbientColor? color = widget.color;
    if (color == null) {
      _controller.stop();
      return;
    }
    _controller
      ..duration = _periods[color]
      ..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant final AmbientGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color) {
      _syncToColor();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_repaint)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final AmbientColor? color = widget.color;
    if (color == null) {
      return const SizedBox.shrink();
    }
    // Ease-in-out breath between a dim and a bright edge (0.45 → 1.0).
    final double breath =
        0.45 + 0.55 * Curves.easeInOut.transform(_controller.value);
    return IgnorePointer(
      child: CustomPaint(
        // Fills the parent (Positioned.fill) — the painter reads this size, so
        // the ring tracks the real screen bounds on any device.
        size: Size.infinite,
        painter: _AmbientPainter(
          color: _colors[color]!,
          intensity: breath,
        ),
      ),
    );
  }
}

/// Strokes the screen perimeter with a thick, blurred, inward-fading band of
/// [color] — the Flutter equivalent of the prototype's
/// `border: 24px solid <color>` + `box-shadow: inset 0 0 34px 6px <color>`.
///
/// The canvas is clipped to its own bounds and the stroke is centered on the
/// edge, so the outer half is clipped away and only the inner glow remains —
/// giving a ring of light that hugs the inside of the screen edge regardless
/// of size.
class _AmbientPainter extends CustomPainter {
  const _AmbientPainter({required this.color, required this.intensity});

  final Color color;
  final double intensity;

  @override
  void paint(final Canvas canvas, final Size size) {
    if (size.isEmpty) {
      return;
    }
    canvas.clipRect(Offset.zero & size);
    final RRect frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(34),
    );

    // Wide soft band centered on the edge; the outer half clips off-screen,
    // leaving a ~24px inward glow.
    final Paint band = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 48
      ..color = color.withValues(alpha: 0.38 * intensity)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 20);
    canvas.drawRRect(frame, band);

    // A crisper bright line right at the edge for the "ring of light" read.
    final Paint edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color.withValues(alpha: 0.55 * intensity)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4);
    canvas.drawRRect(frame.deflate(1.5), edge);
  }

  @override
  bool shouldRepaint(final _AmbientPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.intensity != intensity;
}
