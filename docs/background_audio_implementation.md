# Background Audio Implementation for Safeword

## Overview

This document describes the implementation of background audio processing for continuous wake word detection when the Safeword app is backgrounded on iOS and Android.

## Current Implementation Status

### ✅ Completed

1. **Flutter Service Layer** (`lib/service/background_audio_service.dart`)
   - Created `BackgroundAudioService` singleton
   - Handles audio recording via `record` package
   - Processes audio through `SherpaOnnxService`
   - Manages platform-specific method channel communication
   - Tracks app background/foreground state

2. **iOS Native Implementation** (`ios/Runner/AppDelegate.swift`)
   - Added `AVFoundation` import
   - Created method channel handler: `com.healthyconsent.safeword/background_audio`
   - Implemented `setupIOSBackgroundAudio()`: Configures AVAudioSession for background recording
   - Implemented `bringToForeground()`: Triggers notification (iOS limitation)
   - Background audio mode already enabled in Info.plist (`audio` in UIBackgroundModes)

### 🔄 In Progress / Remaining

3. **Android Native Implementation** (REQUIRED)
   - Need to create `MainActivity.kt` method channel handler
   - Need to create `BackgroundAudioService.kt` foreground service
   - Need to update `AndroidManifest.xml` with service and permissions
   - Need to implement notification channel for foreground service

4. **Integration with Listening Screen** (REQUIRED)
   - Update `listening_screen_home.dart` to use `BackgroundAudioService`
   - Handle app lifecycle transitions (didChangeAppLifecycleState)
   - Start background service when listening begins
   - Stop background service when listening ends
   - Handle safeword detection while backgrounded

5. **App Lifecycle Management** (REQUIRED)
   - Update `main.dart` to call `BackgroundAudioService` lifecycle methods
   - Handle `AppLifecycleState.paused` → call `onAppBackgrounded()`
   - Handle `AppLifecycleState.resumed` → call `onAppForegrounded()`

6. **Notification Handling** (REQUIRED FOR IOS)
   - iOS cannot programmatically bring app to foreground
   - Must use `flutter_local_notifications` to show alert when safeword detected
   - User must tap notification to return to app
   - Update `NotificationService` to handle background alerts

7. **Testing** (CRITICAL)
   - Test iOS background audio session persistence
   - Test Android foreground service reliability
   - Test safeword detection accuracy in background
   - Test battery consumption over extended periods
   - Test handling of phone calls and other audio interruptions

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Application                       │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────┐      ┌────────────────────────┐  │
│  │ Listening Screen     │──────│ Background Audio       │  │
│  │ (UI Layer)           │      │ Service (Dart)         │  │
│  └──────────────────────┘      └───────┬────────────────┘  │
│                                         │                    │
│  ┌──────────────────────┐              │                    │
│  │ App Lifecycle        │──────────────┤                    │
│  │ (main.dart)          │              │                    │
│  └──────────────────────┘              │                    │
│                                         │                    │
│  ┌─────────────────────────────────────┴────────┐          │
│  │      Platform Method Channel                  │          │
│  │  com.healthyconsent.safeword/background_audio│          │
│  └───────────┬─────────────────┬────────────────┘          │
└──────────────┼─────────────────┼───────────────────────────┘
               │                 │
        ┌──────▼──────┐   ┌──────▼──────┐
        │    iOS       │   │   Android    │
        │(AppDelegate) │   │(MainActivity)│
        └──────┬───────┘   └──────┬───────┘
               │                  │
     ┌─────────▼────────┐  ┌──────▼──────────────┐
     │  AVAudioSession  │  │  Foreground Service │
     │  (Background     │  │  (BackgroundAudio   │
     │   Audio Mode)    │  │   Service.kt)       │
     └──────────────────┘  └─────────────────────┘
```

## Key Technical Challenges

### iOS Challenges

1. **Background Audio Limitations**
   - iOS suspends apps aggressively to save battery
   - Background audio mode helps but doesn't guarantee continuous processing
   - Heavy ML inference (ONNX models) may be throttled or suspended

2. **Cannot Programmatically Activate App**
   - iOS security prevents apps from bringing themselves to foreground
   - Must use notifications to alert user
   - User must manually tap notification to return

3. **Battery Consumption**
   - Continuous microphone access and ML inference is battery-intensive
   - Apple may reject apps with excessive background battery usage
   - Need to optimize wake word model inference

### Android Challenges

1. **Foreground Service Requirements**
   - Must show persistent notification (cannot be dismissed)
   - Requires `FOREGROUND_SERVICE` permission
   - Android 12+ requires foreground service type declaration

2. **Doze Mode and Battery Optimization**
   - Modern Android aggressively restricts background processes
   - App may be killed if user enables battery optimization
   - Foreground service helps but isn't foolproof

3. **Notification Channel**
   - Must create notification channel for foreground service
   - Channel must be high priority to ensure visibility
   - User can disable channel, breaking background functionality

## Implementation Steps (Remaining)

### Step 1: Android Native Implementation

Create `android/app/src/main/kotlin/app/safeword/mobile/BackgroundAudioService.kt`:

```kotlin
package app.safeword.mobile

import android.app.*
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class BackgroundAudioService : Service() {
    companion object {
        const val CHANNEL_ID = "safeword_background_audio"
        const val NOTIFICATION_ID = 1001
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createNotificationChannel()
        val notification = createNotification("Listening for safewords...")
        startForeground(NOTIFICATION_ID, notification)
        return START_STICKY
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Safeword Background Listening",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Keeps Safeword listening for wake words in background"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(message: String): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Safeword Active")
            .setContentText(message)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    fun updateNotification(title: String, message: String) {
        val notification = createNotification(message)
        val manager = getSystemService(NotificationManager::class.java)
        manager.notify(NOTIFICATION_ID, notification)
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
```

### Step 2: Update MainActivity

Add method channel handler in `MainActivity.kt` for Android-specific operations.

### Step 3: Update AndroidManifest.xml

Add service declaration and permissions:

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE"/>

<application>
    <!-- ... existing content ... -->
    <service
        android:name=".BackgroundAudioService"
        android:foregroundServiceType="microphone"
        android:exported="false"/>
</application>
```

### Step 4: Integrate with Listening Screen

Update `listening_screen_home.dart`:

```dart
// In initState or when starting listening
final backgroundService = BackgroundAudioService();
await backgroundService.initialize();
await backgroundService.startBackgroundListening(
  sessionId: widget.consentSessionId,
);

// Handle lifecycle
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.paused) {
    _backgroundService.onAppBackgrounded();
  } else if (state == AppLifecycleState.resumed) {
    _backgroundService.onAppForegrounded();
  }
}

// In dispose
@override
void dispose() {
  _backgroundService.stopBackgroundListening();
  super.dispose();
}
```

### Step 5: Update App Lifecycle

Update `main.dart` `didChangeAppLifecycleState` to notify background service.

## Testing Checklist

- [ ] iOS: Audio continues recording when app backgrounded
- [ ] iOS: Wake word detection works in background
- [ ] iOS: Notification appears when safeword detected in background
- [ ] iOS: User can tap notification to return to app
- [ ] iOS: Audio session handles phone calls gracefully
- [ ] Android: Foreground service starts correctly
- [ ] Android: Persistent notification shows and updates
- [ ] Android: Wake word detection works in background
- [ ] Android: App returns to foreground when safeword detected
- [ ] Android: Service survives Doze mode
- [ ] Battery: Usage is acceptable over 1-hour session
- [ ] Battery: Usage is acceptable over 4-hour session
- [ ] Memory: No memory leaks during extended sessions
- [ ] Reliability: No crashes during background operation

## Battery Optimization Notes

1. **Optimize ML Model Inference**
   - Consider using smaller/faster wake word models
   - Implement adaptive inference (reduce frequency when no audio)
   - Cache model outputs to reduce redundant computation

2. **Audio Processing Efficiency**
   - Use VAD (Voice Activity Detection) to skip silence
   - Reduce sample rate if acceptable for model
   - Buffer audio to reduce processing overhead

3. **User Communication**
   - Show clear battery impact warnings
   - Provide option to disable background detection
   - Display battery usage statistics in app

## Regulatory Considerations

1. **Apple App Store**
   - Background audio must be essential to app function (✓ safeword detection)
   - Must provide clear user benefit
   - Battery usage will be reviewed

2. **Google Play Store**
   - Foreground service must have legitimate use case (✓ safety)
   - Must show persistent notification
   - Must handle battery optimization requests

3. **Privacy**
   - Microphone access in background requires explicit consent
   - Must disclose in privacy policy
   - Consider adding opt-in for background mode

## Next Steps

1. **Implement Android native code** (highest priority)
2. **Integrate with listening screen**
3. **Test on physical devices** (cannot test properly on simulators)
4. **Measure battery impact**
5. **Optimize model inference**
6. **Add user controls** for background mode
7. **Update documentation** with usage instructions

## Files Modified/Created

- ✅ `lib/service/background_audio_service.dart` (created)
- ✅ `ios/Runner/AppDelegate.swift` (modified - added background audio support)
- ✅ `ios/Runner/Info.plist` (already had background audio mode enabled)
- ⏳ `android/app/src/main/kotlin/app/safeword/mobile/BackgroundAudioService.kt` (need to create)
- ⏳ `android/app/src/main/kotlin/app/safeword/mobile/MainActivity.kt` (need to modify)
- ⏳ `android/app/src/main/AndroidManifest.xml` (need to modify)
- ⏳ `lib/presentation/screens/listening/listening_screen/listening_screen_home.dart` (need to modify)
- ⏳ `lib/main.dart` (need to modify lifecycle handling)

## Important Notes

**This is a complex feature that requires**:
- Extensive testing on physical devices
- Battery usage monitoring
- User education about battery impact
- Fallback options if background processing fails
- Clear opt-in/opt-out controls

**The implementation is not yet complete and requires**:
- All Android native code
- Integration with listening screen
- Lifecycle management
- Thorough testing

**Do not ship this feature until**:
- Complete testing on both platforms
- Battery impact is acceptable
- User controls are in place
- Privacy disclosures are updated
