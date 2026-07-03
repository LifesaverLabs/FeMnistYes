// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// Shows a Safer Yes bottom sheet: sheet canvas background, top radius 26,
/// 38×4 grabber, scrim rgba(30,38,30,.45).
Future<T?> showSySheet<T>({
  required final BuildContext context,
  required final WidgetBuilder builder,
  final bool isDismissible = true,
  final bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: SyColors.sheetCanvas,
    barrierColor: SyColors.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (final ctx) => SafeArea(
      top: false,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD5D9CF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Flexible(child: builder(ctx)),
          ],
        ),
      ),
    ),
  );
}

/// Custom pill toggle matching the prototype's `tg(on)` helper:
/// track sage when on / #D5D9CF when off, 20px knob travel.
class SyToggle extends StatelessWidget {
  const SyToggle({super.key, required this.on, this.onChanged});

  final bool on;
  final VoidCallback? onChanged;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onChanged,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 42,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on ? SyColors.sage : const Color(0xFFD5D9CF),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Selectable chip / segmented option (radius 13–14; selected = sage fill +
/// white text; unselected = white + muted text + #E4E8DE border).
class SyChip extends StatelessWidget {
  const SyChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.selectedBackground = SyColors.sage,
    this.selectedForeground = Colors.white,
    this.selectedBorder,
    this.unselectedForeground = const Color(0xFF7A8175),
    this.expand = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color selectedBackground;
  final Color selectedForeground;
  final Color? selectedBorder;
  final Color unselectedForeground;
  final bool expand;

  @override
  Widget build(final BuildContext context) {
    final Widget chip = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? selectedBackground : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected
                ? (selectedBorder ?? selectedBackground)
                : SyColors.divider,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? selectedForeground : unselectedForeground,
          ),
        ),
      ),
    );
    return expand ? Expanded(child: chip) : chip;
  }
}
