// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/partnership/cubit/partnership_copy.dart';

/// Pushes the billing-history screen (spec 04 §10).
Future<void> showBillingHistory(final BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (final _) => const BillingHistoryScreen()),
    );

/// Receipt list for the Couples plan (spec 04 §10). Receipts live on-device;
/// the demo data is a fixed `const` list ([kBillingHistory]).
class BillingHistoryScreen extends StatelessWidget {
  const BillingHistoryScreen({super.key});

  @override
  Widget build(final BuildContext context) => Scaffold(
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
                child: SyBackRow(label: 'Plan & billing'),
              ),
              const SizedBox(height: 13),
              Text('Billing history', style: SyType.screenTitle.copyWith(fontSize: 26)),
              const SizedBox(height: 8),
              const Text(
                'Safer Yes Plus · Couples — one charge covers both partners.',
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  color: SyColors.ink2,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 14),
              SyCard(
                clip: true,
                padding: EdgeInsets.zero,
                radius: 18,
                child: Column(
                  children: <Widget>[
                    for (final (int i, BillingRow row) in kBillingHistory.indexed) ...<Widget>[
                      if (i > 0) const SyRowDivider(insetLeft: 0),
                      _ReceiptRow(row: row),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Symbols.lock, size: 16, color: SyColors.muted),
                  SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Receipts are stored on your device · tap any charge for a PDF',
                      style: TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 11.5,
                        color: SyColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.row});

  final BillingRow row;

  @override
  Widget build(final BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: <Widget>[
          const SyIconWell(
            icon: Symbols.receipt_long,
            size: 38,
            radius: 10,
            background: SyColors.sageTint3,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  row.amount,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    '${row.date} · ${row.desc}',
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12,
                      color: SyColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              row.badge,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: SyColors.sageDeep,
              ),
            ),
          ),
        ],
      ),
    );
}
