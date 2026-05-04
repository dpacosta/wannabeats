import 'reflect-metadata';
import { beforeAll, afterAll, beforeEach, afterEach, vi } from 'vitest';
import { PrismaClient } from '@prisma/client';
import Redis from 'ioredis';
import path from 'path';

let prisma: PrismaClient;
let redis: Redis | null = null;

export async function setupTestDb() {
  // Use SQLite for testing (in-memory or file-based)
  const dbUrl = process.env.DATABASE_URL || `file:${path.join(__dirname, '../../.test.db')}`;

  prisma = new PrismaClient({
    datasources: {
      db: {
        url: dbUrl,
      },
    },
  });

  // Try to connect to Redis, but don't fail if it's not available
  try {
    redis = new Redis(process.env.REDIS_URL || 'redis://localhost:6379/1', {
      retryStrategy: () => null, // Don't retry
      lazyConnect: true,
    });
    await redis.connect();
    await redis.flushdb();
  } catch (error) {
    console.warn('Redis not available, using mock cache adapter');
    redis = null;
  }

  // Run Prisma migrations for SQLite
  try {
    await prisma.$executeRawUnsafe(`PRAGMA foreign_keys = ON`);
  } catch (error) {
    // SQLite might not support this, that's ok
  }

  return { prisma, redis };
}

export async function cleanupTestDb() {
  if (redis) {
    try {
      await redis.flushdb();
      redis.disconnect();
    } catch (error) {
      // Redis might already be disconnected
    }
  }
  if (prisma) await prisma.$disconnect();
}

export function mockSpotifyAdapter() {
  return {
    getRecommendations: vi.fn().mockResolvedValue([
      {
        id: 'track-1',
        name: 'Test Track 1',
        artists: [{ id: 'artist-1', name: 'Test Artist' }],
        popularity: 75,
        energy: 0.7,
        valence: 0.8,
      },
      {
        id: 'track-2',
        name: 'Test Track 2',
        artists: [{ id: 'artist-2', name: 'Another Artist' }],
        popularity: 65,
        energy: 0.5,
        valence: 0.6,
      },
    ]),
    getTrackAudioFeatures: vi.fn().mockResolvedValue({
      energy: 0.7,
      valence: 0.8,
      danceability: 0.75,
      tempo: 120,
    }),
  };
}

export function mockClaudeAdapter() {
  return {
    generateCommentary: vi.fn().mockResolvedValue({
      scriptText:
        'Welcome to the show! Here we have Track 1 by Artist 1, and now transitioning to Track 2 by Artist 2. Great selections today!',
      durationEstimateMs: 3000,
      tokenCount: 250,
    }),
    generateCommentaryBatch: vi.fn().mockResolvedValue([
      {
        scriptText: 'Welcome to the show!',
        durationEstimateMs: 2000,
        tokenCount: 200,
      },
    ]),
    estimateTokenCost: vi.fn().mockResolvedValue(100),
    getTokenUsageStats: vi.fn().mockResolvedValue({
      tokensUsed: 10000,
      approximateCost: 0.03,
    }),
  };
}

export function mockElevenLabsAdapter() {
  return {
    synthesizeText: vi.fn().mockResolvedValue({
      storagePath: 'voice/test-audio.mp3',
      durationMs: 2500,
      characterCount: 150,
    }),
    synthesizeTextBatch: vi.fn().mockResolvedValue([
      {
        storagePath: 'voice/test-audio-1.mp3',
        durationMs: 2500,
        characterCount: 150,
      },
    ]),
    getCharacterUsage: vi.fn().mockResolvedValue({
      characterCount: 50000,
      characterLimit: 1000000,
    }),
  };
}

export function mockS3Adapter() {
  return {
    uploadFile: vi.fn().mockResolvedValue({
      key: 'voice-files/audio-123.mp3',
      url: 'https://s3.amazonaws.com/test-bucket/voice-files/audio-123.mp3',
    }),
    getPresignedUrl: vi.fn().mockResolvedValue('https://presigned-url.example.com'),
  };
}

export function mockCacheAdapter() {
  const store = new Map<string, any>();
  return {
    get: vi.fn(async (key: string) => store.get(key)),
    set: vi.fn(async (key: string, value: any, ttl?: number) => {
      store.set(key, value);
    }),
    delete: vi.fn(async (key: string) => store.delete(key)),
  };
}

export function mockAnalyticsAdapter() {
  return {
    track: vi.fn().mockResolvedValue(undefined),
    trackError: vi.fn().mockResolvedValue(undefined),
    trackCost: vi.fn().mockResolvedValue(undefined),
    trackEvent: vi.fn().mockResolvedValue(undefined),
  };
}

export async function truncateDatabase(prisma: PrismaClient) {
  try {
    if (process.env.DATABASE_URL?.includes('postgresql')) {
      // PostgreSQL: Use Prisma to delete records in reverse order of FK relationships
      await prisma.commentaryHost.deleteMany({});
      await prisma.commentaryAnalytics.deleteMany({});
      await prisma.hostVoiceProfile.deleteMany({});
      await prisma.hostPersonalityConfig.deleteMany({});
      await prisma.hostSchedule.deleteMany({});
      await prisma.stationHost.deleteMany({});
      await prisma.sessionState.deleteMany({});
      await prisma.generatedPlaylist.deleteMany({});
      await prisma.listeningHistory.deleteMany({});
      await prisma.stationFollow.deleteMany({});
      await prisma.host.deleteMany({});
      await prisma.station.deleteMany({});
      await prisma.userFollow.deleteMany({});
      await prisma.userSimilarity.deleteMany({});
      await prisma.userPreference.deleteMany({});
      await prisma.user.deleteMany({});
    }
  } catch (error) {
    console.error('Error truncating database:', error);
    throw error;
  }
}

export async function seedTestData(prisma: PrismaClient) {
  // Use timestamp to ensure unique IDs across parallel test runs
  const timestamp = Date.now();
  const userId = `test-user-${timestamp}`;

  const user = await prisma.user.create({
    data: {
      id: userId,
      email: `test-${timestamp}@example.com`,
      spotifyId: `spotify-${timestamp}`,
      displayName: 'Test User',
      preferences: {
        create: {
          genres: ['rock', 'indie', 'electronic'],
          artists: ['artist-1', 'artist-2'],
        },
      },
    },
  });

  // Create test tracks
  const tracks = await Promise.all([
    prisma.track.create({
      data: {
        spotifyId: `track-1-${timestamp}`,
        name: 'Track 1',
        artists: ['Artist 1'],
        durationMs: 240000,
        danceability: 0.7,
        energy: 0.8,
        acousticness: 0.1,
        valence: 0.7,
        tempo: 120,
      },
    }),
    prisma.track.create({
      data: {
        spotifyId: `track-2-${timestamp}`,
        name: 'Track 2',
        artists: ['Artist 2'],
        durationMs: 210000,
        danceability: 0.6,
        energy: 0.5,
        acousticness: 0.2,
        valence: 0.6,
        tempo: 100,
      },
    }),
    prisma.track.create({
      data: {
        spotifyId: `track-a-${timestamp}`,
        name: 'Track A',
        artists: ['Artist A'],
        durationMs: 230000,
        danceability: 0.65,
        energy: 0.75,
        acousticness: 0.15,
        valence: 0.65,
        tempo: 110,
      },
    }),
    prisma.track.create({
      data: {
        spotifyId: `track-b-${timestamp}`,
        name: 'Track B',
        artists: ['Artist B'],
        durationMs: 250000,
        danceability: 0.8,
        energy: 0.85,
        acousticness: 0.05,
        valence: 0.8,
        tempo: 130,
      },
    }),
    prisma.track.create({
      data: {
        spotifyId: `track-3-${timestamp}`,
        name: 'Track 3',
        artists: ['Artist 3'],
        durationMs: 200000,
        danceability: 0.5,
        energy: 0.6,
        acousticness: 0.3,
        valence: 0.5,
        tempo: 90,
      },
    }),
    prisma.track.create({
      data: {
        spotifyId: `track-4-${timestamp}`,
        name: 'Track 4',
        artists: ['Artist 4'],
        durationMs: 235000,
        danceability: 0.72,
        energy: 0.82,
        acousticness: 0.12,
        valence: 0.72,
        tempo: 115,
      },
    }),
  ]);

  const station = await prisma.station.create({
    data: {
      ownerId: user.id,
      name: 'Test Station',
      description: 'A test station',
      theme: 'balanced',
      isPublic: true,
    },
  });

  const host = await prisma.host.create({
    data: {
      name: 'Test Host',
      description: 'A test host for integration tests',
    },
  });

  // Create voice profile for host
  await prisma.hostVoiceProfile.create({
    data: {
      hostId: host.id,
      voiceId: 'test-voice-id',
      voiceName: 'Default Voice',
      stability: 0.75,
      similarityBoost: 0.75,
    },
  });

  await prisma.stationHost.create({
    data: {
      stationId: station.id,
      hostId: host.id,
    },
  });

  return { user, station, host, tracks };
}
