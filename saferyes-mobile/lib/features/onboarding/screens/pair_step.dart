// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Connect your partner (spec 06 §3.8) — ask / has / needs sub-states.
class PairStep extends StatelessWidget {
  const PairStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        ObTitle(l10n.kPairTitle),
        const SizedBox(height: 8),
        ...switch (cubit.state.pairSubStep) {
          PairSubStep.ask => _ask(cubit, l10n),
          PairSubStep.has => _has(cubit),
          PairSubStep.needs => _needs(cubit, l10n),
        },
      ],
    );
  }

  List<Widget> _ask(
    final OnboardingCubit cubit,
    final AppLocalizations l10n,
  ) => [
    const ObBody(
      'Safer Yes only works once both phones are paired and listening together. '
      'Is your partner set up?',
    ),
    if (cubit.state.pendingInviteCode != null) ...[
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: SyColors.sageTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Symbols.mark_email_read, size: 19, color: SyColors.sage),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Invite ${cubit.state.pendingInviteCode} landed — your '
                'partner is waiting. Get face to face and pair.',
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12.5,
                  color: SyColors.ink2,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
    const SizedBox(height: 14),
    _PairCard(
      tileColor: SyColors.sageTint,
      icon: Symbols.how_to_reg,
      iconColor: SyColors.sage,
      fill: true,
      title: 'Yes — they have Safer Yes',
      sub: 'They’re here, set up to this step',
      onTap: cubit.pairHasPartner,
    ),
    const SizedBox(height: 10),
    _PairCard(
      tileColor: ObPalette.sandNote,
      icon: Symbols.download,
      iconColor: ObPalette.amberText,
      title: 'Not yet — they need the app',
      sub: 'Send them a link to install & set up',
      onTap: cubit.pairNeedsPartner,
    ),
    const Spacer(),
    const SizedBox(height: 12),
    GestureDetector(
      onTap: cubit.toTrial,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          l10n.kPairSkip,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF848A7E),
          ),
        ),
      ),
    ),
  ];

  List<Widget> _has(final OnboardingCubit cubit) => [
    const ObBody(
      'Great — get face to face and pick a way to exchange keys. Both work '
      'offline.',
    ),
    const SizedBox(height: 14),
    Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [SyColors.cardShadow],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _MethodRow(
            icon: Symbols.qr_code_2,
            title: 'Scan a QR code',
            sub: 'Show yours, or scan theirs — face to face',
            divider: true,
            onTap: cubit.pairQr,
          ),
          _MethodRow(
            icon: Symbols.wifi_tethering,
            title: 'Bump phones',
            sub: 'Hold your phones together to pair over Bluetooth',
            onTap: cubit.pairBump,
          ),
        ],
      ),
    ),
    const Spacer(),
    const SizedBox(height: 12),
    _BackLink(onTap: cubit.pairBack, color: SyColors.sage),
  ];

  List<Widget> _needs(
    final OnboardingCubit cubit,
    final AppLocalizations l10n,
  ) => [
    const ObBody(
      'Have your partner point their camera at this code to install Safer Yes — '
      'then they run setup up to this same step, and you’ll finish pairing '
      'together.',
      height: 1.5,
    ),
    const SizedBox(height: 14),
    Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        children: [
          // The tight SizedBox is load-bearing: QrImageView is built on a
          // LayoutBuilder, which cannot answer the intrinsic-size queries
          // ObStepBody's IntrinsicHeight makes — unwrapped, the whole step
          // fails layout and renders blank. Tight constraints short-circuit
          // the intrinsic walk before it reaches the LayoutBuilder.
          SizedBox.square(
            dimension: 188,
            child: QrImageView(
              // The real personalized invite once loaded; the prototype's
              // placeholder on the demo path (no InviteService).
              data: cubit.state.inviteUrl ?? kInviteUrl,
              size: 188,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Symbols.smartphone, size: 18, color: SyColors.sage),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'Opens the App Store on iPhone, Google Play on Android — '
                  'automatically',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: ObPalette.body,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE1E5DB), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Not in the same room?',
            style: SyType.overline(color: ObPalette.faint),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE1E5DB), thickness: 1)),
      ],
    ),
    const SizedBox(height: 16),
    GestureDetector(
      onTap: cubit.shareInvite,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SyColors.sage, width: 1.5),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Symbols.ios_share, size: 20, color: SyColors.sage),
            SizedBox(width: 9),
            Text(
              'Share invite link',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: SyColors.sage,
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 12),
    Text.rich(
      TextSpan(
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 11.5,
          color: ObPalette.faint,
          height: 1.45,
        ),
        children: [
          const TextSpan(text: 'Sends your personalized link — '),
          TextSpan(
            text: cubit.inviteLinkDisplay,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const TextSpan(
            text:
                ' — through Messages, WhatsApp, or any app. It installs Safer Yes '
                'and pre-fills your pairing invite.',
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
    if (cubit.state.inviteCopied) ...[
      const SizedBox(height: 12),
      Text(
        l10n.kInviteCopiedToast,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: SyColors.sage,
        ),
      ),
    ],
    const SizedBox(height: 14),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: SyColors.sageTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Symbols.radar, size: 19, color: SyColors.sage),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              l10n.kPairWaiting,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12.5,
                color: SyColors.ink2,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
    const Spacer(),
    const SizedBox(height: 12),
    ObContinueButton(label: l10n.kPairTheyReady, onTap: cubit.pairHasPartner),
    const SizedBox(height: 4),
    _BackLink(onTap: cubit.pairBack, color: const Color(0xFF848A7E)),
  ];
}

class _PairCard extends StatelessWidget {
  const _PairCard({
    required this.tileColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.sub,
    required this.onTap,
    this.fill = false,
  });

  final Color tileColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool fill;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 23, color: iconColor, fill: fill ? 1 : 0),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(sub, style: SyType.caption),
              ],
            ),
          ),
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

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.divider = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Color(0xFFEEF0E9)))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 23, color: SyColors.sage),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(sub, style: SyType.caption),
              ],
            ),
          ),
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

class _BackLink extends StatelessWidget {
  const _BackLink({required this.onTap, required this.color});

  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      alignment: Alignment.center,
      child: Text(
        'Back',
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    ),
  );
}
