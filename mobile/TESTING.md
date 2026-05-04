# Flutter Testing Strategy

This document defines the testing approach for the mobile app, including test layers, commands, and success criteria.

---

## Testing Philosophy

- **Fast feedback:** Unit tests run in <1s, widget tests in <5s
- **Realistic:** Use real models and contract shapes (from backend)
- **Focused:** Each test has one clear purpose
- **Layered:** Unit (services) → Widget (screens) → Integration (full flow)

---

## Test Layers

### 1. Unit Tests

**Scope:** Service logic, independent of UI or platform.

**Examples:**
- `PlaybackService` emits correct state on socket events
- `SocketConnectionManager` reconnects with exponential backoff
- `AuthBootstrapService` restores JWT from secure storage

**Command:**
```bash
cd mobile
flutter test test/services/ --verbose
```

**Current Status:** ✅ All passing (13/13 total)

### 2. Widget Tests

**Scope:** UI screens render correctly and respond to user interactions.

**Examples:**
- StationsListScreen shows empty state before stations load
- PlaybackScreen displays track name, artists, artwork
- CreateStationScreen form submission calls API
- OnboardingScreen handles starter generation success/failure/skip
- PostLoginGate routes first-time vs returning users correctly
- Station detail "Play Station" navigation reaches playback route

**Command:**
```bash
cd mobile
flutter test test/screens/ --verbose
```

**Current Status:** ✅ Passing

### 3. Integration Tests

**Scope:** Full user flows with real backend (during staging/production).

**Examples:**
- User logs in → stations load → real-time playback works
- Disconnect/reconnect → playback resumes without manual repair
- Station creation → new station appears in list

**Command:** (Requires real backend or staging server)
```bash
cd mobile
flutter drive --target=integration_test/app_flow_test.dart
```

**Status:** ⏳ Pending real device testing

---

## Running Tests

### All Tests
```bash
cd mobile
flutter test --verbose
```

### Specific Test File
```bash
flutter test test/services/playback_service_test.dart --verbose
```

### With Coverage
```bash
dart pub global activate coverage
flutter test --coverage
lcov --list coverage/lcov.info  # View coverage report
```

### Docker (Recommended for CI/CD)
```bash
docker run --rm -v $(pwd)/mobile:/app -w /app \
  ghcr.io/cirruslabs/flutter:3.38.4 \
  sh -c "flutter pub get && flutter test --verbose"
```

Feature-focused Docker checks used in this increment:
```bash
docker run --rm -v $(pwd)/mobile:/app -w /app \
  ghcr.io/cirruslabs/flutter:3.38.4 \
  sh -c "flutter pub get && flutter test test/screens/onboarding_screen_test.dart test/screens/post_login_gate_screen_test.dart test/screens/station_detail_playback_navigation_test.dart test/config/router_decision_test.dart --verbose"
```

---

## Test Organization

```
mobile/test/
├── unit/
│   ├── services/
│   │   ├── playback_service_test.dart
│   │   ├── socket_connection_manager_test.dart
│   │   └── auth_bootstrap_service_test.dart
│   ├── models/
│   │   └── playback_test.dart
│   └── utils/
│       └── crypto_test.dart
├── widget/
│   ├── screens/
│   │   ├── login_screen_test.dart
│   │   ├── stations_list_test.dart
│   │   ├── playback_screen_test.dart
│   │   └── create_station_test.dart
│   └── widgets/
│       ├── connection_status_test.dart
│       └── auth_guard_test.dart
├── contract/
│   └── backend_contract_test.dart  # Validate API shapes
└── integration_test/
    └── app_flow_test.dart  # E2E flows (local or staging)
```

---

## Mocking Strategy

### Services (Unit Tests)
Mock external dependencies:
```dart
final mockApiClient = MockApiClient();
final mockSocketManager = MockSocketConnectionManager();
final mockPlaybackService = MockPlaybackService();
```

### Screens (Widget Tests)
Provide mocked Riverpod providers:
```dart
final container = ProviderContainer(
  overrides: [
    playbackServiceProvider.overrideWithValue(mockPlaybackService),
    stationsServiceProvider.overrideWithValue(mockStationsService),
  ],
);
```

### Backend Contracts (Contract Tests)
Use real response shapes from backend:
```dart
// Test validates: API responses match expected schema
final response = {'sessionId': '...', 'reconnectToken': '...', ...};
expect(response, hasKeys(['sessionId', 'reconnectToken']));
```

---

## Success Criteria

### Coverage Targets
- **Services:** 85%+ (core business logic)
- **Screens:** 70%+ (UI integration)
- **Utilities:** 90%+ (helpers, crypto, utils)
- **Overall:** 75%+

### Test Execution
- All unit tests: <30s
- All widget tests: <60s
- No flaky tests (tests must pass 100% of time)
- Tests run in CI/CD on every PR

### Validation Gates
- ✅ `flutter analyze` produces 0 errors
- ✅ All tests pass locally
- ✅ Coverage meets targets
- ✅ No platform-specific failures (iOS + Android)

---

## Known Issues & Workarounds

### Flutter Docker Test Compilation

**Issue:** Flutter 3.41.5 (`:stable` tag) has SDK internal bugs in `star_border.dart` and `matrix_utils.dart` during test compilation.

**Workaround:** Use `ghcr.io/cirruslabs/flutter:3.38.4` (known-good stable release).

**Also:** Transitive dependency `source_span` pinned to `1.10.1` in `pubspec.yaml`.

---

## Future Test Enhancements

- [ ] E2E tests on real iOS/Android devices
- [ ] Performance profiling tests (jank, memory)
- [ ] Accessibility tests (screen reader, contrast)
- [ ] Visual regression tests (key screens)
- [ ] Load testing (simulate 1000+ users)

---

## References

- [flutter.dev/testing](https://flutter.dev/docs/testing)
- Riverpod testing: [riverpod.dev/docs/essentials/testing](https://riverpod.dev/docs/essentials/testing)
- `mobile/pubspec.yaml` - Test dependencies
- `mobile/test/services/playback_service_test.dart` - Example unit test
- `mobile/test/screens/screens_test.dart` - Example widget tests
