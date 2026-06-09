// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

class SherpaTestScreen extends StatefulWidget {
  const SherpaTestScreen({super.key});

  @override
  State<SherpaTestScreen> createState() => _SherpaTestScreenState();
}

class TranscriptionEntry {
  TranscriptionEntry(this.text) : timestamp = DateTime.now();
  final String text;
  final DateTime timestamp;

  bool get isOlderThan10Seconds =>
      DateTime.now().difference(timestamp).inSeconds > 10;
}

class _SherpaTestScreenState extends State<SherpaTestScreen> {
  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final PhraseConfigManager _configManager = PhraseConfigManager();

  final List<TranscriptionEntry> _transcriptions = [];
  final List<PhraseDetection> _detections = [];
  StreamSubscription<String>? _transcriptionSub;
  StreamSubscription<PhraseDetection>? _detectionSub;
  StreamSubscription<RecordState>? _recordStateSub;
  Timer? _cleanupTimer;

  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _isRecording = false;
  String _status = 'Not initialized';
  String _currentTranscription = '';
  String _initializationMessage = 'Preparing models...';

  @override
  void initState() {
    super.initState();
    if (SecureConfig.sherpaExperimentEnabled) {
      // Start cleanup timer to remove old transcriptions every second
      _cleanupTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _removeOldTranscriptions();
      });
      // Delay initialization until after first frame to show loading UI
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeServices();
      });
    }
  }

  @override
  void dispose() {
    _stopRecording();
    _transcriptionSub?.cancel();
    _detectionSub?.cancel();
    _recordStateSub?.cancel();
    _cleanupTimer?.cancel();
    // Don't dispose the singleton service, just stop listening
    _sherpaService.stopListening();
    // Clear transcription buffer to prevent stale data on next visit
    _sherpaService.clearTranscriptionBuffer();
    _configManager.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _removeOldTranscriptions() {
    setState(() {
      _transcriptions.removeWhere((final entry) => entry.isOlderThan10Seconds);
    });
  }

  Future<void> _initializeServices() async {
    setState(() {
      _isInitializing = true;
      _status = 'Initializing...';
      _initializationMessage = 'Initializing Flutter bindings...';
    });

    try {
      // Ensure Flutter bindings are initialized before any service initialization
      // This is critical for services that need to access assets or platform channels
      WidgetsFlutterBinding.ensureInitialized();
      
      setState(() {
        _initializationMessage = 'Checking service status...';
      });

      // Check if service is already initialized from app startup
      if (!_sherpaService.isInitialized) {
        setState(() {
          _initializationMessage = 'Loading ASR models...';
        });
        // Initialize if not already done
        await _sherpaService.initialize();
      }

      setState(() {
        _initializationMessage = 'Loading phrase configuration...';
      });

      // Initialize phrase configuration
      await _configManager.initialize();

      // Set up listeners
      _transcriptionSub = _sherpaService.transcriptionStream.listen((
        final text,
      ) {
        setState(() {
          _currentTranscription = text;
          _transcriptions.add(TranscriptionEntry(text));
          // Keep max 50 entries even if they're not 10 seconds old
          if (_transcriptions.length > 50) {
            _transcriptions.removeAt(0);
          }
        });
      });

      // Listen to detection events from the service
      _detectionSub = _sherpaService.detectionStream.listen((final detection) {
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
        _isInitializing = false;
        _status = 'Ready';
      });
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _status = 'Error: $e';
        _initializationMessage = 'Failed to initialize: $e';
      });
    }
  }

  Future<void> _startRecording() async {
    if (!_isInitialized) {
      return;
    }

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
      stream.listen((final data) {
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
  Widget build(final BuildContext context) {
    if (!SecureConfig.sherpaExperimentEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sherpa ONNX Test')),
        body: const Center(
          child: Text('Sherpa experiment is disabled in SecureConfig'),
        ),
      );
    }
    
    // Show loading screen while initializing
    if (_isInitializing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Safeword Detection Test')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(strokeWidth: 3),
              const SizedBox(height: 24),
              Text(
                _initializationMessage,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'This may take a few seconds...',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safeword Detection Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearTranscriptions,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                  padding: const EdgeInsets.all(16),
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
                  itemBuilder: (final context, final index) {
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
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Transcription History:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '(Auto-deletes after 10s)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _transcriptions.isEmpty
                            ? Center(
                                child: Text(
                                  'No transcriptions yet',
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                              )
                            : ListView.builder(
                                reverse: true,
                                itemCount: _transcriptions.length,
                                itemBuilder: (final context, final index) {
                                  final entry =
                                      _transcriptions[_transcriptions.length -
                                          1 -
                                          index];
                                  final age = DateTime.now()
                                      .difference(entry.timestamp)
                                      .inSeconds;
                                  final opacity = age > 8
                                      ? 0.4
                                      : age > 5
                                      ? 0.7
                                      : 1.0;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 40,
                                          child: Text(
                                            '${age}s',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: AnimatedOpacity(
                                            opacity: opacity,
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            child: Text(entry.text),
                                          ),
                                        ),
                                      ],
                                    ),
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
