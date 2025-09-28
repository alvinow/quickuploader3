#!/bin/bash

echo "Building Flutter Web for Production..."
echo

# Clean previous builds
echo "Cleaning previous builds..."
flutter clean

# Get dependencies
echo "Getting dependencies..."
flutter pub get

# Build for web production
echo "Building for web production..."
flutter build web --release --dart-define=ENVIRONMENT=production

# Check if build was successful
if [ $? -eq 0 ]; then
    echo
    echo "======================================"
    echo "Build completed successfully!"
    echo "======================================"
    echo
    echo "Production files are in: build/web"
    echo
    echo "To run the production build:"
    echo "  ./run-production-server.sh"
    echo
else
    echo
    echo "======================================"
    echo "Build failed! Check errors above."
    echo "======================================"
    echo
    exit 1
fi