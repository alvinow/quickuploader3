@echo off
echo Building Flutter Web for Production...
echo.

REM Clean previous builds
echo Cleaning previous builds...
flutter clean

REM Get dependencies
echo Getting dependencies...
flutter pub get

REM Build for web production
echo Building for web production...
flutter build web --release --dart-define=ENVIRONMENT=production

REM Check if build was successful
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ======================================
    echo Build completed successfully!
    echo ======================================
    echo.
    echo Production files are in: build\web
    echo.
    echo To run the production build:
    echo   run-production-server.bat
    echo.
) else (
    echo.
    echo ======================================
    echo Build failed! Check errors above.
    echo ======================================
    echo.
)

pause