#!/bin/bash

# Read secrets from local.properties
echo "Reading secrets from local.properties..."

# Check if local.properties exists
if [ ! -f "android/local.properties" ]; then
    echo "Error: local.properties not found"
    exit 1
fi

# Read secrets
GOOGLE_MAPS_API_KEY=$(grep "GOOGLE_MAPS_API_KEY" android/local.properties | cut -d'=' -f2 | tr -d ' \r')
GOOGLE_CIVIC_API_KEY_IOS=$(grep "GOOGLE_CIVIC_API_KEY_IOS" android/local.properties | cut -d'=' -f2 | tr -d ' \r')
NOONLIGHT_SECRET=$(grep "NOONLIGHT_SECRET" android/local.properties | cut -d'=' -f2 | tr -d ' \r')
ANALYTICS_TOKEN=$(grep "ANALYTICS_TOKEN" android/local.properties | cut -d'=' -f2 | tr -d ' \r')
MY_SECRET_API_KEY=$(grep "MY_SECRET_API_KEY" android/local.properties | cut -d'=' -f2 | tr -d ' \r')

# Verify required secrets
if [ -z "$GOOGLE_MAPS_API_KEY" ]; then
    echo "Error: GOOGLE_MAPS_API_KEY not found in local.properties"
    exit 1
fi

echo "Found Google Maps API Key: ${GOOGLE_MAPS_API_KEY:0:10}..."

# Install pods
echo "Installing pods..."
cd ios
pod install
cd ..

# Export environment variables
export GOOGLE_MAPS_API_KEY
export GOOGLE_CIVIC_API_KEY_IOS
export NOONLIGHT_SECRET
export ANALYTICS_TOKEN
export MY_SECRET_API_KEY

# Run the app with environment variables
echo "Running Flutter app with environment variables..."
flutter run -d F779CFF5-E774-4AD4-82FF-AB1347015881 \
  --dart-define=GOOGLE_MAPS_API_KEY=$GOOGLE_MAPS_API_KEY \
  --dart-define=GOOGLE_CIVIC_API_KEY_IOS=$GOOGLE_CIVIC_API_KEY_IOS \
  --dart-define=NOONLIGHT_SECRET=$NOONLIGHT_SECRET \
  --dart-define=ANALYTICS_TOKEN=$ANALYTICS_TOKEN \
  --dart-define=MY_SECRET_API_KEY=$MY_SECRET_API_KEY
