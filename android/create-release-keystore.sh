#!/bin/bash

# Script to create a release keystore for Android

echo "=== Android Release Keystore Generator ==="
echo ""
echo "This will create a release keystore for signing your app."
echo "IMPORTANT: Keep this keystore file and passwords safe!"
echo ""

# Default values
KEYSTORE_FILE="steadyyes-release-keystore.jks"
KEY_ALIAS="steadyyes"
VALIDITY_DAYS=10950  # 30 years

echo "Enter keystore filename (default: $KEYSTORE_FILE):"
read -r input
KEYSTORE_FILE=${input:-$KEYSTORE_FILE}

echo "Enter key alias (default: $KEY_ALIAS):"
read -r input
KEY_ALIAS=${input:-$KEY_ALIAS}

echo "Enter your name (for certificate):"
read -r CN

echo "Enter your organizational unit:"
read -r OU

echo "Enter your organization:"
read -r O

echo "Enter your city:"
read -r L

echo "Enter your state/province:"
read -r ST

echo "Enter your country code (2 letters, e.g., US):"
read -r C

# Generate the keystore
keytool -genkey -v \
    -keystore "$KEYSTORE_FILE" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity $VALIDITY_DAYS \
    -dname "CN=$CN, OU=$OU, O=$O, L=$L, ST=$ST, C=$C"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Keystore created successfully!"
    echo ""
    echo "IMPORTANT - Save this information:"
    echo "=================================="
    echo "Keystore file: $(pwd)/$KEYSTORE_FILE"
    echo "Key alias: $KEY_ALIAS"
    echo ""
    echo "Next steps:"
    echo "1. Move this keystore to a secure location"
    echo "2. Back it up in multiple places"
    echo "3. Save the passwords in a password manager"
    echo "4. NEVER commit this file to git"
    echo ""
    echo "For GitHub Actions, encode it with:"
    echo "base64 -i $KEYSTORE_FILE | pbcopy"
    echo "(This copies the base64 to your clipboard)"
else
    echo "❌ Failed to create keystore"
fi