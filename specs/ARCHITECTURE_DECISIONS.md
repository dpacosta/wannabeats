# Architecture Decisions Record (ADR)

This document records key technical choices and their rationale. These decisions guide development and help AI agents understand the architecture's reasoning.

---

## 0. Monetization Policy Source: Server-Driven Hidden Contract

**Status:** ✅ Approved & Started
**Category:** Product Evolution / API Contract

### Decision
Use a **server-driven monetization context** contract in API responses, with hidden MVP defaults:
- `tier`: `FREE | PAID`
- `adPolicy`: `adsEnabled`, `maxAdsPerHour`, `policyVersion`, `effectiveFrom`

### Context
- MVP requires all users to remain ad-free while preparing for future tiered monetization.
- Frontend should be able to consume policy metadata without exposing tier UX yet.
- Avoid future breaking changes by introducing stable response fields now.

### Consequences
**Positive:**
- ✅ Preserves current ad-free behavior with rollout switches.
- ✅ Enables gradual activation later without API shape changes.
- ✅ Keeps policy authority centralized on backend.

**Negative:**
- ⚠️ Adds hidden fields clients must safely ignore until enabled.
- ⚠️ Requires clear telemetry and docs to avoid policy drift.

### Implementation Details
- New helper: `backend/src/domain/monetization.ts`
- Config flags in `backend/src/config/env.ts`
- Contract exposed from:
  - `backend/src/api/routes/auth.ts` (`/callback`, `/me`)
  - `backend/src/api/routes/user.ts` (`/preferences`, `/profile`)

### References
- `backend/SPECIFICATION.md` (Monetization Foundation section)
- `backend/src/domain/monetization.ts`

---

## 1. Dependency Injection Framework: TypeDI vs. Alternatives

## 0.1 Commentary Generation Identity Context + Session Memory

**Status:** ✅ Approved & Implemented
**Category:** LLM Orchestration / Real-time Commentary

### Decision
Augment LLM commentary generation with structured identity context and preserve short-lived continuity memory per user/station session.

Implemented surfaces:
- `CommentaryGenerationParams` additions: `segmentType`, `stationContext`, `callbackRefs`, `antiRepetitionHints`
- Session continuity state: `lastSegmentType`, bounded `recentPhrases`, `lastCallbackRef`
- Rotating segment strategy in host transitions to reduce repetitive commentary structure

### Context
- Commentary quality drift was observed when every transition was generated as a uniform "transition" drop.
- Repetition risk increased in long listening sessions without short-lived memory.
- Prompt quality needed stronger station identity anchoring while preserving cache efficiency.

### Consequences
**Positive:**
- ✅ Better structural variety across consecutive commentary drops.
- ✅ Lower repetition within a live session through anti-repetition hints.
- ✅ Stronger station-level voice through explicit station premise and writing rules.
- ✅ Cache behavior remains stable by excluding highly volatile runtime hints from the key.

**Negative:**
- ⚠️ Added complexity in WebSocket transition orchestration and test surface.
- ⚠️ Requires ongoing prompt-quality tuning for segment instructions.

### Implementation Details
- `backend/src/domain/ports/LLMPort.ts`
- `backend/src/services/LLMService.ts`
- `backend/src/services/SessionManager.ts`
- `backend/src/websocket/SocketManager.ts`
- `backend/src/adapters/llm/ClaudeLLMAdapter.ts`

### References
- `backend/SPECIFICATION.md`
- `backend/TESTING.md`

---

## 0.2 Provider-Neutral Auth Contract: Multi-Provider Preparation

**Status:** ✅ Approved & Started  
**Category:** Future Extensibility / API Contract Evolution

### Decision
Add provider-neutral response fields to auth endpoints while preserving Spotify-specific fields for backward compatibility. This prepares the system for future multi-provider expansion (YouTube Music, Deezer, Apple Music, etc.) without breaking existing clients.

**New fields:**
- `provider`: string identifying the music service (e.g., `"spotify"`)
- `externalProfile`: generic profile object (id, displayName, email, country, externalUrls)
- Legacy `spotifyProfile` kept for backward compatibility

**Implementation:**
- Cache keys scoped by provider: `music:spotify:refresh:{userId}` (falls back to legacy `spotify:refresh:{userId}`)
- Auth routes updated to emit both new and legacy fields
- Mobile models updated to accept both formats with fallback helper

### Context
- Future expansions could include multi-service music compatibility to expand listener reach
- Updating auth contract now avoids client breaking changes during future provider migration
- Provider-scoped cache keys prevent token collisions when multi-provider support ships

### Consequences
**Positive:**
- ✅ Zero breaking changes—existing clients ignore new fields, continue using `spotifyProfile`
- ✅ New clients can adopt `externalProfile`/`provider` immediately
- ✅ Cache is already provider-ready, no migration needed later
- ✅ Gradual rollout: can support multiple providers without API version bumps

**Negative:**
- ⚠️ API responses slightly larger (2-3 extra fields)
- ⚠️ Code duplication: `spotifyProfile` + `externalProfile` emit same data currently
- ⚠️ Requires mobile + backend coordination during migration (both doc updates done)

### Implementation Details
- Backend: `backend/src/api/routes/auth.ts` (provider + externalProfile injection into responses)
- Backend: Auth cache keys scoped with `music:${provider}:` prefix
- Swagger: `backend/src/swagger/auth.paths.ts` (documented both fields)
- Mobile: `mobile/lib/models/auth.dart` (ExternalProfile model + getProfile() helper)
- Mobile: `mobile/lib/services/auth_service.dart` (passes new fields through Riverpod)
- Tests: `mobile/test/services/contract_test.dart` (validates both old + new formats)

### Future Migration Path (not done yet)
1. When first non-Spotify provider is added:
   - Create `YoutubeMusic|DeezerAdapter` implementing new generic provider port
   - Auth flow switches based on user preference or device hint
   - Both cache paths remain active (prefixed by provider)
2. Future migration could phase out `spotifyProfile` from frontend docs
3. Backend can drop `spotifyProfile` emission after client updates complete

### References
- `backend/src/api/routes/auth.ts` - Implementation
- `backend/src/swagger/auth.paths.ts` - API documentation  
- `mobile/lib/models/auth.dart` - Mobile contract

---

## 1. Dependency Injection Framework: TypeDI vs. Alternatives

**Status:** ✅ Approved & Implemented  
**Category:** Backend Architecture

### Decision
Use **TypeDI 0.10** as the DI container for the Node.js backend.

### Context
- Need to manage singletons (Prisma, Redis) that are expensive to instantiate
- Need constructor injection for easy mocking in unit tests
- Multiple service dependencies across 30+ API endpoints
- Considered alternatives: tsyringe, inversify, manual DI

### Consequences
**Positive:**
- ✅ Clean singleton management via `@Service()` decorator
- ✅ Type-safe injection (leverages TypeScript generics)
- ✅ Easy to mock dependencies in tests (pass test doubles directly to Container)
- ✅ Mature library with good documentation
- ✅ Works well with Express.js route handlers

**Negative:**
- ⚠️ Tight coupling to TypeDI decorators (would require refactoring if switched)
- ⚠️ Requires `reflect-metadata` polyfill (adds ~20KB to bundle)
- ⚠️ Learning curve for new team members unfamiliar with DI patterns

### Implementation Details
- File: `backend/src/bootstrap/container.ts`
- Initializes ports (CachePort, StoragePort, SpotifyPort, etc.) as singletons
- Services registered via `@Service()` decorator (LLMService, VoiceService, etc.)
- Configuration stored in container for runtime env access

### References
- [TypeDI GitHub](https://github.com/typestack/typedi)
- `backend/src/bootstrap/container.ts` - Container initialization
- `backend/test/**/*.test.ts` - Mocking examples

---

## 2. Real-time Communication: Socket.io vs. REST Polling vs. WebSub

**Status:** ✅ Approved & Implemented  
**Category:** Real-time Architecture

### Decision
Use **Socket.io v4** for real-time host transitions and WebSocket state management.

### Context
- Need low-latency host transition timing (5-second pre-transition orchestration)
- Host commentary must play seamlessly as track changes occur
- Multiple concurrent user connections per station (scalability concern)
- Considered alternatives:
  - REST polling: 100-200ms minimum latency, high bandwidth
  - WebSub (RSS-based): Designed for feed delivery, overkill for this use case
  - Raw WebSocket: No reconnection logic, fragmented across browsers

### Timing Requirement
```
T-20s: Emit track:upcoming (client prefetches)
T-5s:  Generate dialogue + synthesize voice
T-0s:  Broadcast host:changed with commentary URL
```
Need <50ms latency to maintain seamless transitions.

### Consequences
**Positive:**
- ✅ <50ms latency (vs. 100-200ms with polling)
- ✅ Built-in reconnection logic (handles mobile disconnects gracefully)
- ✅ Server-side event broadcasting (emit to multiple clients efficiently)
- ✅ Namespace support (`/stations/{stationId}`) for logical isolation
- ✅ Fallback to long-polling if WebSocket unavailable
- ✅ Mature library (used by millions of sites)

**Negative:**
- ⚠️ Requires Redis adapter for multi-instance deployment (not needed locally)
- ⚠️ Stateful connections consume memory (need cleanup on disconnect)
- ⚠️ More complex debugging than REST (need WebSocket tools)

### Scaling Considerations
**Current (single server):** Direct in-memory Broadcasting works fine  
**Multi-server deployment:** Need Redis adapter to broadcast across instances
- File: `backend/src/websocket/SocketManager.ts` - ready for adapter integration

### References
- [Socket.io Documentation](https://socket.io/docs/)
- `backend/src/websocket/SocketManager.ts` - Connection handlers
- `backend/test/unit/websocket/SocketManager.test.ts` - Test coverage

---

## 3. Job Queue: BullMQ vs. Bee-Queue

**Status:** ✅ Approved & Implemented  
**Category:** Background Jobs

### Decision
Use **BullMQ 2.x** for background job scheduling and processing.

### Context
- Pre-generation jobs every 6h-24h (playlists, commentary, cache warmup)
- Need retry logic with exponential backoff
- Need dead-letter queue (DLQ) for failed jobs
- Need persistence across restarts
- Considered alternatives:
  - Bee-Queue: Simpler but lacks DLQ support
  - AWS SQS: Overkill for local dev, adds AWS costs and latency

### Consequences
**Positive:**
- ✅ Redis-backed (already using Redis for caching, no new infra)
- ✅ Exponential backoff retry: max 3 retries, 2s → 4s → 8s delays
- ✅ Dead-letter queue for failed jobs (observable in UI for debugging)
- ✅ Repeating jobs via cron expressions (e.g., "0 3 * * *" = daily 3 AM UTC)
- ✅ Job persistence across application restarts
- ✅ Easy to add BullMQ-compatible dashboard tooling for job monitoring

**Negative:**
- ⚠️ Redis dependency (but acceptable—already required for caching)
- ⚠️ Single-threaded job processing (parallelism via concurrency setting, not true threads)
- ⚠️ Memory spike during job execution (pre-generate playlists for 50 stations = ~5MB)

### Scheduled Jobs
| Job | Schedule | Purpose |
|-----|----------|---------|
| `PlaylistGenerationJob` | Daily 3 AM UTC | Generate playlists for top 50 stations |
| `CommentaryPregenerationJob` | Every 6 hours | Pre-generate commentary for 20% transitions |
| `CacheWarmupJob` | Every 12 hours | Refresh Redis TTL for hot content |

### References
- [BullMQ Documentation](https://docs.bullmq.io/)
- `backend/src/jobs/JobQueueManager.ts` - Queue initialization
- `backend/src/jobs/*.ts` - Job processor implementations
- `backend/test/unit/jobs/*.test.ts` - Job test coverage

---

## 4. Database: PostgreSQL + Timescale vs. NoSQL vs. Cloud-native

**Status:** ✅ Approved & Implemented  
**Category:** Data Persistence

### Decision
Use **PostgreSQL 15** with **Timescale extension** (not NoSQL like MongoDB or DynamoDB).

### Context
- Need structured relational data (users, stations, hosts, preferences, listening history)
- Listening history is time-series data (millions of rows, indexed by timestamp)
- Need ACID transactions for data consistency
- Need complex queries (user similarity via collaborative filtering)
- Considered alternatives:
  - MongoDB: Flexible schema, but complicates preference aggregation
  - DynamoDB: Expensive for high-cardinality keys, poor for analytical queries
  - Firebase/Firestore: Vendor lock-in, limited aggregation support

### Why Timescale?
Listening history partitioned by time (hypertable) enables:
- Fast range queries (`WHERE timestamp BETWEEN x AND y`)
- Automatic compression of old data
- Efficient disk usage (~50% savings vs. standard PostgreSQL)

### Data Model
```
Users (authentication + Spotify metadata)
  ├─ UserPreferences (genres, moods, artists, weights)
  ├─ ListeningHistory (time-series, ~1M rows/user/year)
  └─ Sessions (active playback state)

Stations (user-created or system)
  ├─ Hosts (personality definitions, voice profiles)
  ├─ HostSchedules (time-of-day rotation)
  └─ Followers (user follows relationship)

Generated (cache metadata)
  ├─ Playlist (scored track lists)
  └─ Commentary (cached LLM + voice audio)
```

### Consequences
**Positive:**
- ✅ ACID transactions (data consistency)
- ✅ Complex queries (JOINs for user similarity, genre aggregations)
- ✅ Timescale compression saves storage costs
- ✅ Full-text search on listening history
- ✅ Established ecosystem (Prisma ORM, migration tools)
- ✅ Multi-AZ replication on AWS RDS

**Negative:**
- ⚠️ Vertical scaling harder than horizontal (NoSQL advantage)
- ⚠️ Schema migrations required (can't just add fields dynamically)
- ⚠️ Slightly slower than NoSQL for unstructured data (not applicable here)

### Scaling Strategy
- **Read replicas:** Add if query latency > 200ms
- **Connection pooling:** PgBouncer for 1000+ concurrent connections
- **Sharding:** Shard by user_id if >100M users (future consideration)

### References
- [Timescale Documentation](https://docs.timescale.com/)
- `backend/prisma/schema.prisma` - Full data model
- `backend/src/infra/prisma.ts` - Prisma client initialization

---

## 5. Flutter Mobile-First Architecture: Session Continuity, Realtime Resilience, Native Audio

**Status:** ✅ Approved & Implemented
**Category:** Frontend Architecture

### Decision
Flutter is the primary mobile client. App architecture prioritizes mobile-first lifecycle, recovery, and media expectations — not web-first parity.

### Context
- Product is fundamentally a mobile listening experience
- Backend supports WebSocket, reconnection tokens, session recovery, real-time host transitions
- Flutter enables iOS/Android code sharing while supporting native behavior (background audio, lock-screen controls, interruption handling)

### Implementation
Four foundation phases completed sequentially:

1. **Session Continuity:** App bootstrap checks secure storage on launch, restores JWT silently, uses `AuthGuard` route wrapper for protection
2. **Realtime Stability:** App-level `SocketConnectionManager` orchestrates lifecycle independently from UI, exponential backoff (500ms → 30s), separate connection state from playback state
3. **Mobile Audio Experience:** Background session via `audio_session`, lock-screen controls via `just_audio_background`, interruption handling, intentional track/commentary transitions
4. **Product UX Upgrade:** Track metadata surfaced in UI (name, artists, artwork), station creation flow, polished empty states, all state mutations use Freezed `maybeMap`+`copyWith` pattern

### Consequences
**Positive:**
- ✅ Returning users never see login on normal app reopen (session continuity)
- ✅ Playback resilience: temporary disconnects don't force full restart (separate connection state)
- ✅ Native media controls and background playback behave like first-class radio app
- ✅ Product UI communicates value without developer artifacts (human-readable metadata)
- ✅ Freezed + `maybeMap`+`copyWith` pattern prevents fragile positional parameter counts after model changes
- ✅ All 13 tests passing, 0 analyze errors

**Negative:**
- ⚠️ Web support deferred (would require separate React implementation)
- ⚠️ Platform-specific audio/lifecycle configuration required
- ⚠️ Test infrastructure tied to Flutter ecosystem (3.38.4 Docker image for test stability)

### Success Criteria (Mobile-First Definition of Done)
- ✅ Returning users do not see login on normal app reopen
- ✅ Socket reconnect and playback recovery work without manual repair
- ✅ Audio behaves correctly in background and on lock screen
- ✅ Playback UI shows real product information (track name, artists, host name)
- ✅ Empty, loading, and failure states are intentional
- ✅ Core listening flow reliable under mobile interruptions
- ✅ 13/13 tests passing, static analysis clean

### References
- `mobile/lib/services/auth_bootstrap_service.dart` - Auth restore on launch
- `mobile/lib/services/socket_connection_manager.dart` - Realtime lifecycle
- `mobile/lib/services/audio_session_manager.dart` - Audio interruption handling
- `mobile/lib/screens/playback/playback_screen.dart` - Polished UI
- `mobile/lib/screens/stations/create_station_screen.dart` - Station creation
- `mobile/lib/models/playback.dart` - Track metadata fields

---

## 6. Caching Strategy: Redis with TTL-based Eviction

**Status:** ✅ Approved & Implemented  
**Category:** Performance & Cost Optimization

### Decision
Use **Redis 7** with explicit TTL on all cache entries (no indefinite caching).

### Context
- Content generation (playlists, commentaries, voice) is expensive (API calls)
- 90% cache hit rate assumption for commentary/voice files
- Need fast lookups (60,000 req/s = ~16ms max per request)
- Considered alternatives:
  - DynamoDB + TTL: More expensive, slower lookups
  - Memcached: No TTL support (manual cleanup required)
  - In-app cache: Would lose data on restart, can't share across instances

### Cache Keys & TTL Strategy
| Key Pattern | TTL | Use Case |
|------------|-----|----------|
| `user:preferences:{userId}` | 24h | User genre/mood/artist preferences |
| `user:history:{userId}` | 7d | Recent listening history (rolling window) |
| `playlist:{userId}:{stationId}` | 24h | Generated playlists |
| `commentary:{fromSongId}:{toSongId}:{hostId}:{mood}` | 7d | LLM-generated scripts (90% hits) |
| `voice:{commentaryHash}` | 7d | ElevenLabs TTS audio URLs |
| `session:{userId}:{stationId}` | 1h | Playback state (cleaned up on disconnect) |
| `spotify:refresh:{userId}` | 30d | Encrypted refresh tokens |
| `token:blacklist:{token}` | 24h | Logged-out JWT tokens |

### Memory Management
- **Max Redis size:** 32 GB
- **Eviction policy:** LRU (remove least-recently-used when full)
- **Estimated load at 10K DAU:**
  - User prefs: 10K users × 1KB = 10 MB
  - Recent histories: 10K users × 20 tracks × 200B = 40 MB
  - Cached playlists: 1K stations × 20 tracks × 500B = 10 MB
  - Commentaries: 50K unique transitions × 500B = 25 MB
  - Voice URLs: 50K unique × 200B = 10 MB
  - **Total: ~100 MB** (well within 32 GB)

### Consequences
**Positive:**
- ✅ Sub-millisecond lookups (16-bit pipeline)
- ✅ 90% cache hit rate reduces API costs 10x
- ✅ TTL-based cleanup (no manual cache invalidation)
- ✅ Supports complex operations (ZADD for sorted sets, HSET for hashes)
- ✅ Pub/Sub for real-time updates across instances
- ✅ Multi-AZ support on AWS ElastiCache (automatic failover)

**Negative:**
- ⚠️ All data must fit in RAM (size constraints)
- ⚠️ No distributed transactions across cache keys
- ⚠️ LRU eviction when full (hot data could be evicted if not careful)

### Future Optimization
- Monitor cache hit ratio; if <80%, increase TTL or Redis size
- If eviction rate >10%, shard Redis across multiple instances

### References
- [Redis Documentation](https://redis.io/docs/)
- `backend/src/adapters/cache/RedisCacheAdapter.ts` - Cache implementation
- `backend/src/jobs/CacheWarmupJob.ts` - Pre-generation strategies

---

## 6. LLM Provider: Claude API vs. GPT-4 vs. Open-source

**Status:** ✅ Approved & Implemented  
**Category:** External Services

### Decision
Use **Claude 3.5 Sonnet** (Anthropic) for host commentary generation.

### Context
- Need high-quality, context-aware dialogue generation
- Personality-driven responses (tone, vocabulary, catchphrases per host)
- Rate limiting: 500 requests/hour per user (budget control)
- Cost concern: $0.003 per 1K input tokens, $0.015 per 1K output tokens
- Considered alternatives:
  - GPT-4: Better at some tasks, but higher cost ($0.03/$0.06 per 1K tokens)
  - Open-source (Llama, Mistral): Requires on-prem inference (GPU costs, latency)
  - Local fine-tuning: Upfront cost but long-term savings (not explored yet)

### Cost Model
- Input: ~300 tokens/request (context: prev song, next song, host personality)
- Output: ~100 tokens/request (20-30s commentary)
- Cost/request: (300 × $0.003 + 100 × $0.015) / 1000 = $0.0015 (~0.15¢)
- At 1K DAU × 10 req/day/user: $15/day or $450/month

### Prompt Strategy
```markdown
You are {host_personality}, a {tone} radio host.
Previous track: {previous_track_name} by {artist}
Next track: {next_track_name} by {artist}
Listener mood: {mood}
Time of day: {time}
Generate 25-30 seconds of natural, engaging commentary (~300 chars).
```

### Caching Impact
- 90% cache hit rate expected (same songs, same host, similar users)
- Actual requests: 1K DAU × 10 req/day × 10% miss rate = 1K requests/day = $1.50/day
- Real cost: ~$45/month (vs. uncached $450/month)

### Fallback Strategy
If rate limit exceeded: Fall back to template-based commentary
```javascript
// Query cache first
const commentary = cache.get(commentaryKey)
if (!commentary && !isLimited) {
  // Generate via Claude
  commentary = await llm.generateDialogue(...)
  cache.set(commentaryKey, commentary, 7 * 24 * 60 * 60)
} else if (!commentary) {
  // Use template fallback
  commentary = templates.getTemplate(fromSong, toSong, host)
}
```

### Consequences
**Positive:**
- ✅ High-quality, context-aware dialogue
- ✅ Personality-driven responses per host
- ✅ Fast generation (<2s typical, cached 99% of time)
- ✅ Cost-effective with caching strategy
- ✅ Good API documentation + python/node SDKs

**Negative:**
- ⚠️ Vendor lock-in (switching to GPT would require prompt rewrite)
- ⚠️ API outages affect real-time commentary (need fallback)
- ⚠️ Token counting slightly off (may over-estimate costs)

### Future Optimization
- v0.4.0: Switch to Claude 3.5 Haiku for 70% cost reduction (still high quality)
- v0.5.0: Explore fine-tuning on example dialogue (if use case warrants)

### References
- [Claude API Documentation](https://docs.anthropic.com/)
- `backend/src/adapters/llm/ClaudeLLMAdapter.ts` - API integration
- `backend/src/services/LLMService.ts` - Rate limiting + caching
- `backend/test/unit/services/LLMService.test.ts` - Prompt testing

---

## 7. Voice Synthesis: ElevenLabs vs. Google TTS vs. Open-source

**Status:** ✅ Approved & Implemented  
**Category:** External Services

### Decision
Use **ElevenLabs Professional Plan** for host commentary audio synthesis.

### Context
- Need natural-sounding, brand-consistent voices for hosts
- Multiple host personalities (sports commentator, DJ, news anchor)
- Pre-clone custom voices vs. using stock premium voices
- Cost concern: $0.30 per 1K characters (~3¢ per 20-30s commentary)
- Considered alternatives:
  - Google Cloud TTS: Cheaper ($0.016 per 1K chars), less natural
  - AWS Polly: Mid-range quality ($0.000016 per character = $0.016 per 1K)
  - Open-source (Coqui TTS): Free but requires GPU, lower quality

### Cost Model
- Commentary length: ~300-400 characters (20-30s)
- Cost/synthesis: 400 × ($0.30 / 1000) = $0.12 (~1.2¢)
- At 1K DAU × 5 new commentaries/day/user: 5K syntheses/day = $600/day uncached
- With 90% cache hit: 500 syntheses/day = $60/day or $1800/month

### Voice Tuning
```javascript
const response = await elevenLabs.synthesize({
  text: commentary,
  voiceId: host.voiceId,
  stability: 0.75,        // Natural variation
  similarity: 0.85        // Consistent with host brand
})
```
- **Stability 0.75:** Slight variation (doesn't sound robotic)
- **Similarity 0.85:** Maintains voice consistency (recognizable host)

### Storage & Delivery
1. Generate audio via ElevenLabs API
2. Cache in Redis (key = `voice:{commentaryHash}`)
3. Upload to S3 with 7-day lifecycle policy
4. Serve via CloudFront presigned URL (7-day expiry)
5. Automatic S3 deletion after 7 days

### Consequences
**Positive:**
- ✅ Natural-sounding audio (industry-leading quality)
- ✅ Pre-cloned voices (brand consistency for hosts)
- ✅ Fast generation (~3-5s typical, cached after first request)
- ✅ Good API (multiple voice models, stability/similarity tuning)
- ✅ Cost-effective with caching (90% hit rate)

**Negative:**
- ⚠️ Highest cost alternative (mitigated by caching)
- ⚠️ Vendor lock-in (switching would require re-synthesizing all cached audio)
- ⚠️ Voice cloning requires upfront work ($0 if using stock voices)

### Future Optimization
- Monitor cache hit ratio; consider longer TTL (14d) if storage allows
- Analyze which transition types have <90% hit to identify cold paths
- Consider batch synthesis during off-peak hours

### References
- [ElevenLabs API Documentation](https://docs.elevenlabs.io/)
- `backend/src/adapters/voice/ElevenLabsVoiceAdapter.ts` - API integration
- `backend/src/services/VoiceService.ts` - S3 storage + presigned URLs
- `backend/test/unit/services/VoiceService.test.ts` - Synthesis testing

---

## 8. API Strategy: REST + WebSocket vs. GraphQL vs. gRPC

**Status:** ✅ Approved & Implemented  
**Category:** API Design

### Decision
Use **REST + WebSocket** (not GraphQL or gRPC).

### Context
- Frontend needs simple, predictable API contracts
- WebSocket already chosen for real-time (Socket.io)
- REST matches Spotify's API style (familiar to users)
- Considered alternatives:
  - GraphQL: Overkill for this query pattern; hard to cache effectively
  - gRPC: Binary protocol, complex for web clients, need HTTP/2

### Architecture
- **REST endpoints** for CRUD operations (stations, preferences, history)
- **WebSocket events** for real-time updates (host changes, playlist updates)
- **Swagger/OpenAPI** for documentation (interactive UI at `/api-docs`)

### API Organization
```
GET/POST   /api/v1/auth/*           (login, callback, refresh, me, logout)
GET/POST   /api/v1/stations/*       (list, create, get, update, delete, playlist, follow)
GET/POST   /api/v1/hosts/*          (list, get, personality, schedule)
GET/POST   /api/v1/user/*           (preferences, history, profile, stats)
GET        /api/v1/health           (liveness/readiness probes)
```

### WebSocket Namespaces
```
/stations/{stationId}  - Broadcast channel for station-specific events
  ├─ track:upcoming   → JSON { trackId, metadata }
  ├─ host:changed    → JSON { hostId, commentaryUrl, nextTrackId }
  └─ playlist:updated → JSON { tracks: [] }
```

### Consequences
**Positive:**
- ✅ Familiar to developers (REST is ubiquitous)
- ✅ HTTP caching headers work (ETag, Last-Modified)
- ✅ Easy debugging (curl, Postman)
- ✅ Stateless (REST) + stateful (WebSocket) separation of concerns
- ✅ Swagger UI for interactive documentation
- ✅ Works with CDN caching (for historical data endpoints)

**Negative:**
- ⚠️ Slight over-fetching on list endpoints (clients pull what they need)
- ⚠️ WebSocket connection per station (scalability ceiling ~1000 concurrent)

### Scalability Considerations
**Current:** Single server, <1000 concurrent WebSocket connections  
**Multi-server:** Need Socket.io + Redis adapter
- File: `backend/src/websocket/SocketManager.ts` - ready for adapter integration

### References
- [REST API Best Practices](https://restfulapi.net/)
- `backend/src/api/routes/*.ts` - All endpoint implementations
- `backend/src/swagger/*.ts` - Swagger documentation
- `backend/test/integration/api/*.ts` - Integration tests

---

## 9. Frontend Framework: Flutter vs. React Native vs. Native

**Status:** ✅ Approved (Implementation ⏳ future)  
**Category:** Mobile Development

### Decision
Use **Flutter (Dart)** for cross-platform iOS/Android mobile app.

### Context
- Need audio streaming with native playback controls
- Need real-time updates via WebSocket
- Need production-grade performance for audio apps
- Want code sharing across iOS/Android
- Considered alternatives:
  - React Native: Good ecosystem, but audio streaming lags behind Flutter
  - Native (Swift + Kotlin): Best performance, but 2x development cost
  - Web app only: Loss of native playback controls + offline support

### Why Flutter?
1. **Audio Streaming:** `just_audio` library has superior Spotify integration (not just preview URLs)
2. **Compiled Performance:** 60 FPS baseline, better for smooth UI animations
3. **State Management:** Riverpod 2.x is simpler than Redux/MobX
4. **Networking:** Dio HTTP client + Socket.io work seamlessly
5. **Code Sharing:** ~95% code between iOS/Android (vs. ~60% with React Native)

### Constraint: Audio Quality
- **Limitation:** Spotify API doesn't allow full-quality streaming to 3rd-party apps
- **Workaround:** Use preview URLs initially (48 kbps), apply for full access once at 100K DAU

### Tech Stack (Planned)
```
State Management: Riverpod 2.x
HTTP Client:     Dio 5.x (with JWT auth)
WebSocket:       Socket.io-client 1.x
Audio:           just_audio 1.0+
State Service:   audio_service (native controls)
Local Storage:   Hive (structured), shared_preferences (KV)
Auth Storage:    flutter_secure_storage
Analytics:       Firebase Analytics
```

### Consequences
**Positive:**
- ✅ Better audio streaming ecosystem than React Native
- ✅ Superior performance (compiled to native code)
- ✅ Excellent documentation + large community
- ✅ Faster development than native (vs. Swift+Kotlin)

**Negative:**
- ⚠️ Smaller ecosystem than React Native
- ⚠️ New language (Dart) learning curve
- ⚠️ Some native plugins less mature than React Native

### References
- [Flutter Documentation](https://flutter.dev/docs)
- [just_audio GitHub](https://github.com/ryanheise/just_audio)

---

## 10. Deployment: AWS ECS Fargate vs. Kubernetes vs. Heroku

**Status:** ✅ Approved (Deployment ⏳ future)  
**Category:** Infrastructure

### Decision
Use **AWS ECS Fargate** for serverless container orchestration (not Kubernetes or Heroku).

### Context
- Team has AWS experience (familiar with IAM, VPC, RDS)
- Need auto-scaling based on CPU/memory
- Want to avoid infrastructure management overhead
- Considered alternatives:
  - Kubernetes (EKS): Powerful but 10x more operational complexity
  - Heroku: Simple but expensive for sustained use (2x cost vs. ECS)
  - Lambda: Not suitable for long-running background jobs (BullMQ queue)

### Architecture
```
ECS Fargate (auto-scale 2-10 tasks, 1 vCPU, 2GB RAM each)
  ├─ Application Load Balancer (distribute HTTP traffic)
  ├─ RDS PostgreSQL (Multi-AZ, automated backups)
  ├─ ElastiCache Redis (Multi-AZ, automatic failover)
  └─ S3 + CloudFront (voice file delivery)
```

### Auto-scaling Policy
- **Scale up:** When CPU > 70% for 2 minutes
- **Scale down:** When CPU < 30% for 5 minutes
- **Min tasks:** 2 (for availability)
- **Max tasks:** 10 (cost cap ~$500/month)

### Monitoring & Logging
- CloudWatch Logs (application + error logs)
- CloudWatch Alarms (CPU, memory, error rate)
- Sentry integration (error tracking + grouping)
- Datadog APM (optional, for deeper insight)

### Consequences
**Positive:**
- ✅ Serverless (no EC2 instance management)
- ✅ Auto-scaling built-in
- ✅ Integrates with RDS, ElastiCache, S3 (same AWS ecosystem)
- ✅ Predictable costs ($0.04355 per vCPU-hour, $0.004375 per GB-hour)
- ✅ Blue/green deployments (easy rollback)

**Negative:**
- ⚠️ Vendor lock-in (AWS-specific)
- ⚠️ Slightly higher latency than EC2 (not noticeable)
- ⚠️ Cold starts for new tasks (5-10s, acceptable for radio app)

### Cost Estimate (1K DAU)
- ECS: 5 tasks × ($0.04355 × 24 + $0.004375 × 2 × 24) = ~$60/month
- RDS: db.t3.small ~$30/month
- ElastiCache: cache.t3.micro ~$15/month
- S3 + CloudFront: ~$20/month
- **Total: ~$125/month**

### References
- [AWS ECS Fargate Documentation](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/what-is-fargate.html)

---

## Revision History

| Change | Rationale |
|------|--------|-----------|
| Created ADR | Consolidation of 12 markdown files → 6 focused docs |
| Initial ADR | Document all key decisions made during initial development |

---

## How to Use This Document

- **For developers:** Read decisions relevant to your work area (e.g., "Cache Strategy" before modifying Redis)
- **For AI agents:** Understand the "why" behind architecture before proposing changes
- **For architects:** Use as reference for future scaling decisions (e.g., "When to shard Redis")
- **For newcomers:** Get context on non-obvious choices (e.g., "Why TypeDI over manual DI?")

**When to add a new ADR:**
1. Major technology choice (new service, library, pattern)
2. Trade-off decision with lasting impact
3. Non-obvious rationale that should persist in git history

