/**
 * ElevenLabs Voice Adapter - Implements VoicePort using ElevenLabs TTS API
 * Documentation: https://docs.elevenlabs.io/api-reference
 */

import axios, { AxiosInstance } from 'axios';
import {
  VoicePort,
  TextToSpeechParams,
  AudioFileMetadata,
  VoiceProfile,
} from '../../domain/ports/VoicePort';
import { CachePort } from '../../domain/ports/CachePort';
import { StoragePort } from '../../domain/ports/StoragePort';

export interface ElevenLabsVoiceConfig {
  apiKey: string;
  modelId?: string;
}

export class ElevenLabsVoiceAdapter implements VoicePort {
  private axiosInstance: AxiosInstance;

  private modelId: string;

  constructor(
    config: ElevenLabsVoiceConfig,
    private cache: CachePort,
    private storage: StoragePort
  ) {
    this.modelId = config.modelId || 'eleven_monolog_100k_v1';
    this.axiosInstance = axios.create({
      baseURL: 'https://api.elevenlabs.io/v1',
      headers: {
        'xi-api-key': config.apiKey,
      },
      timeout: 30000,
    });
  }

  async synthesizeText(params: TextToSpeechParams): Promise<AudioFileMetadata> {
    const cacheKey = this.buildCacheKey(params);

    // Check cache first
    const cached = await this.cache.get<AudioFileMetadata>(cacheKey);
    if (cached) return cached;

    try {
      const response = await this.axiosInstance.post(
        `/text-to-speech/${params.voiceProfile.voiceId}`,
        {
          text: params.text,
          model_id: params.modelId || this.modelId,
          voice_settings: {
            stability: params.voiceProfile.stability,
            similarity_boost: params.voiceProfile.similarityBoost,
          },
        }
      );

      // Get audio buffer
      const audioBuffer = response.data;

      // Generate S3 key
      const timestamp = Date.now();
      const hash = Buffer.from(params.text).toString('base64').substring(0, 16);
      const s3Key = `commentary/${params.voiceProfile.voiceId}/${timestamp}-${hash}.mp3`;

      // Upload to S3
      const uploadResult = await this.storage.putObject({
        key: s3Key,
        body: audioBuffer,
        contentType: 'audio/mpeg',
        metadata: {
          text_hash: hash,
          voice_id: params.voiceProfile.voiceId,
          created_at: new Date().toISOString(),
        },
        expirationDays: 7, // Auto-cleanup after 7 days
      });

      // Get presigned URL
      const url = await this.storage.getPresignedUrl(s3Key, 604800); // 7 days

      const result: AudioFileMetadata = {
        url,
        durationMs: await this.estimateDuration(params.text),
        sizeBytes: audioBuffer.length,
        formatMimeType: 'audio/mpeg',
      };

      // Cache for 7 days
      await this.cache.set(cacheKey, result, 604800);

      return result;
    } catch (error) {
      console.error('ElevenLabs API error:', error);
      throw error;
    }
  }

  async synthesizeTextBatch(paramsList: TextToSpeechParams[]): Promise<AudioFileMetadata[]> {
    // Check cache for all items first
    const results: AudioFileMetadata[] = [];
    const uncachedParams: TextToSpeechParams[] = [];
    const uncachedIndices: number[] = [];

    for (let i = 0; i < paramsList.length; i++) {
      const cacheKey = this.buildCacheKey(paramsList[i]);
      const cached = await this.cache.get<AudioFileMetadata>(cacheKey);
      if (cached) {
        results[i] = cached;
      } else {
        uncachedParams.push(paramsList[i]);
        uncachedIndices.push(i);
      }
    }

    // Synthesize uncached items (with small delays to avoid rate limiting)
    if (uncachedParams.length > 0) {
      const synthesizedResults: AudioFileMetadata[] = [];
      for (const params of uncachedParams) {
        synthesizedResults.push(await this.synthesizeText(params));
        // Small delay to respect rate limits
        await new Promise((resolve) => setTimeout(resolve, 100));
      }

      for (let i = 0; i < synthesizedResults.length; i++) {
        results[uncachedIndices[i]] = synthesizedResults[i];
      }
    }

    return results;
  }

  async getAvailableVoices(): Promise<Array<{ voice_id: string; name: string; accent: string }>> {
    const cacheKey = 'elevenlabs:voices';
    const cached =
      await this.cache.get<Array<{ voice_id: string; name: string; accent: string }>>(cacheKey);
    if (cached) return cached;

    try {
      const response = await this.axiosInstance.get('/voices');
      const voices = response.data.voices.map((v: any) => ({
        voice_id: v.voice_id,
        name: v.name,
        accent: v.labels?.accent || 'unknown',
      }));

      // Cache for 24 hours
      await this.cache.set(cacheKey, voices, 86400);
      return voices;
    } catch (error) {
      console.error('Failed to fetch ElevenLabs voices:', error);
      throw error;
    }
  }

  async getVoiceDetails(voiceId: string): Promise<{
    voice_id: string;
    name: string;
    samples: Array<{ sample_id: string; file_name: string }>;
  }> {
    const cacheKey = `elevenlabs:voice:${voiceId}`;
    const cached = await this.cache.get<any>(cacheKey);
    if (cached) return cached;

    try {
      const response = await this.axiosInstance.get(`/voices/${voiceId}`);
      const details = {
        voice_id: response.data.voice_id,
        name: response.data.name,
        samples: response.data.samples || [],
      };

      // Cache for 24 hours
      await this.cache.set(cacheKey, details, 86400);
      return details;
    } catch (error) {
      console.error(`Failed to fetch ElevenLabs voice details for ${voiceId}:`, error);
      throw error;
    }
  }

  async getCharacterUsage(): Promise<{ characterCount: number; characterLimit: number }> {
    const cacheKey = 'elevenlabs:character_usage';
    const cached = await this.cache.get<{ characterCount: number; characterLimit: number }>(
      cacheKey
    );
    if (cached) return cached;

    try {
      const response = await this.axiosInstance.get('/user');
      const usage = {
        characterCount: response.data.character_count,
        characterLimit: response.data.character_limit,
      };

      // Cache for 1 hour
      await this.cache.set(cacheKey, usage, 3600);
      return usage;
    } catch (error) {
      console.error('Failed to fetch ElevenLabs character usage:', error);
      throw error;
    }
  }

  private buildCacheKey(params: TextToSpeechParams): string {
    const hash = Buffer.from(params.text).toString('base64').substring(0, 32);
    return `elevenlabs:synthesis:${params.voiceProfile.voiceId}:${hash}`;
  }

  private async estimateDuration(text: string): Promise<number> {
    // Estimate: average speech rate is 2.5 words per second
    const wordCount = text.split(' ').length;
    return Math.ceil((wordCount / 2.5) * 1000);
  }
}
