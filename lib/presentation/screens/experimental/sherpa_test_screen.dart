// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:steadyyes/service/sherpa_onnx_service.dart';
import 'package:steadyyes/service/phrase_config_manager.dart';
import 'package:steadyyes/service/secure_config.dart';

class SherpaTestScreen extends StatefulWidget {
  const SherpaTestScreen({Key? key}) : super(key: key);

  @override
  State<SherpaTestScreen> createState() => _SherpaTestScreenState();
}

class _SherpaTestScreenState extends State<SherpaTestScreen> {
  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final PhraseConfigManager _configManager = PhraseConfigManager();

  final List<String> _transcriptions = [];
  final List<PhraseDetection> _detections = [];
  StreamSubscription<String>? _transcriptionSub;
  StreamSubscription<PhraseDetection>? _detectionSub;
  StreamSubscription<RecordState>? _recordStateSub;
  Stream<Uint8List>? _audioStream;

  bool _isInitialized = false;
  bool _isRecording = false;
  String _status = 'Not initialized';
  String _currentTranscription = '';

  @override
  void initState() {
    super.initState();
    if (SecureConfig.sherpaExperimentEnabled) {
      _initializeServices();
    }
  }

  @override
  void dispose() {
    _stopRecording();
    _transcriptionSub?.cancel();
    _detectionSub?.cancel();
    _recordStateSub?.cancel();
    // Don't dispose the singleton service, just stop listening
    _sherpaService.stopListening();
    _configManager.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    setState(() {
      _status = 'Initializing...';
    });

    try {
      // Initialize sherpa service
      await _sherpaService.initialize();

      // Initialize phrase configuration
      await _configManager.initialize();

      // Set up listeners
      _transcriptionSub = _sherpaService.transcriptionStream.listen((text) {
        setState(() {
          _currentTranscription = text;
          _transcriptions.add(text);
          if (_transcriptions.length > 50) {
            _transcriptions.removeAt(0);
          }
        });
      });

      // Listen to detection events from the service
      _detectionSub = _sherpaService.detectionStream.listen((detection) {
        setState(() {
          _detections.add(detection);
          if (_detections.length > 10) {
            _detections.removeAt(0);
          }
        });
      });

      // Check microphone permission
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        throw Exception('Microphone permission denied');
      }

      setState(() {
        _isInitialized = true;
        _status = 'Ready';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  Future<void> _startRecording() async {
    if (!_isInitialized) return;

    try {
      // Start sherpa listening
      await _sherpaService.startListening();

      // Start audio recording
      final stream = await _audioRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      // Process audio chunks
      stream.listen((data) {
        debugPrint('[SHERPA_TEST] Received audio chunk: ${data.length} bytes');
        _sherpaService.processAudioBuffer(data, 16000);
      });

      setState(() {
        _isRecording = true;
        _status = 'Recording...';
      });
    } catch (e) {
      setState(() {
        _status = 'Recording error: $e';
      });
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _audioRecorder.stop();
      await _sherpaService.stopListening();

      setState(() {
        _isRecording = false;
        _status = 'Stopped';
      });
    } catch (e) {
      setState(() {
        _status = 'Stop error: $e';
      });
    }
  }

  void _clearTranscriptions() {
    setState(() {
      _transcriptions.clear();
      _detections.clear();
      _currentTranscription = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!SecureConfig.sherpaExperimentEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sherpa ONNX Test')),
        body: const Center(
          child: Text('Sherpa experiment is disabled in SecureConfig'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sherpa ONNX Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearTranscriptions,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status: $_status'),
                    const SizedBox(height: 8),
                    Text('Service initialized: $_isInitialized'),
                    Text('Recording: $_isRecording'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Current transcription
            if (_currentTranscription.isNotEmpty)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Transcription:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentTranscription,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Phrase detections
            if (_detections.isNotEmpty) ...[
              const Text(
                'Detected Phrases:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _detections.length,
                  itemBuilder: (context, index) {
                    final detection =
                        _detections[_detections.length - 1 - index];
                    return ListTile(
                      title: Text(detection.phrase),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Action: ${detection.action}, Confidence: ${detection.confidence.toStringAsFixed(2)}',
                          ),
                          if (detection.speakerId != null)
                            Text(
                              'Speaker: ${detection.speakerId}',
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Colors.red,
                        child: Text('${index + 1}'),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Transcription history
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Transcription History:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          reverse: true,
                          itemCount: _transcriptions.length,
                          itemBuilder: (context, index) {
                            final text =
                                _transcriptions[_transcriptions.length -
                                    1 -
                                    index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 2.0,
                              ),
                              child: Text(text),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: !_isInitialized
                      ? null
                      : (_isRecording ? _stopRecording : _startRecording),
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                  label: Text(_isRecording ? 'Stop' : 'Start'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRecording ? Colors.red : Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: (_transcriptions.isEmpty && _detections.isEmpty)
                      ? null
                      : _clearTranscriptions,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
