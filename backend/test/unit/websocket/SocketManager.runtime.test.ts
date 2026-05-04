import { beforeEach, afterEach, describe, expect, it, vi } from 'vitest';
import type { Socket } from 'socket.io';
import { SocketManager } from '../../../src/websocket/SocketManager';
import type { LLMService } from '../../../src/services/LLMService';
import type { VoiceService } from '../../../src/services/VoiceService';
import type { SessionManager } from '../../../src/services/SessionManager';
import type { CachePort } from '../../../src/domain/ports/CachePort';
import type { AnalyticsPort } from '../../../src/domain/ports/AnalyticsPort';

describe('SocketManager runtime behavior', () => {
  let socketManager: SocketManager;
  let mockLLM: Partial<LLMService>;
  let mockVoice: Partial<VoiceService>;
  let mockSession: Partial<SessionManager>;
  let mockCache: Partial<CachePort>;
  let mockAnalytics: Partial<AnalyticsPort>;
  let mockSocket: Partial<Socket>;

  beforeEach(() => {
    mockLLM = {
      generateDialogue: vi.fn().mockResolvedValue({
        scriptText: 'Transition commentary',
        hostIds: ['host-2'],
        tokenCount: 42,
      }),
    };

    mockVoice = {
      synthesizeCommentary: vi.fn().mockResolvedValue({
        audioUrl: 'https://example.com/commentary.mp3',
        durationMs: 2300,
        provider: 'test',
      }),
    };

    mockSession = {
      createSession: vi.fn(),
      ensureSessionBootstrapState: vi.fn(),
      getSession: vi.fn().mockResolvedValue({ hostId: 'host-1' }),
      setCurrentTrack: vi.fn().mockResolvedValue(undefined),
      setCurrentHost: vi.fn().mockResolvedValue(undefined),
      getTrackPlaybackMetadata: vi.fn(),
      getUpcomingTrack: vi.fn(),
      reconnectWithToken: vi.fn(),
      updatePlaybackPosition: vi.fn(),
      getCommentaryMemory: vi.fn().mockResolvedValue({
        lastSegmentType: undefined,
        recentPhrases: [],
        lastCallbackRef: undefined,
      }),
      updateCommentaryMemory: vi.fn().mockResolvedValue(undefined),
    };

    mockCache = {
      get: vi.fn() as any,
      set: vi.fn() as any,
      delete: vi.fn() as any,
    };

    mockAnalytics = {
      trackEvent: vi.fn().mockResolvedValue(undefined),
    };

    mockSocket = {
      id: 'socket-1',
      join: vi.fn(),
      leave: vi.fn(),
      emit: vi.fn(),
    };

    socketManager = new SocketManager(
      mockLLM as LLMService,
      mockVoice as VoiceService,
      mockSession as SessionManager,
      mockCache as CachePort,
      mockAnalytics as AnalyticsPort,
      {} as any
    );
  });

  afterEach(() => {
    vi.useRealTimers();
    vi.clearAllMocks();
  });

  it('bootstraps host and track on join before emitting session:established', async () => {
    const createSessionResult = {
      userId: 'user-1',
      stationId: 'station-1',
      hostId: undefined,
      trackId: undefined,
      positionMs: 0,
      connectionId: 'socket-1',
      reconnectToken: 'token-1',
      startedAt: new Date(),
      lastActivityAt: new Date(),
    };

    const bootstrapResult = {
      ...createSessionResult,
      hostId: 'host-1',
      trackId: 'track-1',
      positionMs: 12345,
    };

    (mockSession.createSession as any).mockResolvedValue(createSessionResult);
    (mockSession.ensureSessionBootstrapState as any).mockResolvedValue(bootstrapResult);
    (mockSession.getTrackPlaybackMetadata as any).mockResolvedValue({
      durationMs: 190000,
      trackName: 'Current Track',
      artists: ['Artist 1'],
      imageUrl: 'https://img.test/current-cover.jpg',
      playableUrl: 'https://audio.test/current.mp3',
    });

    const scheduleSpy = vi
      .spyOn(socketManager as any, 'scheduleHostTransition')
      .mockResolvedValue(undefined);

    await (socketManager as any).handleJoinStation(mockSocket, {
      userId: 'user-1',
      stationId: 'station-1',
    });

    expect(mockSession.ensureSessionBootstrapState).toHaveBeenCalledWith('user-1', 'station-1');
    expect(mockSocket.emit).toHaveBeenCalledWith('session:established', {
      sessionId: 'socket-1',
      reconnectToken: 'token-1',
      hostId: 'host-1',
      trackId: 'track-1',
      positionMs: 12345,
      trackName: 'Current Track',
      artists: ['Artist 1'],
      durationMs: 190000,
      imageUrl: 'https://img.test/current-cover.jpg',
      playableUrl: 'https://audio.test/current.mp3',
    });
    expect(scheduleSpy).toHaveBeenCalledWith('user-1', 'station-1', mockSocket, 'track-1', 12345);
  });

  it('schedules transition and upcoming events using real track metadata and position', async () => {
    vi.useFakeTimers();
    (mockSession.getTrackPlaybackMetadata as any).mockResolvedValue({
      durationMs: 240000,
      trackName: 'Track Name',
      artists: ['Artist A'],
      imageUrl: 'https://img.test/cover.jpg',
    });
    (mockSession.getUpcomingTrack as any).mockResolvedValue({
      trackId: 'track-next',
      durationMs: 210000,
      trackName: 'Next Track',
      artists: ['Artist B'],
      imageUrl: 'https://img.test/next-cover.jpg',
      playableUrl: 'https://audio.test/next.mp3',
    });

    await (socketManager as any).scheduleHostTransition(
      'user-1',
      'station-1',
      mockSocket,
      'track-current',
      60000
    );

    // 240000 duration - 60000 current position = 180000 remaining
    // upcoming emits at remaining - 20000 = 160000
    await vi.advanceTimersByTimeAsync(160000);

    expect(mockSocket.emit).toHaveBeenCalledWith('track:upcoming', {
      trackId: 'track-next',
      trackName: 'Next Track',
      artists: ['Artist B'],
      durationMs: 210000,
      imageUrl: 'https://img.test/next-cover.jpg',
      playableUrl: 'https://audio.test/next.mp3',
      upcomingInMs: 20000,
    });

    // transition runs at remaining - 5000 = 175000
    await vi.advanceTimersByTimeAsync(15000);

    expect(mockSocket.emit).toHaveBeenCalledWith(
      'host:changed',
      expect.objectContaining({
        fromHostId: 'host-1',
        toHostId: 'host-2',
        transitionMs: 175000,
        commentaryUrl: 'https://example.com/commentary.mp3',
      })
    );

    expect(mockLLM.generateDialogue).toHaveBeenCalledWith(
      expect.objectContaining({
        fromTrackId: 'track-current',
        toTrackId: 'track-next',
      })
    );
  });

  it('falls back to default timing when track metadata is unavailable', async () => {
    vi.useFakeTimers();
    (mockSession.getTrackPlaybackMetadata as any).mockResolvedValue(null);
    (mockSession.getUpcomingTrack as any).mockResolvedValue({
      trackId: 'track-next',
      durationMs: 190000,
      trackName: 'Next Track',
      artists: ['Artist C'],
      imageUrl: undefined,
      playableUrl: undefined,
    });

    await (socketManager as any).scheduleHostTransition(
      'user-1',
      'station-1',
      mockSocket,
      'track-current',
      0
    );

    // Fallback duration is 180000ms, so upcoming at 160000ms.
    await vi.advanceTimersByTimeAsync(160000);

    expect(mockSocket.emit).toHaveBeenCalledWith('track:upcoming', {
      trackId: 'track-next',
      trackName: 'Next Track',
      artists: ['Artist C'],
      durationMs: 190000,
      imageUrl: undefined,
      playableUrl: undefined,
      upcomingInMs: 20000,
    });
  });

  it('does not emit upcoming or transition when no upcoming track is resolved', async () => {
    vi.useFakeTimers();
    (mockSession.getTrackPlaybackMetadata as any).mockResolvedValue({
      durationMs: 200000,
      trackName: 'Current',
      artists: ['Artist X'],
      imageUrl: undefined,
    });
    (mockSession.getUpcomingTrack as any).mockResolvedValue(null);

    await (socketManager as any).scheduleHostTransition(
      'user-1',
      'station-1',
      mockSocket,
      'track-current',
      0
    );

    await vi.advanceTimersByTimeAsync(210000);

    expect(mockSocket.emit).not.toHaveBeenCalledWith('track:upcoming', expect.anything());
    expect(mockSocket.emit).not.toHaveBeenCalledWith('host:changed', expect.anything());
  });

  it('emits fallback host transition when LLM or TTS fails', async () => {
    vi.useFakeTimers();
    (mockSession.getTrackPlaybackMetadata as any).mockResolvedValue({
      durationMs: 200000,
      trackName: 'Current',
      artists: ['Artist X'],
      imageUrl: undefined,
    });
    (mockSession.getUpcomingTrack as any).mockResolvedValue({
      trackId: 'track-next',
      durationMs: 210000,
      trackName: 'Next',
      artists: ['Artist Y'],
      imageUrl: undefined,
      playableUrl: 'https://audio.test/next.mp3',
    });
    (mockLLM.generateDialogue as any).mockRejectedValue(new Error('LLM unavailable'));

    await (socketManager as any).scheduleHostTransition(
      'user-1',
      'station-1',
      mockSocket,
      'track-current',
      0
    );

    // 200000 duration, fallback at T-5s => 195000
    await vi.advanceTimersByTimeAsync(195000);

    expect(mockSocket.emit).toHaveBeenCalledWith(
      'host:changed',
      expect.objectContaining({
        fromHostId: 'host-1',
        toHostId: 'host-1',
        transitionMs: 195000,
      })
    );
    expect(mockSocket.emit).toHaveBeenCalledWith(
      'commentary:fallback',
      expect.objectContaining({
        transitionMs: 195000,
        hostId: 'host-1',
        toTrackId: 'track-next',
      })
    );
  });
});
