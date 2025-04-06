#!/bin/bash

echo "Cleaning Flutter project..."
cd ..
flutter clean

echo "Getting Flutter dependencies..."
flutter pub get

echo "Cleaning iOS build..."
cd ios
rm -rf Pods
rm -rf .symlinks
rm -rf Flutter/Flutter.framework
rm -rf Flutter/Flutter.podspec
rm -rf Flutter/Generated.xcconfig
rm -rf Flutter/App.framework
rm -rf Flutter/Flutter.xcframework
rm -rf Flutter/GeneratedPluginRegistrant.*

echo "Installing pods..."
pod install

echo "Done! You can now open the project in Xcode or run it from the command line." 