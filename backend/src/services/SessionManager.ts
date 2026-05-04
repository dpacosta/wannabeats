/**
 * Session Manager - Tracks active user sessions per station
 * Manages WebSocket connections, host transitions, and playback state
 */

import { Service, Inject } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type { CachePort } from '../domain/ports/CachePort';
import type { Config } from '../config/env';

export interface PlaybackSession {
  userId: string;
  stationId: string;
  hostId?: string;
  trackId?: string;
  positionMs: number;
  connectionId: string;
  reconnectToken?: string;
  startedAt: Date;
  lastActivityAt: Date;
}

export interface UpcomingTrack {
  trackName: string;
  artists: string[];
  durationMs: number;
  imageUrl?: string;
}

export interface TrackPlaybackMetadata {
  durationMs: number;
  trackName: string;
  artists: string[];
  imageUrl?: string;
  playableUrl?: string;
}

export interface UpcomingTrackCandidate extends TrackPlaybackMetadata {
  trackId: string;
}

export interface HostTransition {
  fromHostId?: string;
  toHostId: string;
  transitionTimeMs: number; // When to trigger the transition
  commentaryUrl?: string;
  commentaryDurationMs?: number;
}

/** Short-lived per-session commentary state used for continuity and anti-repetition. */
export interface CommentaryMemory {
  lastSegmentType?: string;
  recentPhrases: string[];
  lastCallbackRef?: string;
}

@Service()
export class SessionManager {
  constructor(
    @Inject('PrismaClient') private prisma: PrismaClient,
    @Inject('CachePort') private cache: CachePort,
    @Inject('Config') private config: Config
  ) {}

  /**
   * Create a new playback session
   */
  async createSession(
    userId: string,
    stationId: string,
    connectionId: string
  ): Promise<PlaybackSession> {
    const now = new Date();
    const reconnectToken = this.generateReconnectToken();

    // Save to database and preserve any existing playback state.
    const dbSession = await this.prisma.sessionState.upsert({
      where: { userId_stationId: { userId, stationId } },
      create: {
        userId,
        stationId,
        connectionId,
        reconnectToken,
      },
      update: {
        connectionId,
        reconnectToken,
        updatedAt: now,
      },
    });

    const session: PlaybackSession = {
      userId: dbSession.userId,
      stationId: dbSession.stationId,
      hostId: dbSession.hostId || undefined,
      trackId: dbSession.trackId || undefined,
      positionMs: dbSession.positionMs || 0,
      connectionId: dbSession.connectionId,
      reconnectToken: dbSession.reconnectToken || undefined,
      startedAt: dbSession.createdAt,
      lastActivityAt: dbSession.updatedAt,
    };

    // Cache session for quick access
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);

    return session;
  }

  /**
   * Ensure a session has a usable host/track bootstrap state.
   * This keeps session:established payloads populated for first-time joins.
   */
  async ensureSessionBootstrapState(userId: string, stationId: string): Promise<PlaybackSession> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    const session = await this.getSession(userId, stationId);

    if (!session) {
      throw new Error(`Session not found for user ${userId} on station ${stationId}`);
    }

    let didChange = false;

    if (!session.hostId) {
      const defaultHostId = await this.resolveDefaultHostId(stationId);
      if (defaultHostId) {
        session.hostId = defaultHostId;
        didChange = true;
      }
    }

    if (!session.trackId) {
      const defaultTrackId = await this.resolveDefaultTrackId(stationId);
      if (defaultTrackId) {
        session.trackId = defaultTrackId;
        session.positionMs = 0;
        didChange = true;
      }
    }

    if (!didChange) {
      return session;
    }

    const now = new Date();
    session.lastActivityAt = now;

    await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);

    await this.prisma.sessionState.update({
      where: { userId_stationId: { userId, stationId } },
      data: {
        hostId: session.hostId,
        trackId: session.trackId,
        positionMs: session.positionMs,
        updatedAt: now,
      },
    });

    return session;
  }

  /**
   * Resolve basic playback metadata for a track id (internal id or Spotify id).
   */
  async getTrackPlaybackMetadata(trackId: string): Promise<TrackPlaybackMetadata | null> {
    const track = await this.prisma.track.findFirst({
      where: {
        OR: [{ id: trackId }, { spotifyId: trackId }],
      },
      select: {
        id: true,
        durationMs: true,
        name: true,
        artists: true,
        imageUrl: true,
        previewUrl: true,
        streamUrl: true,
      },
    });

    if (!track) {
      return null;
    }

    return {
      durationMs: track.durationMs,
      trackName: track.name,
      artists: track.artists,
      imageUrl: track.imageUrl || undefined,
      playableUrl: track.streamUrl || track.previewUrl || undefined,
    };
  }

  /**
   * Resolve the upcoming track from the latest active station playlist.
   */
  async getUpcomingTrack(
    stationId: string,
    currentTrackId?: string
  ): Promise<UpcomingTrackCandidate | null> {
    const now = new Date();

    const playlist = await this.prisma.generatedPlaylist.findFirst({
      where: {
        stationId,
        expiresAt: { gt: now },
      },
      orderBy: { createdAt: 'desc' },
      select: { tracks: true },
    });

    const playlistTrackSpotifyIds = playlist?.tracks.filter((trackId) => Boolean(trackId)) || [];
    if (playlistTrackSpotifyIds.length === 0) {
      return null;
    }

    const currentTrack = currentTrackId
      ? await this.prisma.track.findFirst({
          where: {
            OR: [{ id: currentTrackId }, { spotifyId: currentTrackId }],
          },
          select: { spotifyId: true },
        })
      : null;

    const currentSpotifyId = currentTrack?.spotifyId;
    const currentIndex = currentSpotifyId ? playlistTrackSpotifyIds.indexOf(currentSpotifyId) : -1;

    let upcomingSpotifyId = playlistTrackSpotifyIds[0];
    if (currentIndex >= 0 && currentIndex < playlistTrackSpotifyIds.length - 1) {
      upcomingSpotifyId = playlistTrackSpotifyIds[currentIndex + 1];
    } else if (currentIndex >= 0 && playlistTrackSpotifyIds.length > 1) {
      upcomingSpotifyId =
        playlistTrackSpotifyIds.find((id) => id !== currentSpotifyId) || playlistTrackSpotifyIds[0];
    }

    const upcomingTrack = await this.prisma.track.findUnique({
      where: { spotifyId: upcomingSpotifyId },
      select: {
        id: true,
        durationMs: true,
        name: true,
        artists: true,
        imageUrl: true,
        previewUrl: true,
        streamUrl: true,
      },
    });

    if (!upcomingTrack) {
      return null;
    }

    return {
      trackId: upcomingTrack.id,
      durationMs: upcomingTrack.durationMs,
      trackName: upcomingTrack.name,
      artists: upcomingTrack.artists,
      imageUrl: upcomingTrack.imageUrl || undefined,
      playableUrl: upcomingTrack.streamUrl || upcomingTrack.previewUrl || undefined,
    };
  }

  /**
   * Get active session
   */
  async getSession(userId: string, stationId: string): Promise<PlaybackSession | null> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    const cached = await this.cache.get<PlaybackSession>(cacheKey);
    if (cached) {
      return cached;
    }

    const dbSession = await this.prisma.sessionState.findUnique({
      where: { userId_stationId: { userId, stationId } },
    });

    if (dbSession) {
      const session: PlaybackSession = {
        userId: dbSession.userId,
        stationId: dbSession.stationId,
        hostId: dbSession.hostId || undefined,
        trackId: dbSession.trackId || undefined,
        positionMs: dbSession.positionMs || 0,
        connectionId: dbSession.connectionId,
        reconnectToken: dbSession.reconnectToken || undefined,
        startedAt: dbSession.createdAt,
        lastActivityAt: dbSession.updatedAt,
      };

      // Recache
      await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);
      return session;
    }

    return null;
  }

  /**
   * Update playback position
   */
  async updatePlaybackPosition(
    userId: string,
    stationId: string,
    positionMs: number
  ): Promise<void> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    const session = await this.getSession(userId, stationId);

    if (!session) {
      throw new Error(`Session not found for user ${userId} on station ${stationId}`);
    }

    session.positionMs = positionMs;
    session.lastActivityAt = new Date();

    // Update cache
    await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);

    // Update database
    await this.prisma.sessionState.update({
      where: { userId_stationId: { userId, stationId } },
      data: {
        positionMs,
        updatedAt: new Date(),
      },
    });
  }

  /**
   * Set current playing track
   */
  async setCurrentTrack(userId: string, stationId: string, trackId: string): Promise<void> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    const session = await this.getSession(userId, stationId);

    if (!session) {
      throw new Error(`Session not found for user ${userId} on station ${stationId}`);
    }

    session.trackId = trackId;
    session.positionMs = 0;
    session.lastActivityAt = new Date();

    // Update cache
    await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);

    // Update database
    await this.prisma.sessionState.update({
      where: { userId_stationId: { userId, stationId } },
      data: {
        trackId,
        positionMs: 0,
        updatedAt: new Date(),
      },
    });
  }

  /**
   * Set current host (for host transitions)
   */
  async setCurrentHost(userId: string, stationId: string, hostId: string): Promise<void> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    const session = await this.getSession(userId, stationId);

    if (!session) {
      throw new Error(`Session not found for user ${userId} on station ${stationId}`);
    }

    session.hostId = hostId;
    session.lastActivityAt = new Date();

    // Update cache
    await this.cache.set(cacheKey, session, this.config.cacheSessionTtl);

    // Update database
    await this.prisma.sessionState.update({
      where: { userId_stationId: { userId, stationId } },
      data: {
        hostId,
        updatedAt: new Date(),
      },
    });
  }

  /**
   * Reconnect with token (connection recovery)
   */
  async reconnectWithToken(
    userId: string,
    stationId: string,
    reconnectToken: string,
    newConnectionId: string
  ): Promise<PlaybackSession | null> {
    const session = await this.prisma.sessionState.findUnique({
      where: { userId_stationId: { userId, stationId } },
    });

    if (session?.reconnectToken !== reconnectToken) {
      return null; // Token invalid or expired
    }

    const newToken = this.generateReconnectToken();
    const now = new Date();

    // Update database with new connection
    await this.prisma.sessionState.update({
      where: { userId_stationId: { userId, stationId } },
      data: {
        connectionId: newConnectionId,
        reconnectToken: newToken,
        updatedAt: now,
      },
    });

    const result: PlaybackSession = {
      userId: session.userId,
      stationId: session.stationId,
      hostId: session.hostId || undefined,
      trackId: session.trackId || undefined,
      positionMs: session.positionMs || 0,
      connectionId: newConnectionId,
      reconnectToken: newToken,
      startedAt: session.createdAt,
      lastActivityAt: now,
    };

    // Update cache
    const cacheKey = this.buildSessionCacheKey(userId, stationId);
    await this.cache.set(cacheKey, result, this.config.cacheSessionTtl);

    return result;
  }

  /**
   * End session (user disconnects)
   */
  async endSession(userId: string, stationId: string): Promise<void> {
    const cacheKey = this.buildSessionCacheKey(userId, stationId);

    // Remove from cache
    await this.cache.delete(cacheKey);

    // Keep in database for analytics but mark as inactive
    // (could add isActive boolean if needed)
  }

  /**
   * Get all active sessions (for monitoring)
   */
  async getActiveSessions(stationId: string, limit: number = 1000): Promise<PlaybackSession[]> {
    const sessions = await this.prisma.sessionState.findMany({
      where: { stationId },
      take: limit,
    });

    return sessions.map((s) => ({
      userId: s.userId,
      stationId: s.stationId,
      hostId: s.hostId || undefined,
      trackId: s.trackId || undefined,
      positionMs: s.positionMs || 0,
      connectionId: s.connectionId,
      reconnectToken: s.reconnectToken || undefined,
      startedAt: s.createdAt,
      lastActivityAt: s.updatedAt,
    }));
  }

  /**
   * Get user session count per station (for load tracking)
   */
  async getStationSessionCount(stationId: string): Promise<number> {
    return await this.prisma.sessionState.count({
      where: { stationId },
    });
  }

  // -------------------------------------------------------------------------
  // Commentary memory — short-lived, session-scoped, excluded from cache keys
  // -------------------------------------------------------------------------

  /**
   * Retrieve commentary memory for a user/station session.
   * Returns empty defaults when no prior memory exists.
   */
  async getCommentaryMemory(userId: string, stationId: string): Promise<CommentaryMemory> {
    const key = this.buildCommentaryMemoryKey(userId, stationId);
    const cached = await this.cache.get<CommentaryMemory>(key);
    return cached ?? { lastSegmentType: undefined, recentPhrases: [], lastCallbackRef: undefined };
  }

  /**
   * Persist commentary memory after a successful drop.
   * Caps recentPhrases at 5 to prevent unbounded growth.
   * TTL matches session TTL so memory expires with the session.
   */
  async updateCommentaryMemory(
    userId: string,
    stationId: string,
    update: {
      segmentType?: string;
      phrases?: string[];
      callbackRef?: string;
    }
  ): Promise<void> {
    const existing = await this.getCommentaryMemory(userId, stationId);

    const mergedPhrases = [...(update.phrases ?? []), ...existing.recentPhrases].slice(0, 5);

    const next: CommentaryMemory = {
      lastSegmentType: update.segmentType ?? existing.lastSegmentType,
      recentPhrases: mergedPhrases,
      lastCallbackRef: update.callbackRef ?? existing.lastCallbackRef,
    };

    const key = this.buildCommentaryMemoryKey(userId, stationId);
    await this.cache.set(key, next, this.config.cacheSessionTtl);
  }

  /**
   * Build session cache key
   */
  private buildSessionCacheKey(userId: string, stationId: string): string {
    return `session:${userId}:${stationId}`;
  }

  private buildCommentaryMemoryKey(userId: string, stationId: string): string {
    return `commentary-memory:${userId}:${stationId}`;
  }

  private async resolveDefaultHostId(stationId: string): Promise<string | undefined> {
    const stationHost = await this.prisma.stationHost.findFirst({
      where: { stationId },
      orderBy: [{ priority: 'asc' }, { createdAt: 'asc' }],
      select: { hostId: true },
    });

    return stationHost?.hostId;
  }

  private async resolveDefaultTrackId(stationId: string): Promise<string | undefined> {
    const now = new Date();

    const playlist = await this.prisma.generatedPlaylist.findFirst({
      where: {
        stationId,
        expiresAt: {
          gt: now,
        },
      },
      orderBy: { createdAt: 'desc' },
      select: { tracks: true },
    });

    const spotifyTrackId = playlist?.tracks.find((track) => Boolean(track));
    if (spotifyTrackId) {
      const track = await this.prisma.track.findUnique({
        where: { spotifyId: spotifyTrackId },
        select: { id: true },
      });
      if (track?.id) {
        return track.id;
      }
    }

    const fallbackTrack = await this.prisma.track.findFirst({
      orderBy: { updatedAt: 'desc' },
      select: { id: true },
    });

    return fallbackTrack?.id;
  }

  /**
   * Generate secure reconnect token
   */
  private generateReconnectToken(): string {
    return Math.random().toString(36).substring(2) + Date.now().toString(36);
  }
}
