// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';

/// App-wide [ThemeData] built from the Safer Yes design tokens.
// ignore: avoid_classes_with_only_static_members — design-token namespace, mirrors SyColors/SyType
abstract final class SyTheme {
  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: SyColors.sage,
      primary: SyColors.sage,
      surface: SyColors.canvas,
      error: SyColors.red,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: SyColors.canvas,
      fontFamily: SyType.sans,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: const TextTheme(
        headlineMedium: SyType.screenTitle,
        titleMedium: SyType.heading,
        bodyMedium: SyType.body,
        bodySmall: SyType.caption,
        labelLarge: SyType.button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SyColors.sage,
          foregroundColor: Colors.white,
          disabledBackgroundColor: SyColors.sageTint,
          disabledForegroundColor: SyColors.mutedLight,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: SyType.button,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SyColors.sheetCanvas,
        modalBackgroundColor: SyColors.sheetCanvas,
        modalBarrierColor: SyColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SyColors.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
