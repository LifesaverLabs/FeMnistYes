#!/bin/bash

# Script to check aliases in a keystore file

echo "=== Keystore Alias Checker ==="
echo ""
echo "Enter the path to your keystore file:"
read -r KEYSTORE_PATH

if [ ! -f "$KEYSTORE_PATH" ]; then
    echo "❌ Keystore file not found: $KEYSTORE_PATH"
    exit 1
fi

echo ""
echo "Listing all aliases in the keystore..."
echo "(You'll need to enter the keystore password)"
echo ""

keytool -list -keystore "$KEYSTORE_PATH" -v | grep "Alias name:"

echo ""
echo "To see more details about a specific alias, run:"
echo "keytool -list -keystore $KEYSTORE_PATH -alias YOUR_ALIAS -v"