#!/bin/bash

# Test script for Indonesian language pack
echo "🇮🇩 Testing Bahasa Indonesia Language Pack for QuickUploader"
echo "=========================================================="

# Check if server is running
echo "1. Testing server availability..."
curl -s http://localhost:3000/api/language-pack/available > /dev/null
if [ $? -eq 0 ]; then
    echo "✅ Server is running"
else
    echo "❌ Server is not running. Please start with: npm run start:dev"
    exit 1
fi

echo ""
echo "2. Testing available languages..."
curl -s http://localhost:3000/api/language-pack/available | jq -r '.data[] | select(.code == "id") | "✅ Indonesian found: " + .name + " (v" + .version + ")"'

echo ""
echo "3. Testing Indonesian language pack..."
response=$(curl -s http://localhost:3000/api/language-pack/pack/id)
success=$(echo $response | jq -r '.success')

if [ "$success" == "true" ]; then
    echo "✅ Indonesian language pack loaded successfully"
    echo "📊 Sample translations:"
    echo $response | jq -r '.data.keys | to_entries[] | select(.key | startswith("common.") or startswith("auth.") or startswith("files.") or startswith("dashboard.")) | "  " + .key + " = " + .value' | head -10
else
    echo "❌ Failed to load Indonesian language pack"
    echo $response | jq -r '.message // "Unknown error"'
fi

echo ""
echo "4. Testing language pack version..."
version_response=$(curl -s http://localhost:3000/api/language-pack/pack/id/version)
version=$(echo $version_response | jq -r '.data.version')
echo "📋 Indonesian language pack version: $version"

echo ""
echo "5. Testing namespace keys (auth)..."
auth_keys=$(curl -s "http://localhost:3000/api/language-pack/pack/id/keys?namespace=auth")
auth_count=$(echo $auth_keys | jq -r '.data.keys | length')
echo "🔑 Authentication keys available: $auth_count"

echo ""
echo "🎉 Indonesian language pack test completed!"
echo "To use in Flutter frontend:"
echo "1. Start the Flutter web app: flutter run -d chrome"
echo "2. Go to Settings"
echo "3. Select 'Bahasa Indonesia' from language selector"
echo "4. UI should display in Indonesian with 🇮🇩 flag"