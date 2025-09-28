#!/bin/bash

echo "Starting Production Web Server on Port 3001..."
echo

# Check if build directory exists
if [ ! -d "build/web" ]; then
    echo "Error: build/web directory not found!"
    echo "Please run ./build-production.sh first to build the app."
    echo
    exit 1
fi

# Check if http-server is installed globally
if ! command -v http-server &> /dev/null; then
    echo "http-server not found globally. Installing..."
    npm install -g http-server
    if [ $? -ne 0 ]; then
        echo "Failed to install http-server. Please install it manually:"
        echo "npm install -g http-server"
        echo
        exit 1
    fi
fi

echo "======================================"
echo "Starting production server on port 3001..."
echo "======================================"
echo
echo "Frontend will be available at:"
echo "  http://localhost:3001"
echo
echo "NOTE: Backend is usually on port 3001"
echo "Make sure to configure API endpoints properly"
echo "or run backend on a different port."
echo
echo "Press Ctrl+C to stop the server"
echo

# Serve the production build on port 3001
cd build/web
http-server . -p 3001 -c-1 --cors