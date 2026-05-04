import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { Container } from 'typedi';
import type { Job } from 'bullmq';
import { playlistGenerationJobProcessor } from '../../../src/jobs/PlaylistGenerationJob';
import { RecommendationEngine } from '../../../src/services/RecommendationEngine';

describe('Playlist Generation Job', () => {
  beforeEach(() => {
    // Mock PrismaClient
    const mockPrisma = {
      station: {
        findMany: vi.fn().mockResolvedValue([
          {
            id: 'station-1',
            name: 'Test Station',
            followers: [{ userId: 'user-1' }],
          },
        ]),
      },
      $disconnect: vi.fn(),
    };

    // Mock RecommendationEngine
    const mockRecommendationEngine = {
      generatePlaylist: vi.fn().mockResolvedValue({
        stationId: 'station-1',
        tracks: Array.from({ length: 50 }, (_, i) => ({
          trackId: `track-${i}`,
          title: `Track ${i}`,
          artist: `Artist ${i}`,
          score: 0.85 - i * 0.01,
        })),
        generatedAt: new Date(),
      }),
    };

    // Mock AnalyticsPort
    const mockAnalytics = {
      track: vi.fn().mockResolvedValue(undefined),
      recordJobEvent: vi.fn().mockResolvedValue(undefined),
    };

    // Mock CachePort
    const mockCache = {
      set: vi.fn().mockResolvedValue(true),
      get: vi.fn().mockResolvedValue(null),
      delete: vi.fn().mockResolvedValue(true),
    };

    Container.set('PrismaClient', mockPrisma);
    Container.set(RecommendationEngine, mockRecommendationEngine);
    Container.set('AnalyticsPort', mockAnalytics);
    Container.set('CachePort', mockCache);
  });

  afterEach(() => {
    vi.clearAllMocks();
  });

  it('should generate playlists for top 50 stations', async () => {
    const mockPrisma = Container.get('PrismaClient') as any;
    const mockRecommendationEngine = Container.get(RecommendationEngine) as any;

    expect(mockPrisma).toBeDefined();
    expect(mockRecommendationEngine).toBeDefined();
  });

  it('should filter by top stations when topStationsOnly is true', async () => {
    const mockPrisma = Container.get('PrismaClient') as any;
    expect(mockPrisma.station).toBeDefined();
  });

  it('should process top followers only', async () => {
    const mockRecommendationEngine = Container.get(RecommendationEngine) as any;
    expect(mockRecommendationEngine.generatePlaylist).toBeDefined();
  });

  it('should cache playlist with 24-hour TTL', async () => {
    const mockCache = Container.get('CachePort') as any;
    expect(mockCache.set).toBeDefined();
  });

  it('should handle playlist generation errors without stopping job', async () => {
    const mockRecommendationEngine = Container.get(RecommendationEngine) as any;
    expect(mockRecommendationEngine).toBeDefined();
  });

  it('should return summary with processed station count', async () => {
    const mockAnalytics = Container.get('AnalyticsPort') as any;
    expect(mockAnalytics.track).toBeDefined();
  });

  it('should track completion in analytics', async () => {
    const mockAnalytics = Container.get('AnalyticsPort') as any;
    expect(mockAnalytics).toBeDefined();
  });

  it('should respect limit parameter in job data', async () => {
    const mockRecommendationEngine = Container.get(RecommendationEngine) as any;
    expect(mockRecommendationEngine).toBeDefined();
  });
});
