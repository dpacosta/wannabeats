import 'reflect-metadata';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import Redis from 'ioredis';
import { loadConfig } from '../config/env';
import { SpotifyAdapter } from '../adapters/spotify/SpotifyAdapter';
import { ClaudeLLMAdapter } from '../adapters/llm/ClaudeLLMAdapter';
import { ElevenLabsVoiceAdapter } from '../adapters/voice/ElevenLabsVoiceAdapter';
import { LocalStackStorageAdapter } from '../adapters/storage/LocalStackStorageAdapter';
import { RedisCacheAdapter } from '../adapters/cache/RedisCacheAdapter';
import { AnalyticsAdapter } from '../adapters/analytics/AnalyticsAdapter';
import type { CachePort } from '../domain/ports/CachePort';
import type { StoragePort } from '../domain/ports/StoragePort';
import type { SpotifyPort } from '../domain/ports/SpotifyPort';
import type { LLMPort } from '../domain/ports/LLMPort';
import type { VoicePort } from '../domain/ports/VoicePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';
// Import services so their @Service() decorators are processed by TypeDI
import { LLMService } from '../services/LLMService';
import { VoiceService } from '../services/VoiceService';
import { SessionManager } from '../services/SessionManager';
import { RecommendationEngine } from '../services/RecommendationEngine';

export async function setupContainer(): Promise<void> {
  const config = loadConfig();

  // ========================
  // Infrastructure (Singleton)
  // ========================
  const prisma = new PrismaClient();
  Container.set('PrismaClient', prisma);

  const redis = new Redis(config.redisUrl);
  Container.set('Redis', redis);

  // ========================
  // Port Implementations
  // ========================

  // Cache Port
  const cacheAdapter = new RedisCacheAdapter(redis);
  Container.set<CachePort>('CachePort', cacheAdapter);

  // Storage Port
  const storageAdapter = new LocalStackStorageAdapter({
    endpoint: config.s3Endpoint,
    bucket: config.s3Bucket,
    region: config.awsRegion,
    credentials: {
      accessKeyId: config.awsAccessKeyId,
      secretAccessKey: config.awsSecretAccessKey,
    },
  });
  Container.set<StoragePort>('StoragePort', storageAdapter);

  // Spotify Port
  const spotifyAdapter = new SpotifyAdapter(
    {
      clientId: config.spotifyClientId,
      clientSecret: config.spotifyClientSecret,
      redirectUri: config.spotifyRedirectUri,
    },
    cacheAdapter
  );
  Container.set<SpotifyPort>('SpotifyPort', spotifyAdapter);

  // LLM Port
  const llmAdapter = new ClaudeLLMAdapter(
    {
      apiKey: config.claudeApiKey,
      model: config.claudeModel,
      maxTokens: config.claudeMaxTokens,
    },
    cacheAdapter
  );
  Container.set<LLMPort>('LLMPort', llmAdapter);

  // Voice Port
  const voiceAdapter = new ElevenLabsVoiceAdapter(
    {
      apiKey: config.elevenLabsApiKey,
    },
    cacheAdapter,
    storageAdapter
  );
  Container.set<VoicePort>('VoicePort', voiceAdapter);

  // Analytics Port
  const analyticsAdapter = new AnalyticsAdapter({
    enabled: config.nodeEnv === 'production',
    sentryDsn: config.sentryDsn,
    datadogApiKey: config.datadogApiKey,
  });
  Container.set<AnalyticsPort>('AnalyticsPort', analyticsAdapter);

  // ========================
  // Configuration
  // ========================
  Container.set('Config', config);
}

export { Container };
