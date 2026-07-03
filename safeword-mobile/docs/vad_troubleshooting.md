# VAD Troubleshooting Guide

## Problem: VAD Discarding All Speech

If you see logs like:
```
[SHERPA_EXPERIMENT] VAD discarded non-speech segment
[SHERPA_EXPERIMENT] VAD discarded non-speech segment
```

This means the Voice Activity Detection (VAD) threshold is too high for your microphone/environment.

## Current Settings (APP-249)

After commit feb9ab1, VAD uses **extremely sensitive** parameters:

```dart
threshold: 0.05              // 10x lower than default (0.5)
minSpeechDuration: 0.05s     // 50ms minimum
minSilenceDuration: 0.2s     // 200ms silence cutoff
maxSpeechDuration: 15.0s     // Long phrases supported
bufferSize: 15s              // Large circular buffer
```

## How to Verify VAD is Working

### Step 1: Check Initialization
When app starts, look for:
```
[SHERPA_EXPERIMENT] VAD initialized with VERY SENSITIVE parameters:
  - threshold: 0.05 (extremely sensitive - may pick up noise)
  - minSpeechDuration: 0.05s (50ms)
  - maxSpeechDuration: 15.0s
  - bufferSize: 15s
  - WARNING: This will detect almost any sound as speech
```

✅ If you see this, VAD loaded correctly

❌ If you see "VAD model not found", the model file is missing

### Step 2: Test Speech Detection
1. Go to Safeword Detection Test screen (`/sherpa-test` route)
2. Start recording
3. Say "Red Light" or any safeword
4. Check logs

**Success:**
```
[SHERPA_EXPERIMENT] ✅ VAD detected speech segment: 8000 samples (500ms)
[SHERPA_EXPERIMENT] VAD segment start: 0.0
```

**Still Failing:**
```
[SHERPA_EXPERIMENT] ❌ VAD discarded non-speech segment
```

## Solutions

### Solution 1: Disable VAD Entirely (Recommended for Testing)

Add this code wherever Sherpa is initialized (e.g., in listening screen or test screen):

```dart
// After sherpaService.initialize()
_sherpaService.setVadEnabled(false);
debugPrint('[DEBUG] VAD disabled - processing all audio');
```

**Impact:**
- ✅ 100% reliable speech detection
- ✅ No audio will be dropped
- ❌ Higher CPU usage (processes all audio including silence)
- ❌ Higher battery drain for long sessions

### Solution 2: Lower Threshold Even More

Edit `lib/service/sherpa_onnx_service.dart` line 308:

```dart
threshold: 0.01,  // Extremely low - will detect almost anything
```

**Warning:** This will detect background noise, keyboard clicks, breathing, etc. as "speech". But for wake word detection, this is acceptable since the ASR layer will filter out non-words.

### Solution 3: Check Microphone Levels

The VAD threshold is calibrated for typical microphone levels. If your input is too quiet:

1. **iOS:** Check Settings > Privacy > Microphone > Safeword (ensure enabled)
2. **Android:** Check Settings > Apps > Safeword > Permissions > Microphone
3. **Bluetooth:** If using Bluetooth headset, disconnect and try built-in mic
4. **Volume:** Speak louder or move closer to device

### Solution 4: Verify Model File Exists

Check if VAD model is present:

```bash
# iOS
ls -la ios/Runner/Assets/Models/silero_vad.onnx

# Android
ls -la android/app/src/main/assets/silero_vad.onnx
```

If missing, VAD will be disabled automatically and you'll see:
```
[SHERPA_EXPERIMENT] VAD model not found at: [path]
[SHERPA_EXPERIMENT] Continuing without VAD filtering
```

## How VAD Works

### Normal Flow (VAD Enabled)
```
Audio → VAD Analyzer → Speech/Non-Speech Decision
         ↓                    ↓
    [Buffering]        [Discard if non-speech]
         ↓                    ↓
    Speech Detected    [Process if speech]
         ↓
    ASR/Wake Word Detection
```

### Bypass Flow (VAD Disabled)
```
Audio → ASR/Wake Word Detection
(All audio processed, no filtering)
```

## Recommended Settings by Use Case

### Wake Word Detection (Short Sessions)
```dart
_sherpaService.setVadEnabled(false);  // Disable VAD
```
- Duration: < 10 minutes
- Battery impact: Minimal
- Accuracy: Maximum

### Continuous Transcription (Long Sessions)
```dart
_sherpaService.setVadEnabled(true);   // Enable VAD
threshold: 0.05 or lower
```
- Duration: > 30 minutes
- Battery impact: Reduced by 50-70%
- Accuracy: May miss very quiet speech

### Testing/Development
```dart
_sherpaService.setVadEnabled(false);  // Always disable for testing
```

## Debug Commands

### Enable VAD
```dart
final sherpaService = SherpaOnnxService();
sherpaService.setVadEnabled(true);
```

### Disable VAD
```dart
final sherpaService = SherpaOnnxService();
sherpaService.setVadEnabled(false);
```

### Check VAD Status
```dart
final isEnabled = sherpaService.isVadEnabled;
debugPrint('VAD enabled: $isEnabled');
```

## Common Issues

### Issue: "VAD discarded non-speech segment" repeated
**Cause:** Threshold too high for your audio input level
**Fix:** Lower threshold to 0.05 or 0.01, or disable VAD

### Issue: No transcriptions appearing
**Cause:** VAD is filtering out all audio
**Fix:** Disable VAD with `setVadEnabled(false)`

### Issue: Too many false positives (detecting noise as speech)
**Cause:** Threshold too low (0.05 or 0.01)
**Fix:** Raise threshold to 0.1 or 0.2

### Issue: Wake words missed occasionally
**Cause:** VAD buffer delay or threshold too high
**Fix:** Disable VAD for wake word detection

### Issue: High battery drain
**Cause:** VAD disabled, processing all audio
**Fix:** Enable VAD with very low threshold (0.05)

## Technical Details

### VAD Threshold Explained
- **Range:** 0.0 to 1.0
- **0.0:** Detects everything (including noise)
- **0.5:** Default, balanced
- **1.0:** Only detects very loud, clear speech

### Current Setting: 0.05
- Detects speech at ~5% of maximum audio energy
- Will capture:
  - ✅ Normal speech
  - ✅ Whispers
  - ✅ Distant speech
  - ✅ Soft consonants
  - ⚠️ Keyboard typing
  - ⚠️ Background noise
  - ⚠️ Breathing sounds

### minSpeechDuration Explained
- **Current:** 50ms (0.05s)
- **Meaning:** Audio must contain speech patterns for at least 50ms to be considered valid
- **Impact:** Very short sounds (clicks, pops) may still be filtered out even with low threshold

### Buffer Behavior
- **Size:** 15 seconds circular buffer
- **Purpose:** Stores recent audio for VAD analysis
- **Impact:** Can look back up to 15s to find speech beginning
- **Memory:** ~480KB (16000 samples/sec * 2 bytes/sample * 15 sec)

## Testing Checklist

After making changes:
- [ ] Restart app completely (hot reload won't re-initialize VAD)
- [ ] Check logs for VAD initialization message
- [ ] Go to Safeword Detection Test screen
- [ ] Start recording
- [ ] Say "Red Light" at normal volume
- [ ] Verify logs show "VAD detected speech segment" (not "discarded")
- [ ] Check transcription appears on screen
- [ ] Try whisper volume
- [ ] Try loud volume
- [ ] Try different safewords ("Stop", "Yellow Light", etc.)

## Summary

**Quick Fix for Testing:** Disable VAD
```dart
SherpaOnnxService().setVadEnabled(false);
```

**Long-term Solution:** Tune threshold
- Start at 0.05 (current setting)
- Lower to 0.01 if still missing speech
- Raise to 0.1-0.2 if too many false positives

**For Production:**
- Use VAD with threshold 0.05-0.1 for long sessions
- Disable VAD for short wake word detection sessions
- Monitor battery impact and adjust accordingly
