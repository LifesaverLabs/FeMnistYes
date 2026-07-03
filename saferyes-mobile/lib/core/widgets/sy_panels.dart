// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// Advisory / caution panel: gold tint with a leading icon and warm text.
class SyAdvisoryPanel extends StatelessWidget {
  const SyAdvisoryPanel({
    super.key,
    required this.text,
    this.icon,
    this.background = SyColors.goldTint,
    this.textColor = SyColors.goldTextMuted,
    this.iconColor = SyColors.goldText,
    this.textSpan,
    this.radius = 14,
  });

  final String text;
  final TextSpan? textSpan;
  final IconData? icon;
  final Color background;
  final Color textColor;
  final Color iconColor;
  final double radius;

  @override
  Widget build(final BuildContext context) {
    final TextStyle style = TextStyle(
      fontFamily: 'Albert Sans',
      fontSize: 12.5,
      color: textColor,
      height: 1.45,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: textSpan != null
                ? Text.rich(textSpan!, style: style)
                : Text(text, style: style),
          ),
        ],
      ),
    );
  }
}

/// Privacy reassurance panel: dark card with light text — used to state
/// on-device/encryption guarantees.
class SyPrivacyPanel extends StatelessWidget {
  const SyPrivacyPanel({
    super.key,
    required this.text,
    this.icon,
    this.title,
    this.radius = 16,
  });

  final String text;
  final String? title;
  final IconData? icon;
  final double radius;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyColors.darkGreen2,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: SyColors.darkGreenText),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      title!,
                      style: const TextStyle(
                        fontFamily: 'Albert Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'Albert Sans',
                    fontSize: 12,
                    color: SyColors.darkGreenText,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
