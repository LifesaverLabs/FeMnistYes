#!/bin/bash

echo "Testing Deep Link: safeword://listening"
echo "======================================="

# Check if ADB is available
if ! command -v adb &> /dev/null; then
    echo "Error: ADB not found. Please ensure Android SDK is installed and adb is in PATH."
    exit 1
fi

# Check if device is connected
if ! adb devices | grep -q "device$"; then
    echo "Error: No Android device connected. Please connect a device or start an emulator."
    exit 1
fi

echo "Connected devices:"
adb devices

echo ""
echo "Installing debug APK..."
adb install -r build/app/outputs/flutter-apk/app-debug.apk

echo ""
echo "Launching deep link: safeword://listening"
adb shell am start -W -a android.intent.action.VIEW -d "safeword://listening" app.safeword.mobile

echo ""
echo "Deep link test completed!"
echo "Check your device - the app should open and navigate to the listening screen after authentication."