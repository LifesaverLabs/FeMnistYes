import 'dart:async';
import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/letter_grade_large.dart';

class BlitzStartScreen extends StatefulWidget {
  const BlitzStartScreen({super.key, required this.consentMode, required this.practiceMode});

  final String consentMode;
  final bool practiceMode;

  @override
  State<BlitzStartScreen> createState() => _BlitzStartScreenState();
}

class _BlitzStartScreenState extends State<BlitzStartScreen> {
  late String consentMode;
  late bool practiceMode;

  @override
  void initState() {
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      // Only navigate if the widget is still mounted
      if (mounted) {
        consentNavigatorKey.currentState?.pushReplacementNamed('/listening', arguments: {'consentMode': consentMode, 'practiceMode': practiceMode});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Blitz Bystander",
      overrideNavigator: consentNavigatorKey.currentState,
      canGoBack: true,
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