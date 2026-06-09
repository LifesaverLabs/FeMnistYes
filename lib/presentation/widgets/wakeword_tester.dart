// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

/*

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:permission_handler/permission_handler.dart';

class WakewordTester extends StatefulWidget {
  const WakewordTester({super.key});

  @override
  State<WakewordTester> createState() => _WakewordTesterState();
}

class _WakewordTesterState extends State<WakewordTester> {
  final useModel = UseModel();
  String status = 'Initializing...';
  bool _isListening = false;

  final testConfig = InstanceConfig(
    id: 'test_word',
    modelName: 'hey_phoenix_model_28_20032025.onnx', // CHANGE to one you know works
    threshold: 0.9,
    bufferCnt: 5,
    sticky: false,
  );

  @override
  void initState() {
    super.initState();
    _initializeWakeword();
  }

  Future<void> _initializeWakeword() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      setState(() => status = 'Microphone permission not granted.');
      return;
    }

    if (Platform.isAndroid) {
      await Permission.systemAlertWindow.request();
    }

    try {
      await useModel.setKeywordDetectionLicense(
        'MTc0NDY2NDQwMDAwMA==-m4g05tL50nMcnOp4mu6NghsgkfXk1ZNVTPo26+2/Z0E=', // Replace if needed
      );

      await useModel.loadModel([testConfig], (wakewordId) {
        setState(() => status = 'Wakeword detected: $wakewordId ✅');
        debugPrint('Wakeword callback: $wakewordId');
      });

      await useModel.startListening();
      setState(() {
        _isListening = true;
        status = 'Listening for wakeword...';
      });
    } catch (e, st) {
      setState(() => status = 'Error initializing: $e');
      debugPrint('Error: $e\n$st');
    }
  }

  @override
  void dispose() {
    useModel.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wakeword Tester')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(status,
                  style: const TextStyle(fontSize: 20),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_isListening) {
                    await useModel.stopListening();
                    setState(() {
                      _isListening = false;
                      status = 'Stopped listening.';
                    });
                  } else {
                    await useModel.startListening();
                    setState(() {
                      _isListening = true;
                      status = 'Listening resumed.';
                    });
                  }
                },
                child: Text(_isListening ? 'Stop Listening' : 'Start Listening'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
*/
