// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/place_label.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the SOS flow (spec 06 §2). Standing down is biometric-gated.
Future<void> showSos(final BuildContext context) {
  final SafetyCubit cubit = context.read<SafetyCubit>();
  cubit.openSos();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (final _) => const SosScreen()));
}

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.watch<SafetyCubit>();
    final String place = activePlaceLabel(
      context.watch<PlacesCubit>().state,
      AppLocalizations.of(context),
    );
    // The location the cubit hands to the DispatchService. A real provider can
    // enrich this with a captured GPS fix; here it carries the active place.
    final DispatchLocation location = DispatchLocation(label: place);

    void close() {
      cubit.closeSos();
      Navigator.of(context).pop();
    }

    void standDown() => armBiometricGate(
      context,
      BiometricAction.standDown,
      cubit.standConfirm,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF3A2422),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          child: switch (cubit.state.sos) {
            2 => _Alerted(
              tcShow: cubit.state.trustedContactSosShow,
              onSend: () => cubit.sosSend(location: location),
              onCancelAlarm: cubit.standAsk,
            ),
            3 => _Tips(
              onCall911Direct: cubit.sosAlertedBack,
              onSafeClose: cubit.standAsk,
            ),
            4 => _StandConfirm(onConfirm: standDown, onKeep: cubit.standKeep),
            5 => _StoodDown(
              tcShow: cubit.state.trustedContactSosShow,
              onClose: () {
                cubit.standDone();
                Navigator.of(context).pop();
              },
            ),
            _ => _Choice(
              place: place,
              onAlert: () => cubit.sosQuiet(location: location),
              onCall911: () => cubit.sosCall911(location: location),
              onStandDown: standDown,
              onClose: close,
            ),
          },
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.place,
    required this.onAlert,
    required this.onCall911,
    required this.onStandDown,
    required this.onClose,
  });

  final String place;
  final VoidCallback onAlert;
  final VoidCallback onCall911;
  final VoidCallback onStandDown;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.sosGetHelpTitle,
          style: const TextStyle(
            fontFamily: SyType.serif,
            fontSize: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        _DispatchCard(place: place),
        const Spacer(),
        _SosButton(
          label: l10n.sosAlertQuietly,
          icon: Symbols.notifications_active,
          onTap: onAlert,
        ),
        const SizedBox(height: 10),
        _SosButton(
          label: l10n.sosCall911,
          icon: Symbols.call,
          onTap: onCall911,
        ),
        const SizedBox(height: 10),
        _SosButton(
          label: "I'm safe — stand down",
          icon: Symbols.shield,
          muted: true,
          onTap: onStandDown,
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onClose,
          child: Text(
            l10n.sosCancel,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFFC99B93),
            ),
          ),
        ),
      ],
    );
  }
}

class _Alerted extends StatelessWidget {
  const _Alerted({
    required this.tcShow,
    required this.onSend,
    required this.onCancelAlarm,
  });

  final bool tcShow;
  final VoidCallback onSend;
  final VoidCallback onCancelAlarm;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0x33BE5747),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Symbols.notifications_active,
          size: 34,
          color: Color(0xFFE89A8B),
          fill: 1,
        ),
      ),
      const SizedBox(height: 16),
      const Text(
        'Neighbor 911 alerted',
        style: TextStyle(
          fontFamily: SyType.serif,
          fontSize: 26,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Nearby neighbors with coverage are being activated. A 911 text with '
        'your location is precomposed — you must tap Send to reach 911. Stay '
        "where you are if it's safe.",
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          color: Color(0xFFC99B93),
          height: 1.55,
        ),
      ),
      if (tcShow) ...[
        const SizedBox(height: 12),
        const _TrustedContactPill(
          'Maya (sister) has been texted your location.',
        ),
      ],
      const Spacer(),
      _SosButton(
        label: 'Send the 911 text now',
        icon: Symbols.sms,
        onTap: onSend,
      ),
      const SizedBox(height: 10),
      _SosButton(
        label: "Cancel alarm — I'm safe",
        icon: Symbols.shield,
        muted: true,
        onTap: onCancelAlarm,
      ),
    ],
  );
}

class _Tips extends StatelessWidget {
  const _Tips({required this.onCall911Direct, required this.onSafeClose});

  final VoidCallback onCall911Direct;
  final VoidCallback onSafeClose;

  static const List<(IconData, String, String)> _tips = [
    (
      Symbols.door_open,
      'Put distance between you',
      'If you safely can, move to a room that locks, or step outside toward '
          "other people or light. Don't corner yourself.",
    ),
    (
      Symbols.volume_down,
      "Keep it calm if you can't leave",
      "If they're still nearby, don't argue or accuse — keep your voice low and "
          'buy time. Getting out safely matters more than being right.',
    ),
    (
      Symbols.smartphone,
      'Keep your phone on you',
      'Leave it unlocked and stay reachable — 911 may call back, and your live '
          'location keeps updating for responders.',
    ),
    (
      Symbols.no_meals,
      'Try not to wash up yet',
      'If you were assaulted, waiting to shower, change or wash clothes '
          'preserves evidence for later. Only if you’re safe — this is your '
          'choice, not a requirement.',
    ),
    (
      Symbols.group,
      'Reach someone you trust',
      "When it's safe, get a friend or family member to come be with you. You "
          "don't have to handle the next few hours alone.",
    ),
  ];

  @override
  Widget build(final BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0x387AB482),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Symbols.mark_chat_read,
              size: 28,
              color: Color(0xFF8FCB97),
              fill: 1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          '911 text sent',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.serif,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Help is on the way and your location is shared. Take these steps '
          'while you wait — your safety comes first.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            color: Color(0xB8FFFFFF),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        for (final (icon, title, body) in _tips) ...[
          _TipCard(icon: icon, title: title, body: body),
          const SizedBox(height: 11),
        ],
        const SizedBox(height: 4),
        _SosButton(
          label: 'Call 911 directly',
          icon: Symbols.call,
          onTap: onCall911Direct,
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onSafeClose,
          child: const Text(
            'I’m safe now — close',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xA8FFFFFF),
            ),
          ),
        ),
      ],
    ),
  );
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
    decoration: BoxDecoration(
      color: const Color(0x12FFFFFF),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 23, color: const Color(0xFFE8B4A6)),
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
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  color: Color(0xB8FFFFFF),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StandConfirm extends StatelessWidget {
  const _StandConfirm({required this.onConfirm, required this.onKeep});

  final VoidCallback onConfirm;
  final VoidCallback onKeep;

  @override
  Widget build(final BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Container(
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFE7EEE4),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Symbols.shield_person,
            size: 27,
            color: Color(0xFF55875D),
            fill: 1,
          ),
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Call it a false alarm?',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.serif,
          fontSize: 24,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        "We'll tell the Neighbor 911 responders — and the 911 dispatcher if "
        "you texted them — that you're safe and no one needs to come. Only do "
        'this if you’re truly okay.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13,
          color: Color(0xFFC99B93),
          height: 1.55,
        ),
      ),
      const SizedBox(height: 24),
      GestureDetector(
        onTap: onConfirm,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF5E7B60),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            "Yes — I'm safe, send stand-down",
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      _SosButton(
        label: 'No — keep the alarm active',
        icon: Symbols.notifications_active,
        muted: true,
        onTap: onKeep,
      ),
    ],
  );
}

class _StoodDown extends StatelessWidget {
  const _StoodDown({required this.tcShow, required this.onClose});

  final bool tcShow;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(
        Symbols.check_circle,
        size: 56,
        color: Color(0xFF8FBE97),
        fill: 1,
      ),
      const SizedBox(height: 16),
      const Text(
        'Stood down',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.serif,
          fontSize: 26,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Responders were told it was a false alarm and that you’re safe. '
        'Nobody is being dispatched. If anything changes, you can raise SOS '
        'again in one tap.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          color: Color(0xFFC99B93),
          height: 1.55,
        ),
      ),
      const SizedBox(height: 20),
      const _StandDownRow(
        icon: Symbols.groups,
        text: 'Neighbor 911 responders notified · stood down',
      ),
      const SizedBox(height: 8),
      const _StandDownRow(
        icon: Symbols.sms,
        text: '911 dispatcher told, if a text was sent',
      ),
      if (tcShow) ...[
        const SizedBox(height: 8),
        const _StandDownRow(
          icon: Symbols.contact_emergency,
          text: 'Maya (sister) sent an all-clear',
        ),
      ],
      const SizedBox(height: 24),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF5E7B60)),
        onPressed: onClose,
        child: const Text('Done'),
      ),
    ],
  );
}

class _StandDownRow extends StatelessWidget {
  const _StandDownRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0x1AFFFFFF),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFB9E0BF)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              color: Color(0xFFEAF2EB),
            ),
          ),
        ),
      ],
    ),
  );
}

class _TrustedContactPill extends StatelessWidget {
  const _TrustedContactPill(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0x24FFFFFF),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Symbols.contact_emergency, size: 18, color: Colors.white),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({required this.place});

  final String place;

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sosDispatchEyebrow,
            style: SyType.overline(size: 11, color: const Color(0xFFE89A8B)),
          ),
          const SizedBox(height: 4),
          Text(
            place,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SosButton extends StatelessWidget {
  const _SosButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: muted ? const Color(0x1AFFFFFF) : SyColors.red,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
