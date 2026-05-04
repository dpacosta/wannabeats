/**
 * LLM Service - Wrapper around LLMPort for multi-host dialogue
 * Handles host personality selection, dialogue generation, and caching
 */

import 'reflect-metadata';
import { Service, Inject } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type {
  LLMPort,
  CommentaryGenerationParams,
  LlmStationContext,
  SegmentType,
} from '../domain/ports/LLMPort';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';
import type { Config } from '../config/env';
import { TopicalContextService } from './TopicalContextService';

interface DialogueRequest {
  fromTrackId: string;
  toTrackId: string;
  stationId: string;
  hostIds?: string[]; // If not provided, auto-select based on schedule
  userId?: string;
  mood?: string;
  /** Structural drop type — drives tone and length variation. */
  segmentType?: SegmentType;
  /**
   * Short-lived session callbacks the LLM may reference. Excluded from cache key.
   * Sourced from SessionManager.getCommentaryMemory.
   */
  callbackRefs?: string[];
  /**
   * Recent phrases that must not be repeated. Excluded from cache key.
   * Sourced from SessionManager.getCommentaryMemory.
   */
  antiRepetitionHints?: string[];
}

interface DialogueResult {
  scriptText: string;
  durationMs: number;
  hostIds: string[];
  audioUrl?: string; // Populated after voice synthesis
  tokenCount: number;
}

@Service()
export class LLMService {
  private rateLimitMap = new Map<string, { count: number; resetTime: number }>();

  constructor(
    @Inject('PrismaClient') private prisma: PrismaClient,
    @Inject('LLMPort') private llm: LLMPort,
    @Inject('CachePort') private cache: CachePort,
    @Inject('AnalyticsPort') private analytics: AnalyticsPort,
    @Inject('Config') private config: Config,
    private topicalContext: TopicalContextService
  ) {}

  /**
   * Generate multi-host dialogue for track transition
   * Automatically selects hosts based on schedule if not specified
   */
  async generateDialogue(request: DialogueRequest): Promise<DialogueResult> {
    const cacheKey = this.buildDialogueCacheKey(request);

    // Check cache first
    const cached = await this.cache.get<DialogueResult>(cacheKey);
    if (cached) {
      return cached;
    }

    // Check rate limit
    if (request.userId) {
      this.checkRateLimit(request.userId);
    }

    try {
      // Get tracks
      const [fromTrack, toTrack] = await Promise.all([
        this.prisma.track.findFirst({
          where: {
            OR: [{ id: request.fromTrackId }, { spotifyId: request.fromTrackId }],
          },
        }),
        this.prisma.track.findFirst({
          where: {
            OR: [{ id: request.toTrackId }, { spotifyId: request.toTrackId }],
          },
        }),
      ]);

      if (!fromTrack || !toTrack) {
        throw new Error('Track not found');
      }

      // Select hosts (auto if not specified)
      let hostIds = request.hostIds || [];
      if (hostIds.length === 0) {
        hostIds = await this.selectHostsForStation(request.stationId);
      }

      if (hostIds.length === 0) {
        throw new Error('No hosts available for station');
      }

      // Fetch host personalities
      const hosts = await this.prisma.host.findMany({
        where: { id: { in: hostIds } },
        include: { personalities: true, voices: true },
      });

      const station = await this.prisma.station.findUnique({
        where: { id: request.stationId },
        select: { theme: true, description: true },
      });

      // Build station identity context when the station has enough data.
      const stationContext: LlmStationContext | undefined =
        station?.description || station?.theme
          ? {
              premise: [station.description, station.theme].filter(Boolean).join(' — '),
              bannedCliches: [],
              voiceWritingRules: [
                'Avoid quotation marks — ElevenLabs reads them as character voices',
                'Encode emotion in word and sentence choice, not punctuation',
                'Write short declarative sentences with natural pause points',
                'Do not end on a setup line — the punchline must be its own sentence',
              ],
            }
          : undefined;

      const userPreferences = request.userId
        ? await this.prisma.userPreference.findUnique({
            where: { userId: request.userId },
          })
        : null;

      // Build LLM parameters
      const personalities = hosts.map((host) => ({
        id: host.id,
        name: host.name,
        tone: host.personalities[0]?.tone || 'casual',
        vocabulary: host.personalities[0]?.vocabulary || [],
        catchphrases: host.personalities[0]?.catchphrases || [],
        topics: host.personalities[0]?.topics || [],
        stylePrompt: host.personalities[0]?.stylePrompt || '',
      }));

      const params: CommentaryGenerationParams = {
        fromTrack: {
          name: fromTrack.name,
          artists: fromTrack.artists,
        },
        toTrack: {
          name: toTrack.name,
          artists: toTrack.artists,
        },
        hosts: personalities,
        mood: request.mood,
        userPreferences: userPreferences
          ? {
              genres: userPreferences.genres,
              artists: userPreferences.artists,
              moods: userPreferences.moods,
              tonePreference: userPreferences.tonePreference || undefined,
              energyPreference: userPreferences.energyPreference || undefined,
              hostAffinity: userPreferences.hostAffinity,
              exclusions: {
                artists: userPreferences.excludeArtists,
                genres: userPreferences.excludeGenres,
                topics: userPreferences.excludeTopics,
              },
            }
          : undefined,
        topicalSummaries: this.topicalContext.getCuratedTopicalSummaries({
          stationTheme: station?.theme || undefined,
          hostTopics: personalities.flatMap((host) => host.topics),
          limit: 3,
        }),
        stationContext,
        segmentType: request.segmentType,
        // Runtime-only: excluded from cache key, varies per session.
        callbackRefs: request.callbackRefs,
        antiRepetitionHints: request.antiRepetitionHints,
      };

      // Generate dialogue
      const commentary = await this.llm.generateCommentary(params);

      // Track cost
      await this.analytics.trackCost({
        service: 'claude',
        amount: (commentary.tokenCount * 3) / 1_000_000, // Approximate cost per token
        timestamp: new Date(),
        metadata: {
          stationId: request.stationId,
          hostCount: hostIds.length,
          segmentType: request.segmentType,
        },
      });

      await this.analytics.trackEvent({
        name: 'commentary:generated',
        timestamp: new Date(),
        userId: request.userId,
        stationId: request.stationId,
        properties: {
          segmentType: request.segmentType,
          tokenCount: commentary.tokenCount,
          hadStationContext: Boolean(stationContext),
          hadCallbackRefs: Boolean(request.callbackRefs?.length),
        },
      });

      const result: DialogueResult = {
        scriptText: commentary.scriptText,
        durationMs: commentary.durationEstimateMs,
        hostIds,
        tokenCount: commentary.tokenCount,
      };

      // Cache for 7 days
      await this.cache.set(cacheKey, result, this.config.cacheCommentaryTtl);

      return result;
    } catch (error) {
      console.error('LLM dialogue generation error:', error);
      throw error;
    }
  }

  /**
   * Generate batch of dialogues for pre-caching (off-peak job)
   */
  async generateDialogueBatch(requests: DialogueRequest[]): Promise<DialogueResult[]> {
    const results: DialogueResult[] = [];

    for (const request of requests) {
      try {
        const result = await this.generateDialogue(request);
        results.push(result);

        // Small delay to respect rate limits
        await new Promise((resolve) => setTimeout(resolve, 100));
      } catch (error) {
        console.error(`Failed to generate dialogue for transition:`, error);
      }
    }

    return results;
  }

  /**
   * Select hosts for a station based on current schedule
   * Maximum 2 hosts per program (MVP constraint)
   */
  private async selectHostsForStation(stationId: string): Promise<string[]> {
    const now = new Date();
    const currentHour = now.getHours();
    const dayOfWeek = now.getDay();

    // Find active hosts for this time slot
    const activeHosts = await this.prisma.stationHost.findMany({
      where: {
        stationId,
        // Check time-of-day scheduling
        OR: [
          {
            startHour: { lte: currentHour },
            endHour: { gte: currentHour },
          },
          {
            startHour: null,
            endHour: null, // Always active
          },
        ],
      },
      orderBy: { priority: 'asc' },
      take: 2, // Max 2 hosts per program (MVP)
    });

    return activeHosts.map((sh) => sh.hostId);
  }

  /**
   * Build cache key for dialogue.
   * Deliberately excludes callbackRefs and antiRepetitionHints (runtime-only, session-scoped)
   * so the 7-day commentary cache is not fragmented by per-session state.
   */
  private buildDialogueCacheKey(request: DialogueRequest): string {
    const sortedHostIds = (request.hostIds || []).sort().join(',');
    const key = `dialogue:${request.fromTrackId}:${request.toTrackId}:${sortedHostIds}:${request.mood || 'default'}:${request.segmentType || 'transition'}`;
    return `llm:${Buffer.from(key).toString('base64')}`;
  }

  /**
   * Rate limiting: max 500 LLM requests/hour per user
   */
  private checkRateLimit(userId: string): void {
    const now = Date.now();
    const limit = this.rateLimitMap.get(userId);

    if (!limit) {
      // First request
      this.rateLimitMap.set(userId, { count: 1, resetTime: now + 3600000 });
      return;
    }

    if (now > limit.resetTime) {
      // Reset window
      this.rateLimitMap.set(userId, { count: 1, resetTime: now + 3600000 });
      return;
    }

    if (limit.count >= this.config.rateLimitLlmRequestsPerHour) {
      throw new Error(
        `Rate limit exceeded: max ${this.config.rateLimitLlmRequestsPerHour} requests/hour`
      );
    }

    limit.count++;
  }

  /**
   * Get token usage stats for cost monitoring
   */
  async getUsageStats(): Promise<{ totalTokens: number; approxCost: number }> {
    const stats = await this.llm.getTokenUsageStats();
    return {
      totalTokens: stats.tokensUsed,
      approxCost: stats.approximateCost,
    };
  }
}
