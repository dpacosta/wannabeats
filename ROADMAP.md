# Product Roadmap

## Vision
Wannabeats is an AI-powered music streaming platform that transforms passive listening into an engaging, commentary-driven experience. Users discover personalized radio stations hosted by AI personalities, with real-time transitions and contextual insights.

## Current Achievements
- **Backend (85% Complete):** Full API suite with Spotify integration, WebSocket sessions, LLM commentary, caching, and testing.
- **Mobile (100% Complete):** Flutter app with OAuth, station generation, real-time playback, and polished UX.
- **Infrastructure:** Docker-based local setup, PostgreSQL, Redis, and production-ready foundations.

## Potential Roadmap
### Enhanced Personalization
- Mood-based curation using Spotify audio features for tailored listening experiences.
- Time-of-day and seasonal adjustments to adapt stations dynamically.

### Social and Collaborative Features
- Collaborative learning through anonymized user preference aggregation to discover similar tastes.
- Social sharing capabilities for stations and hosts.

### Advanced Host System
- Multiple AI personalities per station with rotating schedules and custom prompts.
- User-created hosts with customizable voices and tones.

### Expanded Content
- Multi-service music compatibility (YouTube Music, Deezer, Apple Music).
- Podcast integration beyond music tracks.

### Business and Monetization
- Premium tiers: Ad-free listening, higher quality, creator tools.
- Enterprise white-label solutions.

### Launch Strategy
- Lean validation approach: Start with small cohort (10-30 users) for feedback.
- Minimal production setup: Managed databases, secure secrets, manual deployments.
- Focused testing: Critical smoke scenarios for auth, playback, and stability.
- Observability: Basic error tracking and uptime monitoring.

## Design Principles
- Ship MVP fast with core reliability.
- AI-first commentary with curated content.
- Privacy-preserving features without exposing user data.
