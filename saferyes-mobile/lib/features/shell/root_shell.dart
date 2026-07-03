// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/features/shell/cubit/nav_cubit.dart';
import 'package:saferyes/features/shell/widgets/flash_overlay.dart';
import 'package:saferyes/features/shell/widgets/sos_pill.dart';
import 'package:saferyes/features/shell/widgets/sy_tab_bar.dart';

/// Root scaffold: the five tab surfaces, fixed tab bar, floating SOS pill,
/// and the safeword flash overlay above everything (spec 01 §2, §8, §9).
class RootShell extends StatelessWidget {
  const RootShell({
    super.key,
    required this.tabs,
    required this.onSos,
    this.flashColor,
    this.flashTrigger = 0,
  });

  /// One body per [SyTab], in enum order.
  final Map<SyTab, WidgetBuilder> tabs;
  final VoidCallback onSos;
  final FlashColor? flashColor;
  final int flashTrigger;

  @override
  Widget build(final BuildContext context) {
    final SyTab active = context.watch<NavCubit>().state;
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: Stack(
        children: [
          Positioned.fill(
            bottom: 0,
            child: IndexedStack(
              index: active.index,
              children: [
                for (final tab in SyTab.values)
                  tabs[tab]?.call(context) ?? const SizedBox.shrink(),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 104 + MediaQuery.of(context).padding.bottom,
            child: SosPill(onTap: onSos),
          ),
          Positioned.fill(
            child: FlashOverlay(color: flashColor, trigger: flashTrigger),
          ),
        ],
      ),
      bottomNavigationBar: SyTabBar(
        active: active,
        onTap: (final t) => context.read<NavCubit>().go(t),
      ),
    );
  }
}
