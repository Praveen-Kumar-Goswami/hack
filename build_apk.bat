@echo off
echo Building Mertiee Driver APK...

REM Clean previous builds
echo Cleaning previous builds...
flutter clean

REM Get dependencies
echo Getting dependencies...
flutter pub get

REM Build APK for release
echo Building release APK...
flutter build apk --release

REM Check if build was successful
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ APK built successfully!
    echo 📱 APK location: build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo To install on device:
    echo adb install build\app\outputs\flutter-apk\app-release.apk
) else (
    echo.
    echo ❌ Build failed! Please check the error messages above.
)

pause

