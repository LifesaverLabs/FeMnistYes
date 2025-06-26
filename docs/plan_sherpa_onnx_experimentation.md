# Implementation Plan: Sherpa ONNX Package Experimentation

## Overview

This document provides a detailed step-by-step implementation plan for the sherpa_onnx experimentation as outlined in the PRD. The plan is divided into two phases with specific tasks, technical details, and verification steps.

**Important Terminology Note**: In sherpa_onnx, "Online" refers to streaming/real-time processing capabilities, NOT internet connectivity. All speech recognition and speaker identification happens entirely on-device with no external data transmission.

## Model Selection

### ASR Model
- **Selected Model**: sherpa-onnx-streaming-zipformer-en-20M-2023-02-17
- **Reason**: Optimized for mobile deployment with excellent compatibility and small file size
- **Size**: ~20MB total (significantly smaller than alternatives)
- **Performance**: Good balance of accuracy and efficiency for mobile devices
- **Compatibility**: Works well on broader range of phones due to smaller memory footprint
- **Download**: https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17.tar.bz2

### Speaker ID Model
- **To be determined**: Research compatible speaker verification models during Phase 2
- **Requirements**: Must work alongside ASR model without significant performance impact

## Phase 1: Flutter Wake Word Deactivation (Days 1-2)

### Day 1: Code Analysis and Preparation

#### Task 1.1: Inventory Wake Word Dependencies (2 hours)
1. Search codebase for all flutter_wake_word imports
2. Document all files using wake word functionality:
   - `lib/service/wakeword_manager.dart`
   - `lib/presentation/screens/listening/listening_screen/listening_screen_home.dart`
   - `lib/presentation/screens/listening/safeword_refresher_screen.dart`
   - Any other dependent files
3. Create a dependency map showing interconnections
4. Plan complete removal of flutter_wake_word code (not just commenting)

**Verification**: Complete list of affected files with line numbers

#### Task 1.2: Create Removal Strategy (1 hour)
1. Since we must remove flutter_wake_word entirely (due to dependency conflicts):
   - Create comprehensive documentation of removed code
   - Save removed code snippets in separate reference file
   - Plan replacement implementations
2. Create placeholder implementations for critical functions
3. Plan UI state messages for replaced features

**Verification**: Removal strategy documented

#### Task 1.3: Create Feature Toggle Infrastructure (2 hours)
1. Add to `lib/service/secure_config.dart`:
   ```dart
   static const bool SHERPA_EXPERIMENT_ENABLED = false;
   static const bool SHOW_EXPERIMENTAL_UI = false;
   ```
2. Create feature flag system for experimental UI access
3. No A/B testing needed (due to dependency conflicts)

**Verification**: Feature flags implemented and accessible

#### Task 1.4: Set Up Experimentation Branch (1 hour)
1. Ensure on `sherpa_onnx_experimentation` branch
2. Create backup branch: `flutter_wake_word_backup`
3. Set up CI to exclude experimental branch from production builds

**Verification**: Branch protection and CI configuration

### Day 2: Deactivation and Verification

#### Task 2.1: Remove WakeWordManager Implementation (2 hours)
1. Save current `wakeword_manager.dart` to `docs/removed_code/wakeword_manager_backup.dart`
2. Replace wake word methods with stub implementations:
   ```dart
   Future<void> initializeWakeWord() async {
     debugPrint('Wake word replaced by sherpa_onnx experimentation');
     return;
   }
   ```
3. Remove all flutter_wake_word specific code
4. Ensure no runtime crashes from missing functionality

**Verification**: App launches without wake word errors

#### Task 2.2: Update UI Screens (2 hours)
1. Modify `listening_screen_home.dart`:
   - Display "Experimental Mode - Wake Words Disabled" banner
   - Disable wake word detection UI elements
   - Keep navigation functional
2. Update `safeword_refresher_screen.dart`:
   - Show placeholder message
   - Disable safe word selection
3. Add info dialogs explaining experimentation

**Verification**: UI shows appropriate disabled states

#### Task 2.3: Remove Package Dependency (1 hour)
1. In `pubspec.yaml`:
   - Remove `flutter_wake_word: ^0.1.0` completely
   - Document removal in commit message
2. Run `flutter clean`
3. Run `flutter pub get`
4. Verify successful build on both platforms

**Verification**: App builds without flutter_wake_word package

#### Task 2.4: Platform-Specific Cleanup (1 hour)
1. iOS:
   - Keep wake word models in Xcode resources (no deletion)
   - Update Info.plist if needed for sherpa_onnx
2. Android:
   - Keep wake word assets in build.gradle (no deletion)
   - Verify no ProGuard issues

**Verification**: Platform builds succeed

#### Task 2.5: Comprehensive Testing (2 hours)
1. Test app launch and basic navigation
2. Verify all screens load without crashes
3. Test that disabled features show appropriate messages
4. Document any unexpected issues

**Verification**: Test report with all features verified

## Phase 2: Sherpa ONNX Integration (Days 3-8)

### Day 3: Package Integration and Model Setup

#### Task 3.1: Add Sherpa ONNX Dependency (1 hour)
1. Add to `pubspec.yaml`:
   ```yaml
   dependencies:
     sherpa_onnx: ^1.10.0  # Check latest version
   ```
2. Run `flutter pub get`
3. Resolve any dependency conflicts

**Verification**: Package successfully added

#### Task 3.2: Download and Prepare Models (2 hours)
1. Download the 20M streaming zipformer model
2. Extract model files:
   - `encoder-epoch-99-avg-1.onnx` (~13MB)
   - `decoder-epoch-99-avg-1.onnx` (~2MB)
   - `joiner-epoch-99-avg-1.onnx` (~3MB)
   - `tokens.txt`
3. Note: Use the model as provided - do not attempt int8 quantization unless pre-packaged
4. Add to project structure:
   ```
   assets/
   ├── models/
   │   ├── sherpa_onnx/
   │   │   ├── asr/
   │   │   │   ├── encoder.onnx
   │   │   │   ├── decoder.onnx
   │   │   │   ├── joiner.onnx
   │   │   │   └── tokens.txt
   │   │   └── speaker_id/  # For future use
   │   └── [existing wake word models remain here]
   └── phrases/
       └── default_phrases.json  # Default configuration
   ```

**Verification**: Models accessible in assets

#### Task 3.3: Platform Configuration (2 hours)
1. iOS:
   - Add sherpa models to Xcode project
   - Update Info.plist for microphone usage
   - Configure background audio if needed
2. Android:
   - Update build.gradle to include sherpa model assets
   - Add permissions in AndroidManifest.xml
   - Configure ProGuard rules for ONNX

**Verification**: Models load on both platforms

#### Task 3.4: Create New Sherpa Service (3 hours)
1. Create `lib/service/sherpa_onnx_service.dart` (new service as requested):
   ```dart
   class SherpaOnnxService {
     // ASR components
     late final StreamingRecognizer _recognizer;
     late final OnlineStream _stream;
     
     // Audio handling
     StreamController<String> _transcriptionController;
     StreamController<PhraseDetection> _detectionController;
     
     // Configuration
     late final PhraseConfigManager _phraseConfigManager;
     
     // Feature flag check
     bool get isEnabled => SecureConfig.SHERPA_EXPERIMENT_ENABLED;
   }
   ```
2. Implement initialization logic
3. Create error handling framework
4. Ensure service is behind feature flag

**Verification**: New service created and isolated

### Day 4: ASR Implementation and Audio Pipeline

#### Task 4.1: Implement Audio Capture (3 hours)
1. Create audio recording interface:
   ```dart
   class AudioCapture {
     static const int SAMPLE_RATE = 16000;
     static const int BUFFER_SIZE = 512;
     
     Future<void> startCapture();
     Future<void> stopCapture();
     Stream<Uint8List> get audioStream;
   }
   ```
2. Implement platform-specific audio capture
3. Handle audio permissions
4. Test audio capture quality

**Verification**: Clean audio stream at 16kHz

#### Task 4.2: Initialize Sherpa Recognizer (2 hours)
1. Load model configuration:
   ```dart
   // Note: "Online" in sherpa_onnx refers to streaming/real-time processing,
   // NOT internet connectivity. All processing is done on-device with no
   // external data transmission.
   final config = OnlineRecognizerConfig(
     modelConfig: OnlineModelConfig(
       transducer: OnlineTransducerModelConfig(
         encoder: 'assets/models/sherpa_onnx/asr/encoder.onnx',
         decoder: 'assets/models/sherpa_onnx/asr/decoder.onnx',
         joiner: 'assets/models/sherpa_onnx/asr/joiner.onnx',
       ),
       tokens: 'assets/models/sherpa_onnx/asr/tokens.txt',
     ),
     featureConfig: FeatureConfig(
       sampleRate: 16000,
       featureDim: 80,
     ),
   );
   ```
2. Create recognizer instance
3. Implement model loading with progress

**Verification**: Model loads successfully

#### Task 4.3: Implement Continuous Transcription (3 hours)
1. Connect audio stream to recognizer:
   ```dart
   void _processAudioBuffer(Uint8List buffer) {
     _stream.acceptWaveform(
       samples: buffer,
       sampleRate: 16000,
     );
     
     while (_recognizer.isReady(_stream)) {
       _recognizer.decode(_stream);
     }
     
     final result = _recognizer.getResult(_stream);
     if (result.text.isNotEmpty) {
       _handleTranscription(result.text);
     }
   }
   ```
2. Implement buffering strategy
3. Handle partial vs final results
4. Create transcription event stream

**Verification**: Real-time transcription working

### Day 5: Phrase Detection and Configuration

#### Task 5.1: Create Dynamic Phrase Configuration System (3 hours)
1. Create phrase configuration manager:
   ```dart
   class PhraseConfigManager {
     static const String DEFAULT_CONFIG = 'assets/phrases/default_phrases.json';
     late File _configFile;
     late PhraseConfig _config;
     final _configChangeController = StreamController<PhraseConfig>.broadcast();
     
     Future<void> initialize() async {
       // Copy default config from assets to documents on first run
       final docsDir = await getApplicationDocumentsDirectory();
       _configFile = File('${docsDir.path}/phrases_config.json');
       
       if (!await _configFile.exists()) {
         final defaultConfig = await rootBundle.loadString(DEFAULT_CONFIG);
         await _configFile.writeAsString(defaultConfig);
       }
       
       await loadConfig();
       _watchConfigFile();
     }
     
     Future<void> updateConfig(PhraseConfig newConfig) async {
       await _configFile.writeAsString(jsonEncode(newConfig.toJson()));
       _config = newConfig;
       _configChangeController.add(_config);
     }
   }
   ```
2. Define configuration structure with regex support:
   ```dart
   class PhraseConfig {
     final List<PhraseEntry> phrases;
     final bool caseSensitive;
     final bool allowPartialMatches;
     
     static PhraseConfig fromJson(Map<String, dynamic> json);
   }
   
   class PhraseEntry {
     final String phrase;
     final String? regexPattern;  // Optional regex for advanced matching
     final List<String> variations;
     final PhraseAction action;
     final double confidenceThreshold;
   }
   ```
3. Create default JSON configuration:
   ```json
   {
     "caseSensitive": false,
     "allowPartialMatches": false,
     "phrases": [
       {
         "phrase": "red light",
         "regexPattern": "red\\s*lights?",
         "variations": ["red light", "redlight"],
         "action": "emergency_stop",
         "confidence": 0.8
       },
       {
         "phrase": "you're hurting me",
         "regexPattern": "you(?:'re|\\s+are)\\s+hurting\\s+me",
         "variations": [],
         "action": "distress_alert",
         "confidence": 0.85
       }
     ]
   }
   ```
4. Implement hot-reload capability:
   ```dart
   void _watchConfigFile() {
     _configFile.parent.watch().listen((event) {
       if (event.path == _configFile.path) {
         loadConfig();
       }
     });
   }
   ```

**Verification**: Configuration loads and updates without restart

#### Task 5.2: Implement Advanced Phrase Detection Logic (3 hours)
1. Create regex-capable phrase detector:
   ```dart
   class PhraseDetector {
     PhraseDetection? detectPhrase(String transcript) {
       final normalized = _normalizeText(transcript);
       
       for (final phrase in _config.phrases) {
         if (_matchesPhrase(normalized, phrase)) {
           return PhraseDetection(
             phrase: phrase.phrase,
             matchedText: normalized,
             confidence: _calculateConfidence(normalized, phrase),
             timestamp: DateTime.now(),
             action: phrase.action,
           );
         }
       }
       return null;
     }
     
     bool _matchesPhrase(String text, PhraseEntry phrase) {
       // Try regex pattern first if available
       if (phrase.regexPattern != null) {
         try {
           final regex = RegExp(
             phrase.regexPattern!,
             caseSensitive: _config.caseSensitive,
           );
           return regex.hasMatch(text);
         } catch (e) {
           debugPrint('Invalid regex: ${phrase.regexPattern}');
         }
       }
       
       // Fall back to exact match or variations
       if (_config.caseSensitive) {
         return phrase.variations.contains(text) || 
                text.contains(phrase.phrase);
       } else {
         final lowerText = text.toLowerCase();
         return phrase.variations.any((v) => 
           lowerText.contains(v.toLowerCase())) ||
           lowerText.contains(phrase.phrase.toLowerCase());
       }
     }
   }
   ```
2. Implement sliding window for continuous detection
3. Handle overlapping phrases
4. Add confidence scoring based on match quality

**Verification**: Complex phrases detected with regex

#### Task 5.3: Create Event Handling System (2 hours)
1. Define event structure:
   ```dart
   class PhraseDetectionEvent {
     final String phrase;
     final String matchedText;
     final String speakerId;  // For future use
     final double confidence;
     final DateTime timestamp;
     final PhraseAction action;
   }
   ```
2. Implement event dispatcher
3. Connect to existing app actions
4. Add event logging with rotation

**Verification**: Events trigger appropriate actions

### Day 6: Speaker Identification Foundation

**Note**: ASR implementation should be fully working before starting speaker ID tasks

#### Task 6.1: Research Speaker ID Models (2 hours)
1. Identify compatible sherpa_onnx speaker models
2. Evaluate model size vs accuracy
3. Download selected model
4. Document model capabilities

**Verification**: Speaker ID model selected

#### Task 6.2: Create Speaker Service Architecture (3 hours)
1. Create `lib/service/sherpa_speaker_service.dart`:
   ```dart
   class SherpaSpeakerService {
     late final SpeakerIdentification _speakerModel;
     final Map<String, SpeakerProfile> _enrolledSpeakers;
     
     Future<String> identifySpeaker(Uint8List audio);
     Future<void> enrollSpeaker(String id, List<Uint8List> samples);
   }
   ```
2. Design speaker profile structure
3. Plan embedding storage strategy

**Verification**: Speaker service skeleton complete

#### Task 6.3: Implement Speaker Enrollment (3 hours)
1. Create enrollment flow for onboarding:
   ```dart
   class SpeakerEnrollment {
     static const int SAMPLES_REQUIRED = 3;  // 3 samples for better user experience
     static const double MIN_DURATION = 3.0;
     
     Future<SpeakerEmbedding> enroll(List<AudioSample> samples) {
       // Extract embeddings
       // Average embeddings
       // Store in encrypted database
     }
   }
   ```
2. Implement embedding extraction
3. Store embeddings in encrypted database:
   ```dart
   // In EncryptedDBHelper
   Future<void> storeSpeakerEmbedding(String userId, SpeakerEmbedding embedding) async {
     // Store in speaker_embeddings table
   }
   ```
4. Create partner profile sharing mechanism:
   ```dart
   // Partner's voice profile shared after device pairing
   Future<void> receivePartnerProfile(String qrData) async {
     // Decode partner's speaker embedding
     // Store in database as partner profile
   }
   ```
5. No re-enrollment feature needed initially

**Verification**: Can enroll during onboarding and share profiles

### Day 7: Integration and UI

#### Task 7.1: Update ListeningHomeScreen (3 hours)
1. Add sherpa_onnx UI elements:
   ```dart
   Widget _buildTranscriptionView() {
     return StreamBuilder<String>(
       stream: _sherpaService.transcriptionStream,
       builder: (context, snapshot) {
         return Column(
           children: [
             Text('Live Transcription:'),
             Text(snapshot.data ?? ''),
             if (_currentSpeaker != null)
               Text('Speaker: $_currentSpeaker'),
           ],
         );
       },
     );
   }
   ```
2. Show real-time transcription
3. Display phrase detections
4. Add speaker identification UI

**Verification**: UI shows all information

#### Task 7.2: Create Debug Dashboard Behind Feature Flag (2 hours)
1. Build experimentation UI (only visible when SHOW_EXPERIMENTAL_UI = true):
   - Model status indicators
   - Performance metrics display
   - Phrase detection log
   - Speaker confidence scores
   - Phrase configuration editor
   - Accuracy testing tool access
2. Add to developer menu:
   ```dart
   if (SecureConfig.SHOW_EXPERIMENTAL_UI) {
     // Show experimental sherpa_onnx options
   }
   ```
3. Include export functionality
4. Hide from production users

**Verification**: Debug UI only accessible via feature flag

#### Task 7.3: Implement Settings Integration (2 hours)
1. Add sherpa_onnx settings:
   - Enable/disable transcription
   - Phrase sensitivity adjustment
   - Speaker enrollment access
   - Phrase configuration reload
2. Create speaker management UI
3. Add phrase testing interface

**Verification**: Settings functional

### Day 8: Testing and Optimization

#### Task 8.1: Performance Testing (3 hours)
1. Measure key metrics:
   - Transcription latency
   - CPU usage during operation
   - Memory consumption
   - Battery drain rate
2. Create benchmark report
3. Compare with flutter_wake_word baseline
4. Identify optimization opportunities

**Verification**: Performance report complete

#### Task 8.2: Accuracy Testing with User Assessment Tool (3 hours)
1. Create automated phrase detection accuracy tool:
   ```dart
   class PhraseDetectionTester {
     // Battery of test phrases users can customize
     List<TestPhrase> testPhrases = [
       TestPhrase('red light', expectedAction: 'emergency_stop'),
       TestPhrase('yellow light', expectedAction: 'pause'),
       TestPhrase('code red', expectedAction: 'emergency'),
       // User can add custom phrases
     ];
     
     Future<TestReport> runAccuracyTest() async {
       // Guide user through speaking each phrase
       // Record detection accuracy
       // Generate personalized report
     }
   }
   ```
2. Implement user-facing test interface:
   - Let users test their own voice
   - Add custom wake words to test
   - Show real-time detection feedback
   - Generate accuracy report
3. Test on mix of Android and iOS devices:
   - Various Android versions (8.0+)
   - iOS versions (13.0+)
   - Different device capabilities
4. Test speaker identification:
   - Enrollment success rate
   - Verification accuracy
   - Unknown speaker detection

**Verification**: Users can independently verify accuracy

#### Task 8.3: Integration Testing (2 hours)
1. Test complete user flows:
   - App launch to listening
   - Phrase detection to action
   - Dynamic phrase updates
   - Speaker enrollment process
   - Settings changes
2. Cross-platform testing
3. Background mode testing
4. Edge case handling

**Verification**: All flows work correctly

#### Task 8.4: Documentation and Cleanup (1 hour)
1. Update CLAUDE.md
2. Document configuration format
3. Create regex pattern guide
4. Write troubleshooting guide
5. Clean up debug code
6. Prepare demonstration

**Verification**: Documentation complete

## Configuration Management

### Phrase Configuration Location
- **Default Template**: `assets/phrases/default_phrases.json` (read-only)
- **Runtime Config**: `<app_documents>/phrases_config.json` (read/write)
- **Hot Reload**: File watcher monitors changes for instant updates

### Regex Pattern Guidelines
- Use raw strings for regex patterns in JSON
- Escape backslashes properly: `"\\s+"` for whitespace
- Test patterns thoroughly before deployment
- Provide fallback variations for complex patterns

### Configuration Update Flow
1. App loads config from documents directory
2. Admin updates config file (via UI or file system)
3. File watcher detects change
4. Config reloads without app restart
5. New phrases immediately active

## Risk Mitigation Strategies

### Rollback Plan
1. Use git branches for easy rollback:
   - `sherpa_onnx_experimentation` - experimental work
   - `flutter_wake_word_backup` - pristine backup
   - `develop` - original state preserved
2. Feature flags control experimental features:
   - `SHERPA_EXPERIMENT_ENABLED` - enables sherpa functionality
   - `SHOW_EXPERIMENTAL_UI` - shows testing UI
3. If rollback needed:
   ```bash
   git checkout flutter_wake_word_backup
   git checkout -b rollback_to_flutter_wake_word
   # Re-add flutter_wake_word to pubspec.yaml
   # Restore original WakeWordManager implementation
   ```
4. Since flutter_wake_word must be completely removed (dependency conflict), maintain comprehensive documentation of removed code

### Performance Issues
1. Use the 20M model as-is (already optimized for mobile)
2. Implement audio processing optimizations
3. Consider cloud fallback for complex scenarios
4. Profile and optimize hot paths

### Compatibility Issues
1. Test on minimum supported devices
2. Have fallback for unsupported platforms
3. Implement graceful degradation
4. Clear error messages for users

## Success Metrics Tracking

### Automated Metrics
- Transcription latency (ms)
- Phrase detection accuracy (%)
- Regex pattern match rate (%)
- Speaker ID accuracy (%)
- CPU usage (%)
- Memory usage (MB)
- Battery drain (%/hour)
- Config reload time (ms)

### Manual Testing Checklist
- [ ] All phrases detected correctly
- [ ] Regex patterns match variations
- [ ] Hot reload works without restart
- [ ] Speaker enrollment works
- [ ] UI responsive during operation
- [ ] No crashes or hangs
- [ ] Settings persist correctly
- [ ] Background operation (if applicable)

## Deliverables

1. Working sherpa_onnx integration on experimental branch
2. Performance comparison report
3. Accuracy testing results with regex patterns
4. Technical documentation
5. Demo video showing functionality
6. Configuration management guide
7. Recommendation for production adoption

## Next Steps After Experimentation

If successful:
1. Plan production migration
2. Implement remaining features
3. Create phrase library with tested patterns
4. Extensive testing phase
5. Gradual rollout strategy

If unsuccessful:
1. Document learnings
2. Re-enable flutter_wake_word
3. Explore alternative solutions
4. Consider hybrid approach