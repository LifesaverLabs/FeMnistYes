// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';
import 'package:saferyes/features/profile/screens/profile_sections.dart';

/// Voice check (spec 05 §12, spec 07 §4.18): review both voiceprints, run a
/// 20-second on-device check (menu → test → result), or jump to the full
/// re-record flow.
class ProfileVoiceCheckScreen extends StatelessWidget {
  const ProfileVoiceCheckScreen({super.key});

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ProfileCubit, ProfileState>(
        builder: (final BuildContext context, final ProfileState state) {
          final ProfileCubit cubit = context.read<ProfileCubit>();
          return switch (state.voiceCheckStep) {
            VoiceCheckStep.test => _TestView(cubit: cubit),
            VoiceCheckStep.result => _ResultView(cubit: cubit),
            VoiceCheckStep.menu ||
            VoiceCheckStep.none => _MenuView(cubit: cubit),
          };
        },
      );
}

// ── Step: menu ───────────────────────────────────────────────────────────────

class _MenuView extends StatelessWidget {
  const _MenuView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) {
    final String firstName = cubit.state.accountName.trim().split(' ').first;
    return ProfileSectionScaffold(
      backLabel: 'Safety',
      title: 'Voice check',
      children: <Widget>[
        const Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text:
                    "Your phones know your voices. That's how a "
                    'safeword counts ',
              ),
              TextSpan(
                text: 'no matter who says it',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              TextSpan(
                text:
                    ' — and how enthusiasm gets credited to the right '
                    'person. All on-device.',
              ),
            ],
          ),
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            color: SyColors.muted,
            height: 1.55,
          ),
        ),
        SyCard(
          clip: true,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _VoiceRow(
                initial: cubit.accountInitial,
                avatarColor: SyColors.sage,
                title: '$firstName — your voiceprint',
                status: cubit.voiceCheckStatusLine,
                statusColor: SyColors.sageDeep,
                bars: const <_Bar>[
                  _Bar(8, SyColors.sageDeep),
                  _Bar(12, SyColors.sageDeep),
                  _Bar(16, SyColors.sageDeep),
                ],
              ),
              const SyRowDivider(),
              const _VoiceRow(
                initial: 'P',
                avatarColor: SyColors.gold,
                title: 'Your partner — on their phone',
                status: 'Ask them to run a check on their phone too',
                statusColor: SyColors.goldText3,
                bars: <_Bar>[
                  _Bar(8, SyColors.goldText3),
                  _Bar(12, SyColors.goldText3),
                  _Bar(16, SyColors.divider),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: SyColors.goldTint2,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: 'When to re-verify: ',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text:
                      'after a cold, in a new bedroom, or if a drill ever '
                      'mishears you. Background noise and echo weaken matching '
                      '— a 20-second check keeps it sharp.',
                ),
              ],
            ),
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: Color(0xFF4A4636),
              height: 1.55,
            ),
          ),
        ),
        _GreenPill(
          label: 'Run a 20-second check',
          icon: Symbols.graphic_eq,
          onTap: cubit.voiceCheckTest,
        ),
        _TextLink(
          label: 'Re-record my voiceprint from scratch',
          onTap: () => showReRecordVoiceprintFlow(context),
        ),
      ],
    );
  }
}

class _Bar {
  const _Bar(this.height, this.color);
  final double height;
  final Color color;
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.initial,
    required this.avatarColor,
    required this.title,
    required this.status,
    required this.statusColor,
    required this.bars,
  });

  final String initial;
  final Color avatarColor;
  final String title;
  final String status;
  final Color statusColor;
  final List<_Bar> bars;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    child: Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: avatarColor, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                status,
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (final (int i, _Bar bar) in bars.indexed) ...<Widget>[
              if (i > 0) const SizedBox(width: 2),
              Container(
                width: 4,
                height: bar.height,
                decoration: BoxDecoration(
                  color: bar.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

// ── Step: test (dark listening) ──────────────────────────────────────────────

class _TestView extends StatelessWidget {
  const _TestView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) => Scaffold(
    backgroundColor: SyColors.darkGreen,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Center(child: _PulseIndicator()),
            const SizedBox(height: 16),
            const Text(
              'Say it like you mean it',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Lora',
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'READ ALOUD',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.88,
                      color: SyColors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '“${cubit.state.changeWordsRedEffective}. '
                    '${cubit.state.changeWordsYellowEffective}.\n'
                    '${cubit.state.changeWordsRedEffective}.”',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 21,
                      color: Color(0xFFE8CE9A),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Normal voice, then a whisper — the check covers both, because '
                "safewords don't always come out loud.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 12.5,
                  color: Color(0xFFAEB5A8),
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: cubit.state.voiceCheckRunning ? null : cubit.voiceCheckRun,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cubit.state.voiceCheckRunning
                      ? Colors.white70
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  cubit.state.voiceCheckRunning
                      ? kVoiceCheckListeningButton
                      : kVoiceCheckStartButton,
                  style: const TextStyle(
                    fontFamily: 'Albert Sans',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: SyColors.darkGreen2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _TextLink(
              label: 'Cancel',
              color: SyColors.muted,
              onTap: cubit.voiceCheckBackMenu,
            ),
          ],
        ),
      ),
    ),
  );
}

// ── Step: result (light success) ─────────────────────────────────────────────

class _ResultView extends StatelessWidget {
  const _ResultView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) {
    // A real check reports its actual outcome; the demo path (no trial
    // service) always lands here as passed.
    final bool passed = cubit.state.voiceCheckPassed ?? true;
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: passed ? SyColors.sageTint : SyColors.goldTint2,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    passed ? Symbols.verified : Symbols.hearing_disabled,
                    size: 38,
                    color: passed ? SyColors.sageDeep : SyColors.goldText3,
                    fill: 1,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Text(
                  passed ? kVoiceCheckPassedTitle : kVoiceCheckFailedTitle,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: SyColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  passed ? kVoiceCheckPassedBody : cubit.voiceCheckFailText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Albert Sans',
                    fontSize: 13.5,
                    color: SyColors.muted,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (passed)
                _GreenPill(label: 'Done', onTap: cubit.voiceCheckBackMenu)
              else ...<Widget>[
                _GreenPill(
                  label: kVoiceCheckTryAgainButton,
                  onTap: cubit.voiceCheckTest,
                ),
                const SizedBox(height: 10),
                _TextLink(
                  label: 'Re-record my voiceprint from scratch',
                  onTap: () => showReRecordVoiceprintFlow(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared pieces ────────────────────────────────────────────────────────────

/// Static listening pulse (spec 05 shared constants): nested translucent
/// circles with a centered `graphic_eq` glyph.
class _PulseIndicator extends StatelessWidget {
  const _PulseIndicator();

  @override
  Widget build(final BuildContext context) => Container(
    width: 110,
    height: 110,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Icon(
        Symbols.graphic_eq,
        size: 32,
        color: Colors.white,
        fill: 1,
      ),
    ),
  );
}

class _GreenPill extends StatelessWidget {
  const _GreenPill({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: SyColors.sage,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TextLink extends StatelessWidget {
  const _TextLink({
    required this.label,
    required this.onTap,
    this.color = SyColors.sage,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ),
  );
}
