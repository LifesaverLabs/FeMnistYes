import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:healthyconsent/presentation/widgets/letter_grade_large.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

final List<InstanceConfig> instanceConfigs = [
  InstanceConfig(
    id: 'hey_look_deep',
    modelName: 'hey_lookdeep.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'need_help_now',
    modelName: 'need_help_now.onnx',
    threshold: 0.999,
    bufferCnt: 5,
    sticky: false,
  )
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

String message = 'Listening to WakeWord:\nGreen Light: "${parsedIds[0]}"!\nRed Light: "${parsedIds[1]}"!\n\nGrade: ${grade.toString()}';

int grade = 95;
String safeword = "Green Light";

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
  final _flutterWakeWordPlugin = FlutterWakeWord();
  bool isFlashing = false;
  String _platformVersion = 'Unknown';
  final useModel = UseModel(); // Single instance of UseModel

  Future<void> initializeKeywordDetection(List<InstanceConfig> configs) async {
    try {
      print("After requestAudioPermissions:");

      print("useModel == : $useModel");
      await useModel.setKeywordDetectionLicense(
        "MTc0NDY2NDQwMDAwMA==-m4g05tL50nMcnOp4mu6NghsgkfXk1ZNVTPo26+2/Z0E=",
      );
      print("After useModel.setKeywordDetectionLicense:");

      await useModel.loadModel(configs, onWakeWordDetected);
      print("After useModel.loadModel:");
    } catch (e) {
      print("Error initializing keyword detection: $e");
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

  Future<void> requestAudioPermissions() async {
    var status = await Permission.microphone.status;
    final record = AudioRecorder();

    // Check and request permission if needed
    if (await record.hasPermission()) {
      print('record.hasPermission() false:');
    } else {
      print('record.hasPermission() true:');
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

    if (wakeWord == 'hey_lookdeep') {
      if (grade <= 106) {
        grade += 4;
      } else {
        grade = 110;
      }
      safeword = "Green Light";
    } else if (wakeWord == 'need_help_now') {
      if (grade >= 9) {
        grade -= 9;
      } else {
        grade = 0;
      }
      safeword = "Red Light";
    }

    setState(() {
      message = "Safeword '$safeword' DETECTED\nGrade: ${grade.toString()}";
      isFlashing = true;
    });

    Future.delayed(Duration(seconds: 5), () {
      setState(() {
        useModel.startListening();
        message = 'Listening to WakeWord:\nGreen Light: "${parsedIds[0]}"!\nRed Light: "${parsedIds[1]}"!\n\nGrade: ${grade.toString()}';
        isFlashing = false;
      });
    });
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

  @override
  void initState() {
    super.initState();
    initPlatformState();
    requestAudioPermissions();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode =
        MediaQuery.of(context).platformBrightness == Brightness.dark;
    final backgroundColor =
        isFlashing
            ? (isDarkMode ? Colors.red[400] : Colors.red[100])
            : (isDarkMode ? Colors.black : Colors.white);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors:
                isDarkMode
                    ? [Colors.grey[800]!, Colors.grey[900]!]
                    : [Colors.blue[50]!, Colors.blue[100]!],
          ),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Center content vertically
          children: [
            Container(
              color: backgroundColor,
              padding: const EdgeInsets.all(16.0),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            LetterGradeLarge(grade: grade),
            const SizedBox(
              height: 20,
            ), // Add space between message and platform version
            Text(
              'Platform Version: $_platformVersion',
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
