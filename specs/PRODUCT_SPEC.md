# Product Specification: WannaBeats AI-Powered Radio Platform

**Status:** Backend 85% complete | Frontend 100% complete

---

## Project Vision

Build a next-generation personalized radio platform where AI hosts conduct real-time commentary between songs, powered by Spotify's music catalog and Claude's dialogue generation. Think "having your own radio station with a personality" — not just a playlist.

**Key Differentiators:**
- **Real-time host transitions:** 5-second orchestration for seamless commentary playback
- **Hybrid recommendations:** Content + collaborative filtering, not simple user-based suggestions
- **Multi-host support:** Schedule multiple personalities per station (sports commentator, DJ, etc.)
- **Aggressive caching:** 90% cache hit rate keeps API costs under control
- **Production-ready from day one:** Monitoring, error handling, rate limiting built in

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Client (Mobile)                      │
│  Flutter iOS/Android  │ Real-time WebSocket + Audio    │
└────────────┬──────────────────────────┬─────────────────┘
             │ REST + WebSocket         │
             ▼                          ▼
┌────────────────────────────────────────────────────────┐
│              Backend (Node.js + TypeScript)            │
│  ─────────────────────────────────────────────────  │
│  Express.js Routes   │ Socket.io Real-time Manager    │
│  ─────────────────────────────────────────────────  │
│  Services (Hybrid Recommendations, LLM, Voice)       │
│  ─────────────────────────────────────────────────  │
│  Adapters (Spotify, Claude, ElevenLabs, S3, Redis)  │
└────────────┬──────────────────────────┬───────────────┘
             │ HTTP                    │ WebSocket
             ▼                         ▼
┌────────────────────────────────────────────────────────┐
│     External Services & Infrastructure                 │
├────────────────────────────────────────────────────────┤
│ Spotify (music)  │ Claude (LLM)   │ ElevenLabs (voice) │
│ PostgreSQL (DB)  │ Redis (cache)  │ S3 + CloudFront    │
│ Bull (jobs)      │ Local Docker   │ AWS ECS Fargate    │
└────────────────────────────────────────────────────────┘
```

---

## Implemented Features

**Backend Services:**
- RecommendationEngine: 6-factor hybrid scoring with caching
- LLMService: Claude integration with rate limiting and caching
- VoiceService: ElevenLabs TTS with S3 storage
- SessionManager: Per-user/station session management
- SocketManager: Real-time host transitions

**Frontend:**
- Flutter app with OAuth, station generation, real-time playback
- Audio experience with background playback and lock-screen controls
- Polished UX with human-readable metadata

**Infrastructure:**
- PostgreSQL database with Prisma ORM
- Redis caching
- Docker Compose for local development
- Job queue with BullMQ

**API:**
- 30+ REST endpoints with Swagger documentation
- WebSocket for real-time events

---

## Tech Stack

### Backend

| Component | Version | Purpose | Status |
|-----------|---------|---------|--------|
| Node.js | 20 LTS | Runtime | ✅ |
| TypeScript | 5.1+ | Type safety | ✅ |
| Express.js | 4.x | Web framework | ✅ |
| Socket.io | 4.x | Real-time | ✅ |
| TypeDI | 0.10 | DI container | ✅ |
| Prisma | 5.x | ORM | ✅ |
| PostgreSQL | 15 + Timescale | Database | ✅ |
| Redis | 7 | Cache | ✅ |
| Bull | 2.0 | Job queue | ✅ |
| Vitest | Latest | Testing | ✅ |
| swagger-jsdoc | 6.x | API docs | ✅ |

### Frontend

| Component | Version | Purpose | Status |
|-----------|---------|---------|--------|
| Flutter | 3.x (Dart 3.3.3) | Mobile framework | ✅ |
| Riverpod | 2.6.1 + Freezed 2.5.8 | State management | ✅ |
| Dio | 5.x | HTTP client | ✅ |
| just_audio | 0.9.44 + background | Audio playback | ✅ |
| Socket.io-client | 1.x | Real-time | ✅ |
| go_router | 13.2.5 | Navigation | ✅ |
| flutter_secure_storage | - | Auth token storage | ✅ |

### External Services

| Service | Tier | Use Case | Status |
|---------|------|----------|--------|
| Spotify API | Premium | Music, recommendations | ✅ Integrated |
| Claude API | N/A | LLM dialogue generation | ✅ Integrated |
| ElevenLabs | Professional | TTS voice synthesis | ✅ Integrated |
| AWS S3 | Standard | Voice file storage | ✅ Ready |
| AWS CloudFront | Standard | CDN delivery | ⏳ Pending AWS setup |
| AWS RDS | db.t3.small | Production database | ⏳ Pending AWS setup |
| AWS ElastiCache | cache.t3.micro | Production cache | ⏳ Pending AWS setup |

---

## Key Design Decisions

See [ARCHITECTURE_DECISIONS.md](ARCHITECTURE_DECISIONS.md) for detailed rationale on:

1. **TypeDI** for DI (vs. tsyringe, manual DI)
2. **Socket.io** for real-time (vs. polling, WebSub)
3. **BullMQ** for job queue (vs. Bee-Queue, AWS SQS)
4. **PostgreSQL** with Timescale (vs. NoSQL, cloud-native)
5. **Redis** with TTL eviction (vs. DynamoDB, Memcached)
6. **Claude 3.5 Sonnet** for LLM (vs. GPT-4, open-source)
7. **ElevenLabs** for voice (vs. Google TTS, AWS Polly, open-source)
8. **REST + WebSocket** for API (vs. GraphQL, gRPC)
9. **Flutter** for mobile (vs. React Native, native)
10. **AWS ECS Fargate** for deployment (vs. Kubernetes, Heroku)

---

## Current Status Summary

### Completion Dashboard

| Component | Status | Completion |
|-----------|--------|-----------|
| DB Schema + Docker | ✅ | 100% |
| DI Container | ✅ | 100% |
| Spotify Integration | ✅ | 100% |
| RecommendationEngine | ✅ | 100% |
| LLMService | ✅ | 100% |
| VoiceService | ✅ | 100% |
| SessionManager | ✅ | 100% |
| SocketManager | ✅ | 100% |
| BullMQ Job Queue | ✅ | 100% |
| Caching Strategy | ✅ | 100% |
| API Routes (30+) | ✅ | 100% |
| Swagger/OpenAPI | ✅ | 100% |
| Flutter Auth & Bootstrap | ✅ | 100% |
| Flutter Realtime Socket | ✅ | 100% |
| Flutter Audio & UX | ✅ | 100% |
| Unit Tests | ✅ | 100% |
| Integration Tests | ⏳ | 5% |
| Overall Backend | ✅ | **85%** |
| Overall Frontend | ✅ | **100%** |
| Overall Project | 🟨 | **60%** |

---

## Cost Model (Estimated)

### Per-User Monthly Cost (1K DAU average)

| Service | Volume | Cost/Unit | Monthly |
|---------|--------|-----------|---------|
| **Spotify API** | ~10 req/user/day | $0 (prepaid) | Included |
| **Claude API** | 1K DAU × 10 miss/day | $0.0015/req | $15 |
| **ElevenLabs** | 1K DAU × 5 miss/day | $0.0012/synth | $60 |
| **AWS RDS** | db.t3.small | $29.73 | $30 |
| **AWS ElastiCache** | cache.t3.micro | $15.26 | $15 |
| **AWS S3** | ~1K hr × voice files | $0.023 | $20 |
| **AWS CloudFront** | ~10GB/month | $0.085/GB | $10 |
| **AWS ECS Fargate** | 5 tasks × 24h | $0.049/vCPU-hr | $60 |
| **Monitoring** | CloudWatch + Sentry | $0 (free tier) | $0 |
| **Total** | | | **~$210/month** |
| **Per DAU** | 1K users | | **$0.21/user/month** |
