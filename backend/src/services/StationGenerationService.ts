import 'reflect-metadata';
import { Inject, Service } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type { CachePort } from '../domain/ports/CachePort';
import type { SpotifyPort, SpotifyTrack } from '../domain/ports/SpotifyPort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';

export interface GenerateStarterStationsInput {
  count: number;
  idempotencyKey?: string;
  moodInfluence?: 'calm' | 'energetic' | 'balanced';
}

export interface StarterStationSummary {
  id: string;
  name: string;
  description: string;
  genre: string;
  vibe: string;
  mood: string;
  hosts: Array<{ id: string; name: string; personality?: string }>;
  createdAt: Date;
}

export interface GenerateStarterStationsResult {
  source: 'created' | 'existing' | 'idempotent';
  stations: StarterStationSummary[];
}

interface StationTemplate {
  name: string;
  description: string;
  genre: string;
  vibe: string;
  mood: string;
}

interface SpotifyLikePort {
  setAccessToken?: (token: string) => void;
}

const IDEMPOTENCY_TTL_SECONDS = 60 * 10;

@Service()
export class StationGenerationService {
  constructor(
    @Inject('PrismaClient') private prisma: PrismaClient,
    @Inject('CachePort') private cache: CachePort,
    @Inject('SpotifyPort') private spotify: SpotifyPort,
    @Inject('AnalyticsPort') private analytics?: AnalyticsPort
  ) {}

  async generateStarterStations(
    userId: string,
    input: GenerateStarterStationsInput
  ): Promise<GenerateStarterStationsResult> {
    const normalizedCount = Math.max(1, Math.min(5, input.count || 3));
    const idempotencyCacheKey = input.idempotencyKey
      ? `stations:starters:${userId}:${input.idempotencyKey}`
      : null;

    if (idempotencyCacheKey) {
      const cached = await this.cache.get<GenerateStarterStationsResult>(idempotencyCacheKey);
      if (cached) {
        return {
          ...cached,
          source: 'idempotent',
        };
      }
    }

    const existingStations = await this.findUserStations(userId, normalizedCount);
    if (existingStations.length > 0) {
      const result: GenerateStarterStationsResult = {
        source: 'existing',
        stations: existingStations.map((station) => this.mapStation(station)),
      };
      await this.maybeCacheIdempotentResult(idempotencyCacheKey, result);
      return result;
    }

    const templates = await this.buildStationTemplates(
      userId,
      normalizedCount,
      input.moodInfluence
    );
    const hostIds = await this.getStarterHostIds(normalizedCount);

    const createdStations = [];
    for (let i = 0; i < templates.length; i += 1) {
      const station = await this.createStationForUser(userId, templates[i], hostIds);
      createdStations.push(this.mapStation(station));
    }

    const result: GenerateStarterStationsResult = {
      source: 'created',
      stations: createdStations,
    };

    // Track analytics event for station creation
    if (this.analytics) {
      await this.analytics.trackEvent({
        name: 'stations.created',
        timestamp: new Date(),
        userId,
        properties: {
          count: createdStations.length,
          moodInfluence: input.moodInfluence,
        },
      });
    }

    await this.maybeCacheIdempotentResult(idempotencyCacheKey, result);

    return result;
  }

  private async findUserStations(userId: string, limit: number): Promise<any[]> {
    const prismaAny = this.prisma as any;

    // Handle both schema variants used in this repository: ownerId and userId.
    return prismaAny.station.findMany({
      where: {
        OR: [{ ownerId: userId }, { userId }],
      },
      take: limit,
      orderBy: { createdAt: 'asc' },
      include: {
        hosts: true,
      },
    });
  }

  private async buildStationTemplates(
    userId: string,
    count: number,
    moodInfluence?: 'calm' | 'energetic' | 'balanced'
  ): Promise<StationTemplate[]> {
    const prismaAny = this.prisma as any;

    const preference = await prismaAny.userPreference.findUnique({
      where: { userId },
    });

    const preferredGenres: string[] = preference?.genres?.length
      ? preference.genres
      : ['mixed', 'indie', 'electronic'];
    const topArtists = await this.loadTopArtistNames(userId);

    const templates: StationTemplate[] = [
      {
        name: `Your ${this.toTitleCase(preferredGenres[0])} Discovery`,
        description: this.buildDescription(preferredGenres[0], topArtists),
        genre: preferredGenres[0],
        vibe: moodInfluence === 'energetic' ? 'high-energy' : 'balanced',
        mood: moodInfluence === 'calm' ? 'chill' : 'balanced',
      },
      {
        name: 'Momentum Mix',
        description: this.buildDescription(preferredGenres[1] || preferredGenres[0], topArtists),
        genre: preferredGenres[1] || preferredGenres[0],
        vibe: 'energetic',
        mood: moodInfluence === 'calm' ? 'focused' : 'energetic',
      },
      {
        name: 'Late Night Drift',
        description: this.buildDescription(preferredGenres[2] || preferredGenres[0], topArtists),
        genre: preferredGenres[2] || preferredGenres[0],
        vibe: 'chill',
        mood: moodInfluence === 'energetic' ? 'uplifting' : 'calm',
      },
    ];

    return templates.slice(0, count);
  }

  private async loadTopArtistNames(userId: string): Promise<string[]> {
    const prismaAny = this.prisma as any;
    const user = await prismaAny.user.findUnique({
      where: { id: userId },
      select: { accessToken: true },
    });

    const spotifyWithTokenSetter = this.spotify as SpotifyPort & SpotifyLikePort;
    if (!user?.accessToken || typeof spotifyWithTokenSetter.setAccessToken !== 'function') {
      return [];
    }

    try {
      spotifyWithTokenSetter.setAccessToken(user.accessToken);
      const topTracks = await this.spotify.getUserTopTracks(userId, 20);
      return this.extractTopArtists(topTracks);
    } catch {
      return [];
    }
  }

  private extractTopArtists(tracks: SpotifyTrack[]): string[] {
    const countByArtist = new Map<string, number>();
    for (const track of tracks) {
      for (const artist of track.artists || []) {
        countByArtist.set(artist.name, (countByArtist.get(artist.name) || 0) + 1);
      }
    }

    return [...countByArtist.entries()]
      .sort((a, b) => b[1] - a[1])
      .slice(0, 3)
      .map(([artist]) => artist);
  }

  private async getStarterHostIds(maxHosts: number): Promise<string[]> {
    const prismaAny = this.prisma as any;
    const hosts = await prismaAny.host.findMany({
      orderBy: { createdAt: 'asc' },
      take: Math.max(1, Math.min(3, maxHosts)),
    });

    return hosts.map((host: any) => host.id);
  }

  private async createStationForUser(
    userId: string,
    template: StationTemplate,
    hostIds: string[]
  ): Promise<any> {
    const prismaAny = this.prisma as any;

    const baseData: Record<string, any> = {
      name: template.name,
      description: template.description,
      genre: template.genre,
      vibe: template.vibe,
      mood: template.mood,
      theme: template.genre,
      hosts: {
        connect: hostIds.map((id) => ({ id })),
      },
    };

    try {
      return await prismaAny.station.create({
        data: {
          ...baseData,
          userId,
        },
        include: { hosts: true },
      });
    } catch {
      return prismaAny.station.create({
        data: {
          ...baseData,
          ownerId: userId,
        },
        include: { hosts: true },
      });
    }
  }

  private buildDescription(genre: string, topArtists: string[]): string {
    if (topArtists.length === 0) {
      return `Personalized ${genre} station generated from your Spotify taste profile.`;
    }

    return `A ${genre} blend inspired by ${topArtists.join(', ')} and your recent listening.`;
  }

  private toTitleCase(input: string): string {
    return input
      .split(/[\s_-]+/)
      .filter(Boolean)
      .map((token) => token.charAt(0).toUpperCase() + token.slice(1).toLowerCase())
      .join(' ');
  }

  private mapStation(station: any): StarterStationSummary {
    return {
      id: station.id,
      name: station.name,
      description: station.description || '',
      genre: station.genre || station.theme || 'mixed',
      vibe: station.vibe || 'balanced',
      mood: station.mood || 'balanced',
      hosts: (station.hosts || []).map((host: any) => ({
        id: host.id,
        name: host.name,
        personality: host.personality,
      })),
      createdAt: station.createdAt || new Date(),
    };
  }

  private async maybeCacheIdempotentResult(
    idempotencyCacheKey: string | null,
    value: GenerateStarterStationsResult
  ): Promise<void> {
    if (!idempotencyCacheKey) {
      return;
    }

    await this.cache.set(idempotencyCacheKey, value, IDEMPOTENCY_TTL_SECONDS);
  }
}
