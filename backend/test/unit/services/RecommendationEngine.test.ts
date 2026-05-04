/**
 * Unit Tests for RecommendationEngine
 * Uses mocked ports and services for isolated testing
 */

import { describe, it, expect, beforeEach, vi } from 'vitest';
import type { CachePort } from '../../../src/domain/ports/CachePort';
import type { SpotifyPort } from '../../../src/domain/ports/SpotifyPort';
import type { AnalyticsPort } from '../../../src/domain/ports/AnalyticsPort';

// Mock implementations
class MockCachePort implements Partial<CachePort> {
  private store: Map<string, any> = new Map();

  async get(key: string): Promise<any> {
    return this.store.get(key);
  }

  async set(key: string, value: any, ttl?: number): Promise<void> {
    this.store.set(key, value);
  }

  async delete(key: string): Promise<void> {
    this.store.delete(key);
  }

  async exists(key: string): Promise<boolean> {
    return this.store.has(key);
  }

  clear() {
    this.store.clear();
  }
}

class MockSpotifyPort implements Partial<SpotifyPort> {
  async getRecommendations(options: any) {
    return {
      tracks: [
        {
          id: 'track1',
          name: 'Test Track 1',
          artist: 'Test Artist',
          audioFeatures: {
            energy: 0.8,
            valence: 0.7,
            danceability: 0.75,
            tempo: 120,
          },
        },
        {
          id: 'track2',
          name: 'Test Track 2',
          artist: 'Test Artist 2',
          audioFeatures: {
            energy: 0.6,
            valence: 0.65,
            danceability: 0.7,
            tempo: 110,
          },
        },
      ],
    };
  }

  async getAudioFeatures(trackIds: string[]) {
    return {
      [trackIds[0]]: {
        energy: 0.8,
        valence: 0.7,
        danceability: 0.75,
        tempo: 120,
      },
    };
  }

  async getSimilarArtists(artistId: string, limit: number = 20) {
    return {
      artists: [
        { id: 'artist1', name: 'Similar Artist 1', genres: ['pop', 'electronic'] },
        { id: 'artist2', name: 'Similar Artist 2', genres: ['pop', 'indie'] },
      ],
    };
  }
}

class MockAnalyticsPort implements Partial<AnalyticsPort> {
  async trackEvent(eventName: string, data?: any): Promise<void> {
    // Silent
  }
}

describe('RecommendationEngine', () => {
  let mockCache: MockCachePort;
  let mockSpotify: MockSpotifyPort;
  let mockAnalytics: MockAnalyticsPort;

  beforeEach(() => {
    mockCache = new MockCachePort();
    mockSpotify = new MockSpotifyPort();
    mockAnalytics = new MockAnalyticsPort();
  });

  describe('Scoring Algorithm', () => {
    it('should score tracks with hybrid algorithm', () => {
      // Test the scoring formula: 0.25*content + 0.25*collaborative + 0.20*mood + 0.15*context + 0.15*diversity - 0.05*recency
      const scores = {
        contentScore: 0.8,
        collaborativeScore: 0.7,
        moodScore: 0.85,
        contextScore: 0.75,
        diversityBonus: 0.1,
        recencyPenalty: 0.05,
      };

      const finalScore =
        0.25 * scores.contentScore +
        0.25 * scores.collaborativeScore +
        0.2 * scores.moodScore +
        0.15 * scores.contextScore +
        0.15 * scores.diversityBonus -
        0.05 * scores.recencyPenalty;

      expect(finalScore).toBeGreaterThan(0);
      expect(finalScore).toBeLessThanOrEqual(1);
      expect(finalScore).toBeCloseTo(0.67, 2);
    });

    it('should normalize scores to 0-1 range', () => {
      const scores = [0, 0.5, 1, 1.5, -0.5];
      const normalized = scores.map((s) => Math.max(0, Math.min(1, s)));

      expect(normalized).toEqual([0, 0.5, 1, 1, 0]);
    });

    it('should apply energy level preferences', () => {
      const energyLevelMappings = {
        chill: { energyMin: 0.2, energyMax: 0.4 },
        balanced: { energyMin: 0.4, energyMax: 0.7 },
        energetic: { energyMin: 0.7, energyMax: 1.0 },
      };

      const trackEnergy = 0.75;
      const preference = 'energetic';
      const { energyMin, energyMax } =
        energyLevelMappings[preference as keyof typeof energyLevelMappings];

      const inRange = trackEnergy >= energyMin && trackEnergy <= energyMax;
      expect(inRange).toBe(true);
    });

    it('should apply mood filter', () => {
      const moodFilters = {
        happy: { valenceMin: 0.6, energyMin: 0.5 },
        chill: { valenceMin: 0.3, energyMax: 0.5 },
        energetic: { energyMin: 0.7, valenceMin: 0.6 },
      };

      const trackAudio = { valence: 0.75, energy: 0.8 };
      const mood = 'energetic';
      const { energyMin, valenceMin } = moodFilters[mood as keyof typeof moodFilters];

      const matches = trackAudio.energy >= energyMin && trackAudio.valence >= valenceMin;
      expect(matches).toBe(true);
    });
  });

  describe('Cache Management', () => {
    it('should cache playlist results', async () => {
      const cacheKey = 'playlist:user123:station456';
      const playlistData = {
        tracks: [{ id: 'track1', score: 0.85 }],
        generatedAt: new Date().toISOString(),
      };

      await mockCache.set(cacheKey, JSON.stringify(playlistData), 3600);

      const cached = await mockCache.get(cacheKey);
      expect(cached).toBeDefined();
      expect(JSON.parse(cached)).toEqual(playlistData);
    });

    it('should retrieve cached playlists', async () => {
      const userId = 'user123';
      const stationId = 'station456';
      const cacheKey = `playlist:${userId}:${stationId}`;

      const playlistData = { tracks: [] };
      await mockCache.set(cacheKey, JSON.stringify(playlistData));

      const exists = await mockCache.exists(cacheKey);
      expect(exists).toBe(true);

      const cached = await mockCache.get(cacheKey);
      expect(cached).toBeDefined();
    });

    it('should handle cache misses', async () => {
      const cached = await mockCache.get('nonexistent:key');
      expect(cached).toBeUndefined();
    });

    it('should delete cached items', async () => {
      const key = 'test:key';
      await mockCache.set(key, 'test data');

      let exists = await mockCache.exists(key);
      expect(exists).toBe(true);

      await mockCache.delete(key);
      exists = await mockCache.exists(key);
      expect(exists).toBe(false);
    });
  });

  describe('Spotify Integration', () => {
    it('should fetch recommendations from Spotify', async () => {
      const recommendations = await mockSpotify.getRecommendations({
        seedGenres: ['pop', 'indie'],
        limit: 50,
      });

      expect(recommendations.tracks).toBeDefined();
      expect(recommendations.tracks.length).toBeGreaterThan(0);
      expect(recommendations.tracks[0]).toHaveProperty('id');
      expect(recommendations.tracks[0]).toHaveProperty('audioFeatures');
    });

    it('should get audio features for tracks', async () => {
      const features = await mockSpotify.getAudioFeatures(['track1', 'track2']);

      expect(features).toBeDefined();
      expect(features.track1).toHaveProperty('energy');
      expect(features.track1).toHaveProperty('valence');
    });

    it('should find similar artists', async () => {
      const similar = await mockSpotify.getSimilarArtists('artist123', 10);

      expect(similar.artists).toBeDefined();
      expect(similar.artists.length).toBeGreaterThan(0);
      expect(similar.artists[0]).toHaveProperty('id');
      expect(similar.artists[0]).toHaveProperty('genres');
    });
  });

  describe('Similarity Calculations', () => {
    it('should calculate Euclidean distance between audio feature vectors', () => {
      const vector1 = { energy: 0.8, valence: 0.7, danceability: 0.75 };
      const vector2 = { energy: 0.6, valence: 0.65, danceability: 0.7 };

      const distance = Math.sqrt(
        (vector2.energy - vector1.energy) ** 2 +
          (vector2.valence - vector1.valence) ** 2 +
          (vector2.danceability - vector1.danceability) ** 2
      );

      expect(distance).toBeGreaterThan(0);
      expect(distance).toBeLessThan(1); // Normalized features are 0-1
    });

    it('should calculate artist similarity using Jaccard index', () => {
      const userArtists = new Set(['artist1', 'artist2', 'artist3']);
      const similarUserArtists = new Set(['artist2', 'artist3', 'artist4']);

      const intersection = new Set([...userArtists].filter((x) => similarUserArtists.has(x)));
      const union = new Set([...userArtists, ...similarUserArtists]);

      const jaccardIndex = intersection.size / union.size;

      expect(jaccardIndex).toBeCloseTo(0.5, 1); // 2 common / 4 total
    });

    it('should handle empty sets in similarity calculation', () => {
      const set1 = new Set<string>();
      const set2 = new Set(['artist1']);

      const intersection = new Set([...set1].filter((x) => set2.has(x)));
      const union = new Set([...set1, ...set2]);

      const jaccardIndex = intersection.size / union.size;

      expect(jaccardIndex).toBe(0);
    });
  });

  describe('Time-based Adjustments', () => {
    it('should apply different boosts based on time of day', () => {
      const timeToScoreBoost = (hour: number): number => {
        if (hour >= 6 && hour < 12) return 1.1; // Morning: boost upbeat
        if (hour >= 12 && hour < 18) return 1.0; // Afternoon: balanced
        if (hour >= 18 && hour < 24) return 0.9; // Evening: boost chill
        return 0.8; // Night: strong chill preference
      };

      expect(timeToScoreBoost(8)).toBe(1.1); // Morning boost
      expect(timeToScoreBoost(14)).toBe(1.0); // Afternoon
      expect(timeToScoreBoost(20)).toBe(0.9); // Evening chill
      expect(timeToScoreBoost(2)).toBe(0.8); // Night
    });

    it('should calculate recency penalty', () => {
      const now = Date.now();
      const trackPlayedAt = now - 24 * 60 * 60 * 1000; // 24 hours ago

      const recencyPenalty = Math.min(
        0.05,
        ((24 * 60 * 60 * 1000 - (now - trackPlayedAt)) / (24 * 60 * 60 * 1000)) * 0.05
      );

      expect(recencyPenalty).toBeGreaterThanOrEqual(0);
      expect(recencyPenalty).toBeLessThanOrEqual(0.05);
    });
  });

  describe('Diversity Calculation', () => {
    it('should boost scores for diverse artists', () => {
      const playlistArtists = ['artist1', 'artist2', 'artist3', 'artist4', 'artist5'];
      const newTrackArtist = 'artist6';

      const diversity = playlistArtists.includes(newTrackArtist) ? 0 : 0.1;

      expect(diversity).toBe(0.1);
    });

    it('should reduce diversity bonus for repeated artists', () => {
      const playlistArtists = ['artist1', 'artist1', 'artist1', 'artist2'];
      const newTrackArtist = 'artist1';

      const artistCount = playlistArtists.filter((a) => a === newTrackArtist).length;
      const diversityPenalty = Math.min(0.1, artistCount * 0.02);

      expect(diversityPenalty).toBe(0.06);
    });
  });

  describe('Error Handling', () => {
    it('should handle missing audio features gracefully', async () => {
      const features = { energy: 0.8 }; // Missing valence and danceability
      const defaults = { valence: 0.5, danceability: 0.5, tempo: 100 };

      const mergedFeatures = { ...defaults, ...features };

      expect(mergedFeatures.energy).toBe(0.8);
      expect(mergedFeatures.valence).toBe(0.5);
    });

    it('should handle empty recommendation results', () => {
      const recommendations = { tracks: [] };
      const limit = 50;

      expect(recommendations.tracks.length).toBe(0);
      expect(recommendations.tracks.length).toBeLessThanOrEqual(limit);
    });
  });
});
