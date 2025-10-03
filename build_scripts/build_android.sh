#!/bin/bash

echo "========================================"
echo "Building Mertiee Driver for Android"
echo "========================================"

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "Error: Flutter is not installed or not in PATH"
    echo "Please install Flutter and add it to your PATH"
    exit 1
fi

# Clean previous builds
echo ""
echo "Cleaning previous builds..."
flutter clean

# Get dependencies
echo ""
echo "Getting dependencies..."
flutter pub get

# Check for any issues
echo ""
echo "Checking for issues..."
flutter analyze

# Build APK for release
echo ""
echo "Building release APK..."
flutter build apk --release --target-platform android-arm,android-arm64,android-x64

# Check if build was successful
if [ $? -eq 0 ]; then
    echo ""
    echo "========================================"
    echo "✅ BUILD SUCCESSFUL!"
    echo "========================================"
    echo ""
    echo "📱 APK location: build/app/outputs/flutter-apk/app-release.apk"
    echo ""
    echo "📋 Installation commands:"
    echo "   adb install build/app/outputs/flutter-apk/app-release.apk"
    echo ""
    echo "📊 APK Info:"
    if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
        ls -lh build/app/outputs/flutter-apk/app-release.apk
    fi
    echo ""
    echo "🚀 Ready for deployment!"
else
    echo ""
    echo "========================================"
    echo "❌ BUILD FAILED!"
    echo "========================================"
    echo ""
    echo "Please check the error messages above and fix the issues."
    echo "Common issues:"
    echo "- Missing Firebase configuration"
    echo "- Invalid Google Maps API key"
    echo "- Missing dependencies"
    echo "- Android SDK not properly configured"
fi

echo ""

