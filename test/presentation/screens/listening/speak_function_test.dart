// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'speak_function_test.mocks.dart';

// Mock class for testing the speak function
class TestableListeningScreenState {
  TestableListeningScreenState(this._tts, {required this.silentMode});
  final FlutterTts _tts;
  final bool silentMode;

  // Voice alternation tracking
  int _speakCallCount = 0;
  bool _isUsingFemaleVoice = false;

  /// Speaks the given utterance with voice alternation, returns false if silentMode is true
  Future<bool> speak(
    final String utterance, {
    final bool silentModeOverride = false,
    final String? forceVoiceGender,
  }) async {
    // Return immediately if in silent mode (unless overridden)
    if (silentMode && !silentModeOverride) {
      return false;
    }

    bool tempVoiceUsed = false;
    final bool originalVoiceState = _isUsingFemaleVoice;

    // Handle forced voice gender
    if (forceVoiceGender != null &&
        (forceVoiceGender.toLowerCase() == 'female' ||
            forceVoiceGender.toLowerCase() == 'male')) {
      if (forceVoiceGender.toLowerCase() == 'female') {
        await _setVoice(true);
        tempVoiceUsed = true;
      } else if (forceVoiceGender.toLowerCase() == 'male') {
        await _setVoice(false);
        tempVoiceUsed = true;
      }
    } else {
      // Normal voice alternation logic (used when forceVoiceGender is null, empty, or invalid)
      _speakCallCount++;
      if (_speakCallCount.isOdd) {
        // Switch voice every two calls
        _isUsingFemaleVoice = !_isUsingFemaleVoice;
        await _setVoice(_isUsingFemaleVoice);
      }
    }

    // Speak the utterance
    await _tts.speak(utterance);

    // Restore original voice if we temporarily switched
    if (tempVoiceUsed) {
      await _setVoice(originalVoiceState);
    }

    return true;
  }

  /// Sets TTS voice to male or female with platform-appropriate voices
  Future<void> _setVoice(final bool useFemaleVoice) async {
    try {
      if (useFemaleVoice) {
        // Female voice settings for both iOS and Android
        await _tts.setVoice({
          'name': 'com.apple.ttsbundle.Samantha-compact', // iOS
          'locale': 'en-US',
        });
        // Fallback for Android
        await _tts.setVoice({
          'name': 'en-us-x-sfg#female_1-local', // Android
          'locale': 'en-US',
        });
      } else {
        // Male voice settings for both iOS and Android
        await _tts.setVoice({
          'name': 'com.apple.ttsbundle.Alex-compact', // iOS
          'locale': 'en-US',
        });
        // Fallback for Android
        await _tts.setVoice({
          'name': 'en-us-x-iom#male_1-local', // Android
          'locale': 'en-US',
        });
      }
    } catch (e) {
      // Fallback to default voice if specific voice setting fails
    }
  }

  // Getter for testing voice alternation state
  int get speakCallCount => _speakCallCount;
  bool get isUsingFemaleVoice => _isUsingFemaleVoice;
}

// Generate mocks for FlutterTts
@GenerateMocks([FlutterTts])
void main() {
  group('ListeningScreenHome speak() function tests', () {
    late MockFlutterTts mockTts;
    late TestableListeningScreenState testState;

    setUp(() {
      mockTts = MockFlutterTts();

      // Setup default mock behaviors
      when(mockTts.speak(any)).thenAnswer((_) async => 1);
      when(mockTts.setVoice(any)).thenAnswer((_) async => 1);

      testState = TestableListeningScreenState(mockTts, silentMode: false);
    });

    test(
      '1. speak() returns true and calls TTS when silentMode is false',
      () async {
        final result = await testState.speak('Hello world');

        expect(result, isTrue);
        verify(mockTts.speak('Hello world')).called(1);
      },
    );

    test(
      '2. speak() returns false and does not call TTS when silentMode is true',
      () async {
        final silentState = TestableListeningScreenState(
          mockTts,
          silentMode: true,
        );

        final result = await silentState.speak('Hello world');

        expect(result, isFalse);
        verifyNever(mockTts.speak(any));
      },
    );

    test(
      '3. speak() with silentModeOverride=true works even when silentMode is true',
      () async {
        final silentState = TestableListeningScreenState(
          mockTts,
          silentMode: true,
        );

        final result = await silentState.speak(
          'Hello world',
          silentModeOverride: true,
        );

        expect(result, isTrue);
        verify(mockTts.speak('Hello world')).called(1);
      },
    );

    test('4. speak() alternates voices every 2 calls in normal mode', () async {
      // First call should switch voice (call count = 1, odd)
      await testState.speak('First');
      verify(mockTts.setVoice(any)).called(2); // Sets twice for female voice
      expect(testState.speakCallCount, 1);

      // Second call should not switch voice (call count = 2, even)
      clearInteractions(mockTts);
      await testState.speak('Second');
      verifyNever(mockTts.setVoice(any));
      expect(testState.speakCallCount, 2);

      // Third call should switch voice again (call count = 3, odd)
      clearInteractions(mockTts);
      await testState.speak('Third');
      verify(mockTts.setVoice(any)).called(2); // Sets twice for male voice
      expect(testState.speakCallCount, 3);
    });

    test(
      '5. speak() with forceVoiceGender="female" sets female voice temporarily',
      () async {
        await testState.speak('Hello', forceVoiceGender: 'female');

        // Should call setVoice four times: twice for female, twice to restore
        verify(mockTts.setVoice(any)).called(4);
        verify(mockTts.speak('Hello')).called(1);
        // Call count should not be affected
        expect(testState.speakCallCount, 0);
      },
    );

    test(
      '6. speak() with forceVoiceGender="male" sets male voice temporarily',
      () async {
        await testState.speak('Hello', forceVoiceGender: 'male');

        // Should call setVoice four times: twice for male, twice to restore
        verify(mockTts.setVoice(any)).called(4);
        verify(mockTts.speak('Hello')).called(1);
        // Call count should not be affected
        expect(testState.speakCallCount, 0);
      },
    );

    test('7. speak() with forceVoiceGender is case-insensitive', () async {
      // Test various case combinations
      await testState.speak('Hello', forceVoiceGender: 'FEMALE');
      await testState.speak('World', forceVoiceGender: 'Male');
      await testState.speak('Test', forceVoiceGender: 'fEmAlE');

      // Each call should set voice 4 times (2 for temp voice + 2 restore)
      verify(mockTts.setVoice(any)).called(12);
      verify(mockTts.speak(any)).called(3);
    });

    test(
      '8. speak() with invalid forceVoiceGender falls back to normal alternation',
      () async {
        // Create a fresh test state for this test
        final freshState = TestableListeningScreenState(
          mockTts,
          silentMode: false,
        );
        clearInteractions(mockTts);

        await freshState.speak('Hello', forceVoiceGender: 'invalid');

        // Should use normal alternation logic (first call is odd, so switches voice)
        verify(mockTts.setVoice(any)).called(2); // Sets twice for voice change
        verify(mockTts.speak(any)).called(1);
        expect(freshState.speakCallCount, 1);
      },
    );

    test(
      '9. speak() with forceVoiceGender does not affect call counter',
      () async {
        // Force voice calls should not increment counter
        await testState.speak('Forced', forceVoiceGender: 'female');
        expect(testState.speakCallCount, 0);

        clearInteractions(mockTts);

        // Next normal call should still be call #1 (odd), so should switch voice
        await testState.speak('Normal');
        verify(mockTts.setVoice(any)).called(2); // Sets twice for voice change
        expect(testState.speakCallCount, 1);
      },
    );

    test(
      '10. speak() combines silentModeOverride and forceVoiceGender correctly',
      () async {
        final silentState = TestableListeningScreenState(
          mockTts,
          silentMode: true,
        );

        final result = await silentState.speak(
          'Override and force',
          silentModeOverride: true,
          forceVoiceGender: 'male',
        );

        expect(result, isTrue);
        verify(mockTts.setVoice(any)).called(4); // Set male (2x) + restore (2x)
        verify(mockTts.speak(any)).called(1);
      },
    );

    test(
      '11. speak() voice restoration works correctly after forced voice',
      () async {
        // First, establish a voice state with normal alternation
        await testState.speak('First'); // This will switch voice (odd call)
        expect(testState.speakCallCount, 1);
        expect(testState.isUsingFemaleVoice, true);

        clearInteractions(mockTts);

        // Use forced voice
        await testState.speak('Forced', forceVoiceGender: 'male');

        // Verify voice was set and restored
        verify(
          mockTts.setVoice(any),
        ).called(4); // Male (2x) + restore to female (2x)

        clearInteractions(mockTts);

        // Next normal call should continue alternation pattern
        await testState.speak(
          'After forced',
        ); // This should be call #2 (even), no voice switch
        verifyNever(mockTts.setVoice(any));
        expect(testState.speakCallCount, 2);
      },
    );

    test(
      '12. speak() handles empty forceVoiceGender string gracefully',
      () async {
        // Create a fresh test state for this test
        final freshState = TestableListeningScreenState(
          mockTts,
          silentMode: false,
        );
        clearInteractions(mockTts);

        await freshState.speak('Hello', forceVoiceGender: '');

        // Empty string should fall back to normal alternation
        verify(
          mockTts.setVoice(any),
        ).called(2); // Normal alternation (first call)
        verify(mockTts.speak(any)).called(1);
        expect(freshState.speakCallCount, 1);
      },
    );
  });
}
