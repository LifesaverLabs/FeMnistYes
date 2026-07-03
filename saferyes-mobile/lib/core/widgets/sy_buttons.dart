// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// Full-width primary button: sage fill, white 700 text, radius 15–16.
class SyPrimaryButton extends StatelessWidget {
  const SyPrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.background = SyColors.sage,
    this.foreground = Colors.white,
    this.disabledBackground,
    this.radius = 15,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.fontSize = 14.5,
  });

  final String label;

  /// Null renders the disabled style and ignores taps.
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color? disabledBackground;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  @override
  Widget build(final BuildContext context) {
    final bool enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: enabled
              ? background
              : (disabledBackground ?? SyColors.mutedLight2),
          borderRadius: BorderRadius.circular(radius),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

/// Secondary button: sage text on sage tint.
class SySecondaryButton extends StatelessWidget {
  const SySecondaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.foreground = SyColors.sage,
    this.background = SyColors.sageTint,
    this.radius = 15,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
  });

  final String label;
  final VoidCallback? onTap;
  final Color foreground;
  final Color background;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(radius),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

/// Small pill button ("Pair", "Continue", "Start" accessories).
class SyPillButton extends StatelessWidget {
  const SyPillButton({
    super.key,
    required this.label,
    this.onTap,
    this.background = SyColors.sage,
    this.foreground = Colors.white,
  });

  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

/// Plain sage text link button.
class SyTextButton extends StatelessWidget {
  const SyTextButton({
    super.key,
    required this.label,
    this.onTap,
    this.color = SyColors.sage,
    this.fontSize = 13,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: padding,
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}
