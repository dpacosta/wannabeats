# WannaBeats Backend - Quick Reference

## 📂 Directory Structure

```
backend/
├── src/
│   ├── main.ts                           # Entry point, server setup
│   ├── bootstrap/
│   │   └── container.ts                  # TypeDI container initialization
│   ├── config/
│   │   └── env.ts                        # Environment configuration (includes monetization rollout flags)
│   ├── api/
│   │   ├── routes/
│   │   │   ├── auth.ts                   # Spotify OAuth, JWT refresh
│   │   │   ├── stations.ts               # Station CRUD, playlist + starter generation
│   │   │   ├── hosts.ts                  # Host management, scheduling
│   │   │   └── user.ts                   # User preferences, history, stats
│   │   └── middleware/
│   │       ├── auth.ts                   # JWT verification
│   │       └── rateLimit.ts              # Rate limiting
│   ├── services/
│   │   ├── RecommendationEngine.ts       # Hybrid recommendation scoring
│   │   ├── StationGenerationService.ts   # First-run starter station generation
│   │   ├── LLMService.ts                 # Dialogue generation, rate limiting
│   │   ├── TopicalContextService.ts      # Curated/safe topical summary selection
│   │   ├── VoiceService.ts               # TTS synthesis, S3 storage
│   │   └── SessionManager.ts             # Session/state tracking
│   ├── domain/
│   │   └── ports/                        # Interface definitions (DDD)
│   │       ├── CachePort.ts
│   │       ├── StoragePort.ts
│   │       ├── SpotifyPort.ts
│   │       ├── LLMPort.ts
│   │       ├── VoicePort.ts
│   │       └── AnalyticsPort.ts
│   │   └── monetization.ts               # Tier + ad policy contract resolver
│   ├── adapters/                         # Port implementations
│   │   ├── cache/
│   │   ├── storage/
│   │   ├── spotify/
│   │   ├── llm/
│   │   ├── voice/
│   │   └── analytics/
│   ├── infra/
│   │   ├── prisma.ts                     # Database client
│   │   └── redis.ts                      # Cache client
│   ├── jobs/
│   │   ├── JobQueueManager.ts            # Queue setup & management
│   │   ├── PlaylistGenerationJob.ts      # Daily playlist pre-generation
│   │   ├── CommentaryPregenerationJob.ts # 6-hourly commentary synthesis
│   │   └── CacheWarmupJob.ts             # 12-hourly cache refresh
│   └── websocket/
│       └── SocketManager.ts              # Real-time host transitions
├── test/
│   ├── unit/                             # Mocked dependency tests
│   │   └── services/
│   │       ├── RecommendationEngine.test.ts
│   │       ├── StationGenerationService.test.ts
│   │       ├── LLMService.test.ts
│   │       └── VoiceService.test.ts
│   ├── integration/                      # Real DB/cache tests (future)
│   └── README.md                         # Testing guide
├── prisma/
│   └── schema.prisma                     # Database schema
├── package.json                          # Dependencies
├── tsconfig.json                         # TypeScript config
├── docker-compose.yml                    # Local services setup
├── .env.example                          # Environment template
└── README.md                             # Main documentation
```

## 🔑 Key Files

### Server Initialization
**`src/main.ts`**
- Loads configuration
- Sets up TypeDI container
- Creates Express + Socket.io servers
- Registers API routes
- Initializes job queue
- Handles graceful shutdown

### DI Container
**`src/bootstrap/container.ts`**
- Initializes Prisma + Redis
- Registers all adapters as port implementations
- Sets up singleton services
- Stores configuration in container

### Services (Business Logic)
- **RecommendationEngine**: Scoring algorithm, playlist generation
- **StationGenerationService**: First-run, idempotent starter station creation
- **LLMService**: Claude integration, rate limiting, caching, identity-enriched prompt context (segment type, station premise, anti-repetition hints, callback references)
- **VoiceService**: ElevenLabs TTS, S3 storage, presigned URLs
- **SessionManager**: User session tracking, reconnection tokens, commentary memory continuity per user/station

### Monetization Contract (Hidden MVP)
- API includes additive `monetization` payload in selected auth/user endpoints.
- Resolver lives in `src/domain/monetization.ts`.
- Flags in `src/config/env.ts`:
  - `MONETIZATION_POLICY_ENABLED`
  - `ADS_RUNTIME_ENABLED`
  - `DEFAULT_USER_TIER`
  - `FREE_TIER_MAX_ADS_PER_HOUR`
  - `AD_POLICY_VERSION`
  - `AD_POLICY_EFFECTIVE_FROM`

### Real-Time Coordination
**`src/websocket/SocketManager.ts`**
- Manages WebSocket connections
- Ensures join bootstrap (`session:established`) uses current/initialized host + track state
- Schedules host transitions using real track durations (with safe fallback when metadata is missing)
- Rotates transition segment types and forwards commentary memory hints into dialogue generation
- Persists recent commentary memory after successful generation to reduce repetition across drops
- Enriches session and upcoming payloads with playable track URLs when available
- Resolves upcoming track from active station playlist order and emits real metadata for UI preloading
- Falls back to host transition without commentary audio when LLM/TTS fails
- Coordinates dialogue + voice synthesis
- Broadcasts events to connected clients

## 🚀 Common Tasks

### Add a New Route
```typescript
// 1. Create handler in src/api/routes/feature.ts
export const createFeatureRouter = () => {
  const router = express.Router()
  
  router.get('/', authMiddleware, async (req: AuthenticatedRequest, res) => {
    // Handler code
  })
  
  return router
}

// 2. Register in src/main.ts
app.use('/api/v1/feature', createFeatureRouter())
```

### Add a Service
```typescript
// 1. Create src/services/MyService.ts
import { Service, Inject } from 'typedi'

@Service()
export class MyService {
  constructor(
    @Inject('CachePort') private cache: CachePort,
    @Inject('SpotifyPort') private spotify: SpotifyPort
  ) {}
  
  async doSomething() {
    // Implementation
  }
}

// 2. Inject in routes/services
constructor(private myService: MyService) {}
```

### Add a Job
```typescript
// 1. Create src/jobs/MyJob.ts
export async function myJobProcessor(job: Job<MyJobData>) {
  // Processor code
}

// 2. Register in src/main.ts
jobQueueManager.registerWorker('queue-name', myJobProcessor, concurrency)
```

### Write a Unit Test
```typescript
import { describe, it, expect, beforeEach } from 'vitest'

describe('MyFeature', () => {
  let mockDep: MockPort
  
  beforeEach(() => {
    mockDep = new MockPort()
  })
  
  it('should do something', () => {
    expect(true).toBe(true)
  })
})
```

## 💾 Database

### Schema Highlights
- **User**: Email, display name, profile image
- **Station**: Genre, vibe, mood, followers, hosts
- **Host**: Personality (tone, vocabulary, topics), voice ID, schedule
- **Program**: Broadcast time slots with host assignments
- **ListeningHistory**: Time-series via Timescale hypertable
- **UserPreferences**: Genres/artists/moods, tone + energy preference, host affinity, exclusions (artists/genres/topics)

### Migrations
```bash
npm run prisma:migrate -- --name migration_name  # Create
npm run prisma:migrate                           # Apply
npm run prisma:db push                           # Reset (dev)
```

## 🔌 API Response Format

### Success (2xx)
```json
{
  "id": "resource-id",
  "name": "value",
  ...
}
```

### Paginated
```json
{
  "data": [...],
  "pagination": {
    "total": 100,
    "limit": 50,
    "offset": 0
  }
}
```

### Error (4xx/5xx)
```json
{
  "error": "Error message",
  "message": "Details (dev only)"
}
```

## 🔄 Data Flow: Playlist Generation

1. Client: `POST /api/v1/stations/{id}/playlist`
2. Route: Calls `RecommendationEngine.generatePlaylist()`
3. Engine: Checks cache (cache key: `playlist:{userId}:{stationId}`)
4. Cache hit → Return cached playlist
5. Cache miss:
   - Fetch user preferences from DB
   - Get user's listening history
   - Find similar users (Jaccard similarity)
   - Call Spotify API for recommendations
   - Score each track (hybrid algorithm)
   - Sort by score, cache 1 hour, return
6. Client: Receives sorted playlist

## 🎤 Data Flow: Host Transition

1. Client: Connected to WebSocket, joined station
2. Track playing, T = track_end - 5s:
   - SocketManager fires `scheduleHostTransition()`
  - Reads session commentary memory (recent phrases, last segment type, callback reference)
  - Selects next segment type from rotation for structural variety
   - Selects hosts based on schedule
   - Calls LLMService.generateDialogue()
   - Calls VoiceService.synthesizeCommentary()
  - Persists updated commentary memory for next transition
   - Gets S3 presigned URL
3. SocketManager emits `host:changed` event with:
   - hostIds, commentary text, audioUrl, durationMs
4. Client: Plays audio URL (presigned S3 link)
5. Commentary plays during track fade

## 📊 Cost Estimation

| Service | Per Unit | Monthly Cap | Cost |
|---------|----------|-------------|------|
| Claude API | $0.003/1K input tokens | 500K requests/user | $180 |
| ElevenLabs | $0.30/1K characters | 10M characters | $3,000 |
| Spotify API | Free tier | Unlimited in dev | $0 |
| AWS S3 | $0.023/GB | 100GB storage | $2.30 |
| **Estimated Total** | — | — | **~$3,200/mo** |

Note: Heavy caching (90% hit rate) reduces costs significantly.

## 🧪 Test Commands

```bash
npm test                                    # All tests
npm test -- --grep "rate limit"            # Specific tests
npm run test:watch                         # Watch mode
npm run test:ui                            # Browser UI
npm test -- --coverage                     # Coverage report
npm test -- test/unit/services             # Directory
```

## 🐛 Debugging

### Enable Debug Logs
```bash
DEBUG=wannabeats:* npm run dev
```

### Check Environment
```bash
node -e "console.log(process.env)"
```

### Database Query Debug
```typescript
// In .env
PRISMA_CLIENT_ENGINE_LOG=debug
```

### Redis Debug
```bash
redis-cli MONITOR           # Watch all commands
redis-cli INFO stats        # Get statistics
```

## 🚨 Common Issues

| Problem | Solution |
|---------|----------|
| Port 3000 in use | `lsof -i :3000`, kill process |
| DB connection failed | Check `docker-compose up`, verify URL in .env |
| Cache miss | Redis might be down, check with `redis-cli ping` |
| Tests timeout | Increase timeout: `{ timeout: 10000 }` |
| JWT expired | Request new token with `POST /refresh` |
| Rate limit hit | Wait 1 hour or check `Redis Keys ratelimit:*` |

## 🔐 Security Checklist

- [ ] `.env` not committed (in `.gitignore`)
- [ ] JWT secret is strong (32+ chars)
- [ ] CORS configured for production domain
- [ ] Rate limiting tuned to prevent abuse
- [ ] Database queries use parameterized statements
- [ ] No logging of sensitive data
- [ ] SSL/TLS in production
- [ ] Regular dependency updates (`npm audit`)

## 📚 Documentation Links

- Architecture: `README.md` § Architecture section
- API Reference: `README.md` § API Documentation
- Testing: `test/README.md`
- Summary: `IMPLEMENTATION_SUMMARY.md`
- This file: `QUICK_REFERENCE.md`

## 🤔 FAQ

**Q: How do I add a new environment variable?**
A: Add to `.env.example`, then `docker-compose down && up` to reload

**Q: Can I modify the recommendation algorithm?**
A: Yes! Edit `src/services/RecommendationEngine.ts`, update tests

**Q: How do I schedule a different time for jobs?**
A: Modify cron expression in `src/main.ts` job scheduling section

**Q: What's the max number of hosts per program?**
A: MVP = 2 (constraint is in `src/api/routes/hosts.ts`)

**Q: How do I test WebSocket events locally?**
A: Use Socket.io client library or curl with `--upgrade websocket`

---

**Happy coding!** 🚀
