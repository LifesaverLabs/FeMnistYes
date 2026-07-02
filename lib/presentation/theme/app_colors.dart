// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

/// Semantic color tokens for Safeword (APP-309).
///
/// The UX audit found ~240 raw `Colors.*` uses in the consent screens
/// alone — every hue re-decided at every call site, and a future dark
/// mode or brand adjustment meaning a hunt across every screen. These
/// tokens name the colors by what they MEAN; re-theming becomes a
/// one-file change.
///
/// Each token currently aliases the exact Material color the screens
/// already used, so migrating a call site is visually a no-op (pinned
/// by test). Tokens are [MaterialColor]s, so `.shade300` / `[800]`
/// lookups keep working unchanged.
abstract final class AppColors {
  /// Brand primary — headers, gradients, identity moments.
  static const MaterialColor brand = Colors.purple;

  /// Brand secondary — the warmer half of the couple gradient.
  static const MaterialColor brandAccent = Colors.pink;

  /// Consent-positive: green scores, agreements, celebration.
  static const MaterialColor go = Colors.green;

  /// Gentle caution: yellow-tier scores, soft warnings.
  static const MaterialColor caution = Colors.amber;

  /// Stronger caution: attention without alarm.
  static const MaterialColor warn = Colors.orange;

  /// Deep caution accent (STD-talk headline tone).
  static const MaterialColor warnDeep = Colors.deepOrange;

  /// Consent-negative: red scores, stop states, danger.
  static const MaterialColor stop = Colors.red;
}
