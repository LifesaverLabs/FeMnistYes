# Adding Safewords

## DaVoice

When adding safewords to DaVoice, you need to add them to both iOS and Android.

### iOS

Safeword ONNX files need to be added to the XCode project. The files should be first added to the /assets/models/ directory, and then in XCode under the Targets > Runner > Build Phases > Copy Bundle Resources, the files should be added to the Copy Bundle Resources phase.

Trigger at least one `flutter clean` XCode build to confirm that the files are packaged with the app on iOS.

### Android

Safeword ONNX files need to be added to the Android project. The files should be first added to the /android/app/src/main/assets directory.

Trigger at least one `flutter clean` Android build to confirm that the files are packaged with the app on Android.

### Integrate the safeword files into the app

The safeword files need to be integrated into the app. This is done by modifying the wakeword_manager.dart file to add the safeword files to the list of models to load, and then following that up with appopriate edits to the following additional files:

- listening_screen_home.dart
- safeword_refresher_screen.dart
- active_safewords_dialog.dart

Future consolidation of safeword master data into one common file is certainly advisable.

