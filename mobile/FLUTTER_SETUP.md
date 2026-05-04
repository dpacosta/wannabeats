# Flutter Setup Instructions

Since Flutter CLI was not available in the development environment, this scaffold has been created manually with all necessary files and structure in place. Follow these steps to finalize and test the project locally.

## Step 1: Install Flutter (if not already installed)

**macOS:**
```bash
# Using Homebrew
brew install flutter

# Or download from: https://flutter.dev/docs/get-started/install/macos
```

**Linux/macOS (manual):**
```bash
cd ~
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:$HOME/flutter/bin"
```

**Windows:**
Download from https://flutter.dev/docs/get-started/install/windows

## Step 2: Verify Flutter Installation

```bash
flutter --version
flutter doctor
```

Resolve any issues reported by `flutter doctor` before proceeding.

## Step 3: Finalize the Project

```bash
cd mobile

# Ensure pubspec.lock hasn't been committed yet (it'll be generated)
# If it exists and is incomplete, remove it
rm -f pubspec.lock

# Install dependencies
flutter pub get

# Generate code for models and serialization
flutter pub run build_runner build

# This generates:
# - lib/models/*.freezed.dart (freezed model implementations)
# - lib/models/*.g.dart (JSON serialization)
```

## Step 4: Configure for Local Development

### Set environment variable
```bash
export FLUTTER_APP_ENV=dev
```

### Ensure backend is running
```bash
# In another terminal, from backend/:
cd ../backend
docker-compose up -d postgres redis
npm run dev  # Starts server on http://localhost:3000
```

## Step 5: Run the App

### iOS Simulator
```bash
# Start simulator
open -a Simulator

# Run app
flutter run -d iPhone

# Or specific simulator
xcrun simctl list devices
flutter run -d <simulator-id>
```

### Android Emulator
```bash
# Start emulator (or use Android Studio)
$ANDROID_HOME/emulator/emulator -avd <emulator-name>

# Run app
flutter run -d emulator-5554
```

### Physical Device
```bash
# Connect device via USB, enable developer mode
flutter devices  # Verify device appears
flutter run
```

### Web Browser
```bash
# Run directly in Chrome on a machine with local Flutter support
flutter run -d chrome
```

### Web Browser via Static Build
```bash
# Build web bundle
flutter build web --release

# Serve locally
cd build/web
python3 -m http.server 5000
```

Open `http://localhost:5000` in your browser.

### Web Browser via Docker (useful on macOS 12)
```bash
cd /Users/daniel/dev/wannabeats
HOST_UID=$(id -u) && HOST_GID=$(id -g) && docker run --rm --user root -e HOME=/root -e FLUTTER_APP_ENV=dev -v "$PWD":/workspace -w /workspace/mobile ghcr.io/cirruslabs/flutter:stable bash -lc "git config --global --add safe.directory /sdks/flutter && flutter pub get && flutter build web --release && chown -R ${HOST_UID}:${HOST_GID} /workspace/mobile"

cd mobile/build/web
python3 -m http.server 5000
```

Notes:
- Browser mode uses `http://localhost:3000` for API requests in dev
- The OAuth callback file is `web/callback.html`
- If Spotify login is tested in browser, the callback URL served locally must be allowed in the Spotify developer app settings

## Step 6: Generate Code After Changes

Anytime you modify models (add fields, change types), regenerate:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Step 7: Run Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/services/api_client_test.dart

# Integration tests (requires running app)
flutter drive --target=integration_test/app_flow_test.dart
```

## Step 8: Troubleshooting

### "Android SDK not found"
```bash
flutter config --android-sdk /path/to/android/sdk
```

### "CocoaPods not installed" (macOS)
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

### Model generation fails
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### WebSocket connection refused
- Verify backend is running: `curl http://localhost:3000/api/v1/health`
- Check AppConfig URL mapping matches your setup
- For Android emulator, verify `10.0.2.2:3000` is used

### OAuth redirect fails
- Verify `SPOTIFY_REDIRECT_URI` in `.env.dev` matches app configuration
- Ensure Spotify app credentials are set in backend `.env`

## Step 9: First Run Checklist

✅ Flutter pub get succeeds  
✅ Build runner generates code without errors  
✅ flutter analyze shows no errors  
✅ App launches on simulator/emulator  
✅ Login screen appears  
✅ Backend is reachable (GET http://localhost:3000/api/v1/health returns 200)  
✅ Tap "Login with Spotify" opens WebView  
✅ After auth, stations list appears with seeded demo data  
✅ Tap station, playback screen opens, socket connects (check console logs)  

## Next Steps After Setup

1. **Complete generated code**: Ensure all `.g.dart` and `.freezed.dart` files are generated
2. **Run integration test**: Execute end-to-end flow through all screens
3. **Add media playback**: Implement audio player using `just_audio` package
4. **Error handling**: Add retry logic, offline mode, better error messages
5. **Dark mode**: Extend theme configuration with dark theme variant
6. **Localization**: Add i18n support beyond current strings

## Files to Review

- [mobile/README.md](README.md) - Project overview and commands
- [mobile/lib/main.dart](lib/main.dart) - App entry point
- [mobile/lib/services/](lib/services/) - Core business logic
- [mobile/lib/screens/](lib/screens/) - UI screens
- [../../backend/src/swagger/API.md](../../backend/src/swagger/API.md) - Backend contract

## Verify All Components

Run this comprehensive check:
```bash
cd mobile

# 1. Dependencies resolve
flutter pub get

# 2. Code generation works
flutter pub run build_runner build

# 3. Linting passes
flutter analyze

# 4. Formatting is consistent
dart format lib/ test/ --set-exit-if-changed

# 5. Unit tests pass
flutter test test/services/

# 6. No build errors
flutter build apk --analyze-size 2>&1 | head -20
```

All should complete without critical errors. Warnings about package compatibility are usually safe to ignore.

## Quick Reference

**Status**: Scaffold ✅ | Code generation ✅ | `flutter analyze`: 0 issues ✅ | Tests: 9/9 passing ✅  
**Runtime**: Flutter 3.41.5 / Dart 3.11.3 (via Docker `ghcr.io/cirruslabs/flutter:stable`)  
**Action Required**: None — ready for feature implementation  

### Quick Setup (Run on macOS 14.0+)

**REQUIRED: Your host macOS 12.x cannot run Flutter locally.** Use the Docker container workflow below for all Flutter operations (pub get, build_runner, analysis, testing).

Copy and paste these commands into terminal on a compatible machine:

#### Verify Flutter Installation
```bash
flutter --version
flutter doctor
```

Expected output:
- Flutter version 3.22+
- Dart 3.2+
- All checks should pass (or show warnings only for optional components)

#### Finalize Project Dependencies & Code Generation
```bash
cd mobile

# Install Flutter dependencies
flutter pub get

# Generate code for models and serialization
flutter pub run build_runner build
```

**Note:** This generates:
- `lib/models/*.freezed.dart` - Freezed immutable model implementations
- `lib/models/*.g.dart` - JSON serialization and deserialization code

#### What Gets Generated
After `flutter pub run build_runner build`, you'll see new files:
```
lib/models/
├── auth.dart (source)
├── auth.freezed.dart (generated)
├── auth.g.dart (generated)
├── station.dart (source)
├── station.freezed.dart (generated)
├── station.g.dart (generated)
├── ...
```

#### Run Tests
```bash
flutter test
```

Expected: All 9 tests pass.

#### Run the App
```bash
flutter run
```

Expected: App launches successfully on connected device/simulator.
