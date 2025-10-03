# 🚑 Mertiee Driver - Build Instructions

## Quick Start (5 minutes)

### Method 1: Use the Build Script
1. **Double-click** `QUICK_BUILD.bat`
2. Follow the on-screen instructions
3. Your APK will be created at: `build\app\outputs\flutter-apk\app-release.apk`

### Method 2: Manual Build
```bash
# Open Command Prompt in this folder
# Run these commands:

flutter clean
flutter pub get
flutter build apk --release
```

## 🔧 If Flutter is Not Installed

### Step 1: Install Flutter
1. Download from: https://flutter.dev/docs/get-started/install/windows
2. Extract to `C:\flutter`
3. Add `C:\flutter\bin` to your PATH environment variable

### Step 2: Install Android Studio
1. Download from: https://developer.android.com/studio
2. Install with default settings
3. Open Android Studio and install Android SDK

### Step 3: Configure Environment
1. Set `ANDROID_HOME` to your Android SDK location (usually `C:\Users\YourName\AppData\Local\Android\Sdk`)
2. Add `%ANDROID_HOME%\platform-tools` to PATH

### Step 4: Build the App
Run `QUICK_BUILD.bat` or the manual commands above.

## 📱 APK Location
After successful build:
```
build\app\outputs\flutter-apk\app-release.apk
```

## 🚀 Installation
```bash
adb install build\app\outputs\flutter-apk\app-release.apk
```

## ⚠️ Important Notes
1. **Firebase Configuration**: Update `lib/firebase_options.dart` with your Firebase project details
2. **Google Maps API**: Add your API key in `android/app/src/main/AndroidManifest.xml`
3. **Android Device**: Enable "Install from unknown sources" in device settings

## 🆘 Troubleshooting
- **"Flutter not found"**: Install Flutter and add to PATH
- **"Android SDK not found"**: Install Android Studio and configure ANDROID_HOME
- **Build errors**: Check Firebase and Google Maps configuration

## 📞 Support
If you need help, check the error messages and follow the troubleshooting steps above.




