@echo off
REM QuickUploader Backend - Build Script
REM This script provides comprehensive building with validation

echo ============================================
echo 🚀 QuickUploader Backend Build Script
echo ============================================

echo.
echo 📋 Step 1: Cleaning previous build...
call npm run compile:clean
if errorlevel 1 (
    echo ❌ Clean failed!
    exit /b 1
)

echo.
echo 📋 Step 2: Type checking...
call npm run compile:check
if errorlevel 1 (
    echo ❌ TypeScript check failed!
    exit /b 1
)

echo.
echo 📋 Step 3: Building application...
call npm run compile:build
if errorlevel 1 (
    echo ❌ Build failed!
    exit /b 1
)

echo.
echo ✅ Build completed successfully!
echo 📂 Output: ./dist/main.js
echo 🚀 Ready to run: npm run start:prod
echo ============================================