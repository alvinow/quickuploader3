@echo off
setlocal EnableDelayedExpansion

echo Building and Running Flutter Web Production Server on Port 3001...
echo.

REM Clean previous builds
echo [1/4] Cleaning previous builds...
call flutter clean
if !ERRORLEVEL! NEQ 0 (
    echo ERROR: Flutter clean failed!
    pause
    exit /b 1
)
echo Clean completed successfully.
echo.

REM Get dependencies
echo [2/4] Getting dependencies...
call flutter pub get
if !ERRORLEVEL! NEQ 0 (
    echo ERROR: Flutter pub get failed!
    pause
    exit /b 1
)
echo Dependencies installed successfully.
echo.

REM Build for web production
echo [3/4] Building for web production...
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

echo [4/4] Starting production server...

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

echo.
echo ======================================
echo Production server starting on port 3001...
echo ======================================
echo.
echo Frontend available at: http://localhost:3001
echo.
echo NOTE: Make sure backend is running on a different port
echo or configure API endpoints properly.
echo.
echo Press Ctrl+C to stop the server
echo.

REM Serve the production build on port 3001
if not exist "build\web" (
    echo ERROR: build\web directory not found!
    echo Build may have failed. Check the build step above.
    pause
    exit /b 1
)

cd build\web
http-server . -p 3001 -c-1 --cors