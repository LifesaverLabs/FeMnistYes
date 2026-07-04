// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

/// Safeword flash colors (spec 01 §9.1).
enum FlashColor { green, yellow, red }

/// Full-screen safeword flash overlay, replaying the prototype's
/// `swFlashPulse` keyframes (1.5s ease-out, opacity
/// 0 → .94 → .32 → .94 → .18 → 0) each time [trigger] increments.
class FlashOverlay extends StatefulWidget {
  const FlashOverlay({required this.trigger, super.key, this.color});

  final FlashColor? color;

  /// Increment to re-key the animation (prototype's `flashN`).
  final int trigger;

  @override
  State<FlashOverlay> createState() => _FlashOverlayState();
}

class _FlashOverlayState extends State<FlashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Created eagerly (not lazily) so [dispose] never forces a ticker to be
    // built during teardown when the overlay was only ever shown with a null
    // colour (no animation).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  static final TweenSequence<double> _pulse = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: .94), weight: 10),
    TweenSequenceItem(tween: Tween(begin: .94, end: .32), weight: 18),
    TweenSequenceItem(tween: Tween(begin: .32, end: .94), weight: 20),
    TweenSequenceItem(tween: Tween(begin: .94, end: .18), weight: 22),
    TweenSequenceItem(tween: Tween(begin: .18, end: 0), weight: 30),
  ]);

  @override
  void didUpdateWidget(covariant final FlashOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.color != null) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const Map<FlashColor, Color> _colors = {
    FlashColor.green: Color(0xFF4FA564),
    FlashColor.yellow: Color(0xFFE0A93A),
    FlashColor.red: Color(0xFFCE4634),
  };

  @override
  Widget build(final BuildContext context) {
    if (widget.color == null) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (final _, final _) => Opacity(
          opacity: _controller.isAnimating ? _pulse.evaluate(_controller) : 0,
          child: Container(color: _colors[widget.color]),
        ),
      ),
    );
  }
}
