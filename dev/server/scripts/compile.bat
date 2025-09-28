@echo off
REM QuickUploader Backend - Compile Script
REM This script handles TypeScript compilation with full validation

echo ============================================
echo ⚙️ QuickUploader Backend Compile Script
echo ============================================

echo.
echo 📋 Step 1: Cleaning build directories...
if exist "dist" rmdir /s /q "dist"
if exist "temp" rmdir /s /q "temp"
echo ✅ Clean completed

echo.
echo 📋 Step 2: TypeScript type checking...
call npx tsc --noEmit --skipLibCheck
if errorlevel 1 (
    echo ❌ TypeScript compilation errors found!
    echo Please fix the above errors before proceeding.
    exit /b 1
)
echo ✅ Type check passed

echo.
echo 📋 Step 3: NestJS compilation...
call npx nest build
if errorlevel 1 (
    echo ❌ NestJS build failed!
    exit /b 1
)

echo.
echo 📋 Step 4: Validating build output...
if exist "dist\main.js" (
    echo ✅ main.js created successfully
) else (
    echo ❌ main.js not found!
    exit /b 1
)

echo.
echo ✅ Compilation completed successfully!
echo 📂 Build output: ./dist/
echo 🏃 Run with: npm run start:prod
echo ============================================