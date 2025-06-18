// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/widgets/steadyyes_appbar.dart';

class BaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool canGoBack;

  const BaseScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.canGoBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SteadyYesAppBar(
        title: title,
        canGoBack: canGoBack,
      ),
      body: SafeArea( // Prevent gesture conflicts with system UI
        child: body,
      ),
    );
  }
}
