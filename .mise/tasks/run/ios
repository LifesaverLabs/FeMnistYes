#!/bin/bash

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if Flutter is installed
if ! command_exists flutter; then
    echo "Error: Flutter is not installed or not in PATH"
    exit 1
fi

# Check if CocoaPods is installed
if ! command_exists pod; then
    echo "Error: CocoaPods is not installed"
    exit 1
fi

echo "Setting up secrets..."
cd ios
./setup_secrets.sh
if [ $? -ne 0 ]; then
    echo "Failed to set up secrets"
    exit 1
fi
cd ..

echo "Installing pods..."
cd ios
pod install
if [ $? -ne 0 ]; then
    echo "Failed to install pods"
    exit 1
fi
cd ..

echo "Running Flutter app..."
flutter run -d ios 