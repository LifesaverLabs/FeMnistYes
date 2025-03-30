import 'package:flutter/material.dart';

class HealthyConsentAScreen1 extends StatelessWidget {
  const HealthyConsentAScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          }
        ),
        title: const Text('Healthy Consent')
      ),
      body: Column(
        children: [
          Center(child: Text("Healthy Consent A Pursuit: Option A")),
          ElevatedButton(onPressed: () { Navigator.of(context).pushNamed('/listening'); }, child: Text("Start Listening"))
        ],
      )
    );
  }
}