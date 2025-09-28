#!/bin/bash

set -e  # Exit on any error

echo "Building and Running Flutter Web Production Server on Port 3001..."
echo

# Clean previous builds
echo "[1/4] Cleaning previous builds..."
if ! flutter clean; then
    echo "ERROR: Flutter clean failed!"
    exit 1
fi
echo "Clean completed successfully."
echo

# Get dependencies
echo "[2/4] Getting dependencies..."
if ! flutter pub get; then
    echo "ERROR: Flutter pub get failed!"
    exit 1
fi
echo "Dependencies installed successfully."
echo

# Build for web production
echo "[3/4] Building for web production..."
if ! flutter build web --release --dart-define=ENVIRONMENT=production; then
    echo
    echo "======================================"
    echo "Build failed! Check errors above."
    echo "======================================"
    echo
    exit 1
fi
echo "Build completed successfully."
echo

echo "[4/4] Starting production server..."

# Check if http-server is installed globally
if ! command -v http-server &> /dev/null; then
    echo "Installing http-server..."
    if ! npm install -g http-server; then
        echo "Failed to install http-server. Please install it manually:"
        echo "npm install -g http-server"
        echo
        exit 1
    fi
fi

# Check if build directory exists
if [ ! -d "build/web" ]; then
    echo "ERROR: build/web directory not found!"
    echo "Build may have failed. Check the build step above."
    exit 1
fi

echo
echo "======================================"
echo "Production server starting on port 3001..."
echo "======================================"
echo
echo "Frontend available at: http://localhost:3001"
echo
echo "NOTE: Make sure backend is running on a different port"
echo "or configure API endpoints properly."
echo
echo "Press Ctrl+C to stop the server"
echo

# Serve the production build on port 3001
cd build/web
http-server . -p 3001 -c-1 --cors