// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';

/// About & open-source licenses — static app identity and facts (spec 04 §8).
class ProfileAboutScreen extends StatelessWidget {
  const ProfileAboutScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return const ProfileSectionScaffold(
      title: null,
      children: <Widget>[
        _IdentityBlock(),
        SyCard(
          clip: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _FactRow(label: 'Made by', value: 'Lifesaver Labs PBC'),
              SyRowDivider(insetLeft: 18),
              _FactRow(label: 'Protected by', value: 'US Patent 12,347,301'),
              SyRowDivider(insetLeft: 18),
              _FactRow(
                label: 'License',
                value: 'Proprietary · all rights reserved',
              ),
            ],
          ),
        ),
        SyCard(
          clip: true,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(18, 14, 18, 4),
                child: SyOverline('Open-source licenses'),
              ),
              _LicenseRow(name: 'Flutter', license: 'BSD-3'),
              _LicenseRow(name: 'sherpa-onnx', license: 'Apache-2.0'),
              _LicenseRow(name: 'SQLCipher', license: 'BSD'),
              _LicenseRow(name: 'All 214 packages', license: ''),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Building the consent infrastructure that should have existed '
            'decades ago.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 11.5,
              color: SyColors.muted,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _IdentityBlock extends StatelessWidget {
  const _IdentityBlock();

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: <Widget>[
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: SyColors.sage,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.favorite,
              size: 36,
              color: Colors.white,
              fill: 1,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Safer Yes',
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 22,
              color: SyColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Version 2.0 (128) · © 2026 Lifesaver Labs PBC',
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: SyColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.muted,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: SyColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LicenseRow extends StatelessWidget {
  const _LicenseRow({required this.name, required this.license});

  final String name;
  final String license;

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      child: Row(
        children: <Widget>[
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.ink,
            ),
          ),
          const Spacer(),
          if (license.isNotEmpty)
            Text(
              license,
              style: const TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 12,
                color: SyColors.muted,
              ),
            ),
          const SizedBox(width: 4),
          const Icon(
            Symbols.chevron_right,
            size: 18,
            color: SyColors.mutedLight,
          ),
        ],
      ),
    );
  }
}
