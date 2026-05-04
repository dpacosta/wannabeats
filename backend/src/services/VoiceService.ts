/**
 * Voice Service - Wrapper around VoicePort for commentary synthesis
 * Handles caching, S3 storage, and presigned URL generation
 */

import 'reflect-metadata';
import { Service, Inject } from 'typedi';
import { PrismaClient } from '@prisma/client';
import crypto from 'crypto';
import type { VoicePort, VoiceProfile } from '../domain/ports/VoicePort';
import type { StoragePort } from '../domain/ports/StoragePort';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';
import type { Config } from '../config/env';

interface SynthesisRequest {
  text: string;
  hostId: string;
  commentaryId?: string; // Link to commentary record
  voiceProfileId?: string;
}

interface SynthesisResult {
  audioUrl: string;
  durationMs: number;
  storageKey: string;
}

@Service()
export class VoiceService {
  constructor(
    @Inject('PrismaClient') private prisma: PrismaClient,
    @Inject('VoicePort') private voice: VoicePort,
    @Inject('StoragePort') private storage: StoragePort,
    @Inject('CachePort') private cache: CachePort,
    @Inject('AnalyticsPort') private analytics: AnalyticsPort,
    @Inject('Config') private config: Config
  ) {}

  /**
   * Synthesize text to speech and return presigned URL
   */
  async synthesizeCommentary(request: SynthesisRequest): Promise<SynthesisResult> {
    const cacheKey = this.buildCacheKey(request);

    // Check Redis cache first
    const cached = await this.cache.get<SynthesisResult>(cacheKey);
    if (cached) {
      return cached;
    }

    try {
      // Get host voice profile
      const hostVoiceProfile = await this.getHostVoiceProfile(
        request.hostId,
        request.voiceProfileId
      );

      if (!hostVoiceProfile) {
        throw new Error(`Voice profile not found for host ${request.hostId}`);
      }

      // Synthesize text
      const audioMetadata = await this.voice.synthesizeText({
        text: request.text,
        voiceProfile: hostVoiceProfile,
      });

      // Generate S3 key with metadata
      const storageKey = this.buildStorageKey(request.hostId, request.text);

      // Store metadata in database
      if (request.commentaryId) {
        await this.prisma.cachedCommentary.update({
          where: { id: request.commentaryId },
          data: {
            audioUrl: audioMetadata.url,
            audioKey: storageKey,
            durationMs: audioMetadata.durationMs,
          },
        });
      }

      const result: SynthesisResult = {
        audioUrl: audioMetadata.url,
        durationMs: audioMetadata.durationMs,
        storageKey,
      };

      // Cache for 7 days
      await this.cache.set(cacheKey, result, this.config.cacheCommentaryTtl);

      // Track cost
      await this.analytics.trackCost({
        service: 'elevenlabs',
        amount: (request.text.length * 0.000001) / 1000, // Rough estimate: $0.15 per 100k characters
        timestamp: new Date(),
        metadata: {
          hostId: request.hostId,
          textLength: request.text.length,
        },
      });

      return result;
    } catch (error) {
      console.error('Voice synthesis error:', error);
      throw error;
    }
  }

  /**
   * Batch synthesize multiple commentaries (off-peak job)
   */
  async synthesizeCommentaryBatch(requests: SynthesisRequest[]): Promise<SynthesisResult[]> {
    const results: SynthesisResult[] = [];

    for (const request of requests) {
      try {
        const result = await this.synthesizeCommentary(request);
        results.push(result);

        // Small delay to respect rate limits
        await new Promise((resolve) => setTimeout(resolve, 50));
      } catch (error) {
        console.error(`Failed to synthesize commentary:`, error);
      }
    }

    return results;
  }

  /**
   * Get presigned URL for audio file
   */
  async getPresignedAudioUrl(
    storageKey: string,
    expirationSeconds: number = 604800
  ): Promise<string> {
    return await this.storage.getPresignedUrl(storageKey, expirationSeconds);
  }

  /**
   * Get host voice profile
   */
  private async getHostVoiceProfile(
    hostId: string,
    voiceProfileId?: string
  ): Promise<VoiceProfile | null> {
    const voiceProfile = await this.prisma.hostVoiceProfile.findFirst({
      where: {
        hostId,
        ...(voiceProfileId ? { id: voiceProfileId } : {}),
      },
    });

    if (!voiceProfile) {
      return null;
    }

    return {
      voiceId: voiceProfile.voiceId,
      name: voiceProfile.voiceName,
      stability: voiceProfile.stability,
      similarityBoost: voiceProfile.similarityBoost,
    };
  }

  /**
   * Build cache key for synthesis result
   */
  private buildCacheKey(request: SynthesisRequest): string {
    const hash = Buffer.from(request.text).toString('base64').substring(0, 32);
    return `voice:${request.hostId}:${hash}`;
  }

  /**
   * Build S3 storage key
   */
  private buildStorageKey(hostId: string, text: string): string {
    const hash = crypto.createHash('sha256').update(text).digest('hex').substring(0, 16);
    const timestamp = Date.now();
    return `commentary/${hostId}/${timestamp}-${hash}.mp3`;
  }

  /**
   * Get character usage for cost tracking
   */
  async getCharacterUsage(): Promise<{ used: number; limit: number; percentUsed: number }> {
    const usage = await this.voice.getCharacterUsage();
    return {
      used: usage.characterCount,
      limit: usage.characterLimit,
      percentUsed: (usage.characterCount / usage.characterLimit) * 100,
    };
  }
}
