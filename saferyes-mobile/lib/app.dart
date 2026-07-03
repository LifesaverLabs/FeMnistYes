// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_theme.dart';

/// Root widget of the Safer Yes app.
class SaferYesApp extends StatelessWidget {
  const SaferYesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safer Yes',
      debugShowCheckedModeBanner: false,
      theme: SyTheme.light(),
      home: const Scaffold(
        body: Center(child: Text('Safer Yes')),
      ),
    );
  }
}
