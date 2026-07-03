// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// List row: leading widget + title/subtitle stack + trailing accessory
/// (chevron by default).
class SyListRow extends StatelessWidget {
  const SyListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.chevron = true,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
    this.titleSize = 14.5,
    this.gap = 12,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double titleSize;
  final double gap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: gap)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: titleSize,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                  ),
                  if (subtitleWidget != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: subtitleWidget,
                    )
                  else if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontFamily: 'Albert Sans',
                          fontSize: 12,
                          color: SyColors.muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (chevron)
              const Icon(
                Symbols.chevron_right,
                size: 20,
                color: SyColors.mutedLight,
              ),
          ],
        ),
      ),
    );
  }
}

/// Overlay header back row: `arrow_back_ios_new` 18px + label, sage, w600.
class SyBackRow extends StatelessWidget {
  const SyBackRow({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.arrow_back_ios_new, size: 18, color: SyColors.sage),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SyColors.sage,
            ),
          ),
        ],
      ),
    );
  }
}

/// Uppercase overline/eyebrow label (11–13px, w700, letter-spacing .06em).
class SyOverline extends StatelessWidget {
  const SyOverline(
    this.text, {
    super.key,
    this.size = 12,
    this.color = SyColors.muted,
  });

  final String text;
  final double size;
  final Color color;

  @override
  Widget build(final BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Albert Sans',
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: size * 0.06,
        color: color,
      ),
    );
  }
}

/// Thin divider used between card rows (1px #EEF0E9, optional left inset).
class SyRowDivider extends StatelessWidget {
  const SyRowDivider({super.key, this.insetLeft = 50});

  final double insetLeft;

  @override
  Widget build(final BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: insetLeft),
      height: 1,
      color: SyColors.sageTint2,
    );
  }
}
