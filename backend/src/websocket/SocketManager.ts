/**
 * Socket Manager - Real-time WebSocket handler for host transitions and playback state
 * Emits: host:changed, track:upcoming, playlist:updated, session:state
 * Max impact: Host transitions 5 seconds before occurrence
 */

import { Service, Inject } from 'typedi';
import { Server as SocketIOServer, Socket } from 'socket.io';
import { LLMService } from '../services/LLMService';
import { VoiceService } from '../services/VoiceService';
import { SessionManager } from '../services/SessionManager';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';
import type { Config } from '../config/env';

interface HostChangePayload {
  fromHostId?: string;
  toHostId: string;
  transitionMs: number;
  commentaryUrl?: string;
  commentaryDurationMs?: number;
}

interface TrackUpcomingPayload {
  trackId: string;
  trackName: string;
  artists: string[];
  durationMs: number;
  imageUrl?: string;
  playableUrl?: string;
  upcomingInMs: number;
  commentaryUrl?: string;
}

interface SessionPlaybackPayload {
  sessionId: string;
  reconnectToken?: string;
  hostId?: string;
  trackId?: string;
  positionMs: number;
  trackName?: string;
  artists?: string[];
  durationMs?: number;
  imageUrl?: string;
  playableUrl?: string;
}

interface ResolvedTrackPlayback {
  durationMs: number;
  trackName: string;
  artists: string[];
  imageUrl?: string;
  playableUrl?: string;
}

@Service()
export class SocketManager {
  private io?: SocketIOServer;

  private activeTransitions = new Map<string, NodeJS.Timeout>();

  private readonly transitionLeadTimeMs = 5000;

  private readonly upcomingLeadTimeMs = 20000;

  constructor(
    private llm: LLMService,
    private voice: VoiceService,
    private session: SessionManager,
    @Inject('CachePort') private cache: CachePort,
    @Inject('AnalyticsPort') private analytics: AnalyticsPort,
    @Inject('Config') private config: Config
  ) {}

  /**
   * Initialize Socket.io server
   */
  initialize(io: SocketIOServer): void {
    this.io = io;

    io.on('connection', (socket) => {
      console.warn(`[WebSocket] Client connected: ${socket.id}`);

      // Join station namespace
      socket.on('join:station', (data) => this.handleJoinStation(socket, data));
      socket.on('leave:station', (data) => this.handleLeaveStation(socket, data));

      // Playback events
      socket.on('playback:position', (data) => this.handlePlaybackPosition(socket, data));
      socket.on('playback:trackchange', (data) => this.handleTrackChange(socket, data));

      // Disconnect
      socket.on('disconnect', (reason) => {
        console.warn(`[WebSocket] Client disconnected: ${socket.id}, reason: ${reason}`);
        this.handleDisconnect(socket);
      });

      // Connection recovery
      socket.on('reconnect:attempt', (data) => this.handleReconnectAttempt(socket, data));
    });
  }

  /**
   * Handle user joining a station
   */
  private async handleJoinStation(
    socket: Socket,
    data: { userId: string; stationId: string }
  ): Promise<void> {
    const { userId, stationId } = data;

    try {
      // Create session
      let playbackSession = await this.session.createSession(userId, stationId, socket.id);
      if (!playbackSession.hostId || !playbackSession.trackId) {
        playbackSession = await this.session.ensureSessionBootstrapState(userId, stationId);
      }

      // Join room
      socket.join(`station:${stationId}`);
      socket.join(`user:${userId}`);

      console.warn(`[WebSocket] User ${userId} joined station ${stationId}`);

      const sessionPayload = await this.buildSessionPlaybackPayload(socket.id, playbackSession);
      socket.emit('session:established', sessionPayload);

      // Schedule host transition based on the currently active track state.
      if (playbackSession.trackId) {
        await this.scheduleHostTransition(
          userId,
          stationId,
          socket,
          playbackSession.trackId,
          playbackSession.positionMs
        );
      }
    } catch (error) {
      console.error('Error joining station:', error);
      socket.emit('error', { message: 'Failed to join station' });
    }
  }

  /**
   * Handle user leaving a station
   */
  private async handleLeaveStation(
    socket: Socket,
    data: { userId: string; stationId: string }
  ): Promise<void> {
    const { userId, stationId } = data;

    try {
      // Clear scheduled transitions
      const key = `transition:${userId}:${stationId}`;
      const timeout = this.activeTransitions.get(key);
      if (timeout) {
        clearTimeout(timeout);
        this.activeTransitions.delete(key);
      }

      // Leave room but keep session for reconnection
      socket.leave(`station:${stationId}`);

      console.warn(`[WebSocket] User ${userId} left station ${stationId}`);
    } catch (error) {
      console.error('Error leaving station:', error);
    }
  }

  /**
   * Handle playback position update
   */
  private async handlePlaybackPosition(
    socket: Socket,
    data: { userId: string; stationId: string; positionMs: number }
  ): Promise<void> {
    const { userId, stationId, positionMs } = data;

    try {
      // Update session
      await this.session.updatePlaybackPosition(userId, stationId, positionMs);

      // Broadcast position to other users listening to same station (optional, for sync)
      // socket.to(`station:${stationId}`).emit('playback:position', { userId, positionMs })
    } catch (error) {
      console.error('Error updating playback position:', error);
    }
  }

  /**
   * Handle track change event
   */
  private async handleTrackChange(
    socket: Socket,
    data: {
      userId: string;
      stationId: string;
      trackId: string;
      previousTrackId?: string;
    }
  ): Promise<void> {
    const { userId, stationId, trackId, previousTrackId } = data;

    try {
      // Update session
      await this.session.setCurrentTrack(userId, stationId, trackId);

      // Track analytics
      await this.analytics.trackEvent({
        name: 'playback:track_changed',
        timestamp: new Date(),
        userId,
        stationId,
        properties: { trackId, previousTrackId },
      });

      // Schedule next host transition/commentary
      await this.scheduleHostTransition(userId, stationId, socket, trackId);
    } catch (error) {
      console.error('Error handling track change:', error);
    }
  }

  /**
   * Schedule host transition 5 seconds before current track ends
   * This gives max impact - hosts switch right as next song starts
   */
  private async scheduleHostTransition(
    userId: string,
    stationId: string,
    socket: Socket,
    currentTrackId?: string,
    currentPositionMs: number = 0
  ): Promise<void> {
    if (!currentTrackId) return;

    try {
      // Clear any existing transition
      const key = `transition:${userId}:${stationId}`;
      const existingTimeout = this.activeTransitions.get(key);
      if (existingTimeout) {
        clearTimeout(existingTimeout);
      }

      const currentTrackPlayback = await this.resolveTrackPlayback(currentTrackId);
      const currentTrackDurationMs = currentTrackPlayback.durationMs;
      const remainingTrackMs = Math.max(currentTrackDurationMs - Math.max(currentPositionMs, 0), 0);

      const upcomingTrack = await this.session.getUpcomingTrack(stationId, currentTrackId);
      if (!upcomingTrack) {
        return;
      }

      // Schedule transition 5 seconds before end
      const transitionDelayMs = Math.max(remainingTrackMs - this.transitionLeadTimeMs, 0);
      const transitionTimeMs = transitionDelayMs;

      const timeout = setTimeout(async () => {
        const session = await this.session.getSession(userId, stationId);
        const fromHostId = session?.hostId;

        // Load per-session commentary memory for continuity and anti-repetition.
        const memory = await this.session.getCommentaryMemory(userId, stationId);

        // Rotate segment type so consecutive drops vary structurally.
        const segmentRotation: Array<
          import('../services/SessionManager').CommentaryMemory['lastSegmentType']
        > = [
          'transition',
          'bumper',
          'observation',
          'transition',
          'dedication',
          'transition',
          'recurring',
        ];
        const lastIdx = segmentRotation.indexOf(memory.lastSegmentType as any);
        const nextSegment = segmentRotation[
          (lastIdx + 1) % segmentRotation.length
        ] as import('../domain/ports/LLMPort').SegmentType;

        try {
          // Generate multi-host dialogue with enriched identity context.
          const dialogue = await this.llm.generateDialogue({
            fromTrackId: currentTrackId,
            toTrackId: upcomingTrack.trackId,
            stationId,
            userId,
            segmentType: nextSegment,
            callbackRefs: memory.lastCallbackRef ? [memory.lastCallbackRef] : undefined,
            antiRepetitionHints: memory.recentPhrases.length > 0 ? memory.recentPhrases : undefined,
          });

          // Persist commentary memory for next drop.
          await this.session.updateCommentaryMemory(userId, stationId, {
            segmentType: nextSegment,
            phrases: dialogue.scriptText
              .split(/\n/)
              .map((line) => line.replace(/^[^:]+:\s*/, '').trim())
              .filter((l) => l.length > 4 && l.length < 60)
              .slice(0, 3),
          });

          // Synthesize voice
          const voiceSynthesis = await this.voice.synthesizeCommentary({
            text: dialogue.scriptText,
            hostId: dialogue.hostIds[0],
            commentaryId: '', // Link to commentary if already created
          });

          // Update session with new host (or keep existing if only 1)
          if (dialogue.hostIds.length > 0) {
            await this.session.setCurrentHost(userId, stationId, dialogue.hostIds[0]);
          }

          // Emit host:changed event WITH commentary URL
          const payload: HostChangePayload = {
            fromHostId,
            toHostId: dialogue.hostIds[0],
            transitionMs: transitionTimeMs,
            commentaryUrl: voiceSynthesis.audioUrl,
            commentaryDurationMs: voiceSynthesis.durationMs,
          };

          socket.emit('host:changed', payload);

          // Analytics
          await this.analytics.trackEvent({
            name: 'host:transition',
            timestamp: new Date(),
            userId,
            stationId,
            properties: {
              fromHostId,
              toHostId: dialogue.hostIds[0],
              hostCount: dialogue.hostIds.length,
              commentaryTokens: dialogue.tokenCount,
              segmentType: nextSegment,
            },
          });
        } catch (error) {
          console.error('Error in scheduled host transition:', error);

          await this.emitTransitionFallback(
            socket,
            userId,
            stationId,
            transitionTimeMs,
            fromHostId,
            upcomingTrack.trackId,
            error
          );
        }

        this.activeTransitions.delete(key);
      }, transitionDelayMs);

      this.activeTransitions.set(key, timeout);

      // Pre-emit upcoming track info 20 seconds before end
      const upcomingInMs = Math.min(this.upcomingLeadTimeMs, remainingTrackMs);
      const upcomingDelayMs = Math.max(remainingTrackMs - upcomingInMs, 0);
      setTimeout(() => {
        const payload: TrackUpcomingPayload = {
          trackId: upcomingTrack.trackId,
          trackName: upcomingTrack.trackName,
          artists: upcomingTrack.artists,
          durationMs: upcomingTrack.durationMs,
          imageUrl: upcomingTrack.imageUrl,
          playableUrl: upcomingTrack.playableUrl,
          upcomingInMs,
        };
        socket.emit('track:upcoming', payload);
      }, upcomingDelayMs);
    } catch (error) {
      console.error('Error scheduling host transition:', error);
    }
  }

  private async emitTransitionFallback(
    socket: Socket,
    userId: string,
    stationId: string,
    transitionTimeMs: number,
    currentHostId: string | undefined,
    toTrackId: string,
    cause: unknown
  ): Promise<void> {
    const fallbackReason = cause instanceof Error ? cause.message : 'Unknown commentary failure';

    if (currentHostId) {
      const fallbackPayload: HostChangePayload = {
        fromHostId: currentHostId,
        toHostId: currentHostId,
        transitionMs: transitionTimeMs,
      };
      socket.emit('host:changed', fallbackPayload);
    }

    socket.emit('commentary:fallback', {
      reason: fallbackReason,
      transitionMs: transitionTimeMs,
      hostId: currentHostId,
      toTrackId,
    });

    await this.analytics.trackEvent({
      name: 'host:transition_fallback',
      timestamp: new Date(),
      userId,
      stationId,
      properties: {
        reason: fallbackReason,
        hostId: currentHostId,
        toTrackId,
      },
    });
  }

  /**
   * Handle reconnection with token
   */
  private async handleReconnectAttempt(
    socket: Socket,
    data: { userId: string; stationId: string; reconnectToken: string }
  ): Promise<void> {
    const { userId, stationId, reconnectToken } = data;

    try {
      const session = await this.session.reconnectWithToken(
        userId,
        stationId,
        reconnectToken,
        socket.id
      );

      if (!session) {
        socket.emit('error', { message: 'Invalid reconnection token' });
        return;
      }

      // Rejoin room
      socket.join(`station:${stationId}`);
      socket.join(`user:${userId}`);

      // Send restored state
      const restoredPayload = await this.buildSessionPlaybackPayload(socket.id, session);
      socket.emit('session:restored', restoredPayload);

      console.warn(`[WebSocket] User ${userId} reconnected to station ${stationId}`);
    } catch (error) {
      console.error('Error handling reconnection:', error);
      socket.emit('error', { message: 'Reconnection failed' });
    }
  }

  /**
   * Handle client disconnect
   */
  private handleDisconnect(socket: Socket): void {
    // Clear any pending transitions for this socket
    for (const [key, timeout] of Array.from(this.activeTransitions.entries())) {
      if (key.includes(socket.id)) {
        clearTimeout(timeout);
        this.activeTransitions.delete(key);
      }
    }
  }

  /**
   * Broadcast to all users on a station
   */
  broadcastToStation(stationId: string, event: string, data: any): void {
    if (!this.io) return;
    this.io.to(`station:${stationId}`).emit(event, data);
  }

  /**
   * Broadcast to specific user
   */
  broadcastToUser(userId: string, event: string, data: any): void {
    if (!this.io) return;
    this.io.to(`user:${userId}`).emit(event, data);
  }

  private async resolveTrackPlayback(trackId: string): Promise<ResolvedTrackPlayback> {
    const fallbackDurationMs = 180000;

    const metadata = await this.session.getTrackPlaybackMetadata(trackId);
    if (!metadata) {
      return {
        durationMs: fallbackDurationMs,
        trackName: '',
        artists: [],
      };
    }

    return {
      durationMs: metadata.durationMs,
      trackName: metadata.trackName,
      artists: metadata.artists,
      imageUrl: metadata.imageUrl,
      playableUrl: metadata.playableUrl,
    };
  }

  private async buildSessionPlaybackPayload(
    sessionId: string,
    playbackSession: {
      reconnectToken?: string;
      hostId?: string;
      trackId?: string;
      positionMs: number;
    }
  ): Promise<SessionPlaybackPayload> {
    const payload: SessionPlaybackPayload = {
      sessionId,
      reconnectToken: playbackSession.reconnectToken,
      hostId: playbackSession.hostId,
      trackId: playbackSession.trackId,
      positionMs: playbackSession.positionMs,
    };

    if (!playbackSession.trackId) {
      return payload;
    }

    const metadata = await this.session.getTrackPlaybackMetadata(playbackSession.trackId);
    if (!metadata) {
      return payload;
    }

    return {
      ...payload,
      trackName: metadata.trackName,
      artists: metadata.artists,
      durationMs: metadata.durationMs,
      imageUrl: metadata.imageUrl,
      playableUrl: metadata.playableUrl,
    };
  }
}
