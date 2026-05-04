# Mobile Architecture Decisions

This document records key technical choices for the Flutter mobile app and their rationale.

---

## 0. Flutter Mobile-First Architecture: Session Continuity, Realtime Resilience, Native Audio

**Status:** ✅ Approved & Implemented  
**Category:** Frontend Architecture

### Decision
Flutter is the primary mobile client. App architecture prioritizes mobile-first lifecycle, recovery, and media expectations — not web-first parity.

### Context
- Product is fundamentally a mobile listening experience
- Backend supports WebSocket, reconnection tokens, session recovery, real-time host transitions
- Flutter enables iOS/Android code sharing while supporting native behavior (background audio, lock-screen controls, interruption handling)

### Implementation

**Four foundation phases completed:**

1. **Phase 1: Session Continuity**
   - App bootstrap checks secure storage on launch, restores JWT silently
   - `AuthGuard` wrapper widget protects routes based on auth state
   - Smart splash screen shows only if bootstrap takes >500ms
   - Returning users never see login on normal app reopen

2. **Phase 2: Realtime Stability**
   - App-level `SocketConnectionManager` orchestrates lifecycle independently from UI
   - Exponential backoff reconnection: 500ms → 30s max with 1.5x multiplier
   - Separate connection state (`SocketConnectionState`) from playback state
   - Connection status UI shows reconnection attempts and retry countdown

3. **Phase 3: Mobile Audio Experience**
   - Background session via `audio_session` package
   - Lock-screen controls via `just_audio_background`
   - Interruption handling: calls, headphone unplug, audio focus loss
   - Intentional track/commentary transitions (pause track before commentary)

4. **Phase 4: Product UX Upgrade**
   - Track metadata surfaced in UI (name, artists, artwork)
   - Station creation flow with host selection
   - Polished empty states and error UX
   - All state mutations use Freezed `maybeMap`+`copyWith` pattern

### Consequences

**Positive:**
- ✅ Returning users never see login on normal app reopen (session continuity)
- ✅ Playback resilience: temporary disconnects don't force full restart
- ✅ Native media controls and background playback behave like first-class radio app
- ✅ Product UI communicates value without developer artifacts
- ✅ Freezed + `maybeMap`+`copyWith` prevents fragile positional parameter counts
- ✅ All 13 tests passing, 0 analyze errors

**Negative:**
- ⚠️ Web support deferred (would require separate React implementation)
- ⚠️ Platform-specific audio/lifecycle configuration required
- ⚠️ Test infrastructure tied to Flutter ecosystem

### Success Criteria

- ✅ Returning users do not see login on normal app reopen
- ✅ Socket reconnect and playback recovery work without manual repair
- ✅ Audio behaves correctly in background and lock screen
- ✅ Playback UI shows real product information (track name, artists, host name)
- ✅ Empty, loading, and failure states are intentional
- ✅ Core listening flow reliable under mobile interruptions
- ✅ 13/13 tests passing, static analysis clean

### References
- `mobile/lib/services/auth_bootstrap_service.dart` - Auth restore on launch
- `mobile/lib/services/socket_connection_manager.dart` - Realtime lifecycle
- `mobile/lib/services/audio_session_manager.dart` - Audio interruption handling
- `mobile/lib/screens/playback/playback_screen.dart` - Polished UI
- `mobile/lib/models/playback.dart` - Track metadata fields

---

## 1. State Management: Riverpod + Freezed

**Status:** ✅ Approved & Implemented  
**Category:** Architecture

### Decision
Use **Riverpod 2.6.1** with **Freezed 2.5.8** for state management and model generation.

### Context
- Need reactive state with minimal boilerplate
- Multiple services with independent providers (auth, socket, playback, stations)
- Model changes should not break all state update code
- Code generation keeps type safety strong

### Consequences
**Positive:**
- ✅ Providers are simple, testable singletons
- ✅ Freezed generates immutable models + copyWith automatically
- ✅ `maybeMap` + `copyWith` pattern prevents positional parameter fragility
- ✅ Hot reload works seamlessly
- ✅ Excellent ecosystem (go_router integration, async providers)

**Negative:**
- ⚠️ Build runner adds ~30s to codegen step
- ⚠️ Requires `.freezed.dart` / `.g.dart` files (noisy git diffs)
- ⚠️ Learning curve for team unfamiliar with Riverpod

### References
- `mobile/pubspec.yaml` - Dependency versions
- `mobile/lib/models/` - Freezed models
- `mobile/lib/services/` - StateNotifier services

---

## 2. HTTP Client: Dio + JWT Refresh

**Status:** ✅ Approved & Implemented  
**Category:** Architecture

### Decision
Use **Dio 5.x** with custom JWT refresh interceptor for API communication.

### Context
- Need automatic token refresh on 401
- Must handle concurrent requests during token refresh
- Prefer interceptor pattern over manual refresh in every screen

### Consequences
**Positive:**
- ✅ Interceptor handles 401 transparently
- ✅ Concurrent requests queued during refresh (no double-refresh)
- ✅ Fallback to login on refresh failure

**Negative:**
- ⚠️ Interceptor ordering matters (can be tricky to debug)

### References
- `mobile/lib/services/api_client.dart` - JWT refresh logic

---

## 3. Real-time Communication: Socket.io-client with Exponential Backoff

**Status:** ✅ Approved & Implemented  
**Category:** Architecture

### Decision
Use **socket.io-client** with app-level lifecycle management and exponential backoff reconnection.

### Context
- Backend uses Socket.io for WebSocket events
- Mobile app needs resilient reconnection on network interruptions
- Reconnection should not interfere with UI rendering

### Consequences
**Positive:**
- ✅ Built-in reconnection logic
- ✅ Separate connection state from playback state
- ✅ Exponential backoff visible to users (countdown UI)

**Negative:**
- ⚠️ Requires manual lifecycle management (not automatic)
- ⚠️ Connection state adds another state machine to track

### References
- `mobile/lib/services/socket_connection_manager.dart`
- `mobile/lib/models/socket_connection.dart`

---

## 4. Audio Playback: just_audio + Native Metadata Publishing

**Status:** ✅ Approved & Implemented  
**Category:** Architecture

### Decision
Use **just_audio 0.9.44** + **just_audio_background** for playback with native media controls.

### Context
- Backend provides track URLs via Spotify
- Need lock-screen controls and background playback
- Must handle audio interruptions (calls, headphone unplug)

### Consequences
**Positive:**
- ✅ Rich media metadata integration (title, artist, artwork)
- ✅ Lock-screen controls work automatically
- ✅ Background playback continues seamlessly

**Negative:**
- ⚠️ Android permissions require user consent
- ⚠️ Each platform requires native code for interruption handling

### References
- `mobile/lib/services/audio_session_manager.dart`
- `mobile/lib/services/playback_service.dart`

---

## 5. Testing Strategy: Unit + Widget + Integration

**Status:** ✅ Partial Implementation (See [mobile/TESTING.md](TESTING.md))  
**Category:** Quality

### Decision
Test layers: unit (services), widget (screens), integration (E2E flows).

### Context
- Need fast feedback loop (unit tests in <1s)
- Must verify UI behavior (widget tests)
- End-to-end validation requires real backend (integration tests)

### Current Coverage
- ✅ Unit: 13/13 tests passing (playback, socket, auth)
- ✅ Widget: Screen rendering tests
- ✅ Contract: API response shape validation
- ⏳ Integration: Real backend + emulator (requires device)

### References
- `mobile/test/` - All test files
- [mobile/TESTING.md](TESTING.md) - Detailed test strategy

---

## 6. Dependency Override: source_span 1.10.1

**Status:** ✅ Approved & Implemented  
**Category:** Dependency Management

### Decision
Pin `source_span: "1.10.1"` in `dependency_overrides` due to transitive upstream incompatibility.

### Context
- `source_span 1.10.2` (published Feb 5, 2026) broke `string_scanner 1.4.1` and `boolean_selector 2.1.2`
- Local tests and Docker builds both require this pin

### Consequences
**Positive:**
- ✅ Stabilizes test infrastructure
- ✅ Allows builds to complete

**Negative:**
- ⚠️ Temporary workaround (removes when upstream packages update)
- ⚠️ Must be tracked for future cleanup

### References
- `mobile/pubspec.yaml` - dependency_overrides section

---

## 7. First-Run Starter Onboarding Gate

**Status:** ✅ Approved & Implemented
**Category:** Product Flow

### Decision
After successful auth, route users through a post-login gate: first-time users go to onboarding that triggers starter station generation once; returning users go directly to stations.

### Context
- Manual station creation alone added first-session friction.
- OAuth callback should stay fast and avoid hidden synchronous generation work.
- Playback should remain explicit user action in MVP (no forced auto-play).

### Consequences
**Positive:**
- ✅ Faster time-to-first-play for new users
- ✅ Deterministic flow: generation runs once with retry/skip fallback
- ✅ Returning users avoid onboarding churn

**Negative:**
- ⚠️ Adds one post-login routing state to maintain/test
- ⚠️ Onboarding failure still requires fallback UX paths

### References
- `mobile/lib/screens/auth/post_login_gate_screen.dart`
- `mobile/lib/screens/auth/onboarding_screen.dart`
- `mobile/lib/config/router.dart`
