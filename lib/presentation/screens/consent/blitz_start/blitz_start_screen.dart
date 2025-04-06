import 'dart:async';
import 'package:flutter/material.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:healthyconsent/presentation/widgets/letter_grade_large.dart';

class BlitzStartScreen extends StatefulWidget {
  const BlitzStartScreen({super.key});

  @override
  State<BlitzStartScreen> createState() => _BlitzStartScreenState();
}

class _BlitzStartScreenState extends State<BlitzStartScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      // Only navigate if the widget is still mounted
      if (mounted) {
        consentNavigatorKey.currentState?.pushReplacementNamed('/listening');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Blitz Start",
      overrideNavigator: consentNavigatorKey.currentState,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LetterGradeLarge(grade: 85),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Are you being coerced? If so, please say, "Red Flag!"',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      )
    );
  }
}