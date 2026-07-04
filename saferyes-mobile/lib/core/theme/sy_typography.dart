// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// Safer Yes typography.
///
/// Lora (serif, 400/500/600) — headings, screen titles, certificates, quoted
/// prompts. Albert Sans (400/500/600/700) — body, UI labels, buttons,
/// captions. See `design/saferyes-mobile/README.md` ("Typography").
// ignore: avoid_classes_with_only_static_members — design-token namespace, mirrors SyColors
abstract final class SyType {
  static const String serif = 'Lora';
  static const String sans = 'Albert Sans';

  /// Screen title: Lora 26–28px weight 500.
  static const TextStyle screenTitle = TextStyle(
    fontFamily: serif,
    fontSize: 27,
    fontWeight: FontWeight.w500,
    color: SyColors.ink,
    height: 1.25,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: serif,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: SyColors.ink,
    height: 1.3,
  );

  /// Overline/label: 11–13px weight 700, uppercase, letter-spacing .06em.
  static TextStyle overline({final double size = 12, final Color color = SyColors.muted}) =>
      TextStyle(
        fontFamily: sans,
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: size * 0.06,
        color: color,
      );

  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: SyColors.ink2,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sans,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: SyColors.muted,
    height: 1.4,
  );

  /// Button text: 14–14.5px weight 700.
  static const TextStyle button = TextStyle(
    fontFamily: sans,
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
}
