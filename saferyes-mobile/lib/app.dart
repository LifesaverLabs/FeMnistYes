// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:saferyes/l10n/app_localizations.dart';

import 'package:saferyes/core/theme/sy_theme.dart';

/// Root widget of the Safer Yes app.
class SaferYesApp extends StatelessWidget {
  const SaferYesApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(final BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (final ctx) => AppLocalizations.of(ctx).appTitle,
      debugShowCheckedModeBanner: false,
      theme: SyTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home ?? const Scaffold(body: Center(child: Text('Safer Yes'))),
    );
  }
}
