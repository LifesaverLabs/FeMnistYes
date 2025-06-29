// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/presentation/widgets/letter_score_large.dart';

class FastBystanderStartScreen extends StatefulWidget {
  const FastBystanderStartScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  State<FastBystanderStartScreen> createState() =>
      _FastBystanderStartScreenState();
}

class _FastBystanderStartScreenState extends State<FastBystanderStartScreen> {
  late String consentMode;
  late bool practiceMode;

  @override
  void initState() {
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    super.initState();

    Future<void>.delayed(const Duration(seconds: 3), () {
      // Only navigate if the widget is still mounted
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          '/listening',
          arguments: {'consentMode': consentMode, 'practiceMode': practiceMode},
        );
      }
    });
  }

  @override
  Widget build(final BuildContext context) => const BaseScaffold(
    title: 'Fast Bystander',
    canGoBack: true,
    body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        LetterScoreLarge(score: 85),
        SizedBox(height: 24),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Are you being coerced? If so, please say, "Red Flag!"',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
