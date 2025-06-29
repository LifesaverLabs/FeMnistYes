// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:steadyyes/main.dart';

class ConsentScoreFAB extends StatefulWidget {
  const ConsentScoreFAB({super.key, this.shrink = false});
  final bool shrink;

  @override
  State<ConsentScoreFAB> createState() => _ConsentScoreFABState();
}

class _ConsentScoreFABState extends State<ConsentScoreFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late ConfettiController _confettiController;

  int _previousScore = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      lowerBound: 0.95,
      upperBound: 1.05,
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );

    _pulseController.addStatusListener((final status) {
      if (status == AnimationStatus.completed) {
        _pulseController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final currentScore = context.select<ConsentProgressProvider, int>(
      (final p) => p.currentScore,
    );

    if (_previousScore != currentScore) {
      _pulseController.forward(from: 0.95);

      if (currentScore == 110 && _previousScore < 110) {
        _confettiController.play();
      }

      _previousScore = currentScore;
    }

    final color = _colorForScore(currentScore);

    return AnimatedScale(
      scale: widget.shrink ? 0.7 : 1.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: _pulseController.drive(CurveTween(curve: Curves.easeInOut)),
            child: FloatingActionButton.extended(
              backgroundColor: color,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Current consent score: $currentScore/110'),
                  ),
                );
              },
              icon: const Icon(Icons.grade),
              label: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (final child, final anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  '$currentScore',
                  key: ValueKey(currentScore),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.3,
              numberOfParticles: 20,
              maxBlastForce: 25,
              minBlastForce: 10,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Color _colorForScore(final int score) {
    if (score >= 100) {
      return Colors.green.shade700;
    }
    if (score >= 92) {
      return Colors.green;
    }
    if (score >= 85) {
      return Colors.lightGreen;
    }
    if (score >= 80) {
      return Colors.orange;
    }
    if (score >= 75) {
      return Colors.deepOrange;
    }
    return Colors.red;
  }
}
