// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/screens/closeness_card.dart';
import 'package:saferyes/features/home/home_greeting.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/shell/cubit/nav_cubit.dart';
import 'package:saferyes/features/sti/cubit/setup_progress.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Home tab (spec 01 §3): greeting + the state-driven card stack.
///
/// Deep-flow launches (start sheet, prep check-in, closeness dial, morning
/// after, STI, drill, pairing) are routed through [onOpenFlow] so the app can
/// wire them as those flows land; the informational cards and the
/// self-contained interactions (practice toggle, setup → Partner tab) work now.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenFlow});

  /// Invoked with a [HomeFlow] when a card that opens a not-yet-built flow is
  /// tapped. Null in early slices (the tap is then a no-op).
  final ValueChanged<HomeFlow>? onOpenFlow;

  void _open(final HomeFlow flow) => onOpenFlow?.call(flow);

  @override
  Widget build(final BuildContext context) {
    final DateTime now = context.read<Clock>().now();
    final String firstName = context
        .watch<OnboardingCubit>()
        .accountName
        .split(' ')
        .first;
    final bool paired = context.watch<PartnershipCubit>().state.paired;
    final bool preppedConsent = context
        .watch<CheckInCubit>()
        .state
        .preppedConsentSaved;
    final bool stiDone = context.watch<StiCubit>().state.done;
    final birthControl = context.watch<BirthControlCubit>().state;
    final progress = SetupProgress(
      birthControlCounts: birthControl.auto || birthControl.done,
      stiDone: stiDone,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 64, 26, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Greeting(dateLine: homeDateLine(now), greeting: homeGreeting(now), name: firstName),
          const SizedBox(height: 14),
          if (paired)
            _SetupProgressCard(
              progress: progress,
              onTap: () => context.read<NavCubit>().go(SyTab.partner),
            )
          else
            _NoPartnerCard(onPair: () => _open(HomeFlow.pairing)),
          const SizedBox(height: 14),
          if (preppedConsent)
            _PreppedConsentCard(
              onBegin: () => _open(HomeFlow.freshSign),
              onRedo: () => _open(HomeFlow.standardCheckIn),
            )
          else ...[
            _StartHero(onTap: () => _open(HomeFlow.startSheet)),
            const SizedBox(height: 12),
            _PrepRow(onTap: () => _open(HomeFlow.standardCheckIn)),
          ],
          const SizedBox(height: 14),
          _PracticeDrillRow(onDrill: () => _open(HomeFlow.drill)),
          const SizedBox(height: 14),
          _ClosenessCard(onTap: () => _open(HomeFlow.closeness)),
          const SizedBox(height: 14),
          _AboutLastNightCard(onTap: () => _open(HomeFlow.morningAfter)),
          if (paired && !stiDone) ...[
            const SizedBox(height: 14),
            _StiNudge(onTap: () => _open(HomeFlow.sti)),
          ],
        ],
      ),
    );
  }
}

/// The flows a Home card can open (wired to real screens in later slices).
enum HomeFlow {
  pairing,
  startSheet,
  standardCheckIn,
  freshSign,
  closeness,
  morningAfter,
  sti,
  drill,
}

// ── Shared card shell ──────────────────────────────────────────────────────

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(18, 15, 18, 15),
    this.radius = 22,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: SyColors.card,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [SyColors.cardShadow],
        ),
        child: child,
      ),
    );
}

const Icon _chevron = Icon(Symbols.chevron_right, size: 20, color: SyColors.mutedLight);

// ── Greeting (spec 01 §3.1) ────────────────────────────────────────────────

class _Greeting extends StatelessWidget {
  const _Greeting({required this.dateLine, required this.greeting, required this.name});

  final String dateLine;
  final String greeting;
  final String name;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateLine,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: SyColors.muted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$greeting,\n$name',
          style: const TextStyle(
            fontFamily: SyType.serif,
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: SyColors.ink,
            height: 1.15,
          ),
        ),
      ],
    );
}

// ── Setup progress (spec 01 §3.2) ──────────────────────────────────────────

class _SetupProgressCard extends StatelessWidget {
  const _SetupProgressCard({required this.progress, required this.onTap});

  final SetupProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _WhiteCard(
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress.doneCount / 6,
                  strokeWidth: 4,
                  backgroundColor: SyColors.sageTint,
                  valueColor: const AlwaysStoppedAnimation(SyColors.sage),
                ),
                Text(
                  progress.fraction,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: SyColors.sage,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Set up with your partner',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(progress.subtitle, style: SyType.caption),
              ],
            ),
          ),
          _chevron,
        ],
      ),
    );
}

// ── No partner (spec 01 §3.3) ──────────────────────────────────────────────

class _NoPartnerCard extends StatelessWidget {
  const _NoPartnerCard({required this.onPair});

  final VoidCallback onPair;

  @override
  Widget build(final BuildContext context) => _WhiteCard(
      onTap: onPair,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: SyColors.sageTint2,
              shape: BoxShape.circle,
              border: Border.all(color: SyColors.mutedLight2, width: 1.5),
            ),
            alignment: Alignment.center,
            child: const Icon(Symbols.person_add, size: 22, color: SyColors.muted),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No partner linked',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(
                  'Pair a phone to set up together — or start solo below',
                  style: SyType.caption,
                ),
              ],
            ),
          ),
          const _Pill(label: 'Pair'),
        ],
      ),
    );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(final BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: SyColors.sage,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
}

// ── Prepped consent (spec 01 §3.4) ─────────────────────────────────────────

class _PreppedConsentCard extends StatelessWidget {
  const _PreppedConsentCard({required this.onBegin, required this.onRedo});

  final VoidCallback onBegin;
  final VoidCallback onRedo;

  @override
  Widget build(final BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SyColors.darkGreen2,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Symbols.verified_user, size: 22, color: Color(0xFF8FBE97), fill: 1),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Consent prepped · with your partner',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Signed earlier · valid a while more. Starting takes one fresh '
            '5-second re-sign.',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              color: SyColors.mutedLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 13),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: SyColors.darkGreen2,
            ),
            onPressed: onBegin,
            child: const Text('Begin listening'),
          ),
          TextButton(
            onPressed: onRedo,
            child: const Text(
              'Redo check-in',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SyColors.mutedLight,
              ),
            ),
          ),
        ],
      ),
    );
}

// ── Start hero + prep row (spec 01 §3.5) ───────────────────────────────────

class _StartHero extends StatelessWidget {
  const _StartHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          color: SyColors.sage,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Color(0x4D5E7B60), offset: Offset(0, 8), blurRadius: 24),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Start Safer Yes',
                  style: TextStyle(
                    fontFamily: SyType.serif,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0x2EFFFFFF),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Symbols.mic, size: 24, color: Colors.white, fill: 1),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'One tap. Choose how much check-in.',
              style: TextStyle(fontFamily: SyType.sans, fontSize: 13, color: Color(0xFFD6E0D4)),
            ),
          ],
        ),
      ),
    );
}

class _PrepRow extends StatelessWidget {
  const _PrepRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: SyColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SyColors.divider, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(color: SyColors.sageTint, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Icon(Symbols.schedule, size: 20, color: SyColors.sage),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prep Consent for later',
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                  Text(
                    'Check in over dinner, start listening when ready',
                    style: SyType.caption,
                  ),
                ],
              ),
            ),
            _chevron,
          ],
        ),
      ),
    );
}

// ── Practice / Drill twin (spec 01 §3.6) ───────────────────────────────────

class _PracticeDrillRow extends StatelessWidget {
  const _PracticeDrillRow({required this.onDrill});

  final VoidCallback onDrill;

  @override
  Widget build(final BuildContext context) {
    final bool practice = context.watch<JournalCubit>().state.practice;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Expanded(
          child: _TwinCard(
            icon: Symbols.school,
            iconColor: SyColors.sage,
            statusText: practice ? 'On' : 'Off',
            statusColor: SyColors.sage,
            title: 'Practice mode',
            sub: "Doesn't count toward scores",
            filled: practice,
            onTap: () => context.read<JournalCubit>().togglePractice(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TwinCard(
            icon: Symbols.shield,
            iconColor: SyColors.gold,
            title: 'Run a drill',
            sub: 'Stop · Separate · Settle',
            onTap: onDrill,
          ),
        ),
        ],
      ),
    );
  }
}

class _TwinCard extends StatelessWidget {
  const _TwinCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.sub,
    required this.onTap,
    this.statusText,
    this.statusColor,
    this.filled = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final String? statusText;
  final Color? statusColor;
  final bool filled;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: filled ? SyColors.sageTint : SyColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: filled ? SyColors.sage : SyColors.divider,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 20, color: iconColor),
                if (statusText != null)
                  Text(
                    statusText!,
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: SyColors.ink,
              ),
            ),
            const SizedBox(height: 1),
            Text(sub, style: SyType.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
}

// ── Closeness dial (spec 01 §3.7) ──────────────────────────────────────────

class _ClosenessCard extends StatelessWidget {
  const _ClosenessCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    final closeness = context.watch<ClosenessCubit>().state;
    final l10n = AppLocalizations.of(context);
    return _WhiteCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: SyColors.goldTint2, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(Symbols.thermostat, size: 21, color: SyColors.goldText, fill: 1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  closenessCardTitle(closeness, l10n),
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(closenessCardSub(closeness, l10n), style: SyType.caption.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
          _chevron,
        ],
      ),
    );
  }
}

// ── About last night (spec 01 §3.8) ────────────────────────────────────────

class _AboutLastNightCard extends StatelessWidget {
  const _AboutLastNightCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _WhiteCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: SyColors.sageTint, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(Symbols.wb_twilight, size: 21, color: SyColors.sage, fill: 1),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About last night',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                Text('Two taps, private, shapes your session score', style: SyType.caption),
              ],
            ),
          ),
          _chevron,
        ],
      ),
    );
}

// ── STI nudge (spec 01 §3.9) ───────────────────────────────────────────────

class _StiNudge extends StatelessWidget {
  const _StiNudge({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
        decoration: BoxDecoration(
          color: SyColors.goldTint2,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TRY THIS TOGETHER',
              style: SyType.overline(size: 11.5, color: SyColors.goldText),
            ),
            const SizedBox(height: 4),
            const Text(
              "You and your partner haven't had the STI conversation yet. Ten "
              "minutes, once — then it's done.",
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                color: Color(0xFF4A4636),
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
}
