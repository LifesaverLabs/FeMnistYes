import 'dart:async';
import 'dart:io';

import 'package:bg_launcher/bg_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:permission_handler/permission_handler.dart';

typedef WakeWordCallback = void Function(String wakeWord);

class WakeWordManager {
  // Singleton instance
  static final WakeWordManager _instance = WakeWordManager._internal();
  factory WakeWordManager() => _instance;
  WakeWordManager._internal();

  final UseModel _useModel = UseModel();
  final StreamController<String> _wakeWordStreamController =
      StreamController<String>.broadcast();

  Stream<String> get wakeWordStream => _wakeWordStreamController.stream;

  /// Initializes the wake word detection with the provided configurations.
  Future<void> initialize(List<InstanceConfig> configs) async {
    try {
      print("Initializing wake word detection...");
      await _useModel.setKeywordDetectionLicense(
        "MTc0NzI1NjQwMDAwMA==-+8iM4SOprtUFdw7//VJCKj23UUr98HLUdvYDixtvRDo=",
      );

      if (configs.isEmpty) {
        print("No keyword configs provided. Aborting model load.");
        return;
      }

      for (final config in configs) {
        if (config.modelName.isEmpty) {
          print("One or more InstanceConfig items has an empty modelName.");
          return;
        }
      }

      debugPrint("0018-001: reached here");

      // Load the models and set up the detection callback
      await _useModel.loadModel(configs, onWakeWordDetected);
      debugPrint("0018-002: reached here");
      await requestAudioPermissions();
      await requestSystemAlertWindowPermission();
      debugPrint("0018-003: reached here");
      await _useModel.startListening();
      debugPrint("0018-004: reached here");
      print(
        "Wake word detection initialized. isListening: ${_useModel.isListening}",
      );
    } catch (e, st) {
      print("Error initializing wake word detection: $e\n$st");
    }
  }

  /// Public method to handle wake word detection events.
  void onWakeWordDetected(String wakeWord) {
    print("Wake word detected: $wakeWord");
    BgLauncher.bringAppToForeground();

    // Stop listening temporarily
    _useModel.stopListening();

    // Restart listening after a short delay
    Future.delayed(Duration(milliseconds: 500), () async {
      await _useModel.startListening();
      print("Restarted listening after detecting wake word.");
    });

    // Broadcast the wake word event
    _wakeWordStreamController.add(wakeWord);
  }

  /// Requests microphone permissions.
  Future<void> requestAudioPermissions() async {
    var status = await Permission.microphone.status;

    if (status.isDenied) {
      print('No Microphone permission requesting:');
      status = await Permission.microphone.request();
    }

    if (status.isGranted) {
      print('Microphone permission granted.');
      if (Platform.isAndroid) {
        var foregroundServicePermission =
            await Permission.systemAlertWindow.request();
        if (!foregroundServicePermission.isGranted) {
          foregroundServicePermission =
              await Permission.systemAlertWindow.request();
        }
      }
    } else {
      print('Microphone permission denied.');
      openSettings();
    }
  }

  Future<void> requestSystemAlertWindowPermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.systemAlertWindow.status;
      if (status.isDenied) {
        print('No System Alert Window permission requesting:');
        status = await Permission.systemAlertWindow.request();
      }
      if (status.isGranted) {
        print('System Alert Window permission granted.');
      } else {
        print('System Alert Window permission denied.');
        openSettings();
      }
    }
  }
}

Future<void> openSettings() async {
  if (await Permission.microphone.isPermanentlyDenied) {
    print('Microphone permission permanently denied.');
    await openAppSettings();
  } else {
    print('Microphone permission denied.');
  }
}

final List<InstanceConfig> instanceConfigs = [
  InstanceConfig(
    id: 'start_recording', // Start Recording
    modelName: 'start_recording_model_28_22032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'stop_recording', // Stop Recording
    modelName: 'stop_recording_model_28_22032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'yes_yes', // Yes Yes!!
    modelName: 'yes_yes_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'nailing_it', // Nailing it!
    modelName: 'nailing_it_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'green_light', // Green Light
    modelName: 'green_light_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'timeout', // Timeout
    modelName: 'timeout_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'yellow_light', // Yellow Light
    modelName: 'yellow_light_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'red_light', // Red Light
    modelName: 'red_light_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'stop', // Stop
    modelName: 'stop_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'uag', // UAG Stop
    modelName: 'u_a_g_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'red_flag', // Red Flag
    modelName: 'red_flag_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'code_red', // Code Red
    modelName: 'code_red_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'drop_and_roll', // Drop and Roll
    modelName: 'drop_and_roll_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'just_testing', // Just Testing
    modelName: 'just_testing_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'game_on', // Game on!
    modelName: 'game_on_model_28_28042025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
];
