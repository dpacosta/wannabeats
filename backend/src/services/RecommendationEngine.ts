/**
 * Recommendation Engine - Hybrid scoring (content + collaborative)
 * Formula:
 *  score(track) =
 *    0.25 * contentScore(track, user) +
 *    0.25 * collaborativeScore(track, similarUsers) +
 *    0.20 * moodScore(track.energy, user.currentMood) +
 *    0.15 * contextScore(track, timeOfDay, station) +
 *    0.15 * diversityBonus(track, recentPlaylist) -
 *    0.05 * recencyPenalty(track.popularity)
 */

import 'reflect-metadata';
import { Service, Inject } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type {
  SpotifyTrack,
  SpotifyTrackAudioFeatures,
  SpotifyPort,
} from '../domain/ports/SpotifyPort';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';
import type { Config } from '../config/env';

interface UserVector {
  userId: string;
  genreVector: Record<string, number>;
  artistVector: Record<string, number>;
  moodVector: Record<string, number>;
  audioFeatureVector: Record<string, number>;
}

interface ScoredTrack {
  track: SpotifyTrack;
  score: number;
  breakdown: {
    contentScore: number;
    collaborativeScore: number;
    moodScore: number;
    contextScore: number;
    diversityBonus: number;
    recencyPenalty: number;
  };
}

interface PlaylistContext {
  mood?: string;
  timeOfDay?: string;
  stationTheme?: string;
}

@Service()
export class RecommendationEngine {
  constructor(
    @Inject('PrismaClient') private prisma: PrismaClient,
    @Inject('SpotifyPort') private spotify: SpotifyPort,
    @Inject('CachePort') private cache: CachePort,
    @Inject('AnalyticsPort') private analytics: AnalyticsPort,
    @Inject('Config') private config: Config
  ) {}

  /**
   * Generate playlist recommendations for a station
   * Returns top N recommendations scored by hybrid algorithm
   */
  async generatePlaylist(
    userId: string,
    stationId: string,
    limit: number = 20,
    context?: PlaylistContext
  ): Promise<SpotifyTrack[]> {
    const cacheKey = `playlist:${userId}:${stationId}:${JSON.stringify(context || {})}`;
    const cached = await this.cache.get<SpotifyTrack[]>(cacheKey);
    if (cached) return cached;

    try {
      // Get user preferences and listening history
      const userPreferences = await this.prisma.userPreference.findUnique({
        where: { userId },
      });

      const recentListening = await this.prisma.listeningHistory.findMany({
        where: { userId },
        orderBy: { playedAt: 'desc' },
        take: 100,
        include: { track: true },
      });

      // Get station hosts for personality-aware recommendations
      const stationHosts = await this.prisma.stationHost.findMany({
        where: { stationId },
        include: { host: { include: { personalities: true } } },
      });

      // Build user preference vector
      const userVector = this.buildUserVector(userPreferences, recentListening);

      // Find similar users (if collaborative filtering enabled)
      let similarUsers: UserVector[] = [];
      if (this.config.enableCollaborativeFiltering) {
        similarUsers = await this.findSimilarUsers(userVector, userId);
      }

      // Get candidate tracks from Spotify recommendations API
      const candidates = await this.getSpotifyRecommendations(
        userId,
        userPreferences,
        context,
        limit * 5 // Get more candidates for scoring
      );

      // Score each candidate
      const scoredTracks: ScoredTrack[] = [];
      for (const track of candidates) {
        const audioFeatures = await this.spotify.getTrackAudioFeatures(track.id);

        const score = this.scoreTrack(
          track,
          audioFeatures,
          userVector,
          similarUsers,
          recentListening.map((l) => l.track),
          context
        );

        scoredTracks.push({
          track,
          score: score.total,
          breakdown: score,
        });
      }

      // Sort by score and return top N
      const sortedTracks = scoredTracks
        .sort((a, b) => b.score - a.score)
        .slice(0, limit)
        .map((t) => t.track);

      // Cache for configured TTL
      await this.cache.set(cacheKey, sortedTracks, this.config.cachePlaylistTtl);

      return sortedTracks;
    } catch (error) {
      console.error('Recommendation engine error:', error);
      throw error;
    }
  }

  /**
   * Score a single track using multi-factor algorithm
   */
  private scoreTrack(
    track: SpotifyTrack,
    audioFeatures: SpotifyTrackAudioFeatures,
    userVector: UserVector,
    similarUsers: UserVector[],
    recentTracks: any[],
    context?: PlaylistContext
  ): {
    total: number;
    contentScore: number;
    collaborativeScore: number;
    moodScore: number;
    contextScore: number;
    diversityBonus: number;
    recencyPenalty: number;
  } {
    // Content-based scoring (genre, artist affinity, audio features)
    const contentScore = this.computeContentScore(track, audioFeatures, userVector);

    // Collaborative filtering score
    const collaborativeScore = this.computeCollaborativeScore(track, similarUsers);

    // Mood-based audio feature matching
    const moodScore = context?.mood ? this.computeMoodScore(audioFeatures, context.mood) : 0;

    // Context-aware scoring (time of day, station theme)
    const contextScore = this.computeContextScore(audioFeatures, context);

    // Diversity penalty (avoid repetition)
    const diversityBonus = this.computeDiversityBonus(track, recentTracks);

    // Recency penalty (less likely to repeat popular tracks)
    const recencyPenalty = this.computeRecencyPenalty(track);

    const total =
      0.25 * contentScore +
      0.25 * collaborativeScore +
      0.2 * moodScore +
      0.15 * contextScore +
      0.15 * diversityBonus -
      0.05 * recencyPenalty;

    return {
      total,
      contentScore,
      collaborativeScore,
      moodScore,
      contextScore,
      diversityBonus,
      recencyPenalty,
    };
  }

  /**
   * Content-based scoring using genre/artist similarity and audio features
   */
  private computeContentScore(
    track: SpotifyTrack,
    audioFeatures: SpotifyTrackAudioFeatures,
    userVector: UserVector
  ): number {
    let score = 0;

    // Artist similarity
    let artistScore = 0;
    for (const artist of track.artists) {
      artistScore = Math.max(artistScore, userVector.artistVector[artist.name] || 0);
    }
    score += artistScore * 0.5;

    // Audio features similarity (energy, valence, danceability, tempo)
    const featureSimilarity =
      (1 - Math.abs(audioFeatures.energy - (userVector.audioFeatureVector.energy || 0.5))) * 0.1 +
      (1 - Math.abs(audioFeatures.valence - (userVector.audioFeatureVector.valence || 0.5))) * 0.1 +
      (1 -
        Math.abs(
          audioFeatures.danceability - (userVector.audioFeatureVector.danceability || 0.5)
        )) *
        0.1 +
      (1 -
        Math.abs(
          (audioFeatures.tempo - 120) / 120 - (userVector.audioFeatureVector.tempo_norm || 0)
        )) *
        0.1;

    score = Math.max(0, Math.min(1, score + featureSimilarity * 0.3));

    return score;
  }

  /**
   * Collaborative filtering score: how popular is this track among similar users?
   */
  private computeCollaborativeScore(track: SpotifyTrack, similarUsers: UserVector[]): number {
    if (similarUsers.length === 0) return 0;

    let totalScore = 0;
    for (const similarUser of similarUsers) {
      const userArtistScore = Math.max(
        ...track.artists.map((artist) => similarUser.artistVector[artist.name] || 0)
      );
      totalScore += userArtistScore;
    }

    return Math.min(1, totalScore / Math.max(1, similarUsers.length));
  }

  /**
   * Mood-based scoring: match audio features to mood
   */
  private computeMoodScore(audioFeatures: SpotifyTrackAudioFeatures, mood: string): number {
    const moodFeatures: Record<string, { energy: [number, number]; valence: [number, number] }> = {
      chill: { energy: [0.3, 0.5], valence: [0.3, 0.6] },
      energetic: { energy: [0.7, 1.0], valence: [0.6, 1.0] },
      focused: { energy: [0.4, 0.7], valence: [0.3, 0.6] },
      happy: { energy: [0.7, 1.0], valence: [0.7, 1.0] },
      sad: { energy: [0.2, 0.5], valence: [0.0, 0.3] },
    };

    const target = moodFeatures[mood];
    if (!target) return 0;

    const energyMatch = this.isInRange(audioFeatures.energy, target.energy)
      ? 1
      : Math.max(
          0,
          1 - Math.abs(audioFeatures.energy - (target.energy[0] + target.energy[1]) / 2) * 2
        );
    const valenceMatch = this.isInRange(audioFeatures.valence, target.valence)
      ? 1
      : Math.max(
          0,
          1 - Math.abs(audioFeatures.valence - (target.valence[0] + target.valence[1]) / 2) * 2
        );

    return (energyMatch + valenceMatch) / 2;
  }

  /**
   * Context-aware scoring (time of day, season)
   */
  private computeContextScore(
    audioFeatures: SpotifyTrackAudioFeatures,
    context?: PlaylistContext
  ): number {
    if (!context?.timeOfDay) return 0.5;

    const timeFeatures: Record<string, { energy: [number, number]; valence: [number, number] }> = {
      morning: { energy: [0.6, 1.0], valence: [0.6, 1.0] },
      afternoon: { energy: [0.5, 0.9], valence: [0.5, 0.9] },
      evening: { energy: [0.3, 0.7], valence: [0.4, 0.8] },
      night: { energy: [0.2, 0.5], valence: [0.2, 0.6] },
    };

    const target = timeFeatures[context.timeOfDay];
    if (!target) return 0.5;

    const energyMatch = this.isInRange(audioFeatures.energy, target.energy)
      ? 1
      : Math.max(0, 1 - Math.abs(audioFeatures.energy - (target.energy[0] + target.energy[1]) / 2));
    const valenceMatch = this.isInRange(audioFeatures.valence, target.valence)
      ? 1
      : Math.max(
          0,
          1 - Math.abs(audioFeatures.valence - (target.valence[0] + target.valence[1]) / 2)
        );

    return (energyMatch + valenceMatch) / 2;
  }

  /**
   * Diversity bonus: avoid tracks similar to recent listens
   */
  private computeDiversityBonus(track: SpotifyTrack, recentTracks: any[]): number {
    const recentSet = new Set(recentTracks.slice(0, 20).map((t: any) => t.spotifyId));

    if (recentSet.has(track.id)) {
      return 0; // Heavy penalty for exact repeats
    }

    // Check artist diversity (bonus for new artists, penalty for frequently played)
    const artistFrequency =
      recentTracks.filter((t: any) =>
        t.artists?.some((a: any) => track.artists.some((ta: any) => ta.id === a.id))
      ).length / Math.max(1, recentTracks.length);

    return Math.max(0, 1 - artistFrequency);
  }

  /**
   * Recency penalty: popular tracks are played more often
   */
  private computeRecencyPenalty(track: SpotifyTrack): number {
    // Normalize popularity (0-100) to 0-1
    return track.popularity / 100;
  }

  /**
   * Build user preference vector from preferences and listening history
   */
  private buildUserVector(preferences: any, listeningHistory: any[]): UserVector {
    const genreVector: Record<string, number> = {};
    const artistVector: Record<string, number> = {};
    const moodVector: Record<string, number> = {};
    const audioFeatureVector: Record<string, number> = {};

    // Aggregate from listening history
    let totalEnergy = 0;
    let totalValence = 0;
    let totalDanceability = 0;
    let totalTempo = 0;

    for (const item of listeningHistory) {
      if (item.track.artists) {
        for (const artist of item.track.artists) {
          artistVector[artist.name] = (artistVector[artist.name] || 0) + 1;
        }
      }

      totalEnergy += item.track.energy || 0.5;
      totalValence += item.track.valence || 0.5;
      totalDanceability += item.track.danceability || 0.5;
      totalTempo += item.track.tempo || 120;
    }

    // Normalize
    const historySize = listeningHistory.length;
    if (historySize > 0) {
      audioFeatureVector.energy = totalEnergy / historySize;
      audioFeatureVector.valence = totalValence / historySize;
      audioFeatureVector.danceability = totalDanceability / historySize;
      audioFeatureVector.tempo_norm = (totalTempo / historySize - 60) / 100;
    }

    // Normalize artist vector to probabilities
    const totalArtistPlays = Object.values(artistVector).reduce((a: number, b: number) => a + b, 0);
    for (const artist of Object.keys(artistVector)) {
      artistVector[artist] = artistVector[artist] / totalArtistPlays;
    }

    return {
      userId: preferences?.userId || '',
      genreVector,
      artistVector,
      moodVector,
      audioFeatureVector,
    };
  }

  /**
   * Find similar users using KMeans-style clustering
   * (Simplified: uses preferences similarity)
   */
  private async findSimilarUsers(
    userVector: UserVector,
    excludeUserId: string,
    topK: number = 10
  ): Promise<UserVector[]> {
    const cacheKey = `similar_users:${excludeUserId}`;
    const cached = await this.cache.get<UserVector[]>(cacheKey);
    if (cached) return cached;

    const allUsers = await this.prisma.user.findMany({
      where: { id: { not: excludeUserId } },
      include: {
        preferences: true,
        listeningHistory: { take: 50 },
      },
    });

    // Compute similarity with each user
    const similarities = allUsers
      .map((user) => {
        const userPrefs = user.preferences;
        if (!userPrefs) return { userId: user.id, similarity: 0 };

        // Simple Jaccard similarity on genres/artists
        const userGenres = new Set(userPrefs.genres || []);
        const userArtists = new Set(userPrefs.artists || []);
        const myGenres = new Set(Object.keys(userVector.genreVector));
        const myArtists = new Set(Object.keys(userVector.artistVector));

        const genreIntersection = new Set([...userGenres].filter((g) => myGenres.has(g))).size;
        const genreUnion = new Set([...userGenres, ...myGenres]).size;

        const artistIntersection = new Set([...userArtists].filter((a) => myArtists.has(a))).size;
        const artistUnion = new Set([...userArtists, ...myArtists]).size;

        const genreSimilarity = genreUnion === 0 ? 0 : genreIntersection / genreUnion;
        const artistSimilarity = artistUnion === 0 ? 0 : artistIntersection / artistUnion;

        return {
          userId: user.id,
          similarity: (genreSimilarity + artistSimilarity) / 2,
        };
      })
      .sort((a, b) => b.similarity - a.similarity)
      .slice(0, topK);

    const similarUserVectors = similarities
      .filter((s) => s.similarity > 0.3) // Min similarity threshold
      .map((s) => ({
        userId: s.userId,
        genreVector: {},
        artistVector: {},
        moodVector: {},
        audioFeatureVector: {},
      }));

    // Cache for 24 hours
    await this.cache.set(cacheKey, similarUserVectors, 86400);

    return similarUserVectors;
  }

  /**
   * Get initial candidates from Spotify recommendations API
   */
  private async getSpotifyRecommendations(
    userId: string,
    userPreferences: any,
    context?: PlaylistContext,
    limit: number = 100
  ): Promise<SpotifyTrack[]> {
    const seedGenres = (userPreferences?.genres || []).slice(0, 3);
    const seedArtists = (userPreferences?.artists || []).slice(0, 2);

    if (seedGenres.length === 0 && seedArtists.length === 0) {
      return [];
    }

    const params: any = {
      limit,
      seed_genres: seedGenres,
      seed_artists: seedArtists,
    };

    // Add context-specific audio feature targets
    if (context?.mood === 'chill') {
      params.target_energy = 0.4;
      params.target_valence = 0.4;
    } else if (context?.mood === 'energetic') {
      params.target_energy = 0.8;
      params.target_valence = 0.8;
    }

    return await this.spotify.getRecommendations(params);
  }

  /**
   * Helper: check if value is in range
   */
  private isInRange(value: number, range: [number, number]): boolean {
    return value >= range[0] && value <= range[1];
  }
}
