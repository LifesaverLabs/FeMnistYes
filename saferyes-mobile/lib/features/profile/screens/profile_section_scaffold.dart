// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';

/// Shared shell for a pushed Profile sub-screen (spec 04): canvas background,
/// a back affordance that pops the route, an optional serif title, then the
/// section's own content column.
class ProfileSectionScaffold extends StatelessWidget {
  const ProfileSectionScaffold({
    super.key,
    required this.children,
    this.title,
    this.backLabel = 'Profile',
    this.gap = 13,
  });

  /// Serif screen title; omitted (e.g. About) when the section leads with its
  /// own identity block.
  final String? title;

  /// Back-row label (the screen you return to).
  final String backLabel;

  /// Vertical spacing between the section's content children.
  final double gap;

  final List<Widget> children;

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: SyBackRow(
                  label: backLabel,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 13),
              if (title != null) ...<Widget>[
                Text(
                  title!,
                  style: SyType.screenTitle.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 13),
              ],
              for (final (int i, Widget child) in children.indexed) ...<Widget>[
                if (i > 0) SizedBox(height: gap),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
