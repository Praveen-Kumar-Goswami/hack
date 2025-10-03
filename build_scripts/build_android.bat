@echo off
echo ========================================
echo Building Mertiee Driver for Android
echo ========================================

REM Set environment variables
set FLUTTER_ROOT=C:\flutter
set PATH=%FLUTTER_ROOT%\bin;%PATH%

REM Check if Flutter is installed
flutter --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Error: Flutter is not installed or not in PATH
    echo Please install Flutter and add it to your PATH
    pause
    exit /b 1
)

REM Clean previous builds
echo.
echo Cleaning previous builds...
flutter clean

REM Get dependencies
echo.
echo Getting dependencies...
flutter pub get

REM Check for any issues
echo.
echo Checking for issues...
flutter analyze

REM Build APK for release
echo.
echo Building release APK...
flutter build apk --release --target-platform android-arm,android-arm64,android-x64

REM Check if build was successful
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo ✅ BUILD SUCCESSFUL!
    echo ========================================
    echo.
    echo 📱 APK location: build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo 📋 Installation commands:
    echo    adb install build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo 📊 APK Info:
    for %%F in (build\app\outputs\flutter-apk\app-release.apk) do (
        echo    Size: %%~zF bytes
        echo    Date: %%~tF
    )
    echo.
    echo 🚀 Ready for deployment!
) else (
    echo.
    echo ========================================
    echo ❌ BUILD FAILED!
    echo ========================================
    echo.
    echo Please check the error messages above and fix the issues.
    echo Common issues:
    echo - Missing Firebase configuration
    echo - Invalid Google Maps API key
    echo - Missing dependencies
    echo - Android SDK not properly configured
)

echo.
pause

