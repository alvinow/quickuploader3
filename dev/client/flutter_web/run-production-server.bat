@echo off
echo Starting Production Web Server on Port 3001...
echo.

REM Check if build directory exists
if not exist "build\web" (
    echo Error: build\web directory not found!
    echo Please run build-production.bat first to build the app.
    echo.
    pause
    exit /b 1
)

REM Check if http-server is installed globally
npm list -g http-server >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo http-server not found globally. Installing...
    npm install -g http-server
    if %ERRORLEVEL% NEQ 0 (
        echo Failed to install http-server. Please install it manually:
        echo npm install -g http-server
        echo.
        pause
        exit /b 1
    )
)

echo ======================================
echo Starting production server on port 3001...
echo ======================================
echo.
echo Frontend will be available at:
echo   http://localhost:3001
echo.
echo NOTE: Backend is usually on port 3001
echo Make sure to configure API endpoints properly
echo or run backend on a different port.
echo.
echo Press Ctrl+C to stop the server
echo.

REM Serve the production build on port 3001
cd build\web
http-server . -p 3001 -c-1 --cors

pause