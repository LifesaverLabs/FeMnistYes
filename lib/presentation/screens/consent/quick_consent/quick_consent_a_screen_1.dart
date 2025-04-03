import 'package:flutter/material.dart';
import 'package:healthyconsent/service/biometric_PIN_authentication.dart';

class QuickConsentAScreen1 extends StatelessWidget {
  const QuickConsentAScreen1({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text('Quick Consent'),
      ),
      body: Column(
        children: [
          Center(child: Text("Quick Consent A Pursuit: Option A")),
          ElevatedButton(
            onPressed: () async {
              final success = await authenticateUser(context);
              final message =
                  success
                      ? 'Consent granted.'
                      : 'Authentication failed. Consent not given.';
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
              if (success) {
                Navigator.of(context).pushNamed('/listening');
              } else {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('Give Consent'),
          ),
        ],
      ),
    );
  }
}