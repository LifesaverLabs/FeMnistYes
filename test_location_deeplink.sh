#!/bin/bash

# Test script for location deep links
# This script demonstrates how to test location deep links on iOS and Android

echo "================================================"
echo "Location Deep Link Test Script"
echo "================================================"
echo ""

# Example location data
LATITUDE="37.7749"
LONGITUDE="-122.4194"
LABEL="My%20Home"
ADDRESS="123%20Main%20Street%2C%20San%20Francisco%2C%20CA%2094102"
FLOOR="2"
ROOM="Bedroom"
GATE_CODE="1234"
ACCURACY="10.5"
IS_BEDROOM="true"

# Build the deep link URL
DEEP_LINK="safeword://location?lat=${LATITUDE}&lng=${LONGITUDE}&label=${LABEL}&address=${ADDRESS}&floor=${FLOOR}&room=${ROOM}&gateCode=${GATE_CODE}&accuracy=${ACCURACY}&isBedroom=${IS_BEDROOM}"

echo "Testing location deep link:"
echo "$DEEP_LINK"
echo ""

# Detect platform
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS - test on iOS simulator
    echo "Detected macOS - Testing on iOS simulator..."
    echo "================================================"
    echo ""

    # Get the device ID of the booted simulator
    DEVICE_ID=$(xcrun simctl list devices | grep "Booted" | head -1 | grep -o '\([A-Z0-9-]*\)' | head -1)

    if [ -z "$DEVICE_ID" ]; then
        echo "Error: No iOS simulator is currently booted."
        echo "Please start an iOS simulator first."
        exit 1
    fi

    echo "Using simulator: $DEVICE_ID"
    echo "Opening deep link..."
    xcrun simctl openurl "$DEVICE_ID" "$DEEP_LINK"

    echo ""
    echo "Deep link sent to iOS simulator!"

elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux - test on Android
    echo "Detected Linux - Testing on Android..."
    echo "================================================"
    echo ""

    # Check if adb is available
    if ! command -v adb &> /dev/null; then
        echo "Error: adb not found. Please install Android SDK tools."
        exit 1
    fi

    # Check if device is connected
    DEVICE_COUNT=$(adb devices | grep -v "List" | grep -c "device")
    if [ "$DEVICE_COUNT" -eq 0 ]; then
        echo "Error: No Android device or emulator connected."
        echo "Please connect a device or start an emulator first."
        exit 1
    fi

    echo "Opening deep link on Android..."
    adb shell am start -W -a android.intent.action.VIEW -d "$DEEP_LINK"

    echo ""
    echo "Deep link sent to Android device/emulator!"

else
    echo "Unsupported platform: $OSTYPE"
    echo "This script supports macOS (iOS) and Linux (Android) only."
    exit 1
fi

echo ""
echo "================================================"
echo "Test complete!"
echo "================================================"
echo ""
echo "You can also test with different location data by editing this script"
echo "or by running the adb/xcrun commands directly with your own parameters."
echo ""
