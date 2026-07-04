// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/plan_billing_labels.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Pushes the unlink confirmation (spec 06 §1.8). The caller supplies the
/// [onUnlink] callback so the sensitive unlink can stay biometric-gated
/// upstream; if omitted, the screen calls [PartnershipCubit.unlink] directly.
Future<void> showUnlinkConfirm(
  final BuildContext context, {
  final VoidCallback? onUnlink,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (final _) => UnlinkConfirmScreen(onUnlink: onUnlink),
  ),
);

/// "Unlink partner?" — what-happens summary and the license-continuation line
/// (spec 06 §1.8). The partner is referenced generically (workspace divergence).
class UnlinkConfirmScreen extends StatelessWidget {
  const UnlinkConfirmScreen({super.key, this.onUnlink});

  final VoidCallback? onUnlink;

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.read<PartnershipCubit>();
    final PartnershipState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    void unlink() {
      (onUnlink ?? cubit.unlink).call();
      Navigator.of(context).maybePop();
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Align(
                alignment: Alignment.centerLeft,
                child: SyBackRow(label: 'Back'),
              ),
              const SizedBox(height: 14),
              Text(
                'Unlink partner?',
                style: SyType.screenTitle.copyWith(fontSize: 25, height: 1.25),
              ),
              const SizedBox(height: 8),
              const Text(
                'Either of you can do this, anytime, without the other’s approval — '
                'a connection you can’t leave isn’t consent.',
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13.5,
                  color: SyColors.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              SyCard(
                radius: 18,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: SyOverline('What happens'),
                    ),
                    const _WhatRow(
                      icon: Symbols.key_off,
                      color: SyColors.red,
                      text: 'Pairing keys revoked on both phones, immediately',
                    ),
                    const _WhatRow(
                      icon: Symbols.inventory_2,
                      color: SyColors.muted,
                      text: 'Consent topics archive — restored if you re-pair',
                    ),
                    const _WhatRow(
                      icon: Symbols.lock,
                      color: SyColors.sage,
                      text: 'Your journal stays yours, on your phone',
                    ),
                    const _WhatRow(
                      icon: Symbols.notifications_off,
                      color: SyColors.muted,
                      text: 'Your partner is notified it happened — never why',
                    ),
                    _WhatRow(
                      icon: Symbols.verified_user,
                      color: SyColors.sage,
                      text: unlinkLicenseLine(state, l10n),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SyPrimaryButton(
                label: 'Unlink',
                radius: 16,
                background: SyColors.red,
                onTap: unlink,
              ),
              SyTextButton(
                label: 'Keep the pairing',
                color: SyColors.muted,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhatRow extends StatelessWidget {
  const _WhatRow({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: SyColors.ink,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}
