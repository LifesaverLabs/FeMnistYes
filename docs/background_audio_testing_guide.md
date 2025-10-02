# Background Audio Testing Guide

This document provides comprehensive testing instructions for the background audio processing feature implemented in APP-254.

## Overview

The background audio feature enables continuous wake word detection while the Safeword app is backgrounded on both iOS and Android. Due to platform-specific native code and audio processing requirements, comprehensive testing **requires physical devices** - simulators/emulators cannot fully test background audio functionality.

## Testing Prerequisites

### Required Hardware
- Physical iOS device (iPhone running iOS 13+)
- Physical Android device (running Android 8.0+)
- Quiet testing environment for reliable wake word detection

### Required Permissions
- **iOS**: Microphone permission, Notification permission
- **Android**: Microphone permission, Notification permission, Battery optimization exemption (optional but recommended)

### Build Requirements
```bash
# iOS
flutter build ios --release
# Deploy to physical device via Xcode

# Android
flutter build apk --release
# Or use: mise build:android-prod
# Install APK on physical device
```

## Unit Tests

### Running Unit Tests
```bash
# Run all tests
flutter test

# Run background audio service tests only
flutter test test/service/background_audio_service_test.dart
```

### Unit Test Coverage
Current unit tests cover:
- ✅ State initialization and singleton pattern
- ✅ Lifecycle state tracking (backgrounded/foregrounded)
- ✅ Stop and dispose behavior
- ✅ Multiple lifecycle transitions

### Unit Test Limitations
Cannot test in unit tests:
- ❌ Platform-specific native code (iOS AVAudioSession, Android Foreground Service)
- ❌ Audio recording and processing
- ❌ Method channel communication
- ❌ Wake word detection
- ❌ Automatic foreground return

## Integration Testing on Physical Devices

### iOS Integration Tests

#### Test 1: Background Audio Session Setup
**Objective**: Verify iOS AVAudioSession configures correctly for background audio

**Steps**:
1. Launch app on physical iOS device
2. Complete onboarding (voice registration, biometric setup, permissions)
3. Start a listening session (any consent mode)
4. Check Xcode logs for: `✅ iOS background audio session configured`
5. Verify no errors in console related to AVAudioSession

**Expected Result**: AVAudioSession initializes without errors

**Pass Criteria**: Log shows successful configuration, no AVAudioSession errors

---

#### Test 2: Background Listening Continuity
**Objective**: Verify audio processing continues when app is backgrounded

**Steps**:
1. Start a listening session
2. Verify listening UI shows active (animated waveforms, "Listening..." text)
3. Press home button to background the app
4. Wait 30 seconds
5. Say a safeword (e.g., "Red Light")
6. Check if notification appears

**Expected Result**: Notification appears with "⚠️ Safeword Detected! Tap to return to Safeword app"

**Pass Criteria**: Safeword detected within 5 seconds, notification displayed

**Debug**: If notification doesn't appear, check Xcode logs for:
- `[BackgroundAudio] Phrase detected`
- `[BackgroundAudio] iOS notification shown`

---

#### Test 3: Notification Tap Return
**Objective**: Verify tapping notification returns to app

**Steps**:
1. Complete Test 2 to get notification
2. Tap the notification
3. Verify app returns to foreground
4. Verify listening screen is still active

**Expected Result**: App activates and listening session continues

**Pass Criteria**: App opens to listening screen, session remains active

---

#### Test 4: Multiple Safewords in Background
**Objective**: Verify continuous detection over extended time

**Steps**:
1. Start listening session
2. Background the app
3. Wait 1 minute
4. Say "Yellow Light"
5. Wait for notification, do NOT tap it
6. Wait 30 seconds
7. Say "Red Light"
8. Wait for second notification

**Expected Result**: Both safewords trigger separate notifications

**Pass Criteria**: Two notifications received, both with correct titles

---

#### Test 5: Phone Call Interruption
**Objective**: Verify behavior during phone call

**Steps**:
1. Start listening session and background app
2. Receive or make a phone call
3. During call, check if listening continues (difficult to test)
4. After call ends, say a safeword

**Expected Result**: Listening resumes after call, safeword detected

**Pass Criteria**: Safeword detected post-call within 5 seconds

**Known Limitation**: Audio may be interrupted during active call due to system audio routing

---

### Android Integration Tests

#### Test 6: Foreground Service Notification
**Objective**: Verify persistent notification appears and persists

**Steps**:
1. Launch app on physical Android device
2. Complete onboarding
3. Start a listening session
4. Pull down notification shade
5. Verify notification shows: "Safeword Listening" / "Monitoring for safewords"
6. Try to swipe away notification

**Expected Result**: Notification is persistent and cannot be dismissed

**Pass Criteria**: Notification visible, swipe to dismiss does nothing

---

#### Test 7: Notification Updates on Background/Foreground
**Objective**: Verify notification text updates based on app state

**Steps**:
1. Start listening session
2. Note notification text: "Safeword Listening" / "Monitoring for safewords"
3. Press home button to background app
4. Check notification text: Should show "Safeword Active" / "Listening for safewords in background - Tap to return"
5. Tap notification to return to app
6. Check notification text: Should revert to foreground message

**Expected Result**: Notification text changes based on app state

**Pass Criteria**: All three notification states display correctly

---

#### Test 8: Automatic Foreground Return
**Objective**: Verify Android brings app to foreground automatically

**Steps**:
1. Start listening session
2. Press home button (app backgrounded)
3. Say a safeword (e.g., "Stop")
4. Observe device screen

**Expected Result**: App automatically comes to foreground WITHOUT user interaction

**Pass Criteria**: App activates within 2 seconds of safeword detection

**Debug**: Check logcat for:
```
[BackgroundAudio] Phrase detected: Stop
[BackgroundAudio] Bringing app to foreground
[BackgroundAudio] Android app brought to foreground
```

---

#### Test 9: Service Survival Under Doze Mode
**Objective**: Verify foreground service survives aggressive battery optimization

**Steps**:
1. Enable developer options on Android device
2. Go to Settings > Developer options
3. Find "Inactive apps" or "Standby apps"
4. Force app into standby/doze mode (adb command):
   ```bash
   adb shell dumpsys deviceidle force-idle
   ```
5. Start listening session before forcing idle
6. Wait 5 minutes
7. Say a safeword

**Expected Result**: Safeword still detected, service not killed

**Pass Criteria**: Detection occurs even in doze mode

**Note**: Foreground services SHOULD survive doze, but this verifies it

---

#### Test 10: Long-Running Background Session
**Objective**: Verify stability over extended background operation

**Steps**:
1. Start listening session
2. Background the app
3. Leave device idle for 30 minutes
4. Periodically say safewords (every 5-10 minutes)
5. Verify each detection works

**Expected Result**: All safewords detected throughout 30-minute period

**Pass Criteria**: No missed detections, no crashes, notification persists

---

### Battery and Performance Tests

#### Test 11: Battery Consumption Measurement
**Objective**: Measure battery drain during background listening

**Steps**:
1. Fully charge device to 100%
2. Note battery percentage
3. Start listening session
4. Background the app
5. Leave device idle for 1 hour
6. Note battery percentage after 1 hour

**Expected Result**: Battery drain should be measurable but reasonable

**Pass Criteria**: <10% battery drain per hour during background listening

**Baseline**: Compare to battery drain with app fully closed (no background processing)

---

#### Test 12: CPU Usage Monitoring
**Objective**: Verify background audio doesn't cause excessive CPU usage

**iOS Steps**:
1. Connect device to Mac
2. Open Xcode > Window > Devices and Simulators
3. Select device > Open Console
4. Start listening session and background app
5. Monitor CPU usage in Xcode Instruments

**Android Steps**:
1. Enable developer options
2. Go to Settings > Developer options > Running services
3. Find "Safeword" service
4. Note CPU and memory usage
5. Or use Android Studio Profiler

**Expected Result**: CPU usage <5% while backgrounded, memory stable

**Pass Criteria**: No memory leaks, CPU spikes only during speech detection

---

### Edge Case Tests

#### Test 13: Bluetooth Headset Compatibility
**Objective**: Verify background listening works with Bluetooth audio

**Steps**:
1. Connect Bluetooth headset or earbuds
2. Start listening session
3. Background app
4. Say safeword through Bluetooth microphone

**Expected Result**: Safeword detected via Bluetooth mic

**Pass Criteria**: Detection works, notification appears

**Known Issue**: Some Bluetooth devices may disconnect when app backgrounds

---

#### Test 14: Multiple App Switches
**Objective**: Verify stability through rapid app switching

**Steps**:
1. Start listening session
2. Press home button
3. Open another app
4. Press home button
5. Open Settings app
6. Return to Safeword app via app switcher
7. Background again
8. Say safeword

**Expected Result**: Listening continues despite multiple app switches

**Pass Criteria**: Safeword detected after app switches

---

#### Test 15: System Reboot While Listening
**Objective**: Verify graceful handling of device reboot

**Steps**:
1. Start listening session
2. Background app
3. Reboot device
4. After reboot, open app

**Expected Result**: Session ended (expected behavior), no crashes

**Pass Criteria**: App opens cleanly, no crash logs

**Note**: Background listening is session-based and doesn't persist across reboots

---

## Testing Checklist

### iOS Testing
- [ ] Test 1: Background Audio Session Setup
- [ ] Test 2: Background Listening Continuity
- [ ] Test 3: Notification Tap Return
- [ ] Test 4: Multiple Safewords in Background
- [ ] Test 5: Phone Call Interruption

### Android Testing
- [ ] Test 6: Foreground Service Notification
- [ ] Test 7: Notification Updates
- [ ] Test 8: Automatic Foreground Return
- [ ] Test 9: Doze Mode Survival
- [ ] Test 10: Long-Running Background Session

### Performance Testing
- [ ] Test 11: Battery Consumption
- [ ] Test 12: CPU Usage Monitoring

### Edge Cases
- [ ] Test 13: Bluetooth Headset
- [ ] Test 14: Multiple App Switches
- [ ] Test 15: System Reboot

## Debugging Tips

### iOS Debugging
```bash
# View system logs during testing
xcrun simctl logverbose enable

# Monitor specific subsystem
log stream --predicate 'subsystem == "com.getsafeword.safeword"'

# Check audio session
log stream --predicate 'subsystem == "com.apple.coreaudio"'
```

### Android Debugging
```bash
# View all app logs
adb logcat | grep -E "BackgroundAudio|Safeword|Sherpa"

# Monitor specific log level
adb logcat *:E

# Check foreground service status
adb shell dumpsys activity services app.safeword.mobile
```

### Common Issues and Solutions

**iOS: No notification appears**
- Check notification permissions: Settings > Safeword > Notifications
- Verify AVAudioSession initialized: Check Xcode logs
- Ensure app has microphone permission

**Android: Service gets killed**
- Check battery optimization: Settings > Battery > App > Safeword > Unrestricted
- Verify foreground service type in manifest: `android:foregroundServiceType="microphone"`
- Check notification channel importance: Should be IMPORTANCE_HIGH

**Both: Safewords not detected in background**
- Verify Sherpa models loaded: Check for model initialization logs
- Test in quiet environment: Background noise may affect detection
- Check microphone permission granted
- Verify VAD (Voice Activity Detection) not filtering speech

## Performance Metrics

### Acceptable Ranges
- **Battery Drain**: <10% per hour of background listening
- **CPU Usage**: <5% while idle, <20% during speech processing
- **Memory**: <100MB during background operation
- **Detection Latency**: <2 seconds from speech end to notification

### Monitoring Commands
```bash
# iOS Memory Usage
instruments -t "Activity Monitor" -D output.trace -w <device_id>

# Android Memory Usage
adb shell dumpsys meminfo app.safeword.mobile

# Android Battery Stats
adb shell dumpsys batterystats --reset
# Run tests...
adb shell dumpsys batterystats app.safeword.mobile
```

## Reporting Issues

When reporting background audio issues, include:
1. Device model and OS version
2. Steps to reproduce
3. Expected vs actual behavior
4. Console/logcat logs during failure
5. Battery level at time of issue
6. Other apps running concurrently
7. Network connectivity state
8. Screenshot of notification (if applicable)

## Next Steps

After completing these tests:
1. Document all test results in Jira (APP-254)
2. File bugs for any failures with detailed repro steps
3. Measure and document battery consumption baseline
4. Consider implementing adaptive detection rate based on battery level
5. Implement analytics to track background detection success rate in production

## Related Documentation

- **Implementation**: `docs/background_audio_implementation.md`
- **Architecture**: See Background Audio section in CLAUDE.md
- **Native Code**:
  - iOS: `ios/Runner/AppDelegate.swift`
  - Android: `android/app/src/main/kotlin/.../BackgroundAudioService.kt`
- **Flutter Service**: `lib/service/background_audio_service.dart`
