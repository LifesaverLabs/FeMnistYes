#!/bin/bash

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if required tools are installed
if ! command_exists flutter; then
    echo "Error: Flutter is not installed or not in PATH"
    exit 1
fi

if ! command_exists pod; then
    echo "Error: CocoaPods is not installed"
    exit 1
fi

# Clean the project
echo "Cleaning project..."
flutter clean

# Get dependencies
echo "Getting dependencies..."
flutter pub get

# Install pods
echo "Installing pods..."
cd ios
pod install
cd ..

# Build the app in release mode
echo "Building release version..."
flutter build ios --release --no-codesign

echo "Build complete. You can now open Xcode to archive and distribute the app."
echo "Note: Make sure to configure your signing certificate and provisioning profile in Xcode." 