# Flutter Wake Word Removal Strategy

This document outlines the strategy for removing flutter_wake_word from the codebase to resolve dependency conflicts with sherpa_onnx.

## Overview

Due to libonnxruntime.so conflicts between flutter_wake_word and sherpa_onnx packages, we must completely remove flutter_wake_word from the codebase. This is a destructive operation that requires careful planning.

## Removal Steps

### 1. Core Service Replacement

#### WakeWordManager (`lib/service/wakeword_manager.dart`)
- **Current**: Uses flutter_wake_word for wake word detection
- **Action**: Replace with stub implementation that:
  - Maintains the same public API
  - Returns empty streams for wake word events
  - Logs that wake word is disabled for experimentation
  - Preserves the CircularAudioBuffer and SpeakerWakeWordEvent classes (may be useful for sherpa_onnx)

### 2. Screen Updates

#### ListeningScreenHome (`lib/presentation/screens/listening/listening_screen/listening_screen_home.dart`)
- **Current**: Listens to wake word stream for detections
- **Action**: 
  - Keep wake word listener subscription code (will receive no events)
  - Add banner indicating experimental mode
  - Disable UI elements that show wake word status

#### SafewordRefresherScreen (`lib/presentation/screens/consent/safeword_refresher_screen.dart`)
- **Current**: Shows available safe words and tests detection
- **Action**:
  - Display "Experimental Mode - Wake Words Temporarily Disabled" message
  - Keep UI structure but disable functionality
  - Preserve safe word list for future use with sherpa_onnx

#### OnboardingScreens (permissions_screen.dart, biometric_enrollment_screen.dart)
- **Current**: May reference WakeWordManager for initialization
- **Action**: Remove or comment out wake word initialization calls

### 3. Widget Updates

#### WakewordTester (`lib/presentation/widgets/wakeword_tester.dart`)
- **Current**: Direct flutter_wake_word usage for testing
- **Action**: Replace with placeholder widget showing disabled state

### 4. Main App Updates

#### main.dart
- **Current**: Imports and initializes flutter_wake_word
- **Action**: Remove import and initialization code

### 5. Speaker Service Updates

These services have flutter_wake_word imports causing conflicts:
- `speaker_recognition_service.dart`
- `sherpa_speaker_identification_service.dart`
- `tflite_speaker_identification_service.dart`

**Action**: Remove flutter_wake_word imports from these files

### 6. Test Updates

- **Action**: Comment out or update tests that depend on wake word functionality
- Keep test structure for future restoration

### 7. Package Removal

- Remove from `pubspec.yaml`
- Run `flutter clean` and `flutter pub get`

## Code Preservation

All removed code will be saved in:
- `docs/removed_code/wakeword_manager_original.dart`
- `docs/removed_code/wakeword_related_snippets.dart`

## Rollback Plan

If rollback is needed:
1. Checkout `flutter_wake_word_backup` branch
2. Re-add flutter_wake_word to pubspec.yaml
3. Restore original implementations from saved code
4. Remove sherpa_onnx package

## Implementation Order

1. Create feature flags
2. Save original code to backup files
3. Update all imports and remove flutter_wake_word references
4. Replace implementations with stubs
5. Update UI to show experimental state
6. Remove package from pubspec.yaml
7. Test application functionality

## Verification

After each step:
- Ensure app compiles
- Test basic navigation
- Verify no crashes
- Check that experimental messages appear