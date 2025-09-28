@echo off
setlocal EnableDelayedExpansion

echo Quick Build and Run Flutter Web Production Server on Port 3000...
echo (Skipping clean step for faster build)
echo.

REM Get dependencies
echo [1/3] Getting dependencies...
call flutter pub get
if !ERRORLEVEL! NEQ 0 (
    echo ERROR: Flutter pub get failed!
    pause
    exit /b 1
)
echo Dependencies installed successfully.
echo.

REM Build for web production
echo [2/3] Building for web production...
call flutter build web --release --dart-define=ENVIRONMENT=production
if !ERRORLEVEL! NEQ 0 (
    echo.
    echo ======================================
    echo Build failed! Check errors above.
    echo ======================================
    echo.
    pause
    exit /b 1
)
echo Build completed successfully.
echo.

echo [3/3] Starting production server...

REM Kill any process using port 3000
echo Checking for processes using port 3000...
powershell -Command "Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }"
echo Port 3000 is now available.
echo.

REM Check if http-server is installed globally
npm list -g http-server >nul 2>&1
if !ERRORLEVEL! NEQ 0 (
    echo Installing http-server...
    call npm install -g http-server
    if !ERRORLEVEL! NEQ 0 (
        echo Failed to install http-server. Please install it manually:
        echo npm install -g http-server
        echo.
        pause
        exit /b 1
    )
)

REM Check if build directory exists
if not exist "build\web" (
    echo ERROR: build\web directory not found!
    echo Build may have failed. Check the build step above.
    pause
    exit /b 1
)

echo.
echo ======================================
echo Production server starting on port 3000...
echo ======================================
echo.
echo Frontend available at: http://localhost:3000
echo.
echo NOTE: Make sure backend is running on a different port
echo or configure API endpoints properly.
echo.
echo Press Ctrl+C to stop the server
echo.

REM Serve the production build on port 3000
cd build\web
http-server . -p 3000 -c-1 --cors