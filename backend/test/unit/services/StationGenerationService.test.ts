import { beforeEach, describe, expect, it, vi } from 'vitest';
import { StationGenerationService } from '../../../src/services/StationGenerationService';

describe('StationGenerationService', () => {
  let prisma: any;
  let cache: any;
  let spotify: any;
  let analytics: any;
  let service: StationGenerationService;

  beforeEach(() => {
    prisma = {
      station: {
        findMany: vi.fn().mockResolvedValue([]),
        create: vi.fn(),
      },
      userPreference: {
        findUnique: vi.fn().mockResolvedValue({
          genres: ['indie', 'electronic', 'rnb'],
        }),
      },
      user: {
        findUnique: vi.fn().mockResolvedValue({
          accessToken: 'spotify-token',
        }),
      },
      host: {
        findMany: vi.fn().mockResolvedValue([{ id: 'host-1' }, { id: 'host-2' }]),
      },
    };

    cache = {
      get: vi.fn().mockResolvedValue(null),
      set: vi.fn().mockResolvedValue(undefined),
    };

    spotify = {
      setAccessToken: vi.fn(),
      getUserTopTracks: vi.fn().mockResolvedValue([
        {
          id: 'track-1',
          artists: [{ id: 'artist-1', name: 'Artist One' }],
        },
        {
          id: 'track-2',
          artists: [{ id: 'artist-1', name: 'Artist One' }],
        },
        {
          id: 'track-3',
          artists: [{ id: 'artist-2', name: 'Artist Two' }],
        },
      ]),
    };

    analytics = {
      trackEvent: vi.fn().mockResolvedValue(undefined),
    };

    service = new StationGenerationService(prisma, cache, spotify, analytics);
  });

  it('returns cached result for repeated idempotency key', async () => {
    cache.get.mockResolvedValueOnce({
      source: 'created',
      stations: [
        {
          id: 'station-cached',
          name: 'Cached Station',
          description: 'Cached',
          genre: 'indie',
          vibe: 'balanced',
          mood: 'balanced',
          hosts: [],
          createdAt: new Date('2026-01-01T00:00:00.000Z'),
        },
      ],
    });

    const result = await service.generateStarterStations('user-1', {
      count: 2,
      idempotencyKey: 'idem-12345678',
    });

    expect(result.source).toBe('idempotent');
    expect(result.stations).toHaveLength(1);
    expect(prisma.station.findMany).not.toHaveBeenCalled();
  });

  it('returns existing stations without creating new ones', async () => {
    prisma.station.findMany.mockResolvedValueOnce([
      {
        id: 'existing-1',
        name: 'Existing Station',
        description: 'Already here',
        genre: 'indie',
        vibe: 'chill',
        mood: 'calm',
        hosts: [{ id: 'host-1', name: 'Ari Nova' }],
        createdAt: new Date('2026-01-01T00:00:00.000Z'),
      },
    ]);

    const result = await service.generateStarterStations('user-1', {
      count: 3,
      idempotencyKey: 'idem-existing',
    });

    expect(result.source).toBe('existing');
    expect(result.stations).toHaveLength(1);
    expect(prisma.station.create).not.toHaveBeenCalled();
    expect(cache.set).toHaveBeenCalledTimes(1);
  });

  it('creates requested number of starter stations when none exist', async () => {
    prisma.station.create
      .mockResolvedValueOnce({
        id: 'new-1',
        name: 'Your Indie Discovery',
        description: 'desc 1',
        genre: 'indie',
        vibe: 'balanced',
        mood: 'balanced',
        hosts: [{ id: 'host-1', name: 'Ari Nova' }],
        createdAt: new Date('2026-01-01T00:00:00.000Z'),
      })
      .mockResolvedValueOnce({
        id: 'new-2',
        name: 'Momentum Mix',
        description: 'desc 2',
        genre: 'electronic',
        vibe: 'energetic',
        mood: 'energetic',
        hosts: [{ id: 'host-2', name: 'Milo Hart' }],
        createdAt: new Date('2026-01-01T00:01:00.000Z'),
      });

    const result = await service.generateStarterStations('user-1', {
      count: 2,
      idempotencyKey: 'idem-create',
      moodInfluence: 'balanced',
    });

    expect(result.source).toBe('created');
    expect(result.stations).toHaveLength(2);
    expect(prisma.station.create).toHaveBeenCalledTimes(2);
    expect(cache.set).toHaveBeenCalledTimes(1);
    expect(analytics.trackEvent).toHaveBeenCalledTimes(1);
  });
});
