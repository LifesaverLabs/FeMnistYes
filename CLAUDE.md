# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is the SaferYes mobile app - a Flutter application focused on consent management and safety features. The app uses wake word detection, emergency services integration, and consent tracking features to help prevent sexual assault and unwanted romantic side effects.

## Development Commands

### Running the App

```bash
# Run on iOS (with secrets setup)
./run_ios.sh

# Run on iOS with environment variables from local.properties
./run_ios_dev.sh

# Run on Android
flutter run -d android

# Clean and rebuild
flutter clean
flutter pub get
```

### Building for Production

```bash
# Build iOS release
./build_ios_prod.sh

# Build Android release
flutter build apk --release
```

### Code Quality

```bash
# Run linter
flutter analyze

# Run tests
flutter test

# Run a specific test file
flutter test test/path/to/test_file.dart
```

## Architecture

### Key Services (`lib/service/`)
- **WakeWordManager**: Manages wake word detection using ONNX models stored in `assets/models/`
- **NotificationService**: Local notifications using flutter_local_notifications
- **OnboardingService**: Handles first-time user flow and permissions
- **FlicButtonManager**: Integrates with Flic smart buttons for emergency triggers
- **AuthService**: Firebase authentication with Google Sign-In support
- **ECDHKeyService**: Cryptographic key management for secure communications

### Navigation Architecture
- Uses named routes defined in `main.dart`
- Bottom navigation managed by `RootBottomNavigation`
- State management via Provider pattern with `NavigationState` and `ConsentProgressProvider`
- Emergency navigation can be triggered via Flic button or wake words

### Screen Organization (`lib/presentation/screens/`)
- **consent/**: Consent flow screens (Quick Consent, Healthy Consent, Ground Rules)
- **emergency/**: Emergency response screens with Bloc pattern
- **listening/**: Wake word detection and active listening screens
- **onboarding/**: First-time user setup (Welcome, PIN, Biometrics, Permissions)
- **session_summary/**: Post-session consent scoring and validation

### Data Models (`lib/models/`)
- **UserProfile**: User authentication and profile data
- **PartnerProfile**: Partner consent and verification data
- **ModeStats**: Usage statistics and consent mode tracking

## Critical Configuration

### Secrets Management
- Secrets are stored in `android/local.properties` (not in version control)
- Required keys:
  - `GOOGLE_MAPS_API_KEY`
  - `GOOGLE_CIVIC_API_KEY_IOS`
  - `NOONLIGHT_SECRET`
  - `ANALYTICS_TOKEN`
  - `MY_SECRET_API_KEY`
- iOS secrets are passed via MethodChannel in `main.dart`
- Development secrets can be loaded from `secrets_dev.dart`

### Platform-Specific Setup

#### iOS
- Wake word models must be added to Xcode's Copy Bundle Resources
- Google Maps requires native initialization via MethodChannel
- Firebase configuration in `ios/Runner/GoogleService-Info.plist`

#### Android
- Wake word models go in `android/app/src/main/assets/`
- Firebase configuration in `android/app/google-services.json`
- Gradle JVM args configured for large builds (8GB heap)

### Adding Wake Words
See `lib/docs/adding_safewords.md` for detailed instructions. Key files to update:
- `wakeword_manager.dart` - Add model configuration
- `listening_screen_home.dart` - Handle detection events
- `safeword_refresher_screen.dart` - Update UI
- `active_safewords_dialog.dart` - Update dialog

## Dependencies

### Core Flutter Packages
- **State Management**: bloc, flutter_bloc, provider
- **Backend**: firebase_core, firebase_auth, cloud_firestore
- **Security**: flutter_secure_storage, biometric_signature, cryptography
- **ML/AI**: tflite_flutter, flutter_wake_word
- **Maps**: google_maps_flutter, flutter_map, geolocator
- **Hardware**: flutter_blue_plus, flic_button, flutter_compass
- **Notifications**: flutter_local_notifications
- **UI**: flutter_svg, lottie, confetti

## Testing Approach

- Unit tests in `test/` directory
- Integration tests supported via `integration_test` package
- Mock dependencies using mockito
- Test individual screens and services separately

## Important Notes

- The app handles sensitive consent and emergency features - ensure proper testing of all safety-critical paths
- Wake word detection runs in background mode on supported platforms
- Emergency features integrate with Noonlight dispatch API
- Biometric and PIN authentication required for certain features
- Consent scores are validated using letter grades (A+, A, B, etc.)