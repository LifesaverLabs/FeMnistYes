// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/features/shell/cubit/nav_cubit.dart';

/// Fixed 84px bottom tab bar (spec 01 §9): five items, active = sage + filled
/// icon, inactive = gray outline.
class SyTabBar extends StatelessWidget {
  const SyTabBar({super.key, required this.active, required this.onTap});

  final SyTab active;
  final ValueChanged<SyTab> onTap;

  static const Color _active = Color(0xFF5E7B60);
  static const Color _inactive = Color(0xFF9BA295);

  static const List<(SyTab, IconData, String)> _items = [
    (SyTab.home, Symbols.home, 'Home'),
    (SyTab.partner, Symbols.favorite, 'Partner'),
    (SyTab.safety, Symbols.shield, 'Safety'),
    (SyTab.journal, Symbols.auto_stories, 'Journal'),
    (SyTab.profile, Symbols.person, 'Profile'),
  ];

  @override
  Widget build(final BuildContext context) {
    final double bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 84 + bottomInset,
      padding: EdgeInsets.only(top: 10, bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xF5FFFFFF),
        border: Border(top: BorderSide(color: Color(0xFFE8EBE3))),
      ),
      child: Row(
        children: [
          for (final (tab, icon, label) in _items)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(tab),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 24,
                      color: tab == active ? _active : _inactive,
                      fill: tab == active ? 1 : 0,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Albert Sans',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: tab == active ? _active : _inactive,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
