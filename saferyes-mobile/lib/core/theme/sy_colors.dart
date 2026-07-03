// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

/// Safer Yes color tokens.
///
/// Single source of truth: `design/saferyes-mobile/README.md` ("Color tokens").
/// Do not introduce ad-hoc colors in widgets — add a token here if the design
/// HTML uses a hex value not yet covered.
abstract final class SyColors {
  // Sage (primary)
  static const Color sage = Color(0xFF5E7B60);
  static const Color sageDeep = Color(0xFF55875D);
  static const Color sageSuccess = Color(0xFF3E7A46);
  static const Color sageTint = Color(0xFFE7EEE4);
  static const Color sageTint2 = Color(0xFFEEF0E9);
  static const Color sageTint3 = Color(0xFFF2F4EF);

  // Ink (text)
  static const Color ink = Color(0xFF2C3229);
  static const Color ink2 = Color(0xFF3E4A3F);
  static const Color ink2Alt = Color(0xFF3C4237);
  static const Color muted = Color(0xFF848A7E);
  static const Color mutedLight = Color(0xFFAEB5A8);
  static const Color mutedLight2 = Color(0xFFC2C8BC);

  // Surfaces
  static const Color canvas = Color(0xFFF5F6F0);
  static const Color sheetCanvas = Color(0xFFFAFBF7);
  static const Color card = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE4E8DE);
  static const Color scrim = Color(0x731E261E); // rgba(30,38,30,.45)

  // Gold (bond / milestone)
  static const Color gold = Color(0xFFC79A4B);
  static const Color goldGradientStart = Color(0xFFF0DCA8);
  static const Color goldTint = Color(0xFFF3EAD3);
  static const Color goldTint2 = Color(0xFFEDE3CF);
  static const Color goldTint3 = Color(0xFFFBF3E2);
  static const Color goldText = Color(0xFF8A6A2C);
  static const Color goldText2 = Color(0xFFB07D1E);
  static const Color goldText3 = Color(0xFFC1902F);
  static const Color goldTextMuted = Color(0xFF6C6249);

  // Dark green (immersive screens)
  static const Color darkGreen = Color(0xFF232B24);
  static const Color darkGreen2 = Color(0xFF26302A);
  static const Color darkGreenText = Color(0xFFCBD4C9);

  // Alert red
  static const Color red = Color(0xFFBE5747);
  static const Color red2 = Color(0xFFB5564A);
  static const Color redTint = Color(0xFFF2E1DD);
  static const Color redTint2 = Color(0xFFF3E0DC);
  static const Color redDark = Color(0xFF3A2422);
  static const Color redText = Color(0xFFE89A8B);
  static const Color redText2 = Color(0xFFC99B93);
  static const Color redDisabled = Color(0xFFE2C9C3);

  // Info blue
  static const Color infoBlue = Color(0xFF3F6FA8);
  static const Color infoBlueDark = Color(0xFF2E4A6B);
  static const Color infoBlueTint = Color(0xFFEAF1FA);

  // Card shadow: 0 1px 4px rgba(44,50,41,.05)
  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x0D2C3229),
    offset: Offset(0, 1),
    blurRadius: 4,
  );
}
