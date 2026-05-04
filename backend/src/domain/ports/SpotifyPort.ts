/**
 * Spotify Port - Outgoing port for Spotify API interactions
 * Based on: https://developer.spotify.com/documentation/web-api
 */

export interface SpotifyTrackAudioFeatures {
  acousticness: number; // 0.0-1.0
  danceability: number; // 0.0-1.0
  energy: number; // 0.0-1.0
  instrumentalness: number; // 0.0-1.0
  key: number; // Pitch class notation (0-11)
  liveness: number; // 0.0-1.0
  loudness: number; // dB (-60 to 0)
  mode: number; // Major (1) or minor (0)
  speechiness: number; // 0.0-1.0
  tempo: number; // BPM
  timeSignature: number; // 3-7
  valence: number; // 0.0-1.0 (musical positiveness)
}

export interface SpotifyTrack {
  id: string;
  name: string;
  artists: Array<{ id: string; name: string }>;
  album: {
    id: string;
    name: string;
    images: Array<{ url: string; height?: number; width?: number }>;
  };
  duration_ms: number;
  external_ids: { isrc: string; ean: string; upc: string };
  external_urls: { spotify: string };
  href: string;
  is_playable: boolean;
  preview_url: string | null;
  uri: string;
  popularity: number; // 0-100
}

export interface SpotifyRecommendationParams {
  limit?: number; // 1-100, default 20
  market?: string; // ISO 3166-1 alpha-2 country code
  seed_artists?: string[]; // Up to 5 artist IDs
  seed_genres?: string[]; // Up to 5 genres
  seed_tracks?: string[]; // Up to 5 track IDs
  // Target audio features
  target_energy?: number;
  target_valence?: number;
  target_danceability?: number;
  target_tempo?: number;
  target_acousticness?: number;
  target_instrumentalness?: number;
  target_liveness?: number;
  target_speechiness?: number;
  // Range constraints
  min_energy?: number;
  max_energy?: number;
  min_valence?: number;
  max_valence?: number;
  [key: string]: any;
}

export interface SpotifyUserProfile {
  id: string;
  external_urls: { spotify: string };
  followers: { href: string | null; total: number };
  href: string;
  images: Array<{ url: string; height?: number; width?: number }>;
  display_name: string;
  uri: string;
}

export interface SpotifyPort {
  /**
   * Get user's access token via OAuth2 refresh token
   */
  refreshAccessToken(refreshToken: string): Promise<{ accessToken: string; expiresIn: number }>;

  /**
   * Get user's top tracks (cached 24h)
   */
  getUserTopTracks(userId: string, limit?: number): Promise<SpotifyTrack[]>;

  /**
   * Get user's top artists (cached 24h)
   */
  getUserTopArtists(userId: string, limit?: number): Promise<Array<{ id: string; name: string }>>;

  /**
   * Get track audio features
   * Based on: https://developer.spotify.com/documentation/web-api/reference/get-audio-features
   */
  getTrackAudioFeatures(trackId: string): Promise<SpotifyTrackAudioFeatures>;

  /**
   * Get multiple tracks' audio features
   */
  getTracksAudioFeatures(trackIds: string[]): Promise<Record<string, SpotifyTrackAudioFeatures>>;

  /**
   * Get recommendations based on seed tracks/artists/genres and parameters
   * Based on: https://developer.spotify.com/documentation/web-api/reference/get-recommendations
   */
  getRecommendations(params: SpotifyRecommendationParams): Promise<SpotifyTrack[]>;

  /**
   * Get details of a track
   */
  getTrack(trackId: string): Promise<SpotifyTrack>;

  /**
   * Get multiple tracks
   */
  getTracks(trackIds: string[]): Promise<SpotifyTrack[]>;

  /**
   * Get current user profile
   */
  getCurrentUserProfile(): Promise<SpotifyUserProfile>;

  /**
   * Get available genres for recommendations
   * Based on: https://developer.spotify.com/documentation/web-api/reference/get-recommendation-genres
   */
  getAvailableGenres(): Promise<string[]>;
}
