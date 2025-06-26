# Sherpa ONNX Platform Configuration

## iOS Configuration

### 1. Add Model Files to Xcode
After downloading the ASR model files to `assets/models/sherpa_onnx/asr/`:
1. Open the iOS project in Xcode (`ios/Runner.xcworkspace`)
2. Right-click on Runner folder → Add Files to "Runner"
3. Navigate to `assets/models/sherpa_onnx/asr/`
4. Select all model files:
   - encoder.onnx
   - decoder.onnx
   - joiner.onnx
   - tokens.txt
5. Check "Copy items if needed" and "Create folder references"
6. Ensure "Add to targets: Runner" is checked

### 2. Update Info.plist
Add or verify microphone permission in `ios/Runner/Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs access to the microphone for voice commands and consent recording.</string>
```

### 3. Background Audio (if needed)
If background audio processing is required, add to Info.plist:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

## Android Configuration

### 1. Update build.gradle
In `android/app/build.gradle`, the assets are automatically included from Flutter's pubspec.yaml.

### 2. Add Permissions
In `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" /> <!-- Only for downloading models if needed -->
```

### 3. ProGuard Rules (for Release builds)
Create or update `android/app/proguard-rules.pro`:
```
# Sherpa ONNX
-keep class com.k2fsa.sherpa.onnx.** { *; }
-keep class org.pytorch.** { *; }
-keepclassmembers class * {
    native <methods>;
}
```

### 4. Enable ProGuard
In `android/app/build.gradle`:
```gradle
buildTypes {
    release {
        minifyEnabled true
        proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
    }
}
```

## Platform-Specific Notes

### iOS
- Minimum iOS version: 11.0 (verify in `ios/Podfile`)
- Sherpa ONNX uses ONNX Runtime which supports iOS ARM64
- Model files must be included in Xcode project for iOS

### Android
- Minimum Android SDK: 21 (Android 5.0)
- Sherpa ONNX supports armeabi-v7a, arm64-v8a, x86, x86_64
- Large heap size may be needed for model loading

## Testing Platform Configuration

1. Run `flutter clean`
2. Run `flutter pub get`
3. For iOS: `cd ios && pod install`
4. Test on both platforms:
   - iOS: `flutter run -d ios`
   - Android: `flutter run -d android`

## Common Issues

### iOS Build Errors
- If models not found: Ensure they're added to Xcode's Copy Bundle Resources
- If pod install fails: Try `cd ios && pod deintegrate && pod install`

### Android Build Errors
- If OOM during build: Increase heap in `android/gradle.properties`:
  ```
  org.gradle.jvmargs=-Xmx4G -XX:MaxPermSize=2048m
  ```
- If models not found: Verify assets are listed in pubspec.yaml

## Verification
After configuration, verify:
1. Models load successfully in SherpaOnnxService
2. No runtime errors when initializing
3. Audio permissions are properly requested
4. Models are included in app bundle (check app size)