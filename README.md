# WannaBeats: AI-Powered Radio Platform

Build next-generation personalized radio where AI hosts conduct real-time commentary between songs, powered by Spotify's music catalog, Claude's dialogue generation, and ElevenLabs voice synthesis.

**Status:** Backend ✅ 85% | Frontend ✅ 100% | Deployment ⏳ 0% → **Overall: 60% complete**

---

## Quick Navigation

### 📖 Getting Started
- **[Roadmap](ROADMAP.md)** — Product vision and potential features
- **[Product Spec](specs/PRODUCT_SPEC.md)** — Tech stack, architecture, cost model
- **[Architecture Decisions](specs/ARCHITECTURE_DECISIONS.md)** — Why key choices exist

### 🔧 Backend
- **[Backend README](backend/README.md)** — Backend quick start, project structure
- **[Testing](backend/TESTING.md)** — Test strategy, commands, coverage

### 📱 Mobile
- **[Mobile README](mobile/README.md)** — Flutter quick start, features
- **[Mobile Architecture](specs/MOBILE_ARCHITECTURE.md)** — Design decisions (Riverpod, Freezed, Socket.io)
- **[Mobile Testing](mobile/TESTING.md)** — Test layers, commands, strategies

---

## What Is This?

WannaBeats is an AI-powered radio platform where:
- **Users** create personalized stations (e.g., "Jazz for Work") and tune in
- **Backends** orchestrate real-time transitions: track → AI host commentary → next track
- **LLMs** (Claude) generate contextual dialogue based on track info and user preferences
- **Voice Synthesis** (ElevenLabs) creates host voices
- **Caching** keeps costs low with 90% hit rates on commentary and audio

### Key Features
- ✅ Real-time host transitions (5-second orchestration)
- ✅ Hybrid recommendations (content + collaborative + mood + context)
- ✅ Background audio playback with lock-screen controls
- ✅ Seamless reconnection on network interruptions
- ✅ Production-ready monitoring + cost tracking

---

## Project Structure

```
wannabeats/
│
├── backend/                          ← Node.js + TypeScript
│   ├── README.md                     ← Backend quick start
│   ├── PRODUCT_SPEC.md              ← Tech stack, architecture, cost model
│   ├── ARCHITECTURE_DECISIONS.md     ← Design rationale (ADRs)
│   ├── TESTING.md                    ← Test strategy + commands
│   ├── QUICK_REFERENCE.md            ← File map + patterns
│   ├── FRONTEND_READINESS.md         ← API contracts for mobile
│   ├── src/                          ← Application code
│   ├── test/                         ← Unit + integration tests
│   ├── prisma/                       ← DB schema + migrations
│   ├── docker-compose.yml            ← Local services
│   └── package.json
│
├── mobile/                           ← Flutter + Dart
│   ├── README.md                     ← Mobile quick start
│   ├── ARCHITECTURE.md               ← Design decisions
│   ├── TESTING.md                    ← Test strategy + layers
│   ├── QUICK_START.md                ← Setup checklist (optional rename from FLUTTER_QUICK_START.md)
│   ├── SETUP_GUIDE.md                ← Full install guide (optional rename from FLUTTER_SETUP.md)
│   ├── lib/                          ← Flutter app code
│   ├── test/                         ← Unit + widget tests
│   ├── pubspec.yaml
│   └── web/                          ← Web target (optional)
│
└── infrastructure/                   ← (Placeholder for IaC, TBD)
```

---

## Current Status

### Backend ✅ 85% Complete
- Core services implemented (recommendations, LLM, voice, sessions)
- 676/676 tests passing
- All 30+ API endpoints working
- Docker Compose running locally

### Frontend ✅ 100% Complete
- Flutter app with full MVP features
- 13/13 tests passing
- Session continuity, realtime resilience, mobile audio, product UX
- All screens implemented

### Infrastructure
- Local development setup complete
- Production deployment foundations in place

---

## Getting Started

### Backend
```bash
cd backend
docker-compose up -d
npm run dev
# Server runs on http://localhost:3000
# API docs: http://localhost:3000/api-docs
```

### Mobile
```bash
cd mobile
flutter pub get
flutter pub run build_runner build
flutter run -d iPhone  # or your emulator
```

Both can run simultaneously — mobile talks to backend on `localhost:3000`.

---

## Documentation Philosophy

**Three scopes, three folders:**
1. **Strategic** (root) — For everyone: roadmap, priorities, architecture overview
2. **Backend** (backend/) — For backend devs: specification, decisions, testing, source code
3. **Mobile** (mobile/) — For mobile devs: architecture, testing, Flutter setup

**Avoid scattering context.** When in doubt:
- Backend question? Check `backend/` folder docs
- Mobile question? Check `mobile/` folder docs
- Strategic question? Check root docs

---

## Key Metrics

| Metric | Status | Target |
|--------|--------|--------|
| **Backend Tests** | 676/676 ✅ | >80% coverage |
| **Mobile Tests** | 13/13 ✅ | >75% coverage |
| **API Endpoints** | 30+ ✅ | All documented |
| **Cost/DAU** | ~$0.21 | <$0.50 |
| **Cache Hit Rate** | 90% ✅ | >85% |
| **Latency (p99)** | <100ms | <200ms |

---

## Tech Stack

**Backend:**
- Node.js 20 + TypeScript
- Express.js + Socket.io
- PostgreSQL 15 + Timescale
- Redis 7
- BullMQ (jobs)
- Vitest (testing)

**Frontend:**
- Flutter 3.x + Dart
- Riverpod 2.6.1 (state)
- Freezed 2.5.8 (models)
- Socket.io-client
- just_audio (playback)

**External:**
- Spotify API
- Claude 3.5 Sonnet
- ElevenLabs TTS
- AWS (S3, CloudFront, ECS, RDS, ElastiCache)

---

## Contributing

See backend and mobile READMEs for development setup.

---

## Support

- **Backend issues?** Check [backend/QUICK_REFERENCE.md](backend/QUICK_REFERENCE.md)
- **Mobile issues?** Check [mobile/TESTING.md](mobile/TESTING.md)
- **Architecture questions?** Check [specs/ARCHITECTURE_DECISIONS.md](specs/ARCHITECTURE_DECISIONS.md) and [specs/MOBILE_ARCHITECTURE.md](specs/MOBILE_ARCHITECTURE.md)
- **Feature roadmap?** See [ROADMAP.md](ROADMAP.md)

---

**Last Updated:** March 30, 2026 | **Status:** MVP Complete, Deployment Pending
