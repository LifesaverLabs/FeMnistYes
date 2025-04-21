import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:saferyes/models/mode_stats.dart';
import 'package:saferyes/presentation/widgets/active_safewords_dialog.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/letter_grade_large.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';

final Map<String, List<DateTime>> wakewordTimestamps = {};

void recordWakeword(String wakeword) {
  final now = DateTime.now();
  wakewordTimestamps.putIfAbsent(wakeword, () => []);
  wakewordTimestamps[wakeword]!.add(now);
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

final List<String> parsedIds =
    instanceConfigs.map((item) {
      return item.id
          .replaceAll('_', ' ')
          .splitMapJoin(
            RegExp(r'\b\w'),
            onMatch: (m) => m.group(0)!.toUpperCase(),
            onNonMatch: (n) => n,
          );
    }).toList();

String message = 'Quick Consent';

/// Returns "YYYY-MM-DD HH:MM" from a DateTime
String _simpleDateTime(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return "$y-$m-$d $hh:$mm";
}

/// Converts a Duration to a short "2h10m" or "5m30s" format
String _humanDuration(Duration diff) {
  final hours = diff.inHours;
  final minutes = diff.inMinutes.remainder(60);
  final seconds = diff.inSeconds.remainder(60);

  if (hours > 0 && minutes > 0) {
    return "${hours}h${minutes}m";
  } else if (hours > 0) {
    return "${hours}h";
  } else if (minutes > 0 && seconds > 0) {
    return "${minutes}m${seconds}s";
  } else if (minutes > 0) {
    return "${minutes}m";
  } else {
    return "${seconds}s";
  }
}

class ListeningScreenHome extends StatefulWidget {
  const ListeningScreenHome({super.key});

  @override
  State<ListeningScreenHome> createState() => _ListeningScreenHomeState();
}

class _ListeningScreenHomeState extends State<ListeningScreenHome> {
  int grade = 95;
  late String safeword;

  final _flutterWakeWordPlugin = FlutterWakeWord();
  String _platformVersion = 'Unknown';
  final useModel = UseModel(); // Single instance of UseModel
  late List<Color> _currentGradient;

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  late String _audioPath;
  late Interpreter _interpreter;
  bool _isRecording = false;
  Float32List? _currentEmbedding;
  Float32List? _savedEmbedding;

  bool _isInitialized = false;

  final currentMode = "Quick Consent";

  final Map<String, Color> safewordColors = {
    "Yes! Yes!! Yes!!!": Colors.green,
    "Yes Yes!": Colors.green,
    "Pineapple": Colors.yellow,
    "Green Light": Colors.green,
    "Yellow Light": Colors.yellow,
    "Red Light": Colors.red,
    "Red Flag": Color(0xFFFF6347), // Tomato red
    "Start Recording": Colors.red,
    "Stop Recording": Colors.green,
  };

  Set<String> activeWords = {}; // Words currently "lit up"

  Future<void> init() async {
    safeword = "Green Light";
    Directory tempDir = await getTemporaryDirectory();
    _audioPath = '${tempDir.path}/recorded.wav';
    await _recorder.openRecorder();
    _interpreter = await Interpreter.fromAsset('assets/models/frill.tflite');
    setState(() {
      _isInitialized = true;
    });
  }

Future<void> initializeKeywordDetection(List<InstanceConfig> configs) async {
  try {
    print("Initializing keyword detection...");
    
    await useModel.setKeywordDetectionLicense(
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

    await useModel.loadModel(configs, onWakeWordDetected);
    await useModel.startListening();
    print("Keyword detection initialized. isListening: ${useModel.isListening}");
  } catch (e, st) {
    print("Error initializing keyword detection: $e\n$st");
  }
}

  Future<void> _startRecording() async {
    await _recorder.startRecorder(
      toFile: _audioPath,
      codec: Codec.pcm16WAV,
      sampleRate: 16000,
      numChannels: 1,
    );
    setState(() => _isRecording = true);
  }

  Future<void> _stopRecording() async {
    await _recorder.stopRecorder();
    setState(() => _isRecording = false);
    File wavFile = File(_audioPath);
    Float32List audioInput = _preprocessWavToFloat32(wavFile);
    Float32List embedding = _getSpeakerEmbedding(audioInput);
    setState(() => _currentEmbedding = embedding);
  }

  Float32List _preprocessWavToFloat32(File wavFile) {
    final bytes = wavFile.readAsBytesSync();
    final audioData = bytes.sublist(44);
    final buffer = Float32List(audioData.length ~/ 2);
    final byteData = ByteData.sublistView(Uint8List.fromList(audioData));
    for (int i = 0; i < buffer.length; i++) {
      final sample = byteData.getInt16(i * 2, Endian.little);
      buffer[i] = sample / 32768.0;
    }
    return buffer;
  }

  Float32List _getSpeakerEmbedding(Float32List input) {
    final output = List.filled(192, 0.0).reshape([1, 192]);
    _interpreter.run(input.reshape([1, input.length]), output);
    return Float32List.fromList(output[0].cast<double>());
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0.0, normA = 0.0, normB = 0.0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    return dot / (sqrt(normA) * sqrt(normB));
  }

  void _enrollSpeaker() {
    if (_currentEmbedding != null) {
      setState(() => _savedEmbedding = _currentEmbedding);
    }
  }

  String _matchResult() {
    if (_savedEmbedding == null || _currentEmbedding == null)
      return 'No speaker enrolled.';
    double score = _cosineSimilarity(
      _savedEmbedding!.toList(),
      _currentEmbedding!.toList(),
    );
    return 'Match Score: ${score.toStringAsFixed(4)}';
  }

  Future<void> openSettings() async {
    if (await Permission.microphone.isPermanentlyDenied) {
      print('Microphone permission permanently denied.');
      await openAppSettings();
    } else {
      print('Microphone permission denied.');
    }
  }

  Future<void> requestAudioPermissions() async {
    var status = await Permission.microphone.status;
    final record = AudioRecorder();

    // Check and request permission if needed
    if (await record.hasPermission()) {
      print('record.hasPermission() true:');
    } else {
      print('record.hasPermission() false:');
    }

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
      await initializeKeywordDetection(instanceConfigs);
    } else {
      print('Microphone permission denied.');
      openSettings();
    }
  }

  void onWakeWordDetected(String wakeWord) {
    print("onWakeWordDetected(): $wakeWord");
    print("Calling stopListening(): $wakeWord");
    useModel.stopListening();
    Future.delayed(Duration(milliseconds: 500), () {
      setState(() {
        useModel.startListening();
        message = 'Quick Consent';
      });
    });

    recordWakeword(wakeWord);

    final count = wakewordTimestamps[wakeWord]!.length;

    switch (wakeWord) {
      case 'hey_sky_model_28_26032025': // Yes! Yes!! Yes!!!
        grade = bigScorePerMode(currentMode);
        safeword = "Yes! Yes!! Yes!!!";
        break;
      case 'hey_siemens_model_28_15032025': // Green Light
        grade = min(grade + 4, 110);
        safeword = "Green Light";
        break;
      case 'lunafit_pause_model_28_17022025': // Pineapple
        safeword = "Pineapple";
        break;
      case 'hey_phoenix_model_28_20032025': // Yellow Light
        grade = max(grade - 4, lowScorePerMode(currentMode));
        safeword = "Yellow Light";
        break;
      case 'wakeup_room_model_28_29032025': // Red Light
        grade =
            (count < 1)
                ? max(grade - 8, lowScorePerMode(currentMode))
                : max(grade - 18, lowScorePerMode(currentMode));
        safeword = "Red Light";
        break;
      case 'lunafit_end_model_28_17022025': // Red Flag
        grade =
            (count < 1)
                ? max(grade - 15, lowScorePerMode(currentMode))
                : lowScorePerMode(currentMode);
        safeword = "Red Flag";
        break;
      case 'start_recording_model_28_22032025': // Button Press Encouragement
        safeword = "Start Recording";
        break;
      case 'stop_recording_model_28_22032025': // Button Press Encouragement
        safeword = "Stop Recording";
        break;
      case 'yes_yes!': // Button Press Encouragement
        grade = bigScorePerMode(currentMode);
        safeword = "Yes Yes!";
        break;
    }

    setState(() {
      message = "Safeword '$safeword' DETECTED\nGrade: ${grade.toString()}";
      print('Setting safeword: $safeword');
      print('safewordColors keys: ${safewordColors.keys}');
      if (safewordColors.keys.contains(safeword)) {
        activeWords.add(safeword);
      } else {
        print("⚠️ safeword '$safeword' not in safewordColors keys!");
      }
       
      _currentGradient = _getGradientForGrade(grade);
      Future.delayed(Duration(seconds: 2), () {
        setState(() {
          activeWords.remove(safeword);
        });
      });
    });
  }

  void showSafewordsDialog() {
    showDialog(
      context: context,
      builder: (_) => ActiveSafewordsDialog(activeWords: activeWords),
    );
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      platformVersion =
          await _flutterWakeWordPlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  List<Color> _getGradientForGrade(int grade) {
    debugPrint("Grade for gradient is: $grade");
    if (grade >= 90) return [Colors.green.shade400, Colors.green.shade700]; // A or better
    if (grade >= 85)
      return [Colors.lime.shade300, Colors.yellow.shade600]; // B+
    if (grade >= 80)
      return [Colors.yellow.shade300, Colors.orange.shade400]; // B
    return [Colors.red.shade300, Colors.red.shade700]; // B- or below
  }

  @override
  void initState() {
    super.initState();
    initPlatformState();
    requestAudioPermissions();
    _currentGradient = _getGradientForGrade(grade);
    init();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Active Bystander Mode",
      body: SingleChildScrollView(
        child: AnimatedContainer(
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _currentGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                LetterGradeLarge(grade: grade),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    message,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Listening for:",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                ElevatedButton(
                  onPressed: showSafewordsDialog,
                  child: Text("Active Safewords"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade400,
                  ),
                ),
                const SizedBox(height: 20),
                Text(_matchResult(), style: TextStyle(color: Colors.white)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => {onWakeWordDetected("yes_yes!")},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    textStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    side: BorderSide(
                      color: Colors.white,
                      width: 2,
                    ), // white border
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        20,
                      ), // optional rounded corners
                    ),
                  ),
                  child: const Text("Yes Yes!!"),
                ),
                ElevatedButton(
                  onPressed: () {
                    debugPrint("Calling for support....");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                  ),
                  child: Text("Call for Support"),
                ),
                ElevatedButton(
                  onPressed:
                      () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                  child: const Text('Stop Session'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    super.dispose();
  }
}

/*
              ElevatedButton(
                onPressed: !_isInitialized
                    ? null
                    : _isRecording
                        ? _stopRecording
                        : _startRecording,
                child: Text(_isRecording ? 'Stop Recording' : 'Start Recording'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _enrollSpeaker,
                child: const Text('Enroll This Speaker'),
              ),
*/
