// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';

/// Onboarding-local hexes from spec 06 §3 that have no shared [SyColors] token
/// (kept here rather than editing the tokens file).
abstract final class ObPalette {
  /// Body copy `#6C7264`.
  static const Color body = Color(0xFF6C7264);

  /// Footnote / skip `#9AA093`.
  static const Color faint = Color(0xFF9AA093);

  /// Amber label / dot `#8A6A2C`.
  static const Color amberText = Color(0xFF8A6A2C);

  /// Amber note bg `#F4EAD4`.
  static const Color amberNote = Color(0xFFF4EAD4);

  /// Sand tip bg `#EDE3CF`.
  static const Color sandNote = Color(0xFFEDE3CF);

  /// Yellow-chip selected `#F3EAD3` bg / `#DCC489` border.
  static const Color yellowChipBg = Color(0xFFF3EAD3);
  static const Color yellowChipBorder = Color(0xFFDCC489);

  /// Red-chip / note `#F6E5E1` bg / `#E3B3AB` border, text `#BE5747`.
  static const Color redChipBg = Color(0xFFF6E5E1);
  static const Color redChipBorder = Color(0xFFE3B3AB);

  /// Too-young block card `#F6E5E1` with heading `#8A3F33`, body `#7A4A42`.
  static const Color blockHeading = Color(0xFF8A3F33);
  static const Color blockBody = Color(0xFF7A4A42);

  /// ToS nudge state: bg `#FBEDE9`, border `#E9C4BB`, check `#BE5747`.
  static const Color nudgeBg = Color(0xFFFBEDE9);
  static const Color nudgeBorder = Color(0xFFE9C4BB);

  /// Idle field border `#E8EBE3`.
  static const Color fieldBorder = Color(0xFFE8EBE3);

  /// Idle checkbox `#AEB5A8`, consent text `#3E4A3F`.
  static const Color checkboxIdle = Color(0xFFAEB5A8);

  /// Store-button black `#111`.
  static const Color storeButton = Color(0xFF1A1A1A);

  /// Progress-dot idle `#D4D9CE`.
  static const Color dotIdle = Color(0xFFD4D9CE);

  /// Carousel dot idle `#CBD2C4`.
  static const Color carouselDot = Color(0xFFCBD2C4);
}

/// Scrollable step body that still lets a trailing [Spacer] push its
/// bottom-pinned button to the foot of the viewport. Mirrors the prototype's
/// `flex:1` column that scrolls only when the content overflows.
class ObStepBody extends StatelessWidget {
  const ObStepBody({
    required this.padding,
    required this.children,
    super.key,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final EdgeInsets padding;
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(final BuildContext context) => LayoutBuilder(
    builder: (final ctx, final constraints) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.maxHeight - padding.vertical,
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: crossAxisAlignment,
            mainAxisAlignment: mainAxisAlignment,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// Lora step title (26–31px w500 ink).
class ObTitle extends StatelessWidget {
  const ObTitle(
    this.text, {
    super.key,
    this.size = 26,
    this.align = TextAlign.start,
  });

  final String text;
  final double size;
  final TextAlign align;

  @override
  Widget build(final BuildContext context) => Text(
    text,
    textAlign: align,
    style: SyType.screenTitle.copyWith(fontSize: size, height: 1.18),
  );
}

/// Muted body paragraph.
class ObBody extends StatelessWidget {
  const ObBody(
    this.text, {
    super.key,
    this.size = 13.5,
    this.color = ObPalette.body,
    this.align = TextAlign.start,
    this.height = 1.55,
  });

  final String text;
  final double size;
  final Color color;
  final TextAlign align;
  final double height;

  @override
  Widget build(final BuildContext context) => Text(
    text,
    textAlign: align,
    style: TextStyle(
      fontFamily: SyType.sans,
      fontSize: size,
      color: color,
      height: height,
    ),
  );
}

/// Full-width sage continue button (radius 16, 15px w700, disabled = SDIS).
class ObContinueButton extends StatelessWidget {
  const ObContinueButton({
    required this.label,
    required this.onTap,
    super.key,
    this.background = SyColors.sage,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final Color background;
  final bool enabled;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: enabled ? onTap : null,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: enabled ? background : SyColors.mutedLight2,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ),
  );
}

/// A left-aligned back affordance ("‹ Back") used by sub-steps.
class ObBackRow extends StatelessWidget {
  const ObBackRow({required this.onTap, super.key, this.label = 'Back'});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.arrow_back_ios_new, size: 16, color: SyColors.sage),
        const SizedBox(width: 2),
        Text(
          label,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: SyColors.sage,
          ),
        ),
      ],
    ),
  );
}
