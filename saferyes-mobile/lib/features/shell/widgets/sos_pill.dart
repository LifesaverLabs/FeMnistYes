// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';

/// Floating red SOS pill shown on every tab (spec 01 §8):
/// 54×54 circle, 20px above the tab bar.
class SosPill extends StatelessWidget {
  const SosPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: const BoxDecoration(
          color: SyColors.red,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x66BE5747),
              offset: Offset(0, 6),
              blurRadius: 16,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Text(
          'SOS',
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.52,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
