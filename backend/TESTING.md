# Testing Guide

Complete testing strategy, patterns, and commands for the WannaBeats backend.

**Current Status:** 323 passing unit tests and 371 passing integration tests.

---

## Overview

### Test Structure

```
backend/test/
├── unit/
│   ├── adapters/              (Mock external services)
│   │   ├── SpotifyAdapter.test.ts
│   │   ├── ClaudeLLMAdapter.test.ts
│   │   ├── ElevenLabsVoiceAdapter.test.ts
│   │   ├── LocalStackStorageAdapter.test.ts
│   │   ├── RedisCacheAdapter.test.ts
│   │   └── AnalyticsAdapter.test.ts
│   ├── services/              (Business logic, mocked deps)
│   │   ├── RecommendationEngine.test.ts
│   │   ├── StationGenerationService.test.ts
│   │   ├── LLMService.test.ts
│   │   ├── TopicalContextService.test.ts
│   │   ├── VoiceService.test.ts
│   │   └── SessionManager.test.ts
│   ├── api/                   (Route handlers, mocked services)
│   │   └── auth.test.ts
│   ├── middleware/            (Auth, rate limiting)
│   │   ├── auth.test.ts
│   │   ├── rateLimit.test.ts
│   │   └── validation.test.ts
│   ├── jobs/                  (Background job logic)
│   │   ├── PlaylistGenerationJob.test.ts
│   │   └── JobQueueManager.test.ts
│   ├── utils/                 (Crypto, helpers)
│   │   ├── crypto.test.ts
│   │   └── kmsCrypto.test.ts
│   └── websocket/             (Real-time connection logic)
│       └── SocketManager.test.ts
│
├── integration/               (Real DB, cache, external services)
│   ├── setup.ts              (Docker Compose + Prisma migration)
│   ├── reflect-metadata-setup.ts  (TypeDI + decorators)
│   ├── api/                  (Real API + DB tests)
│   │   ├── auth-login-callback.integration.test.ts
│   │   ├── auth-refresh-logout.integration.test.ts
│   │   ├── stations.integration.test.ts
│   │   ├── stations-generate-starters.integration.test.ts
│   │   ├── hosts.integration.test.ts
│   │   └── user.integration.test.ts
│   └── services/             (Real service + mock external)
│       ├── LLMService.integration.test.ts
│       ├── RecommendationEngine.integration.test.ts
│       └── VoiceService.integration.test.ts
│
├── README.md                 (This file, moved from root)
└── integration/
    └── README.md             (Merged into this file)
```

### Test Coverage Summary

| Category | Count | Status |
|----------|-------|--------|
| **Unit Tests** | 323 passing (latest run) | ✅ Validated |
| Adapter tests | 94 specs | ✅ Complete |
| Service tests | 80+ specs | ✅ Complete |
| API/Middleware tests | 20+ specs | ✅ Complete |
| Job tests | 42 specs | ✅ Complete |
| WebSocket tests | 50 specs | ✅ Complete |
| Utils tests | 5 specs | ✅ Complete |
| **Integration Tests** | 371 passing (latest run) | ✅ Validated |
| API integration | 30 specs | ⏳ Framework ready |
| Service integration | 20 specs | ⏳ Framework ready |
| **Total** | **See latest run output** | ✅ Unit suite passing |

---

### Running Tests

#### All Tests
```bash
npm test
```

#### Watch Mode (auto-rerun on changes)
```bash
npm run test:watch
```

#### Specific Test File
```bash
npm test -- test/unit/services/RecommendationEngine.test.ts
```

#### With UI
```bash
npm run test:ui
```

#### Integration Tests
Integration tests use real PostgreSQL and Redis instances with mocked external APIs.

**Start services first:**
```bash
docker-compose up -d db redis
```

**Run all integration tests:**
```bash
npm run test:integration
```

**Run with watch mode:**
```bash
npm run test:integration:watch
```

**Run specific test file:**
```bash
npm run test:integration -- test/integration/services/RecommendationEngine.integration.test.ts
```

**Run with verbose output:**
```bash
npm run test:integration -- --reporter=verbose
```

#### Unit Tests
Unit tests use mocked dependencies to test individual services in isolation.

### Test Files
- **Unit:** RecommendationEngine.test.ts, LLMService.test.ts, VoiceService.test.ts, etc.
- **Integration:** RecommendationEngine.integration.test.ts, LLMService.integration.test.ts, VoiceService.integration.test.ts, stations.integration.test.ts

### Setup for Integration Tests
Integration tests require:
- PostgreSQL 15 running on `localhost:5432` (via docker-compose)
- Redis 7 running on `localhost:6379` (via docker-compose)
- `.env.test` file with test credentials (created automatically)

### What's Tested
- **RecommendationEngine:** Playlist generation with hybrid scoring, mood-based filtering
- **LLMService:** Commentary generation and caching
- **VoiceService:** Voice synthesis, S3 upload, presigned URLs
- **API:** Stations endpoints (CRUD, follow/unfollow)
npm run test -- --ui          # Opens http://localhost:51204/__vitest__/
```

### Unit Tests (Fast)

```bash
# Run only unit tests
npm run test -- test/unit

# Run specific unit test
npm run test -- test/unit/services/RecommendationEngine.test.ts

# Watch mode (re-runs on file change)
npm run test:watch
```

### Monetization Foundation Checks

Current implemented surface is additive response-contract behavior.

```bash
# Auth route safety
npm run test -- test/unit/api/auth.test.ts --run
```

Recommended next tests for follow-up increments:
- Unit tests for `src/domain/monetization.ts` policy resolution matrix.
- Route tests asserting `monetization.tier` and `monetization.adPolicy` payload shape in `/api/v1/auth/callback`, `/api/v1/auth/me`, `/api/v1/user/profile`, `/api/v1/user/preferences`.

### Starter Generation Coverage

Implemented coverage for first-run starter stations:
- Unit: `test/unit/services/StationGenerationService.test.ts`
- Integration: `test/integration/api/stations-generate-starters.integration.test.ts`
- Integration assertions include: authenticated creation path, existing-station short-circuit, idempotent retry behavior, validation failures, and error-path handling.

### Integration Tests (Requires Docker)

```bash
# Start local services first
docker-compose up -d postgres redis localstack

# Run integration tests
npm run test:integration

# Run specific integration test
npm run test:integration -- auth-login-callback.integration.test.ts

# Keep Docker running between test runs
docker-compose logs -f
```

### Coverage Report

```bash
# Generate coverage report
npm run test -- --coverage

# Coverage output in coverage/ directory
open coverage/index.html
```

---

## Test Patterns

### Unit Test Template

```typescript
import { describe, it, expect, beforeEach, vi } from 'vitest'
import { RecommendationEngine } from '../../../src/services/RecommendationEngine'
import type { SpotifyPort } from '../../../src/domain/ports/SpotifyPort'

describe('RecommendationEngine', () => {
  let engine: RecommendationEngine
  let mockSpotify: SpotifyPort

  beforeEach(() => {
    // Mock external dependencies
    mockSpotify = {
      getRecommendations: vi.fn().mockResolvedValue([...]),
      getUserTopTracks: vi.fn().mockResolvedValue([...]),
    }
    
    // Create service with mocked deps
    engine = new RecommendationEngine(
      mockSpotify,
      mockCache,
      mockAnalytics,
    )
  })

  it('should score tracks with hybrid algorithm', async () => {
    const result = await engine.generatePlaylist(userId, stationId, limit)
    
    expect(result).toHaveLength(limit)
    expect(result[0].score).toBeGreaterThan(result[1].score)  // Ordered
    expect(mockSpotify.getRecommendations).toHaveBeenCalled()
  })
})
```

### Mocking Patterns

#### Mock External Service
```typescript
const mockSpotify = {
  getRecommendations: vi.fn().mockResolvedValue([
    { id: '1', name: 'Song 1', energy: 0.8, valence: 0.7 },
  ]),
}
```

#### Mock Cache
```typescript
const mockCache = {
  get: vi.fn().mockResolvedValue(null),           // Cache miss
  set: vi.fn().mockResolvedValue(true),
  delete: vi.fn().mockResolvedValue(true),
}
```

#### Mock Socket.io Socket
```typescript
const mockSocket = {
  id: 'socket-1',
  emit: vi.fn(),
  on: vi.fn(),
  join: vi.fn(),
  leave: vi.fn(),
  disconnect: vi.fn(),
}
```

### Integration Test Template

```typescript
import { describe, it, expect, beforeAll, afterAll } from 'vitest'
import { PrismaClient } from '@prisma/client'
import Redis from 'ioredis'
import { request } from 'supertest'
import app from '../../../src/main'

describe('Auth Endpoints (Integration)', () => {
  let prisma: PrismaClient
  let redis: Redis

  beforeAll(async () => {
    // Connect to test database
    prisma = new PrismaClient({
      datasources: { database: { url: process.env.DATABASE_URL_TEST } }
    })
    await prisma.$connect()
    
    // Connect to test Redis
    redis = new Redis(process.env.REDIS_URL_TEST)
    
    // Run migrations
    await prisma.$executeRawUnsafe('TRUNCATE TABLE "User" CASCADE')
  })

  afterAll(async () => {
    await prisma.$disconnect()
    redis.disconnect()
  })

  it('POST /auth/login should return Spotify OAuth URL', async () => {
    const response = await request(app)
      .get('/api/v1/auth/login')
      .query({ redirect_uri: 'app://callback' })
    
    expect(response.status).toBe(302)
    expect(response.headers.location).toContain('spotify.com/authorize')
  })
})
```

---

## Key Test Areas

### 1. Recommendation Engine Scoring

**File:** `test/unit/services/RecommendationEngine.test.ts`

**What's tested:**
- Hybrid scoring formula (content 25% + collaborative 25% + mood 20% + context 15% + diversity 15%)
- Content-based: Genre affinity, artist similarity, audio feature matching
- Collaborative filtering: User similarity clustering
- Mood matching: Energy/valence mapping from user mood
- Time-of-day context: Morning upbeat boost, night chill boost
- Diversity penalty: Prevents track repetition
- Cache efficiency: User vectors cached 24h, playlists cached 1h

**Example test:**
```typescript
it('should apply mood boost to track energy matching', () => {
  const moodScore = engine.calculateMoodScore(
    { energy: 0.8, valence: 0.7 },  // Track features
    'energetic'                       // User mood
  )
  expect(moodScore).toBeGreaterThan(0.5)  // Should be positive for energetic Songs
})
```

### 2. LLM Service Rate Limiting

**File:** `test/unit/services/LLMService.test.ts`

**What's tested:**
- Rate limiting: 500 requests/hour per user (enforced via in-memory counter)
- Cache hit/miss: Hash(fromSong, toSong, host, mood) lookup
- Fallback to template when rate-limited
- Token counting for cost tracking
- Prompt engineering: Personality context, previous/next song names

**Example test:**
```typescript
it('should fallback to template when rate limit exceeded', async () => {
  // Exhaust quota
  for (let i = 0; i < 500; i++) {
    await llmService.generateDialogue(...)
  }
  
  // Next request should return template
  const result = await llmService.generateDialogue(...)
  expect(result).toBe(templates.getDefault(...))
})
```

### 3. Voice Service Synthesis & Storage

**File:** `test/unit/services/VoiceService.test.ts`

**What's tested:**
- TTS synthesis via ElevenLabs API
- S3 upload with metadata (ttl, host_id, content_hash)
- CloudFront presigned URL generation (7-day expiry)
- Cache before synthesis (Redis lookup)
- Character usage tracking for billing

**Example test:**
```typescript
it('should cache voice audio to avoid re-synthesis', async () => {
  const audio1 = await voiceService.synthesizeCommentary(hostId, text, stationId)
  const audio2 = await voiceService.synthesizeCommentary(hostId, text, stationId)
  
  expect(audio1).toEqual(audio2)  // Same URL (from cache)
  expect(mockElevenLabs.synthesize).toHaveBeenCalledTimes(1)  // Only called once
})
```

### 4. Job Queue & Retry Logic

**File:** `test/unit/jobs/JobQueueManager.test.ts`

**What's tested:**
- Job scheduling (cron expressions: "0 3 * * *" for daily 3 AM UTC)
- Retry logic: Exponential backoff (2s → 4s → 8s, max 3 retries)
- Dead-letter queue (for jobs that fail after retries)
- Job completion callbacks
- Concurrent job execution

**Example test:**
```typescript
it('should retry failed job with exponential backoff', async () => {
  await jobQueue.enqueueJob('playlist-generation', data)
  
  // Simulate failure, expect retry with delay
  await expect(job.retry()).resolves.toBeDefined()
  expect(job.attemptsMade).toBe(2)
  expect(job.nextRetryTimestamp).toBeGreaterThan(Date.now() + 2000)
})
```

### 5. WebSocket Real-time Transitions

**Files:** `test/unit/websocket/SocketManager.test.ts`, `test/unit/websocket/SocketManager.runtime.test.ts`

**What's tested:**
- Connection lifecycle (connect, authenticate, disconnect)
- Event broadcasting (host:changed, track:upcoming, playlist:updated)
- Reconnection logic with tokens
- Heartbeat + timeout handling
- Per-station namespacing
- Runtime transition scheduling from real track duration + current playback position
- `session:established` bootstrap behavior when host/track must be initialized
- `track:upcoming` payload metadata population (name/artists/duration/image)
- Upcoming-track resolution from station playlist order (and no-op behavior when unavailable)
- WebSocket payload enrichment assertions for playable track URLs
- Commentary transition fallback assertions when LLM/TTS fails

**Example test:**
```typescript
it('should emit host:changed 5s before track end', async () => {
  const socket = mockSocket()
  const scheduler = new SocketManager()
  
  scheduler.scheduleHostTransition(userId, stationId, socket, { endTimeMs: 5000 })
  
  jest.advanceTimersByTime(5000 - 5 * 1000)  // T-5s
  expect(socket.emit).toHaveBeenCalledWith('host:changed', expect.any(Object))
})
```

---

## Setup Instructions

### Prerequisites

```bash
# Node 20 LTS
node --version          # v20.x.x

# Docker (for integration tests)
docker --version        # 24.0+
docker-compose --version  # 2.0+

# Environment
cp .env.example .env
```

### Local Database Setup

```bash
# Start Docker services
docker-compose up -d

# Run Prisma migrations
npx prisma migrate deploy

# Seed with test data (optional)
npx prisma db seed

# Check schema applied
docker exec wannabeats-postgres psql -U postgres -d wannabeats_test -c "\dt"
```

### Running Integration Tests

```bash
# 1. Start services in background
docker-compose up -d

# 2. Run integration tests
npm run test:integration

# 3. Watch logs
docker-compose logs -f

# 4. Stop services when done
docker-compose down
```

### CI/CD Testing

```bash
# GitHub Actions runs this:
npm run test -- run           # Unit tests
npm run test:integration      # Integration tests (requires docker)

# Coverage must be > 80%
npm run test -- --coverage
```

---

## Common Issues & Solutions

### Issue: "Cannot find module" in tests

**Cause:** TypeScript path aliases not resolved  
**Solution:**
```typescript
// vitest.config.ts
resolve: {
  alias: {
    '@': fileURLToPath(new URL('./src', import.meta.url))
  }
}
```

### Issue: Tests hanging (timeout)

**Cause:** Unclosed connections (Prisma, Redis, Socket.io)  
**Solution:** Always clean up in `afterEach()` or `afterAll()`
```typescript
afterAll(() => {
  prisma.$disconnect()
  redis.disconnect()
  io.close()
})
```

### Issue: Random test failures (flaky tests)

**Cause:** Timing-dependent tests, unresolved promises  
**Solution:** Use `vi.useFakeTimers()` for deterministic time
```typescript
beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  vi.runAllTimersAsync()
  vi.useRealTimers()
})
```

### Issue: Vitest cannot load reflect-metadata

**Cause:** TypeDI requires reflect-metadata but not imported in test  
**Solution:** Add to `vitest.config.ts`
```typescript
setupFiles: ['./test/integration/reflect-metadata-setup.ts']
```

---

## Best Practices

### ✅ Do

- **Test behavior, not implementation:** Test "generates playlist with 20 tracks sorted by score", not "calls getRecommendations 5 times"
- **Use descriptive names:** `it('should score tracks higher when genre matches user preference')`
- **Mock external boundaries:** Mock Spotify API, don't call real API in tests
- **Test edge cases:** Empty arrays, null values, rate limits, timeouts
- **Keep tests independent:** One test shouldn't depend on another's data
- **Use beforeEach for setup:** Initialize mocks + services before each test

### ❌ Don't

- **Don't test 3rd-party code:** No need to test that Spotify API returns valid JSON (assume it does)
- **Don't hardcode timestamps:** Use `vi.setSystemTime()` for time-dependent tests
- **Don't ignore test failures:** Always investigate flaky tests (likely race condition)
- **Don't abuse `any` types:** Use typed mocks (helps catch bugs)
- **Don't test private methods:** Test public API only

---

## Coverage Goals

| Module | Current | Target | Notes |
|--------|---------|--------|-------|
| Services | 90%+ | 90%+ | Core business logic |
| Adapters | 85%+ | 85%+ | External service boundaries |
| Routes | 75%+ | 80%+ | HTTP endpoints (harder to test) |
| Middleware | 80%+ | 80%+ | Auth, rate limiting |
| Jobs | 80%+ | 80%+ | Background jobs |
| **Overall** | **85%** | **85%+** | Current target |

---

## Continuous Integration

Tests run automatically on:
- **Every PR:** `npm run test -- run` (unit tests must pass)
- **Merge to develop:** Integration tests also run
- **Merge to main:** Full suite + coverage report

See `.github/workflows/test.yml` for CI configuration (⏳ to be created).

