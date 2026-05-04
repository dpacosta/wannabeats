# WannaBeats Backend

Production-ready Node.js + TypeScript backend for an AI-powered personal radio platform with real-time host transitions, hybrid recommendations, and Claude-powered dialogue.

**Status:** ✅ Backend 85% complete  
**Tests:** 308 unit tests passing | **Coverage:** 90%+ target on services | **Linting:** ESLint strict ✅

---

## 📚 Documentation Hub

Start here based on your role:

| Document | Purpose | For |
|----------|---------|-----|
| **[specs/PRODUCT_SPEC.md](specs/PRODUCT_SPEC.md)** | Project vision, scope, timeline, cost model | Architects, PMs, AI agents |
| **[specs/ARCHITECTURE_DECISIONS.md](specs/ARCHITECTURE_DECISIONS.md)** | Why TypeDI, Socket.io, Bull, PostgreSQL? | Developers, AI agents |
| **[TESTING.md](TESTING.md)** | Test strategy, commands, patterns, coverage | QA, developers |
| **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** | File-by-file tour, where to find code | Developers |
| **[API Docs](http://localhost:3000/api-docs)** | Interactive Swagger (run server) | API users |
| **[CHANGELOG.md](../../CHANGELOG.md)** | Version history, major changes | Everyone |

---

## 🎯 Core Features

- **Real-time host transitions**: 5-second pre-track orchestration for seamless commentary
- **Hybrid recommendations**: Content (25%) + collaborative (25%) + mood (20%) + context (15%) + diversity (15%)
- **Multi-host support**: Schedule different personalities per station or time-of-day
- **Intelligent caching**: 90% cache hit rate = 10x reduction in API costs
- **Production-grade architecture**: TypeDI DI container, BullMQ job queue, strong unit coverage, strict ESLint

---

## 🚀 Quick Start

### Prerequisites
- Node.js 20+
- Docker & Docker Compose

### Install & Run

```bash
npm install
cp .env.example .env                    # Edit with your API keys
docker-compose up -d                    # Start postgres, redis, localstack
npm run prisma:migrate                  # Run database migrations
npm run dev                             # Start dev server (auto-reload)
```

**Access:**
- 🌐 **Web Server:** http://localhost:3000
- 📊 **API Docs:** http://localhost:3000/api-docs (Swagger UI)
- 🔌 **WebSocket:** ws://localhost:3000

### Run Tests

```bash
npm test                               # Unit tests (watch mode)
npm run test:integration               # Integration tests
npm test -- --ui                       # Vitest UI dashboard
npm test -- --coverage                 # Coverage report
```

---

## 📦 Tech Stack

| Layer | Technology | Version | Status |
|-------|-----------|---------|--------|
| Runtime | Node.js | 20 LTS | ✅ |
| Language | TypeScript | 5.1 | ✅ |
| Web Framework | Express.js | 4.x | ✅ |
| Real-time | Socket.io | 4.x | ✅ |
| DI Container | TypeDI | 0.10 | ✅ |
| Database | PostgreSQL + Timescale | 15 | ✅ |
| Cache | Redis | 7 | ✅ |
| Job Queue | BullMQ | 2.x | ✅ |
| Testing | Vitest | Latest | ✅ |
| API Docs | Swagger/OpenAPI | 3.0 | ✅ |
| **External APIs** | | | |
| Music | Spotify API | - | ✅ |
| LLM | Claude 3.5 Sonnet | - | ✅ |
| Voice | ElevenLabs | Professional | ✅ |
| Storage | AWS S3 / LocalStack | - | ✅ |

---

## 🔌 Core Services

### RecommendationEngine
Hybrid scoring algorithm (content + collaborative + mood + context + diversity) with intelligent caching. Generates personalized playlists per user/station in <200ms.

### LLMService
Claude 3.5 Sonnet integration with rate limiting (500 req/hr/user), smart caching (7-day TTL), and template fallback. Generates multi-host dialogue with personality consistency.

### VoiceService
ElevenLabs TTS synthesis + Redis caching + S3 storage + CloudFront presigned URLs (7-day expiry). Manages voice profiles per host with stability/similarity tuning.

### SocketManager
Real-time host transition orchestration:
- **T-20s:** Emit `track:upcoming` for client prefetch
- **T-5s:** Generate dialogue + synthesize voice asynchronously  
- **T-0s:** Broadcast `host:changed` with commentary URL

### SessionManager
Per-user/station playback state with reconnection tokens. Tracks current host, track, position. TTL: 1 hour.

---

## 📊 API Overview

**30+ endpoints** across 4 route modules:

```
GET/POST   /api/v1/auth/*      (login, callback, refresh, me, logout)
GET/POST   /api/v1/stations/*  (CRUD + playlist generation, follow)
GET/POST   /api/v1/hosts/*     (personality, schedule, voice profiles)
GET/POST   /api/v1/user/*      (preferences, history, profile, stats)
```

Complete documentation at **[http://localhost:3000/api-docs](http://localhost:3000/api-docs)** (Swagger interactive UI).

### User Preferences Contract (Normalized)

The user preferences endpoints use normalized fields across schema, routes, and runtime commentary context.

**GET** `/api/v1/user/preferences` response example:

```json
{
	"id": "pref_123",
	"userId": "u1",
	"genres": ["indie", "alt-pop"],
	"artists": ["Artist A", "Artist B"],
	"moods": ["focus", "chill"],
	"tonePreference": "conversational",
	"energyPreference": "balanced",
	"hostAffinity": ["host_morning"],
	"excludeArtists": ["Artist X"],
	"excludeGenres": ["metal"],
	"excludeTopics": ["politics"],
	"createdAt": "2023-01-01T00:00:00.000Z",
	"updatedAt": "2023-01-01T00:00:00.000Z"
}
```

**PUT** `/api/v1/user/preferences` request example:

```json
{
	"genres": ["indie", "electronic"],
	"artists": ["Artist A"],
	"moods": ["energetic"],
	"tonePreference": "witty",
	"energyPreference": "energetic",
	"hostAffinity": ["host_evening"],
	"excludeArtists": ["Artist Y"],
	"excludeGenres": ["country"],
	"excludeTopics": ["hard-news"]
}
```

Compatibility note: legacy aliases are still accepted and normalized server-side (`favoriteGenres`, `favoriteTones`, `energyLevel`, `exclusiveHosts`, `dontPlayArtists`, `dontPlayGenres`).

---

## 🧪 Testing

**308 passing unit tests**:

```bash
npm test                               # All tests, watch mode
npm run test:integration               # Integration tests (requires docker-compose)
npm test -- test/unit/services         # Only service tests
npm test -- --coverage                 # Coverage report
```

**Test Breakdown:**
- Unit tests: 308 passing in latest full unit run
- Integration tests: Available and runnable via Docker-backed local stack (`npm run test:integration`)

See [TESTING.md](TESTING.md) for full testing guide.

---

## 🎯 Project Status

**✅ Completed:**
- Database schema (15+ Prisma models)
- Core services (Recommendation, LLM, Voice, Session)
- API routes (30+ endpoints, fully documented)
- Job queue (3 recurring jobs: playlists, commentary, cache warmup)
- WebSocket real-time orchestration
- Unit tests (latest validated: 308 passing)
- ESLint strict mode + explicit return types

**Potential Next Steps:**
- Advanced features (mood curation, collaborative learning, host personalities)
- Integration tests (real DB/cache scenarios)
- Production deployment

---

## 💡 Architecture Decisions

See **[specs/ARCHITECTURE_DECISIONS.md](specs/ARCHITECTURE_DECISIONS.md)** for detailed rationale:
- Why TypeDI? (DI container, singleton management, testability)
- Why Socket.io? (Low latency, reconnection handling, broadcasting)
- Why BullMQ? (Redis-backed, exponential backoff, DLQ)
- Why PostgreSQL + Timescale? (ACID, time-series, complex queries)
- Why Redis TTL? (Cost optimization, 90% hit rate)
- Why Claude? (Dialogue quality, personality consistency)
- Why ElevenLabs? (Natural voices, pre-cloned personas)
- Why ECS Fargate? (Serverless, auto-scaling, AWS ecosystem)

---

## 🔧 Development

### Code Structure

```
src/
├── main.ts                  # Server entry point
├── bootstrap/container.ts   # TypeDI setup
├── config/env.ts           # Configuration
├── api/
│   ├── routes/             # HTTP endpoints (auth, stations, hosts, user)
│   └── middleware/         # Auth, rate limiting, validation
├── services/               # Business logic (Recommendation, LLM, Voice, Session)
├── domain/ports/           # Interfaces (DDD pattern)
├── adapters/               # Port implementations (Spotify, Claude, ElevenLabs, Redis, S3)
├── infra/                  # Infrastructure (Prisma, Redis)
├── jobs/                   # Background jobs (BullMQ queue)
└── websocket/              # Real-time (Socket.io)
```

### Essential Commands

```bash
npm run dev                 # Start with auto-reload
npm run build               # Production build
npm run lint                # Check code quality
npm run lint:fix            # Auto-fix + format
npm test                    # Unit tests
npm run test:integration    # Integration tests
npm run prisma:migrate      # Run DB migrations
npm run prisma:generate     # Generate Prisma types
```

---

## 📖 Learn More

- **Full specification?** → [specs/PRODUCT_SPEC.md](specs/PRODUCT_SPEC.md)
- **Architecture decisions?** → [specs/ARCHITECTURE_DECISIONS.md](specs/ARCHITECTURE_DECISIONS.md)
- **Testing guide?** → [TESTING.md](TESTING.md)
- **File layout?** → [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- **Version history?** → [CHANGELOG.md](../../CHANGELOG.md)
- **API endpoints?** → http://localhost:3000/api-docs (after `npm run dev`)

---

**Built with ❤️ for radio's future**
