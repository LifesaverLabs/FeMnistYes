// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/presentation/theme/app_colors.dart';

/// Persistent "recording is happening" banner (APP-309).
///
/// For a consent app, "am I being recorded right now?" must never be
/// ambiguous — the audit found conflict recording was tracked in state
/// with no on-screen indication. This pill sits on the listening screen
/// whenever a conflict recording is live: a pulsing red dot, plain
/// words, and a screen-reader live region so the state change is
/// announced, not just painted.
class RecordingIndicator extends StatefulWidget {
  const RecordingIndicator({super.key});

  @override
  State<RecordingIndicator> createState() => _RecordingIndicatorState();
}

class _RecordingIndicatorState extends State<RecordingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.35,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Semantics(
    liveRegion: true,
    label: 'Recording — protecting this moment',
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.stop.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stop.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _pulse,
            child: const Icon(
              Icons.fiber_manual_record,
              color: AppColors.stop,
              size: 14,
            ),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Recording — protecting this moment',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}
