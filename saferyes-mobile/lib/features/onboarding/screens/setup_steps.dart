// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// ── How Safer Yes works (spec 06 §3.3) ─────────────────────────────────────

/// The recording-awareness gate. Consent itself was given via the mandatory
/// Terms at the account step; this is a deliberate "I understand" acknowledgement
/// before continuing (see the state doc / sealed_recording_sync).
class HowStep extends StatelessWidget {
  const HowStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        ObTitle(l10n.kHowTitle),
        const SizedBox(height: 16),
        const _HowCard(
          icon: Symbols.hearing,
          title: 'It listens only for your words',
          body:
              'On both phones, on-device. It’s waiting for a safeword — not '
              'transcribing your night.',
        ),
        const SizedBox(height: 12),
        const _HowCard(
          icon: Symbols.lock,
          title: 'Nothing is recorded — unless',
          body:
              'Audio is only ever sealed if a safeword drops the night into '
              'yellow or red. Green nights leave no recording at all.',
        ),
        const SizedBox(height: 12),
        const _HowCard(
          icon: Symbols.groups,
          title: 'You both hold the keys',
          body:
              'Records are signed by both phones. Neither of you can change or '
              'delete them alone.',
        ),
        const Spacer(),
        const SizedBox(height: 12),
        _ConsentRow(
          checked: cubit.state.recordingAcknowledged,
          onToggle: cubit.toggleRecordingAck,
        ),
        const SizedBox(height: 12),
        ObContinueButton(
          label: 'Continue',
          enabled: cubit.state.recordingAcknowledged,
          onTap: cubit.toPerms,
        ),
      ],
    );
  }
}

class _HowCard extends StatelessWidget {
  const _HowCard({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [SyColors.cardShadow],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: SyColors.sage, fill: 1),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  color: ObPalette.body,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({required this.checked, required this.onToggle});

  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(final BuildContext context) {
    const TextStyle base = TextStyle(
      fontFamily: SyType.sans,
      fontSize: 12.5,
      color: SyColors.ink2,
      height: 1.5,
    );
    final TextStyle bold = base.copyWith(fontWeight: FontWeight.w700);
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ObPalette.fieldBorder, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              checked ? Symbols.check_box : Symbols.check_box_outline_blank,
              size: 23,
              color: checked ? SyColors.sage : ObPalette.checkboxIdle,
              fill: checked ? 1 : 0,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: base,
                  children: [
                    const TextSpan(
                      text: 'I agree that if a safeword drops the night to ',
                    ),
                    TextSpan(text: 'yellow or red', style: bold),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text:
                          'conflict-recording audio is sealed and signed by both phones',
                      style: bold,
                    ),
                    const TextSpan(
                      text:
                          '. Nothing is recorded at any other time. This recording '
                          'consent is part of the ',
                    ),
                    TextSpan(text: 'Terms of Service', style: bold),
                    const TextSpan(text: ' and applies to both partners.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Permissions (spec 06 §3.4) ─────────────────────────────────────────────

class PermsStep extends StatelessWidget {
  const PermsStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        ObTitle(l10n.kPermsTitle),
        const SizedBox(height: 8),
        const ObBody(
          'Safer Yes needs these to do its job. You can change them anytime in '
          'Settings.',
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
              _PermRow(
                icon: Symbols.mic,
                title: 'Microphone',
                sub: 'To hear your safewords. Audio stays on-device.',
                granted: cubit.state.permissionMic,
                onTap: cubit.grantMic,
                divider: true,
              ),
              _PermRow(
                icon: Symbols.bluetooth,
                title: 'Bluetooth',
                sub:
                    'To pair with your partner’s phone and a Bystander button.',
                granted: cubit.state.permissionBluetooth,
                onTap: cubit.grantBluetooth,
                divider: true,
              ),
              _PermRow(
                icon: Symbols.notifications,
                title: 'Notifications',
                titleSuffix: ' · optional',
                sub: 'Check-in reminders and drill nudges.',
                granted: cubit.state.permissionNotif,
                onTap: cubit.grantNotif,
              ),
            ],
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        // Prototype does not hard-block Continue — it stays tappable but dims
        // until mic + bluetooth are granted.
        ObContinueButton(
          label: 'Continue',
          background: cubit.permsReady ? SyColors.sage : SyColors.mutedLight2,
          onTap: cubit.toLock,
        ),
      ],
    );
  }
}

class _PermRow extends StatelessWidget {
  const _PermRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.granted,
    required this.onTap,
    this.titleSuffix,
    this.divider = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final bool granted;
  final VoidCallback onTap;
  final String? titleSuffix;
  final bool divider;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Color(0xFFEEF0E9)))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 23, color: SyColors.sage),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                    children: [
                      TextSpan(text: title),
                      if (titleSuffix != null)
                        TextSpan(
                          text: titleSuffix,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: SyColors.mutedLight,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: SyColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            granted ? Symbols.check_circle : Symbols.add_circle,
            size: 24,
            fill: 1,
            color: granted ? SyColors.sageDeep : SyColors.mutedLight2,
          ),
        ],
      ),
    ),
  );
}

// ── Set a PIN (spec 06 §3.5) ───────────────────────────────────────────────

class LockStep extends StatelessWidget {
  const LockStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int pin = cubit.state.pinDigits;

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 30),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ObTitle(l10n.kLockTitle, align: TextAlign.center),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: ObBody(
            'This locks your journal and settings. Choose four digits.',
            align: TextAlign.center,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 7.5),
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: i < pin ? SyColors.sage : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: SyColors.sage, width: 1.5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _Keypad(onDigit: cubit.pinDigit, onDelete: cubit.pinBackspace),
        if (cubit.pinSet) ...[
          const SizedBox(height: 14),
          _BiometricRow(
            enabled: cubit.state.biometricEnabled,
            sub: cubit.biometricSub,
            onTap: cubit.enableBiometric,
          ),
        ],
        const Spacer(),
        const SizedBox(height: 12),
        ObContinueButton(
          label: 'Continue',
          enabled: cubit.pinSet,
          onTap: cubit.toWords,
        ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onDelete});

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  @override
  Widget build(final BuildContext context) {
    const List<String> keys = <String>[
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '',
      '0',
      'del',
    ];
    return SizedBox(
      width: 68 * 3 + 12 * 2,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final String k in keys)
            SizedBox(
              width: 68,
              height: 58,
              child: k.isEmpty
                  ? const SizedBox.shrink()
                  : GestureDetector(
                      onTap: k == 'del' ? onDelete : () => onDigit(k),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: k == 'del'
                            ? const Icon(
                                Symbols.backspace,
                                size: 23,
                                color: SyColors.ink,
                              )
                            : Text(
                                k,
                                style: const TextStyle(
                                  fontFamily: SyType.sans,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w600,
                                  color: SyColors.ink,
                                ),
                              ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _BiometricRow extends StatelessWidget {
  const _BiometricRow({
    required this.enabled,
    required this.sub,
    required this.onTap,
  });

  final bool enabled;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Row(
        children: [
          const Icon(
            Symbols.familiar_face_and_zone,
            size: 24,
            color: SyColors.sage,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Also unlock with Face ID / fingerprint',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: SyColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            enabled ? Symbols.check_circle : Symbols.radio_button_unchecked,
            size: 22,
            fill: 1,
            color: enabled ? SyColors.sageDeep : SyColors.mutedLight2,
          ),
        ],
      ),
    ),
  );
}

// ── Choose your safewords (spec 06 §3.6) ───────────────────────────────────

class WordsStep extends StatelessWidget {
  const WordsStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        ObTitle(l10n.kWordsTitle),
        const SizedBox(height: 8),
        const ObBody(
          'Two words: one to slow down, one to stop everything. Pick a starting '
          'point — you can change them anytime, together.',
        ),
        const SizedBox(height: 16),
        _WordGroup(
          dotColor: const Color(0xFFC1902F),
          labelColor: ObPalette.amberText,
          label: 'Slow down',
          options: kYellowWordOptions,
          selected: cubit.state.yellowWord,
          selectedBg: ObPalette.yellowChipBg,
          selectedBorder: ObPalette.yellowChipBorder,
          selectedFg: ObPalette.amberText,
          onTap: cubit.setYellowWord,
        ),
        const SizedBox(height: 14),
        _WordGroup(
          dotColor: SyColors.red,
          labelColor: SyColors.red,
          label: 'Stop everything',
          options: kRedWordOptions,
          selected: cubit.state.redWord,
          selectedBg: ObPalette.redChipBg,
          selectedBorder: ObPalette.redChipBorder,
          selectedFg: SyColors.red,
          onTap: cubit.setRedWord,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: ObPalette.sandNote,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Pick words you’d never say in the moment by accident — distinct from '
            'pet names or dirty talk.',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: Color(0xFF6C6249),
              height: 1.5,
            ),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ObContinueButton(label: 'Continue', onTap: cubit.toVoice),
      ],
    );
  }
}

class _WordGroup extends StatelessWidget {
  const _WordGroup({
    required this.dotColor,
    required this.labelColor,
    required this.label,
    required this.options,
    required this.selected,
    required this.selectedBg,
    required this.selectedBorder,
    required this.selectedFg,
    required this.onTap,
  });

  final Color dotColor;
  final Color labelColor;
  final String label;
  final List<String> options;
  final String selected;
  final Color selectedBg;
  final Color selectedBorder;
  final Color selectedFg;
  final ValueChanged<String> onTap;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(label.toUpperCase(), style: SyType.overline(color: labelColor)),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [
          for (final String w in options)
            GestureDetector(
              onTap: () => onTap(w),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: w == selected ? selectedBg : Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: w == selected
                        ? selectedBorder
                        : ObPalette.fieldBorder,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  w,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: w == selected ? selectedFg : ObPalette.body,
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

// ── Teach it your voice (spec 06 §3.7) ─────────────────────────────────────

class VoiceStep extends StatelessWidget {
  const VoiceStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int done = cubit.state.voiceRecordings;

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 32),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ObTitle(l10n.kVoiceTitle, align: TextAlign.center),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: ObBody(
            'So a safeword counts only when you say it — not a movie, not someone '
            'else. Record three short phrases.',
            align: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.5),
                width: 44,
                height: 6,
                decoration: BoxDecoration(
                  color: i < done
                      ? SyColors.sageDeep
                      : (i == done ? SyColors.sage : ObPalette.dotIdle),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: cubit.state.voiceRecording
                ? SyColors.red.withValues(alpha: 0.12)
                : SyColors.sageTint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: cubit.state.voiceEnrolling
              ? const SizedBox(
                  width: 46,
                  height: 46,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: SyColors.sage,
                  ),
                )
              : Icon(
                  cubit.voiceDone ? Symbols.verified : Symbols.mic,
                  size: 64,
                  color: cubit.state.voiceRecording
                      ? SyColors.red
                      : SyColors.sage,
                  fill: 1,
                ),
        ),
        const SizedBox(height: 12),
        Text(
          cubit.voicePhrase,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: SyColors.ink,
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        if (cubit.voiceDone)
          ObContinueButton(
            label: l10n.kVoiceContinue,
            background: SyColors.sageDeep,
            onTap: cubit.toCheck,
          )
        else
          ObContinueButton(
            label: cubit.voiceButtonLabel,
            background: cubit.voiceBusy ? SyColors.mutedLight2 : SyColors.sage,
            onTap: cubit.recordVoice,
          ),
      ],
    );
  }
}

// ── Prove the safewords land (mandatory speak-check) ───────────────────────

/// The gate between voice enrolment and pairing: each chosen safeword must be
/// spoken aloud and pass the live on-device trial — the ASR heard the word AND
/// the voiceprint matched this user — before the words are confirmed. Words
/// that can't pass get changed here, not discovered failing mid-session.
class CheckStep extends StatelessWidget {
  const CheckStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final int passed = cubit.checkPassedCount;
    final String? fail = cubit.checkFailText;

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 32),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const ObTitle(kCheckTitle, align: TextAlign.center),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: ObBody(kCheckBody, align: TextAlign.center),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 2; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.5),
                width: 44,
                height: 6,
                decoration: BoxDecoration(
                  color: i < passed
                      ? SyColors.sageDeep
                      : (i == passed ? SyColors.sage : ObPalette.dotIdle),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: cubit.state.checkListening
                ? SyColors.red.withValues(alpha: 0.12)
                : SyColors.sageTint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            cubit.checkDone ? Symbols.verified : Symbols.hearing,
            size: 64,
            color: cubit.state.checkListening ? SyColors.red : SyColors.sage,
            fill: 1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          cubit.checkPhrase,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: SyColors.ink,
          ),
        ),
        if (fail != null) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              fail,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                color: SyColors.red,
                height: 1.5,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (fail != null) ...[
          GestureDetector(
            onTap: cubit.checkPickNewWords,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Text(
                kCheckLinkNewWords,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SyColors.sage,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: cubit.checkReRecordVoice,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Text(
                kCheckLinkReRecord,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SyColors.sage,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (cubit.checkDone)
          ObContinueButton(
            label: kCheckContinue,
            background: SyColors.sageDeep,
            onTap: cubit.checkConfirm,
          )
        else
          ObContinueButton(
            label: cubit.checkButtonLabel,
            background: cubit.state.checkListening
                ? SyColors.mutedLight2
                : SyColors.sage,
            onTap: cubit.checkSpeak,
          ),
      ],
    );
  }
}
