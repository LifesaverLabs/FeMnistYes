// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// White card shell (design README: radius 18–22, padding ~15×18,
/// shadow 0 1px 4px rgba(44,50,41,.05)).
class SyCard extends StatelessWidget {
  const SyCard({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
    this.color = SyColors.card,
    this.border,
    this.onTap,
    this.clip = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color color;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final bool clip;

  @override
  Widget build(final BuildContext context) {
    final Widget card = Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: const [SyColors.cardShadow],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}

/// 44×44 tinted icon well (rounded square, radius 12) used in list rows.
class SyIconWell extends StatelessWidget {
  const SyIconWell({
    super.key,
    required this.icon,
    this.size = 44,
    this.radius = 12,
    this.background = SyColors.sageTint,
    this.iconColor = SyColors.sage,
    this.iconSize = 23,
    this.fill = false,
    this.circle = false,
  });

  final IconData icon;
  final double size;
  final double radius;
  final Color background;
  final Color iconColor;
  final double iconSize;
  final bool fill;
  final bool circle;

  @override
  Widget build(final BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor,
        fill: fill ? 1 : 0,
      ),
    );
  }
}

/// Colored circle avatar with a single initial (no raster images by design).
class SyAvatar extends StatelessWidget {
  const SyAvatar({
    super.key,
    required this.initial,
    required this.color,
    this.size = 44,
    this.fontSize,
    this.border,
  });

  final String initial;
  final Color color;
  final double size;
  final double? fontSize;
  final BoxBorder? border;

  @override
  Widget build(final BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration:
          BoxDecoration(color: color, shape: BoxShape.circle, border: border),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: 'Albert Sans',
          fontSize: fontSize ?? size * 0.4,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
