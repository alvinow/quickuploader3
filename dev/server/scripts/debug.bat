@echo off
REM QuickUploader Backend - Debug Script
REM This script starts the application in debug mode with inspection

echo ============================================
echo 🔍 QuickUploader Backend Debug Script
echo ============================================

echo.
echo 📋 Preparing debug environment...
call npm run debug:clean
if errorlevel 1 (
    echo ❌ Debug clean failed!
    exit /b 1
)

echo.
echo 🔍 Debug Information:
echo - Debug port: 9229
echo - Access URL: chrome://inspect
echo - VS Code: Attach to Node.js (port 9229)
echo - Watch mode: Enabled
echo.

echo 📋 Starting debug server...
echo Press Ctrl+C to stop the debug server
echo ============================================
call npm run debug:start