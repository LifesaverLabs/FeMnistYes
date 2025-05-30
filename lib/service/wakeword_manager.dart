import 'dart:async';
import 'dart:io';

import 'package:bg_launcher/bg_launcher.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saferyes/service/secret_manager.dart';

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
      // print("Initializing wake word detection with ${configs.length} models...");

      final davoiceLicenseKey = await SecretManager.getSecret(
        'DAVOICE_LICENSE_KEY',
      );
      if (davoiceLicenseKey == null || davoiceLicenseKey.isEmpty) {
        // print('Error: DAVOICE_LICENSE_KEY not found in secure storage. Wake word detection cannot initialize.');
        return;
      }
      await _useModel.setKeywordDetectionLicense(davoiceLicenseKey);

      if (configs.isEmpty) {
        // print("No keyword configs provided. Aborting model load.");
        return;
      }

      for (final config in configs) {
        if (config.modelName.isEmpty) {
          // print("One or more InstanceConfig items has an empty modelName.");
          return;
        }
        // print("Loading model: ${config.modelName} with id: ${config.id}");
      }

      // Load the models and set up the detection callback
      await _useModel.loadModel(configs, onWakeWordDetected);

      await requestAudioPermissions();
      await requestSystemAlertWindowPermission();

      await _useModel.startListening();
      // print(
      //   "Wake word detection initialized. isListening: ${_useModel.isListening}",
      // );

      // Verify the wake word stream is active
      // print("Wake word stream has listener: ${_wakeWordStreamController.hasListener}");
    } catch (e, st) {
      // print("Error initializing wake word detection: $e\n$st");
      rethrow;
    }
  }

  Timer? _yesYesDelayTimer;
  bool _pendingYesYes = false;
  bool _yesYesYesDetectedRecently = false;

  /// Public method to handle wake word detection events.
  void onWakeWordDetected(String wakeWord) {
    // print("Wake word detected: $wakeWord");
    if (Platform.isAndroid) {
      BgLauncher.bringAppToForeground();
    }

    if (wakeWord == 'yes_yes') {
      _pendingYesYes = true;
      _yesYesYesDetectedRecently = false;
      _yesYesDelayTimer?.cancel();
      _yesYesDelayTimer = Timer(Duration(milliseconds: 500), () {
        if (!_yesYesYesDetectedRecently) {
          // Only execute yes_yes logic if yes_yes_yes was NOT detected
          _useModel.stopListening();
          Future.delayed(Duration(milliseconds: 200), () async {
            await _useModel.startListening();
          });
          _wakeWordStreamController.add(wakeWord);
        }
        _pendingYesYes = false;
        _yesYesYesDetectedRecently = false;
      });
      return;
    }

    if (wakeWord == 'yes_yes_yes') {
      if (_pendingYesYes) {
        _yesYesYesDetectedRecently = true;
        _yesYesDelayTimer?.cancel();
        _pendingYesYes = false;
      }
      // Execute yes_yes_yes logic immediately
      _useModel.stopListening();
      Future.delayed(Duration(milliseconds: 200), () async {
        await _useModel.startListening();
      });
      _wakeWordStreamController.add(wakeWord);
      return;
    }

    // Default behavior for other wake words
    _useModel.stopListening();
    Future.delayed(Duration(milliseconds: 200), () async {
      await _useModel.startListening();
    });
    _wakeWordStreamController.add(wakeWord);
  }

  /// Requests microphone permissions.
  Future<void> requestAudioPermissions() async {
    var status = await Permission.microphone.status;

    if (status.isDenied) {
      // print('No Microphone permission requesting...');
      status = await Permission.microphone.request();
    }

    if (status.isGranted) {
      // print('Microphone permission granted.');
      if (Platform.isAndroid) {
        var notificationStatus = await Permission.notification.status;
        if (notificationStatus.isDenied) {
          // print('No notification permission granted. Requesting...');
          await Permission.notification.request();
        }
      }
    } else {
      // print('Microphone permission denied.');
    }
  }

  /// Requests system alert window permission.
  Future<void> requestSystemAlertWindowPermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.systemAlertWindow.status;
      if (status.isDenied) {
        // print('No system alert window permission requesting...');
        status = await Permission.systemAlertWindow.request();
      }
      // print('System alert window permission status: $status');
      if (!status.isGranted) {
        // print('System alert window permission not granted. Opening settings...');
        await openSettings();
      }
    }
  }
}

Future<void> openSettings() async {
  if (await Permission.microphone.isPermanentlyDenied) {
    // print('Microphone permission permanently denied.');
    await openAppSettings();
  } else {
    // print('Microphone permission denied.');
  }
}

final List<InstanceConfig> instanceConfigs = [
  InstanceConfig(
    id: 'start_recording', // Start Recording
    modelName: 'start_recording_model_28_22032025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'stop_recording', // Stop Recording
    modelName: 'stop_recording_model_28_22032025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'game_on', // Game on!
    modelName: 'game_on_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'yes_yes_yes', // Game on!
    modelName: 'yes_yes_yes_model_28_23052025.onnx',
    threshold: 0.99,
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
  /*
  InstanceConfig(
    id: 'nailing_it', // Nailing it!
    modelName: 'nailing_it_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  */
  InstanceConfig(
    id: 'green_light', // Green Light
    modelName: 'green_light_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'timeout', // Timeout
    modelName: 'timeout_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'yellow_light', // Yellow Light
    modelName: 'yellow_light_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'red_light', // Red Light
    modelName: 'red_light_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'stop', // Stop
    modelName: 'stop_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  /*
  InstanceConfig(
    id: 'session', // Game on!
    modelName: 'session_model_28_23052025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  */
  /*
  InstanceConfig(
    id: 'uag', // UAG Stop
    modelName: 'u_a_g_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  */
  InstanceConfig(
    id: 'red_flag', // Red Flag
    modelName: 'red_flag_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'code_red', // Code Red
    modelName: 'code_red_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'drop_and_roll', // Drop and Roll
    modelName: 'drop_and_roll_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  /*
  InstanceConfig(
    id: '911', // Game on!
    modelName: '911_model_28_23052025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'emergency', // Game on!
    modelName: 'emergency_model_28_23052025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  */
  InstanceConfig(
    id: 'hands_off', // Game on!
    modelName: 'hands_off_model_28_23052025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'just_testing', // Just Testing
    modelName: 'just_testing_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'score', // Game on!
    modelName: 'score_model_28_23052025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
];
