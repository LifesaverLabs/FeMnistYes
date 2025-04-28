import 'dart:async';
import 'dart:io';

import 'package:bg_launcher/bg_launcher.dart';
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

      // Load the models and set up the detection callback
      await _useModel.loadModel(configs, onWakeWordDetected);
      await requestAudioPermissions();
      await requestSystemAlertWindowPermission();
      await _useModel.startListening();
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
    id: 'hey_sky', // Yes Yes Yes!!!
    modelName: 'hey_sky_model_28_26032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'hey_siemens', // Green Light
    modelName: 'hey_siemens_model_28_15032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'lunafit_pause', // Pineapple
    modelName: 'lunafit_pause_model_28_17022025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'hey_phoenix', // Yellow Light
    modelName: 'hey_phoenix_model_28_20032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'wakeup_room', // Red Light
    modelName: 'wakeup_room_model_28_29032025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'lunafit_end', // Red Flag
    modelName: 'lunafit_end_model_28_17022025.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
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
];