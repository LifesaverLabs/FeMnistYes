// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/steadyyes_appbar.dart';

class BaseScaffold extends StatelessWidget {
  const BaseScaffold({
    required this.title,
    required this.body,
    required this.canGoBack,
    super.key,
  });
  final String title;
  final Widget body;
  final bool canGoBack;

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: SteadyYesAppBar(title: title, canGoBack: canGoBack),
    body: SafeArea(
      // Prevent gesture conflicts with system UI
      child: body,
    ),
  );
}
