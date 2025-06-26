# Flutter Wake Word Dependency Inventory

This document inventories all flutter_wake_word dependencies to be removed for sherpa_onnx experimentation.

## Package Dependencies

### pubspec.yaml
- `flutter_wake_word: ^1.0.3` - Main package dependency

### pubspec.lock  
- flutter_wake_word package lock entry

### iOS Dependencies
- ios/Podfile.lock - Contains flutter_wake_word pod references

## Core Service Files

### lib/service/wakeword_manager.dart
- Main service managing wake word detection
- Imports: `import 'package:flutter_wake_word/flutter_wake_word.dart';`
- Key functionality:
  - Wake word initialization
  - Model loading
  - Detection handling
  - Audio streaming

## Screen Files Using WakeWordManager

### lib/presentation/screens/listening/listening_screen/listening_screen_home.dart
- Uses WakeWordManager for active listening
- Displays wake word detection status
- Handles detection events

### lib/presentation/screens/consent/safeword_refresher_screen.dart  
- Displays available safe words
- Uses WakeWordManager to check active words

### lib/presentation/screens/onboarding/permissions_screen.dart
- References WakeWordManager for permission setup

### lib/presentation/screens/onboarding/biometric_enrollment_screen.dart
- May reference WakeWordManager for initialization

## Widget Files

### lib/presentation/widgets/wakeword_tester.dart
- Widget for testing wake word detection
- Direct flutter_wake_word usage

## Main App File

### lib/main.dart
- Imports flutter_wake_word
- Initializes wake word service

## Speaker Services with flutter_wake_word Conflicts

### lib/service/speaker_recognition_service.dart
- Imports flutter_wake_word (conflict with sherpa_onnx)

### lib/service/sherpa_speaker_identification_service.dart  
- Has flutter_wake_word import (causes libonnxruntime.so conflict)

### lib/service/tflite_speaker_identification_service.dart
- Imports flutter_wake_word

## Test Files

### test/presentation/screens/listening/listening_screen_home_test.dart
- Tests for listening screen with wake word functionality

### test/presentation/screens/listening/tts_wakeword_test.mocks.dart
- Mock files for wake word testing

## Other Files

### lib/oss_licenses.dart
- Contains flutter_wake_word license information

### android/build.gradle.kts
- May contain flutter_wake_word specific configurations

## Assets (to be kept)

### assets/models/
- Contains ONNX wake word models
- These will be kept in place as per plan

## Summary

Total files with direct flutter_wake_word imports: 7
Total files using WakeWordManager: 4
Test files affected: 2

All these files need modification or replacement to completely remove flutter_wake_word dependency.