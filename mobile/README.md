# WannaBeats Mobile App

AI-powered radio platform with real-time host commentary, built with Flutter.

⚠️ **IMPORTANT: Flutter on this machine runs in Docker.** See [FLUTTER_SETUP.md](FLUTTER_SETUP.md) for required setup. Do not try to run `flutter` directly on the host—use the Docker container commands provided.

## Quick Start

### Prerequisites
- Docker (for Flutter build/test environment)
- Dart SDK 3.2+ (optional, for local editing only)
- iOS 12.0+ or Android API 21+ (for device deployment)

### Development Setup

**First, read [FLUTTER_SETUP.md](FLUTTER_SETUP.md) for environment-specific instructions.**

For local macOS < 14.0, use Docker for all Flutter operations:

```bash
# Build code in Docker container
HOST_UID=$(id -u) && HOST_GID=$(id -g) && docker run --rm --user root \
  -e HOME=/root -e FLUTTER_APP_ENV=dev \
  -v "$PWD":/workspace -w /workspace/mobile \
  ghcr.io/cirruslabs/flutter:stable \
  bash -lc "git config --global --add safe.directory /sdks/flutter && \
            flutter pub get && \
            flutter pub run build_runner build --delete-conflicting-outputs && \
            chown -R ${HOST_UID}:${HOST_GID} /workspace/mobile"
```

## Run Locally

### Backend

Start the backend first in a separate terminal:

```bash
cd backend
docker-compose up -d postgres redis
npm run dev
```

Health check:

```bash
curl http://localhost:3000/api/v1/health
```

### Mobile App on Simulator

From the Flutter project root:

```bash
cd mobile
export FLUTTER_APP_ENV=dev
flutter pub get
flutter run -d iPhone
```

For Android emulator:

```bash
cd mobile
export FLUTTER_APP_ENV=dev
flutter pub get
flutter run -d emulator-5554
```

Notes:
- iOS simulator uses `localhost:3000`
- Android emulator is auto-mapped to `10.0.2.2:3000`

### Web App in Browser (Docker)

Build using Docker container (required on macOS < 14.0):

```bash
cd mobile
export FLUTTER_APP_ENV=dev

HOST_UID=$(id -u) && HOST_GID=$(id -g) && docker run --rm --user root \
  -e HOME=/root -e FLUTTER_APP_ENV=dev \
  -v "$PWD":/workspace -w /workspace/mobile \
  ghcr.io/cirruslabs/flutter:stable \
  bash -lc "git config --global --add safe.directory /sdks/flutter && \
            flutter pub get && \
            flutter build web --release && \
            chown -R ${HOST_UID}:${HOST_GID} /workspace/mobile"

# Then serve locally from host
cd build/web
python3 -m http.server 5000
```

Open: `http://localhost:5000`

For older macOS machines where Flutter CLI is blocked locally, use Docker for the build step and still open the app in your browser from the host:

```bash
cd /Users/daniel/dev/wannabeats
HOST_UID=$(id -u) && HOST_GID=$(id -g) && docker run --rm --user root -e HOME=/root -e FLUTTER_APP_ENV=dev -v "$PWD":/workspace -w /workspace/mobile ghcr.io/cirruslabs/flutter:stable bash -lc "git config --global --add safe.directory /sdks/flutter && flutter pub get && flutter build web --release && chown -R ${HOST_UID}:${HOST_GID} /workspace/mobile"
cd mobile/build/web
python3 -m http.server 5000
```

Web-specific notes:
- Browser dev flow uses `localhost:3000` for the backend API
- The OAuth callback page is [mobile/web/callback.html](web/callback.html)
- If using Spotify auth in browser, ensure your Spotify app allows the web callback origin you are serving from

## Layout

- `mobile/` is the Flutter project root for the repository.
- `web/` is the Flutter web target for the same app, not a separate customer-facing frontend project.
- If the repo later adds multiple client apps, the right pattern would be `apps/mobile/` and `apps/web/`. With one Flutter app today, nesting under `mobile/wannabeats_mobile/` adds noise without adding structure.

### Platform-Specific Setup

#### iOS
```bash
cd ios
pod install
cd ..
flutter run
```

#### Android
- Ensure Android SDK API 21+ is installed
- Configure emulator or connect physical device
- Run: `flutter run`

## Documentation

All mobile documentation lives in this folder:

| File | Purpose |
|------|---------|
| **FLUTTER_SETUP.md** | Setup checklist + quick reference |
| **FLUTTER_SETUP.md** | Full Flutter install, environment, code generation |
| **ARCHITECTURE.md** | Design decisions for mobile app (Riverpod, Freezed, Socket.io, etc.) |
| **TESTING.md** | Test strategy, commands, layers (unit, widget, integration) |

---

## Project Structure

```
lib/
├── config/          # Configuration (environment, routing, app config)
├── models/          # Data models (freezed, serializable)
├── services/        # Business logic (API, auth, socket, playback)
├── screens/
│   ├── auth/        # Authentication flow (login, redirect)
│   ├── stations/    # Stations list, creation, detail
│   └── playback/    # Real-time playback with WebSocket
├── widgets/         # Shared UI components (splash, auth guard, connection status)
├── bootstrap/       # App initialization
├── main.dart        # Entry point
└── app.dart         # App configuration + lifecycle

test/
├── unit/            # Service logic tests
├── widget/          # Screen rendering tests
├── contract/        # Backend API contract validation
└── integration/     # E2E flows (require real backend)
```

---

## Key Features

**Phase 1: Session Continuity** ✅
- Auth bootstrap on launch (restores JWT from secure storage)
- Silent session restore (returning users skip login)
- Route guards for protected screens

**Phase 2: Realtime Stability** ✅
- App-level socket lifecycle orchestration
- Exponential backoff reconnection (500ms → 30s)
- Connection status UI with attempt counter

**Phase 3: Mobile Audio Experience** ✅
- Background audio session + lock-screen controls
- Audio interruption handling (calls, headphone unplug)
- Intentional track/commentary transitions

**Phase 4: Product UX Upgrade** ✅
- Human-readable metadata (track name, artists, artwork)
- Polished album art, host card, commentary banner
- Station creation with host selection
- Empty states with intentional UX

**Test Coverage:** 13/13 passing | Analysis: 0 errors

---

## Testing

### Run All Tests
```bash
cd mobile
flutter test --verbose
```

### Run Specific Layer
```bash
flutter test test/services/          # Unit tests only
flutter test test/screens/           # Widget tests only
flutter test test/contract/          # Backend contract validation
```

### Docker (CI/CD Environment)
```bash
docker run --rm -v $(pwd)/mobile:/app -w /app \
  ghcr.io/cirruslabs/flutter:3.38.4 \
  sh -c "flutter pub get && flutter test --verbose"
```

See [TESTING.md](TESTING.md) for detailed test strategy and coverage targets.

test/               # Unit and widget tests
integration_test/   # End-to-end flow tests
web/                # Flutter web host files (index.html, callback.html, manifest)
```

## Backend Integration

### API Base URLs

- **Dev:** `http://localhost:3000` (iOS: same | Android: `10.0.2.2:3000`)
- **Staging:** `https://staging-api.wannabeats.app`
- **Prod:** `https://api.wannabeats.app`

### WebSocket URLs
- **Dev:** `ws://localhost:3000`
- **Staging:** `wss://staging-api.wannabeats.app`
- **Prod:** `wss://api.wannabeats.app`

Configure in `.env.dev`, `.env.staging`, `.env.prod`

## Authentication Flow

1. **Login**: User taps "Login with Spotify" → `GET /api/v1/auth/login` → Opens WebView
2. **OAuth Callback**: Spotify redirects to app → `POST /api/v1/auth/callback` with code + state
3. **Token Storage**: JWT stored securely; refresh token server-side
4. **Auto-Refresh**: Calls `POST /api/v1/auth/refresh` on token expiry

See [backend contracts](../../backend/src/swagger/API.md) for exact payloads.

## Real-Time Features (WebSocket)

### Client → Server Events
- `join:station` - User joins station
- `playback:position` - Playback position update
- `playback:trackchange` - Track changed

### Server → Client Events
- `session:established` - Initial session state
- `host:changed` - Host transition with commentary
- `track:upcoming` - Upcoming track preview

## Running Tests

```bash
# Unit tests
flutter test test/services/

# Widget tests
flutter test test/screens/

# Integration tests
flutter drive --target=integration_test/app_flow_test.dart

# Coverage
flutter test --coverage
```

## Building for Release

```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
flutter build appbundle --release
```

## Code Quality

```bash
# Analyze code
flutter analyze

# Format code
dart format lib/ test/

# Run all checks
flutter pub run build_runner build  # Regenerate models
flutter analyze && dart format lib/
flutter test
```

## Key Dependencies

- **riverpod** - State management
- **go_router** - Navigation
- **socket_io_client** - WebSocket real-time events
- **flutter_secure_storage** - Secure JWT storage
- **flutter_web_auth_2** - Spotify OAuth
- **freezed** - Immutable models + serialization

## Troubleshooting

### Android emulator can't reach localhost
Use `10.0.2.2` instead of `localhost` for Android emulator (auto-configured in AppConfig)

### WebSocket connection fails on startup
Ensure backend is running on configured URL and socket service is initialized after auth

### Model generation fails
Run: `flutter pub run build_runner build --delete-conflicting-outputs`

## Future Work

- Media playback integration (just_audio)
- Advanced caching and offline support
- Push notifications
- Analytics integration
- Localization support
- Dark mode theming

## Architecture Notes

- **Feature-based** directory structure for scalability
- **Riverpod** for reactive state and testing
- **Freezed models** for type-safe serialization
- **Socket.io** for real-time host transitions
- **Secure storage** for auth tokens (Keychain on iOS, Keystore on Android)

## License

Proprietary - WannaBeats &copy; 2026

## Support

For issues or questions, see [backend documentation](../../backend/README.md)
