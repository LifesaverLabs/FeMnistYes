// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/domain/logic/grades.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_copy.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/shell/widgets/ambient_glow.dart';
import 'package:saferyes/features/shell/widgets/flash_overlay.dart';

/// Live-session listening screen (spec 02 §1) and the red-stop screen (§2).
///
/// End routes the bond-counting outcome to [BondCubit] and records the
/// session in the journal, then pops. The demo safeword controls stand in for
/// on-device listening — their state effects are the contract (spec 02 §1
/// "demo controls"); real listening replaces them.
class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key});

  void _end(final BuildContext context) {
    // Ending a session is biometric-gated (spec 07 §4.24): only the phone's
    // owner can turn off protection.
    armBiometricGate(context, BiometricAction.end, () {
      final outcome = context.read<SessionCubit>().endSession();
      context.read<BondCubit>().applySessionEnd(outcome);
      unawaited(context.read<JournalCubit>().recordSessionEnd(outcome));
      Navigator.of(context).pop();
    });
  }

  void _sos(final BuildContext context) {
    final outcome = context.read<SessionCubit>().sosFromStop();
    context.read<BondCubit>().applySosFromStop();
    unawaited(context.read<JournalCubit>().recordSessionEnd(outcome));
    Navigator.of(context).pop();
  }

  @override
  Widget build(final BuildContext context) {
    final SessionState state = context.watch<SessionCubit>().state;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: state.stopped
            ? const Color(0xFF3A2422)
            : SyColors.darkGreen,
        body: Stack(
          children: [
            SafeArea(
              child: state.stopped
                  ? _RedStop(
                      redWord: state.redWord,
                      onEnd: () => _end(context),
                      onSos: () => _sos(context),
                    )
                  : _Live(state: state, onEnd: () => _end(context)),
            ),
            // The persistent consent-color ring (spec 02 §1.14) — sits above
            // the content edges, below the safeword flash.
            Positioned.fill(child: AmbientGlow(color: _ambientColor(state))),
            Positioned.fill(
              child: FlashOverlay(
                color: _flashColor(state.flash),
                trigger: state.flashCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

FlashColor? _flashColor(final SyFlash? flash) => switch (flash) {
  SyFlash.green => FlashColor.green,
  SyFlash.yellow => FlashColor.yellow,
  SyFlash.red => FlashColor.red,
  null => null,
};

/// The persistent ambient-ring color (spec 02 §1.14): the red-stop screen has
/// no ring, an active caution breathes yellow, and calm/recovering listening
/// breathes green.
AmbientColor? _ambientColor(final SessionState state) {
  if (state.stopped) {
    return null;
  }
  return state.cautionActive ? AmbientColor.yellow : AmbientColor.green;
}

class _Live extends StatelessWidget {
  const _Live({required this.state, required this.onEnd});

  final SessionState state;
  final VoidCallback onEnd;

  @override
  Widget build(final BuildContext context) {
    final cubit = context.read<SessionCubit>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 40, 26, 24),
      child: Column(
        children: [
          const _PulseOrb(),
          const SizedBox(height: 13),
          const Text(
            'Listening for your safewords',
            style: TextStyle(
              fontFamily: SyType.serif,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          Text(
            state.sessionKind,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: Color(0xFF8B948A),
            ),
          ),
          const SizedBox(height: 13),
          // Remind the couple of their words IN FULL — the whole phrase, so
          // "Red light" never shows as just "Red".
          _SafewordReminder(
            yellowWord: state.yellowWord,
            redWord: state.redWord,
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Chip(
                label: _connectivityText(state.connectivityState),
                dotColor: _connectivityDot(state.connectivityState),
                onTap: cubit.cycleConnectivity,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: _batteryText(state.batteryState),
                onTap: cubit.cycleBattery,
              ),
            ],
          ),
          const SizedBox(height: 13),
          _ScoreCard(state: state),
          if (state.consentPulseStage == 1) ...[
            const SizedBox(height: 13),
            const _ConsentPulseNudge(),
          ],
          if (state.cautionActive) ...[
            const SizedBox(height: 13),
            _CautionNote(by: state.cautionBy, word: state.yellowWord),
          ],
          if (state.blockedBy != null) ...[
            const SizedBox(height: 10),
            const Text(
              'Only the person who called yellow can lift it.',
              key: ValueKey('blockedNote'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12,
                color: Color(0xFFE8CE9A),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _DemoControls(cubit: cubit, state: state),
          const SizedBox(height: 20),
          TextButton(
            onPressed: onEnd,
            child: const Text(
              'End session',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFCBD4C9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _connectivityText(final ConnectivityState c) => switch (c) {
  ConnectivityState.ok => "Partner's phone · in sync",
  ConnectivityState.reconnecting => "Reconnecting to partner's phone…",
  ConnectivityState.offline => "Partner's phone offline · you're still covered",
};

Color _connectivityDot(final ConnectivityState c) => switch (c) {
  ConnectivityState.ok => const Color(0xFF7FB388),
  ConnectivityState.reconnecting => const Color(0xFFD9A648),
  ConnectivityState.offline => SyColors.red,
};

String _batteryText(final BatteryState b) => switch (b) {
  BatteryState.ok => 'Battery 82%',
  BatteryState.low => 'Battery 14%',
  BatteryState.critical => 'Battery 6%',
};

class _PulseOrb extends StatelessWidget {
  const _PulseOrb();

  @override
  Widget build(final BuildContext context) => Container(
    width: 110,
    height: 110,
    decoration: const BoxDecoration(
      color: Color(0x1FFFFFFF),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        color: Color(0x29FFFFFF),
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.dotColor});

  final String label;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x12FFFFFF),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0x24FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11.5,
              color: Color(0xFFCBD4C9),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.state});

  final SessionState state;

  @override
  Widget build(final BuildContext context) {
    final int gi = state.gradeIndex;
    final Color gradeCol = Color(gradeColor(gi));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0x12FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x24FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SESSION SCORE · LIVE', style: SyType.overline(size: 11)),
              Text(
                state.gradeLabel,
                style: TextStyle(
                  fontFamily: SyType.serif,
                  fontSize: 28,
                  color: gradeCol,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: gradeBarFraction(gi),
              minHeight: 6,
              backgroundColor: const Color(0x1FFFFFFF),
              valueColor: AlwaysStoppedAnimation(gradeCol),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            gradeNote(gradeIndex: gi, caution: state.cautionActive),
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: SyColors.mutedLight,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// The couple's two safewords, shown in full so the whole phrase is always
/// visible on the listening screen (e.g. "Red light", never "Red").
class _SafewordReminder extends StatelessWidget {
  const _SafewordReminder({required this.yellowWord, required this.redWord});

  final String yellowWord;
  final String redWord;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _WordPill(
        word: yellowWord,
        color: const Color(0xFFF0DDB0),
        border: const Color(0x55D9A648),
        fill: const Color(0x24D9A648),
      ),
      const SizedBox(width: 8),
      _WordPill(
        word: redWord,
        color: const Color(0xFFF3C4BC),
        border: const Color(0x55C4453A),
        fill: const Color(0x24C4453A),
      ),
    ],
  );
}

class _WordPill extends StatelessWidget {
  const _WordPill({
    required this.word,
    required this.color,
    required this.border,
    required this.fill,
  });

  final String word;
  final Color color;
  final Color border;
  final Color fill;

  @override
  Widget build(final BuildContext context) => Flexible(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        // The FULL phrase — never truncated to a single word.
        word,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ),
  );
}

/// The in-session consent-pulse nudge (spec 07 §4.9): a gentle reminder that
/// fires once the configured interval passes with no "Yes, yes". Buzzes once
/// on appearance — "one soft buzz on your phone" — and clears when a green is
/// heard.
class _ConsentPulseNudge extends StatefulWidget {
  const _ConsentPulseNudge();

  @override
  State<_ConsentPulseNudge> createState() => _ConsentPulseNudgeState();
}

class _ConsentPulseNudgeState extends State<_ConsentPulseNudge> {
  @override
  void initState() {
    super.initState();
    // The single soft buzz the copy promises. Fire-and-forget; harmless where
    // the platform has no haptics.
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(final BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0x1FFFFFFF),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x33FFFFFF)),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Symbols.favorite, size: 18, color: Color(0xFFCBD4C9)),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ConsentPulseCopy.nudgedTitle,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 3),
              Text(
                ConsentPulseCopy.nudgedSub,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12,
                  color: Color(0xFFB6C0B4),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CautionNote extends StatelessWidget {
  const _CautionNote({required this.by, required this.word});

  final Speaker? by;
  final String word;

  @override
  Widget build(final BuildContext context) {
    final String who = by == Speaker.you
        ? 'You'
        : partnerDisplayNameOf(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x24D9A648),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x55D9A648)),
      ),
      child: Text(
        '$who said “$word” — slowing down. Only $who can lift it.',
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12.5,
          color: Color(0xFFF0DDB0),
          height: 1.45,
        ),
      ),
    );
  }
}

class _DemoControls extends StatelessWidget {
  const _DemoControls({required this.cubit, required this.state});

  final SessionCubit cubit;
  final SessionState state;

  @override
  Widget build(final BuildContext context) => Column(
    children: [
      Text(
        'DEMO CONTROLS · STANDS IN FOR LISTENING',
        style: SyType.overline(size: 10),
      ),
      const SizedBox(height: 10),
      for (final speaker in Speaker.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  speaker == Speaker.you
                      ? 'You'
                      : partnerDisplayNameOf(context),
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12.5,
                    color: Color(0xFFCBD4C9),
                  ),
                ),
              ),
              Expanded(
                child: _EventButton(
                  label: 'Yes, yes',
                  color: SyColors.sageDeep,
                  onTap: () => cubit.speakGo(speaker),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _EventButton(
                  label: state.yellowWord,
                  color: const Color(0xFFC1902F),
                  onTap: () => cubit.speakYellow(speaker),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _EventButton(
                  label: state.redWord,
                  color: SyColors.red,
                  onTap: () => cubit.speakRed(speaker),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _EventButton extends StatelessWidget {
  const _EventButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(11),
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
    ),
  );
}

// ── Red stop screen (spec 02 §2) ───────────────────────────────────────────

class _RedStop extends StatelessWidget {
  const _RedStop({
    required this.onEnd,
    required this.onSos,
    required this.redWord,
  });

  final VoidCallback onEnd;
  final VoidCallback onSos;
  final String redWord;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 30),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: Color(0x33BE5747),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.pan_tool,
            size: 34,
            color: Color(0xFFE89A8B),
            fill: 1,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Everything stopped',
          style: TextStyle(
            fontFamily: SyType.serif,
            fontSize: 26,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Both phones heard “$redWord”. Listening has ended. Take the time '
          "you need — you can get help or close this when you're ready.",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            color: Color(0xFFC99B93),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SyColors.red),
            onPressed: onSos,
            child: const Text('Get help now — SOS'),
          ),
        ),
        TextButton(
          onPressed: onEnd,
          child: const Text(
            'Close',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFC99B93),
            ),
          ),
        ),
      ],
    ),
  );
}
