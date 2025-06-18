// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// This code is inactive and fully commented out now.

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

/* Residual code from original file with some salvage value in implementing speaker identification
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:steadyyes/models/mode_stats.dart';
import 'package:steadyyes/presentation/widgets/active_safewords_dialog.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/presentation/widgets/letter_score_large.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:steadyyes/service/wakeword_manager.dart' as wakewordService;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';

final Map<String, List<SafewordEvent>> wakewordTimestamps = {};
// Remove these fields from the global scope. They are now only inside _ListeningScreenHomeState.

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
    setState(() {
      _isRecording = false;
      _recordingTimestamp = DateTime.now();
    });
    File wavFile = File(_audioPath);
    Float32List audioInput = _preprocessWavToFloat32(wavFile);
    Float32List embedding = _getSpeakerEmbedding(audioInput);
    setState(() => _currentEmbedding = embedding);
  }

  Future<void> _playRecording() async {
    if (_isPlaying) return;
    await _player.openPlayer();
    setState(() => _isPlaying = true);
    await _player.startPlayer(
      fromURI: _audioPath,
      codec: Codec.pcm16WAV,
      whenFinished: () {
        setState(() => _isPlaying = false);
        _player.closePlayer();
      },
    );
  }

  Future<void> _stopPlayback() async {
    if (_isPlaying) {
      await _player.stopPlayer();
      setState(() => _isPlaying = false);
    }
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

*/
