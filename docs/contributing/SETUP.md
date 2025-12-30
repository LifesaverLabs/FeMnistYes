# Development Environment Setup

This guide walks you through setting up a development environment for Safeword on macOS, Linux, or Windows.

## Prerequisites

### Required Software

| Software | Version | Purpose |
|----------|---------|---------|
| Flutter | 3.8.0+ | Mobile app framework |
| Dart | 3.8.0+ | Programming language (included with Flutter) |
| Xcode | 15.0+ | iOS development (macOS only) |
| Android Studio | Latest | Android development |
| CocoaPods | Latest | iOS dependency management |
| Git | Latest | Version control |

### Optional but Recommended

| Software | Purpose |
|----------|---------|
| VS Code | Recommended IDE with Flutter extension |
| mise | Task runner (see `mise.toml` for available tasks) |

## Step 1: Install Flutter

### macOS (Homebrew)

```bash
brew install flutter
```

### Other Platforms

Follow the official Flutter installation guide:
https://docs.flutter.dev/get-started/install

### Verify Installation

```bash
flutter doctor
```

Address any issues reported by `flutter doctor` before proceeding.

## Step 2: Clone the Repository

```bash
git clone https://github.com/lifesaverlabs/safeword_flutter.git
cd safeword_flutter
```

Or if you're working from a fork:

```bash
git clone https://github.com/YOUR_USERNAME/safeword_flutter.git
cd safeword_flutter
git remote add upstream https://github.com/lifesaverlabs/safeword_flutter.git
```

## Step 3: Install Dependencies

```bash
flutter pub get
```

### iOS Additional Setup (macOS only)

```bash
cd ios
pod install
cd ..
```

## Step 4: Configure Secrets

The app requires API keys for various services. These are never committed to the repository.

### Create Local Secrets File

```bash
cp lib/secrets_dev.example.dart lib/secrets_dev.dart
```

### Edit `lib/secrets_dev.dart`

Replace the placeholder values with your actual API keys:

```dart
const localSecrets = {
  'GOOGLE_MAPS_API_KEY': 'your-actual-key-here',
  'GOOGLE_CIVIC_API_KEY_IOS': 'your-actual-key-here',
  'GOOGLE_CIVIC_API_KEY_ANDROID': 'your-actual-key-here',
  'NOONLIGHT_SECRET': 'your-actual-key-here',
  'DAVOICE_API_KEY': 'your-actual-key-here',
  'ANALYTICS_TOKEN': 'your-actual-key-here',
  'MY_SECRET_API_KEY': 'your-actual-key-here',
  'GCLOUD_SERVICE_API_KEY': 'your-actual-key-here',
  'PICOVOICE_PORCUPINE_KEY': 'your-actual-key-here',
  'DAVOICE_LICENSE_KEY': 'your-actual-key-here',
};
```

### Obtaining API Keys

| Key | How to Obtain |
|-----|---------------|
| `GOOGLE_MAPS_API_KEY` | [Google Cloud Console](https://console.cloud.google.com/) - Enable Maps SDK |
| `GOOGLE_CIVIC_API_KEY_*` | [Google Cloud Console](https://console.cloud.google.com/) - Enable Civic Info API |
| `NOONLIGHT_SECRET` | [Noonlight Developer Portal](https://www.noonlight.com/developers) |
| `DAVOICE_API_KEY` | Contact DaVoice for developer access |
| `PICOVOICE_PORCUPINE_KEY` | [Picovoice Console](https://console.picovoice.ai/) |

**Note**: For initial development and testing, some features will gracefully degrade without valid API keys. The app should still build and run with placeholder values.

### Android Secrets (Optional)

For Android-specific secret handling:

```bash
cp android/local.properties.example android/local.properties
```

Edit `android/local.properties` with your keys.

## Step 5: Firebase Configuration

The app uses Firebase for authentication and cloud features.

### Option A: Use Existing Configuration (Recommended for Contributors)

The Firebase configuration files are included in the repository:
- `ios/Runner/GoogleService-Info.plist`
- `android/app/google-services.json`

These connect to the Lifesaver Labs development Firebase project.

### Option B: Use Your Own Firebase Project

If you need your own Firebase instance:

1. Create a project at [Firebase Console](https://console.firebase.google.com/)
2. Add iOS and Android apps with bundle ID `app.safeword.mobile`
3. Download and replace the configuration files
4. Enable Authentication (Google Sign-In) and Firestore

## Step 6: Run the App

### iOS Simulator

```bash
flutter run -d ios
```

Or with mise:

```bash
mise run ios
```

### Android Emulator

```bash
flutter run -d android
```

Or with mise:

```bash
mise run android
```

### Physical Device

Connect your device and run:

```bash
flutter devices  # List available devices
flutter run -d <device-id>
```

## Step 7: Verify Your Setup

Run the test suite to verify everything is working:

```bash
flutter test
```

Run the linter:

```bash
flutter analyze
```

## Common Issues

### iOS: Pod Install Fails

```bash
cd ios
pod deintegrate
pod cache clean --all
pod install
cd ..
```

### Android: Gradle Sync Fails

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### Missing Secrets Error

If the app crashes on startup with a secrets-related error, ensure you've created `lib/secrets_dev.dart` with valid (or placeholder) values.

### Model Files Missing

Some ML model files are large and may not be in the repository. If you encounter missing model errors:

1. Check if the model is referenced in `pubspec.yaml`
2. Contact maintainers if models are required for your work

### CocoaPods Version Issues

```bash
sudo gem install cocoapods
pod repo update
```

## IDE Setup

### VS Code

Recommended extensions:
- Flutter
- Dart
- Error Lens
- GitLens

Settings are included in `.vscode/settings.json` (if tracked).

### Android Studio / IntelliJ

1. Install Flutter and Dart plugins
2. Open the project folder
3. Trust the project when prompted

## Building for Release

### iOS (No Code Signing)

```bash
flutter build ios --no-codesign
```

### Android APK

```bash
flutter build apk --debug
```

### Android App Bundle

```bash
flutter build appbundle
```

## Database Development

The app uses Drift (SQLite with SQLCipher encryption). When modifying database schemas:

```bash
# Regenerate Drift code after schema changes
flutter packages pub run build_runner build --delete-conflicting-outputs
```

See `CLAUDE.md` for detailed database migration instructions.

## Getting Help

- Check existing [GitHub Issues](https://github.com/lifesaverlabs/safeword_flutter/issues)
- Open a new issue with `[Setup]` prefix
- See [CONTRIBUTING.md](./CONTRIBUTING.md) for contribution guidelines

---

## Mission Alignment Reminder

By setting up this development environment, you're joining a community dedicated to preventing sexual assault and supporting consent practices. Your contributions, whether code, documentation, or bug reports, help make this technology accessible to everyone who needs it.

If you fork or branch this project, please remember that the underlying technology is patent-protected. Use of this code is subject to patent enforcement if applications deviate from the mission of preventing harm and supporting consent. We welcome all builders who share these values.

---

*Last updated: December 2025*
