import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:bg_launcher/bg_launcher.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saferyes/service/secret_manager.dart';
import 'package:saferyes/service/tflite_speaker_identification_service.dart';
import 'package:saferyes/utilities/audio_feature_extractor.dart';

typedef WakeWordCallback = void Function(String wakeWord);
typedef SpeakerWakeWordCallback = void Function(String wakeWord, String? speakerName);

/// Event containing wake word and identified speaker
class SpeakerWakeWordEvent {
  final String wakeWord;
  final String? speakerName;
  final DateTime timestamp;
  final double? confidence;

  SpeakerWakeWordEvent({
    required this.wakeWord,
    this.speakerName,
    required this.timestamp,
    this.confidence,
  });

  @override
  String toString() => 'SpeakerWakeWordEvent(wakeWord: $wakeWord, speaker: $speakerName, time: $timestamp)';
}

/// Circular buffer for storing audio chunks with memory optimization
class CircularAudioBuffer {
  static const int _maxChunkSize = 3200; // 100ms at 16kHz * 2 bytes per sample
  final int _maxChunks;
  late final List<Uint8List> _chunks;
  late final List<int> _chunkSizes;
  int _currentIndex = 0;
  bool _isFull = false;
  int _totalBytes = 0;

  CircularAudioBuffer(this._maxChunks) {
    // Pre-allocate fixed-size buffers to avoid GC pressure
    _chunks = List.generate(_maxChunks, (_) => Uint8List(_maxChunkSize));
    _chunkSizes = List.filled(_maxChunks, 0);
  }

  void addChunk(Uint8List chunk) {
    // Limit chunk size to prevent memory issues
    final sizeToAdd = chunk.length > _maxChunkSize ? _maxChunkSize : chunk.length;
    
    // Copy data into pre-allocated buffer
    _chunks[_currentIndex].setRange(0, sizeToAdd, chunk);
    _chunkSizes[_currentIndex] = sizeToAdd;
    
    _currentIndex = (_currentIndex + 1) % _maxChunks;
    if (_currentIndex == 0) _isFull = true;
    
    // Update total bytes tracking
    _totalBytes = _isFull 
        ? _chunkSizes.reduce((a, b) => a + b)
        : _currentIndex > 0 ? _chunkSizes.take(_currentIndex).reduce((a, b) => a + b) : 0;
  }

  Uint8List getRecentAudio() {
    if (_totalBytes == 0) return Uint8List(0);
    
    // Pre-allocate result buffer
    final result = Uint8List(_totalBytes);
    int offset = 0;
    
    final chunksToProcess = _isFull ? _maxChunks : _currentIndex;
    final startIndex = _isFull ? _currentIndex : 0;
    
    for (int i = 0; i < chunksToProcess; i++) {
      final index = (startIndex + i) % _maxChunks;
      final chunkSize = _chunkSizes[index];
      if (chunkSize > 0) {
        result.setRange(offset, offset + chunkSize, _chunks[index]);
        offset += chunkSize;
      }
    }
    
    return result;
  }

  void clear() {
    _chunkSizes.fillRange(0, _maxChunks, 0);
    _currentIndex = 0;
    _isFull = false;
    _totalBytes = 0;
  }
}

class WakeWordManager {
  // Singleton instance
  static final WakeWordManager _instance = WakeWordManager._internal();
  factory WakeWordManager() => _instance;
  WakeWordManager._internal();

  final UseModel _useModel = UseModel();
  StreamController<String>? _wakeWordStreamController;
  StreamController<SpeakerWakeWordEvent>? _speakerWakeWordStreamController;
  bool _isInitialized = false;

  // Audio recording for speaker identification
  final AudioRecorder _audioRecorder = AudioRecorder();
  final CircularAudioBuffer _audioBuffer = CircularAudioBuffer(20); // ~2 seconds at 100ms chunks
  TFLiteSpeakerIdentificationService? _speakerService;
  bool _isRecordingForSpeaker = false;
  Timer? _bufferTimer;

  Stream<String> get wakeWordStream {
    _wakeWordStreamController ??= StreamController<String>.broadcast();
    return _wakeWordStreamController!.stream;
  }
  
  Stream<SpeakerWakeWordEvent> get speakerWakeWordStream {
    _speakerWakeWordStreamController ??= StreamController<SpeakerWakeWordEvent>.broadcast();
    return _speakerWakeWordStreamController!.stream;
  }

  /// Initializes the wake word detection with the provided configurations.
  /// If [enableSpeakerIdentification] is true, also starts audio buffering for speaker ID.
  Future<void> initialize(List<InstanceConfig> configs, {bool enableSpeakerIdentification = true}) async {
    // Prevent re-initialization if already initialized
    if (_isInitialized) {
      debugPrint('[DEBUG] WakeWordManager already initialized, skipping...');
      return;
    }
    
    try {
      // debugPrint("Initializing wake word detection with ${configs.length} models...");

      final davoiceLicenseKey = await SecretManager.getSecret(
        'DAVOICE_LICENSE_KEY',
      );
      if (davoiceLicenseKey == null || davoiceLicenseKey.isEmpty) {
        // debugPrint('Error: DAVOICE_LICENSE_KEY not found in secure storage. Wake word detection cannot initialize.');
        return;
      }
      await _useModel.setKeywordDetectionLicense(davoiceLicenseKey);

      if (configs.isEmpty) {
        // debugPrint("No keyword configs provided. Aborting model load.");
        return;
      }

      for (final config in configs) {
        if (config.modelName.isEmpty) {
          // debugPrint("One or more InstanceConfig items has an empty modelName.");
          return;
        }
        // debugPrint("Loading model: ${config.modelName} with id: ${config.id}");
      }

      // Load the models and set up the detection callback
      await _useModel.loadModel(configs, onWakeWordDetected);

      await requestAudioPermissions();
      await requestSystemAlertWindowPermission();

      // Initialize speaker identification if enabled
      if (enableSpeakerIdentification) {
        debugPrint('[DEBUG] Speaker identification requested, but temporarily disabled due to poor model accuracy');
        debugPrint('[DEBUG] Wake words will be detected without speaker identification');
        // TODO: Re-enable when we have a proper speaker identification model
        // await _initializeSpeakerIdentification();
        // await _startAudioBuffering();
      }

      await _useModel.startListening();
      // debugPrint(
      //   "Wake word detection initialized. isListening: ${_useModel.isListening}",
      // );

      _isInitialized = true;
      
      // Verify the wake word stream is active
      // debugPrint("Wake word stream has listener: ${_wakeWordStreamController?.hasListener ?? false}");
    } catch (e) {
      debugPrint("Error initializing wake word detection: $e");
      rethrow;
    }
  }

  Timer? _yesYesDelayTimer;
  bool _pendingYesYes = false;
  bool _yesYesYesDetectedRecently = false;

  /// Initialize speaker identification service
  Future<void> _initializeSpeakerIdentification() async {
    try {
      _speakerService = TFLiteSpeakerIdentificationService();
      await _speakerService!.initialize(
        modelPath: 'assets/models/speaker_embedding_model.tflite',
      );
      debugPrint('[DEBUG] Speaker identification initialized for wake word detection');
    } catch (e) {
      debugPrint('[ERROR] Failed to initialize speaker identification: $e');
      _speakerService = null;
    }
  }

  /// Start audio buffering for speaker identification
  Future<void> _startAudioBuffering() async {
    if (_isRecordingForSpeaker) return;
    
    try {
      final hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        debugPrint('[ERROR] Audio recording permission not granted');
        return;
      }

      // Start recording stream with PCM format (raw audio)
      final stream = await _audioRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,  // Use PCM instead of WAV for streaming
          sampleRate: 16000,
          numChannels: 1,
          bitRate: 128000,
        ),
      );

      _isRecordingForSpeaker = true;
      debugPrint('[DEBUG] Started audio buffering for speaker identification');

      // Process audio chunks with throttling to reduce GC pressure
      int skipCounter = 0;
      stream.listen(
        (chunk) {
          // Skip every other chunk to reduce memory pressure (still get 50 chunks/sec)
          if (skipCounter++ % 2 == 0) {
            // The chunk is already Uint8List from record package
            _audioBuffer.addChunk(chunk);
          }
        },
        onError: (error) {
          debugPrint('[ERROR] Audio recording stream error: $error');
          _isRecordingForSpeaker = false;
        },
        onDone: () {
          debugPrint('[DEBUG] Audio recording stream ended');
          _isRecordingForSpeaker = false;
        },
      );

    } catch (e) {
      debugPrint('[ERROR] Failed to start audio buffering: $e');
      _isRecordingForSpeaker = false;
    }
  }

  /// Stop audio buffering
  Future<void> _stopAudioBuffering() async {
    if (!_isRecordingForSpeaker) return;
    
    try {
      await _audioRecorder.stop();
      _isRecordingForSpeaker = false;
      _audioBuffer.clear();
      debugPrint('[DEBUG] Stopped audio buffering');
    } catch (e) {
      debugPrint('[ERROR] Failed to stop audio buffering: $e');
    }
  }

  /// Identify speaker from recent audio buffer
  Future<String?> _identifySpeakerFromBuffer() async {
    if (_speakerService == null) return null;
    
    try {
      final recentAudio = _audioBuffer.getRecentAudio();
      if (recentAudio.isEmpty) {
        debugPrint('[DEBUG] No audio in buffer for speaker identification');
        return null;
      }

      // Create temporary file for audio processing
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/wake_word_audio_${DateTime.now().millisecondsSinceEpoch}.wav');
      
      // Write WAV header + audio data
      await _writeWavFile(tempFile, recentAudio);
      
      // Extract features and identify speaker
      final features = await AudioFeatureExtractor.extractMelSpectrogram(tempFile);
      final speakerName = await _speakerService!.identifySpeaker(features);
      
      // Clean up
      try {
        await tempFile.delete();
      } catch (e) {
        debugPrint('[DEBUG] Failed to delete temp file: $e');
      }
      
      debugPrint('[DEBUG] Speaker identified: ${speakerName ?? "unknown"}');
      return speakerName;
    } catch (e) {
      debugPrint('[ERROR] Failed to identify speaker from buffer: $e');
      return null;
    }
  }

  /// Write WAV file with proper header
  Future<void> _writeWavFile(File file, Uint8List audioData) async {
    const sampleRate = 16000;
    const numChannels = 1;
    const bitsPerSample = 16;
    final dataSize = audioData.length;
    final fileSize = 36 + dataSize;

    final header = ByteData(44);
    
    // WAV header
    header.setUint8(0, 0x52); // 'R'
    header.setUint8(1, 0x49); // 'I'
    header.setUint8(2, 0x46); // 'F'
    header.setUint8(3, 0x46); // 'F'
    header.setUint32(4, fileSize, Endian.little);
    header.setUint8(8, 0x57); // 'W'
    header.setUint8(9, 0x41); // 'A'
    header.setUint8(10, 0x56); // 'V'
    header.setUint8(11, 0x45); // 'E'
    header.setUint8(12, 0x66); // 'f'
    header.setUint8(13, 0x6D); // 'm'
    header.setUint8(14, 0x74); // 't'
    header.setUint8(15, 0x20); // ' '
    header.setUint32(16, 16, Endian.little); // Subchunk1Size
    header.setUint16(20, 1, Endian.little); // AudioFormat (PCM)
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * numChannels * bitsPerSample ~/ 8, Endian.little); // ByteRate
    header.setUint16(32, numChannels * bitsPerSample ~/ 8, Endian.little); // BlockAlign
    header.setUint16(34, bitsPerSample, Endian.little);
    header.setUint8(36, 0x64); // 'd'
    header.setUint8(37, 0x61); // 'a'
    header.setUint8(38, 0x74); // 't'
    header.setUint8(39, 0x61); // 'a'
    header.setUint32(40, dataSize, Endian.little);

    final combined = Uint8List(44 + audioData.length);
    combined.setRange(0, 44, header.buffer.asUint8List());
    combined.setRange(44, 44 + audioData.length, audioData);
    
    await file.writeAsBytes(combined);
  }

  /// Public method to handle wake word detection events.
  void onWakeWordDetected(String wakeWord) async {
    // debugPrint("Wake word detected: $wakeWord");
    if (Platform.isAndroid) {
      BgLauncher.bringAppToForeground();
    }

    // Perform speaker identification if enabled
    String? speakerName;
    if (_speakerService != null) {
      try {
        speakerName = await _identifySpeakerFromBuffer();
        debugPrint('[DEBUG] Wake word "$wakeWord" detected by speaker: ${speakerName ?? "unknown"}');
      } catch (e) {
        debugPrint('[ERROR] Speaker identification failed: $e');
      }
    }

    // Create speaker wake word event
    final event = SpeakerWakeWordEvent(
      wakeWord: wakeWord,
      speakerName: speakerName,
      timestamp: DateTime.now(),
    );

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
          _wakeWordStreamController?.add(wakeWord);
          _speakerWakeWordStreamController?.add(event);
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
      _wakeWordStreamController?.add(wakeWord);
      _speakerWakeWordStreamController?.add(event);
      return;
    }

    // Default behavior for other wake words
    _useModel.stopListening();
    Future.delayed(Duration(milliseconds: 200), () async {
      await _useModel.startListening();
    });
    _wakeWordStreamController?.add(wakeWord);
    _speakerWakeWordStreamController?.add(event);
  }

  /// Requests microphone permissions.
  Future<void> requestAudioPermissions() async {
    var status = await Permission.microphone.status;

    if (status.isDenied) {
      // debugPrint('No Microphone permission requesting...');
      status = await Permission.microphone.request();
    }

    if (status.isGranted) {
      // debugPrint('Microphone permission granted.');
      if (Platform.isAndroid) {
        var notificationStatus = await Permission.notification.status;
        if (notificationStatus.isDenied) {
          // debugPrint('No notification permission granted. Requesting...');
          await Permission.notification.request();
        }
      }
    } else {
      // debugPrint('Microphone permission denied.');
    }
  }

  /// Requests system alert window permission.
  Future<void> requestSystemAlertWindowPermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.systemAlertWindow.status;
      if (status.isDenied) {
        // debugPrint('No system alert window permission requesting...');
        status = await Permission.systemAlertWindow.request();
      }
      // debugPrint('System alert window permission status: $status');
      if (!status.isGranted) {
        // debugPrint('System alert window permission not granted. Opening settings...');
        await openSettings();
      }
    }
  }

  /// Clean up resources
  Future<void> dispose() async {
    // Stop wake word detection first
    if (_useModel.isListening) {
      await _useModel.stopListening();
    }
    
    await _stopAudioBuffering();
    _speakerService?.dispose();
    _bufferTimer?.cancel();
    _yesYesDelayTimer?.cancel();
    await _wakeWordStreamController?.close();
    await _speakerWakeWordStreamController?.close();
    _wakeWordStreamController = null;
    _speakerWakeWordStreamController = null;
    _isInitialized = false;
  }

  /// Get list of registered speakers
  List<String> getRegisteredSpeakers() {
    return _speakerService?.getRegisteredSpeakers() ?? [];
  }

  /// Get detailed debug info about registered speakers
  List<Map<String, dynamic>> getRegisteredSpeakersDebug() {
    return _speakerService?.getRegisteredSpeakersDebug() ?? [];
  }

  /// Force refresh speakers from database
  Future<void> refreshSpeakersFromDatabase() async {
    await _speakerService?.refreshSpeakersFromDatabase();
  }

  /// Clear all speakers and re-register (useful for debugging stale data)
  Future<void> clearAllSpeakers() async {
    await _speakerService?.clearAllSpeakers();
    debugPrint('[DEBUG] All speakers cleared from database');
  }

  /// Check if speaker identification is enabled and working
  bool get isSpeakerIdentificationEnabled => _speakerService != null && _isRecordingForSpeaker;
}

Future<void> openSettings() async {
  if (await Permission.microphone.isPermanentlyDenied) {
    // debugPrint('Microphone permission permanently denied.');
    await openAppSettings();
  } else {
    // debugPrint('Microphone permission denied.');
  }
}

// Reduced model set to help with memory pressure
// TODO: Implement dynamic model loading based on context
final List<InstanceConfig> instanceConfigs = [
  // Essential positive feedback models
  InstanceConfig(
    id: 'game_on', // Game on!
    modelName: 'game_on_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  InstanceConfig(
    id: 'yes_yes_yes', // Yes Yes Yes!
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
  InstanceConfig(
    id: 'green_light', // Green Light
    modelName: 'green_light_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  
  // Essential warning models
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
  
  // Critical emergency models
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
  
  // Utility models
  InstanceConfig(
    id: 'just_testing', // Just Testing
    modelName: 'just_testing_model_28_28042025.onnx',
    threshold: 0.99,
    bufferCnt: 5,
    sticky: false,
  ),
  
  // Temporarily disabled to reduce memory pressure:
  // - start_recording / stop_recording (can use UI buttons instead)
  // - timeout (less critical)
  // - session (less critical)
  // - drop_and_roll (redundant with code_red)
  // - 911 / emergency / hands_off (redundant with red_flag/code_red)
  // - score (not critical for core functionality)
  // - nailing_it / uag (already commented out)
];
