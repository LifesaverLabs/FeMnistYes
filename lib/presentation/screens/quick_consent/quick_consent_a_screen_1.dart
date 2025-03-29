import 'package:flutter/material.dart';

class QuickConsentAScreen1 extends StatelessWidget {
  const QuickConsentAScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          }
        ),
        title: const Text('Quick Consent')
      ),
      body: Center(child: Text("Quick Consent A Pursuit: Option A"))
    );
  }
}