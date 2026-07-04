// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/screens/plan_card_labels.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// The flows a Profile row can open (wired to real screens in later slices).
enum ProfileFlow {
  account,
  plan,
  security,
  privacy,
  preferences,
  feedback,
  about,
  replayOnboarding,
  signOut,
}

/// Profile tab (spec 01 §7): account, plan, settings rows, replay, sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onOpenFlow});

  final ValueChanged<ProfileFlow>? onOpenFlow;

  void _open(final ProfileFlow flow) => onOpenFlow?.call(flow);

  @override
  Widget build(final BuildContext context) {
    final onboarding = context.watch<OnboardingCubit>();
    final partnership = context.watch<PartnershipCubit>();
    final l10n = AppLocalizations.of(context);
    final String name = onboarding.accountName;
    final String email = onboarding.state.accountEmail ?? 'jess@example.com';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Profile', style: SyType.screenTitle.copyWith(fontSize: 28)),
          const SizedBox(height: 16),
          _AccountCard(
            name: name,
            email: email,
            onTap: () => _open(ProfileFlow.account),
          ),
          const SizedBox(height: 16),
          _PlanCard(
            title: planCardTitle(partnership.state, l10n),
            role: planCardRole(partnership.state, l10n),
            onTap: () => _open(ProfileFlow.plan),
          ),
          const SizedBox(height: 16),
          _SettingsGroup(onOpen: _open),
          const SizedBox(height: 16),
          _Card(
            onTap: () => _open(ProfileFlow.replayOnboarding),
            child: const _RowContent(
              icon: Symbols.restart_alt,
              title: 'Replay welcome & setup',
              sub: 'See the first-run tour again',
              chevron: true,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _open(ProfileFlow.signOut),
            child: const Text(
              'Sign out',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SyColors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared ─────────────────────────────────────────────────────────────────

TextStyle _title(final double size) => TextStyle(
  fontFamily: SyType.sans,
  fontSize: size,
  fontWeight: FontWeight.w600,
  color: SyColors.ink,
);

const Icon _chevron = Icon(
  Symbols.chevron_right,
  size: 20,
  color: SyColors.mutedLight,
);

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap, this.clip = false});

  final Widget child;
  final VoidCallback? onTap;
  final bool clip;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: child,
    ),
  );
}

class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.icon,
    required this.title,
    required this.sub,
    this.chevron = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final bool chevron;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    child: Row(
      children: [
        Icon(icon, size: 21, color: SyColors.sage),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _title(14.5)),
              Text(sub, style: SyType.caption),
            ],
          ),
        ),
        if (chevron) _chevron,
      ],
    ),
  );
}

// ── Account card (spec 01 §7.1) ────────────────────────────────────────────

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.name,
    required this.email,
    required this.onTap,
  });

  final String name;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _Card(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: SyColors.sage,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: _title(16)),
                Text(email, style: SyType.caption),
              ],
            ),
          ),
          _chevron,
        ],
      ),
    ),
  );
}

// ── Plan card (spec 01 §7.2) ───────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.role,
    required this.onTap,
  });

  final String title;
  final String role;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _Card(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.verified_user,
              size: 23,
              color: SyColors.sage,
              fill: 1,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _title(15)),
                Text(role, style: SyType.caption),
              ],
            ),
          ),
          _chevron,
        ],
      ),
    ),
  );
}

// ── Settings group (spec 01 §7.3) ──────────────────────────────────────────

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.onOpen});

  final ValueChanged<ProfileFlow> onOpen;

  static const List<(IconData, String, String, ProfileFlow)> _rows = [
    (
      Symbols.fingerprint,
      'Security',
      'Biometrics & PIN · on',
      ProfileFlow.security,
    ),
    (
      Symbols.policy,
      'Privacy & legal',
      'Your agreements and data choices',
      ProfileFlow.privacy,
    ),
    (
      Symbols.tune,
      'Preferences',
      'Identity, notifications, language',
      ProfileFlow.preferences,
    ),
    (
      Symbols.feedback,
      'Send feedback',
      'Bugs, ideas, anything',
      ProfileFlow.feedback,
    ),
    (
      Symbols.description,
      'About & open-source licenses',
      'Safer Yes v2.0',
      ProfileFlow.about,
    ),
  ];

  @override
  Widget build(final BuildContext context) => _Card(
    clip: true,
    child: Column(
      children: [
        for (final (index, row) in _rows.indexed) ...[
          if (index > 0)
            const Padding(
              padding: EdgeInsets.only(left: 50),
              child: Divider(height: 1),
            ),
          GestureDetector(
            onTap: () => onOpen(row.$4),
            behavior: HitTestBehavior.opaque,
            child: _RowContent(
              icon: row.$1,
              title: row.$2,
              sub: row.$3,
              chevron: true,
            ),
          ),
        ],
      ],
    ),
  );
}
