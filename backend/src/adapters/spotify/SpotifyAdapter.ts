/**
 * Spotify Adapter - Implements SpotifyPort using Spotify Web API
 * Documentation: https://developer.spotify.com/documentation/web-api
 */

import axios, { AxiosInstance } from 'axios';
import {
  SpotifyPort,
  SpotifyTrack,
  SpotifyTrackAudioFeatures,
  SpotifyRecommendationParams,
  SpotifyUserProfile,
} from '../../domain/ports/SpotifyPort';
import { CachePort } from '../../domain/ports/CachePort';

export interface SpotifyAdapterConfig {
  clientId: string;
  clientSecret: string;
  redirectUri: string;
}

export class SpotifyAdapter implements SpotifyPort {
  private axiosInstance: AxiosInstance;

  private clientId: string;

  private clientSecret: string;

  private redirectUri: string;

  private currentAccessToken?: string;

  constructor(
    config: SpotifyAdapterConfig,
    private cache: CachePort
  ) {
    this.clientId = config.clientId;
    this.clientSecret = config.clientSecret;
    this.redirectUri = config.redirectUri;

    this.axiosInstance = axios.create({
      baseURL: 'https://api.spotify.com/v1',
      timeout: 10000,
    });
  }

  async refreshAccessToken(
    refreshToken: string
  ): Promise<{ accessToken: string; expiresIn: number }> {
    const cacheKey = `spotify:token:${refreshToken}`;
    const cached = await this.cache.get<{ accessToken: string; expiresIn: number }>(cacheKey);
    if (cached) return cached;

    const response = await axios.post(
      'https://accounts.spotify.com/api/token',
      new URLSearchParams({
        grant_type: 'refresh_token',
        refresh_token: refreshToken,
        client_id: this.clientId,
        client_secret: this.clientSecret,
      }).toString(),
      { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
    );

    const result = {
      accessToken: response.data.access_token,
      expiresIn: response.data.expires_in,
    };

    // Cache for 95% of expiration time (safety margin)
    await this.cache.set(cacheKey, result, Math.floor(result.expiresIn * 0.95));
    return result;
  }

  async getUserTopTracks(userId: string, limit = 50): Promise<SpotifyTrack[]> {
    const cacheKey = `spotify:user:${userId}:toptracks:${limit}`;
    const cached = await this.cache.get<SpotifyTrack[]>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get(
      `/me/top/tracks?limit=${limit}&time_range=medium_term`,
      {
        headers: { Authorization: `Bearer ${this.currentAccessToken}` },
      }
    );

    const tracks = response.data.items as SpotifyTrack[];
    // Cache for 24 hours
    await this.cache.set(cacheKey, tracks, 86400);
    return tracks;
  }

  async getUserTopArtists(
    userId: string,
    limit = 50
  ): Promise<Array<{ id: string; name: string }>> {
    const cacheKey = `spotify:user:${userId}:topartists:${limit}`;
    const cached = await this.cache.get<Array<{ id: string; name: string }>>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get(
      `/me/top/artists?limit=${limit}&time_range=medium_term`,
      {
        headers: { Authorization: `Bearer ${this.currentAccessToken}` },
      }
    );

    const artists = response.data.items.map((item: any) => ({ id: item.id, name: item.name }));
    // Cache for 24 hours
    await this.cache.set(cacheKey, artists, 86400);
    return artists;
  }

  async getTrackAudioFeatures(trackId: string): Promise<SpotifyTrackAudioFeatures> {
    const cacheKey = `spotify:track:features:${trackId}`;
    const cached = await this.cache.get<SpotifyTrackAudioFeatures>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get(`/audio-features/${trackId}`, {
      headers: { Authorization: `Bearer ${this.currentAccessToken}` },
    });

    const features = response.data as SpotifyTrackAudioFeatures;
    // Cache for 7 days (audio features are stable)
    await this.cache.set(cacheKey, features, 604800);
    return features;
  }

  async getTracksAudioFeatures(
    trackIds: string[]
  ): Promise<Record<string, SpotifyTrackAudioFeatures>> {
    const result: Record<string, SpotifyTrackAudioFeatures> = {};
    const uncachedIds: string[] = [];

    // Check cache first
    for (const trackId of trackIds) {
      const cacheKey = `spotify:track:features:${trackId}`;
      const cached = await this.cache.get<SpotifyTrackAudioFeatures>(cacheKey);
      if (cached) {
        result[trackId] = cached;
      } else {
        uncachedIds.push(trackId);
      }
    }

    // Fetch uncached in batches (API limit: 100 IDs per request)
    for (let i = 0; i < uncachedIds.length; i += 100) {
      const batch = uncachedIds.slice(i, i + 100);
      const response = await this.axiosInstance.get(`/audio-features?ids=${batch.join(',')}`, {
        headers: { Authorization: `Bearer ${this.currentAccessToken}` },
      });

      for (const features of response.data.audio_features) {
        if (features) {
          result[features.id] = features;
          // Cache for 7 days
          await this.cache.set(`spotify:track:features:${features.id}`, features, 604800);
        }
      }
    }

    return result;
  }

  async getRecommendations(params: SpotifyRecommendationParams): Promise<SpotifyTrack[]> {
    const cacheKey = `spotify:recommendations:${JSON.stringify(params)}`;
    const cached = await this.cache.get<SpotifyTrack[]>(cacheKey);
    if (cached) return cached;

    const queryParams = new URLSearchParams();
    Object.entries(params).forEach(([key, value]) => {
      if (Array.isArray(value)) {
        queryParams.append(key, value.join(','));
      } else if (value !== undefined) {
        queryParams.append(key, String(value));
      }
    });

    const response = await this.axiosInstance.get(`/recommendations?${queryParams.toString()}`, {
      headers: { Authorization: `Bearer ${this.currentAccessToken}` },
    });

    const tracks = response.data.tracks as SpotifyTrack[];
    // Cache for 1 hour
    await this.cache.set(cacheKey, tracks, 3600);
    return tracks;
  }

  async getTrack(trackId: string): Promise<SpotifyTrack> {
    const cacheKey = `spotify:track:${trackId}`;
    const cached = await this.cache.get<SpotifyTrack>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get(`/tracks/${trackId}`, {
      headers: { Authorization: `Bearer ${this.currentAccessToken}` },
    });

    const track = response.data as SpotifyTrack;
    // Cache for 7 days
    await this.cache.set(cacheKey, track, 604800);
    return track;
  }

  async getTracks(trackIds: string[]): Promise<SpotifyTrack[]> {
    const result: SpotifyTrack[] = [];
    const uncachedIds: string[] = [];

    // Check cache first
    for (const trackId of trackIds) {
      const cacheKey = `spotify:track:${trackId}`;
      const cached = await this.cache.get<SpotifyTrack>(cacheKey);
      if (cached) {
        result.push(cached);
      } else {
        uncachedIds.push(trackId);
      }
    }

    // Fetch uncached in batches (API limit: 50 IDs per request)
    for (let i = 0; i < uncachedIds.length; i += 50) {
      const batch = uncachedIds.slice(i, i + 50);
      const response = await this.axiosInstance.get(`/tracks?ids=${batch.join(',')}`, {
        headers: { Authorization: `Bearer ${this.currentAccessToken}` },
      });

      for (const track of response.data.tracks) {
        if (track) {
          result.push(track);
          // Cache for 7 days
          await this.cache.set(`spotify:track:${track.id}`, track, 604800);
        }
      }
    }

    return result;
  }

  async getCurrentUserProfile(): Promise<SpotifyUserProfile> {
    const cacheKey = 'spotify:current:user:profile';
    const cached = await this.cache.get<SpotifyUserProfile>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get('/me', {
      headers: { Authorization: `Bearer ${this.currentAccessToken}` },
    });

    const profile = response.data as SpotifyUserProfile;
    // Cache for 24 hours
    await this.cache.set(cacheKey, profile, 86400);
    return profile;
  }

  async getAvailableGenres(): Promise<string[]> {
    const cacheKey = 'spotify:available:genres';
    const cached = await this.cache.get<string[]>(cacheKey);
    if (cached) return cached;

    const response = await this.axiosInstance.get('/recommendations/available-genre-seeds', {
      headers: { Authorization: `Bearer ${this.currentAccessToken}` },
    });

    const genres = response.data.genres as string[];
    // Cache for 7 days (genres rarely change)
    await this.cache.set(cacheKey, genres, 604800);
    return genres;
  }

  // Set access token for subsequent API calls
  setAccessToken(token: string): void {
    this.currentAccessToken = token;
  }
}
