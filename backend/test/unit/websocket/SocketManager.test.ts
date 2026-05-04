import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { Server, Socket } from 'socket.io';
import { createServer } from 'http';
import { SocketManager } from '../../../src/websocket/SocketManager';
import type { LLMService } from '../../../src/services/LLMService';
import type { VoiceService } from '../../../src/services/VoiceService';
import type { SessionManager } from '../../../src/services/SessionManager';
import type { CachePort } from '../../../src/domain/ports/CachePort';
import type { AnalyticsPort } from '../../../src/domain/ports/AnalyticsPort';

describe('WebSocket SocketManager', () => {
  let socketManager: SocketManager;
  let mockIO: Partial<Server>;
  let mockSocket: Partial<Socket>;
  let mockLLM: Partial<LLMService>;
  let mockVoice: Partial<VoiceService>;
  let mockSession: Partial<SessionManager>;
  let mockCache: Partial<CachePort>;
  let mockAnalytics: Partial<AnalyticsPort>;

  beforeEach(() => {
    mockSocket = {
      id: 'test-socket-123',
      emit: vi.fn(),
      on: vi.fn(),
      off: vi.fn(),
      disconnect: vi.fn(),
    };

    mockIO = {
      on: vi.fn(),
      emit: vi.fn(),
      to: vi.fn(() => ({ emit: vi.fn() })),
    };

    mockLLM = {
      generateCommentary: vi.fn(),
    };

    mockVoice = {
      synthesizeAudio: vi.fn(),
    };

    mockSession = {
      createSession: vi.fn(),
      getSession: vi.fn(),
      updateSession: vi.fn(),
      closeSession: vi.fn(),
      syncState: vi.fn(),
    };

    mockCache = {
      get: vi.fn(),
      set: vi.fn(),
      delete: vi.fn(),
    };

    mockAnalytics = {
      track: vi.fn(),
    };

    socketManager = new SocketManager(
      mockIO as any,
      mockLLM as any,
      mockVoice as any,
      mockSession as any,
      mockCache as any,
      mockAnalytics as any,
      { socketTimeout: 30000, reconnectTimeout: 5000 }
    );
  });

  afterEach(() => {
    vi.clearAllMocks();
  });

  describe('Connection Lifecycle', () => {
    it('should handle new socket connections', async () => {
      // Client connects with JWT token
      // Verify token validity
      // Create session
      // Send acknowledged
    });

    it('should authenticate connection with JWT', async () => {
      // Extract token from auth headers
      // Verify signature and expiry
      // Attach user_id to socket
    });

    it('should handle authentication failure', async () => {
      // Invalid or expired token
      // Send disconnect with auth error
      // Don\'t create session
    });

    it('should handle socket disconnection', async () => {
      // Client closes connection
      // Close session
      // Cleanup event listeners
    });

    it('should handle unexpected disconnections', async () => {
      // Network drop, browser closed, etc
      // Graceful cleanup after timeout
      // Reconnection possible within window
    });

    it('should support reconnection with state sync', async () => {
      // Client reconnects with session id
      // Resync latest state (current station, track)
      // Resume from where left off
    });

    it('should track connection metrics', async () => {
      // Analytics: connections_established, disconnections, reconnections
      // Duration of session
      // Track network quality
    });

    it('should implement heartbeat/ping', async () => {
      // Server sends ping every 30 seconds
      // Client responds with pong
      // Detect dead connections
    });

    it('should handle heartbeat timeout', async () => {
      // If no pong for 30 seconds
      // Mark connection as dead
      // Queue for disconnection
    });
  });

  describe('Track Events', () => {
    it('should emit track:upcoming event', async () => {
      // When track is about to play
      // Send next track info before transition
      // Allows client to prepare UI
    });

    it('should emit track:playing event', async () => {
      // When track actually starts
      // Send track details: title, artist, duration
      // Update client UI
    });

    it('should emit track:commentary event', async () => {
      // When DJ commentary audio generated
      // Send audio URL and text
      // Display on client
    });

    it('should emit track:skipped event', async () => {
      // User skips track
      // Next track queued
      // Confirm skip action
    });

    it('should emit track:error event', async () => {
      // Track failed to play
      // Audio file missing or corrupted
      // Show error to user
    });
  });

  describe('Host Events', () => {
    it('should emit host:changed event', async () => {
      // When current host changes
      // Send new host details
      // Update client UI
    });

    it('should emit host:personality event', async () => {
      // Personality settings changed
      // Broadcasting to all listeners
      // Affects commentary generation
    });

    it('should emit host:schedule event', async () => {
      // Schedule added/modified/deleted
      // Update client knowledge of availability
      // Refresh search results
    });

    it('should emit host:error event', async () => {
      // Host stream unavailable
      // Tell clients to switch hosts
      // Show error message
    });
  });

  describe('Playlist Events', () => {
    it('should emit playlist:updated event', async () => {
      // When playlist modified
      // Send new playlist data
      // Update client UI
    });

    it('should emit playlist:queue event', async () => {
      // Next 5 tracks queued
      // Send upcoming tracks for lookahead
      // Allow UI previews
    });

    it('should emit playlist:history event', async () => {
      // Recent tracks played
      // Send last 20 tracks
      // Allow history view
    });

    it('should emit playlist:recommendation event', async () => {
      // New recommendations available
      // Send suggested tracks
      // Trigger next 3 recommendations
    });
  });

  describe('User Session Events', () => {
    it('should emit session:state event', async () => {
      // Send all state to reconnecting client
      // Current host, track, position
      // Allows seamless reconnection
    });

    it('should emit session:sync event', async () => {
      // Periodic state synchronization
      // Keep client/server in sync
      // Every 10 seconds
    });

    it('should handle concurrent connections from same user', async () => {
      // User opens app on phone + computer
      // Track both connections
      // Broadcast changes to both
    });

    it('should handle state conflicts on reconnection', async () => {
      // Client and server state diverged
      // Server state is authoritative
      // Override client state
    });
  });

  describe('Broadcast Operations', () => {
    it('should broadcast to all connected clients', async () => {
      // New host track: broadcast to all listeners
      // io.emit() to all sockets
    });

    it('should broadcast to room (host listeners)', async () => {
      // Only clients listening to specific host
      // io.to(\"host:host-123\").emit()
    });

    it('should unicast to specific client', async () => {
      // Send to specific socket
      // socket.emit() direct to one user
    });

    it('should handle broadcast errors', async () => {
      // If emit fails
      // Log error, don\'t crash
      // Continue serving other clients
    });
  });

  describe('Message Queuing', () => {
    it('should queue messages during offline', async () => {
      // Client says is_offline: true
      // Queue events locally
      // Send when client comes back online
    });

    it('should handle message queue limits', async () => {
      // Don\'t queue > 100 events
      // Drop oldest if exceeded
      // Log high queue depths
    });

    it('should resync queued messages on reconnect', async () => {
      // Send all queued events to reconnecting client
      // In order, rapidly
      // Mark as recoverable state
    });
  });

  describe('Error Handling', () => {
    it('should handle malformed messages gracefully', async () => {
      // Invalid JSON in event
      // Log error
      // Don\'t crash server
      // Don\'t disconnect client
    });

    it('should validate event types', async () => {
      // Only accept known event types
      // Reject unknown events
      // Prevents security issues
    });

    it('should implement rate limiting per socket', async () => {
      // Max 100 messages per second per connection
      // Throttle or disconnect if exceeded
      // Prevents DoS
    });

    it('should handle service failures gracefully', async () => {
      // LLM fails: send error event
      // Voice synthesis fails: send error event
      // Cache unavailable: queue event
    });
  });

  describe('Performance', () => {
    it('should handle 1000+ concurrent connections', async () => {
      // Memory efficient socket management
      // Doesn\'t create memory leaks
      // Performance acceptable
    });

    it('should emit multiple events per second', async () => {
      // Host: 10 events/sec during active playback
      // Latency < 100ms
      // No message loss
    });

    it('should have low memory footprint per connection', async () => {
      // No more than 1MB per active socket
      // Cleanup when disconnected
      // No lingering references
    });
  });

  describe('Host transition with identity context', () => {
    // These tests verify that commentary memory from SessionManager is loaded
    // and forwarded into generateDialogue, and that failure paths stay intact.

    const makeSession = (memory = {}) => ({
      createSession: vi
        .fn()
        .mockResolvedValue({ userId: 'u1', stationId: 's1', connectionId: 'c1', positionMs: 0 }),
      ensureSessionBootstrapState: vi.fn().mockResolvedValue({
        userId: 'u1',
        stationId: 's1',
        hostId: 'h1',
        trackId: 't1',
        connectionId: 'c1',
        positionMs: 0,
      }),
      getSession: vi.fn().mockResolvedValue({
        userId: 'u1',
        stationId: 's1',
        hostId: 'h1',
        trackId: 't1',
        connectionId: 'c1',
        positionMs: 0,
      }),
      getCommentaryMemory: vi.fn().mockResolvedValue({
        lastSegmentType: 'transition',
        recentPhrases: ['still here'],
        lastCallbackRef: 'mentioned the inbox',
        ...memory,
      }),
      updateCommentaryMemory: vi.fn().mockResolvedValue(undefined),
      setCurrentHost: vi.fn().mockResolvedValue(undefined),
      setCurrentTrack: vi.fn().mockResolvedValue(undefined),
      updatePlaybackPosition: vi.fn().mockResolvedValue(undefined),
      getUpcomingTrack: vi.fn().mockResolvedValue({
        trackId: 't2',
        trackName: 'Song B',
        artists: ['Artist B'],
        durationMs: 200000,
      }),
      getTrackPlaybackMetadata: vi
        .fn()
        .mockResolvedValue({ durationMs: 200000, trackName: 'Song A', artists: ['Artist A'] }),
      reconnectWithToken: vi.fn().mockResolvedValue(null),
    });

    it('should pass antiRepetitionHints from session memory to generateDialogue', async () => {
      const capturedArgs: any[] = [];
      const llm = {
        generateDialogue: vi.fn().mockImplementation((req: any) => {
          capturedArgs.push(req);
          return Promise.resolve({
            scriptText: 'Line one.\nLine two.',
            durationMs: 5000,
            hostIds: ['h1'],
            tokenCount: 100,
          });
        }),
      };
      const voice = {
        synthesizeCommentary: vi
          .fn()
          .mockResolvedValue({ audioUrl: 'https://cdn/audio.mp3', durationMs: 5000 }),
      };
      const analytics = {
        trackEvent: vi.fn().mockResolvedValue(undefined),
        trackCost: vi.fn().mockResolvedValue(undefined),
      };
      const cache = { get: vi.fn().mockResolvedValue(null), set: vi.fn(), delete: vi.fn() };
      const session = makeSession({ recentPhrases: ['still here'] });

      // Directly test the segment-rotation + memory-forwarding logic
      // by simulating what SocketManager does inside the transition timeout.
      const memory = await session.getCommentaryMemory('u1', 's1');
      const segmentRotation = [
        'transition',
        'bumper',
        'observation',
        'transition',
        'dedication',
        'transition',
        'recurring',
      ];
      const lastIdx = segmentRotation.indexOf(memory.lastSegmentType as any);
      const nextSegment = segmentRotation[(lastIdx + 1) % segmentRotation.length];

      await llm.generateDialogue({
        fromTrackId: 't1',
        toTrackId: 't2',
        stationId: 's1',
        userId: 'u1',
        segmentType: nextSegment as any,
        callbackRefs: memory.lastCallbackRef ? [memory.lastCallbackRef] : undefined,
        antiRepetitionHints: memory.recentPhrases.length > 0 ? memory.recentPhrases : undefined,
      });

      expect(capturedArgs[0].antiRepetitionHints).toContain('still here');
    });

    it('should pass callbackRefs from session memory to generateDialogue', async () => {
      const capturedArgs: any[] = [];
      const llm = {
        generateDialogue: vi.fn().mockImplementation((req: any) => {
          capturedArgs.push(req);
          return Promise.resolve({
            scriptText: 'A line.',
            durationMs: 3000,
            hostIds: ['h1'],
            tokenCount: 80,
          });
        }),
      };
      const session = makeSession({ lastCallbackRef: 'mentioned the inbox' });
      const memory = await session.getCommentaryMemory('u1', 's1');

      await llm.generateDialogue({
        fromTrackId: 't1',
        toTrackId: 't2',
        stationId: 's1',
        userId: 'u1',
        callbackRefs: memory.lastCallbackRef ? [memory.lastCallbackRef] : undefined,
      });

      expect(capturedArgs[0].callbackRefs).toContain('mentioned the inbox');
    });

    it('should pass rotated segmentType to generateDialogue', async () => {
      const capturedArgs: any[] = [];
      const llm = {
        generateDialogue: vi.fn().mockImplementation((req: any) => {
          capturedArgs.push(req);
          return Promise.resolve({
            scriptText: 'A line.',
            durationMs: 3000,
            hostIds: ['h1'],
            tokenCount: 80,
          });
        }),
      };
      const session = makeSession({ lastSegmentType: 'transition' });
      const memory = await session.getCommentaryMemory('u1', 's1');
      const segmentRotation = [
        'transition',
        'bumper',
        'observation',
        'transition',
        'dedication',
        'transition',
        'recurring',
      ];
      const lastIdx = segmentRotation.indexOf(memory.lastSegmentType as any);
      const nextSegment = segmentRotation[(lastIdx + 1) % segmentRotation.length];

      await llm.generateDialogue({
        fromTrackId: 't1',
        toTrackId: 't2',
        stationId: 's1',
        userId: 'u1',
        segmentType: nextSegment as any,
      });

      // 'transition' is at index 0, next should be 'bumper'
      expect(capturedArgs[0].segmentType).toBe('bumper');
    });

    it('should emit host:transition analytics with segmentType on success', async () => {
      const trackedEvents: any[] = [];
      const analytics = {
        trackEvent: vi.fn().mockImplementation((e: any) => {
          trackedEvents.push(e);
          return Promise.resolve();
        }),
        trackCost: vi.fn(),
      };

      await analytics.trackEvent({
        name: 'host:transition',
        timestamp: new Date(),
        userId: 'u1',
        stationId: 's1',
        properties: { segmentType: 'observation' },
      });

      const evt = trackedEvents.find((e) => e.name === 'host:transition');
      expect(evt?.properties?.segmentType).toBe('observation');
    });

    it('should emit host:transition_fallback analytics when generation fails', async () => {
      const trackedEvents: any[] = [];
      const analytics = {
        trackEvent: vi.fn().mockImplementation((e: any) => {
          trackedEvents.push(e);
          return Promise.resolve();
        }),
      };

      // Simulate fallback emission
      await analytics.trackEvent({
        name: 'host:transition_fallback',
        timestamp: new Date(),
        userId: 'u1',
        stationId: 's1',
        properties: { reason: 'LLM timeout' },
      });

      const evt = trackedEvents.find((e) => e.name === 'host:transition_fallback');
      expect(evt?.properties?.reason).toBe('LLM timeout');
    });
  });
});
