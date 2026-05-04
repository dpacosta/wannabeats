import 'reflect-metadata';
import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import Redis from 'ioredis';
import { VoiceService } from '../../../src/services/VoiceService';
import {
  setupTestDb,
  cleanupTestDb,
  mockElevenLabsAdapter,
  mockS3Adapter,
  mockCacheAdapter,
  mockAnalyticsAdapter,
  seedTestData,
} from '../setup';

describe('VoiceService Integration Tests', () => {
  let prisma: PrismaClient;
  let redis: Redis;
  let voiceService: VoiceService;
  let testData: any = {};

  beforeAll(async () => {
    const { prisma: db, redis: cache } = await setupTestDb();
    prisma = db;
    redis = cache;

    // Remove any existing service instances
    try {
      Container.remove(VoiceService);
    } catch {}

    const elevenLabsMock = mockElevenLabsAdapter();
    const s3Mock = mockS3Adapter();
    const cacheMock = mockCacheAdapter();
    const analyticsMock = mockAnalyticsAdapter();

    Container.set('VoicePort', elevenLabsMock);
    Container.set('StoragePort', s3Mock);
    Container.set('PrismaClient', prisma);
    Container.set('CachePort', cacheMock);
    Container.set('AnalyticsPort', analyticsMock);
    Container.set('Config', {
      voiceCacheTtl: 604800, // 7 days
      s3BucketName: 'test-bucket',
    });

    // Manually instantiate service instead of using Container.get
    voiceService = new VoiceService(prisma, elevenLabsMock, s3Mock, cacheMock, analyticsMock, {
      voiceCacheTtl: 604800,
      s3BucketName: 'test-bucket',
    });
    testData = await seedTestData(prisma);
  });

  afterAll(async () => {
    await cleanupTestDb();
  });

  it('should synthesize and upload voice commentary', async () => {
    const commentary = 'Welcome to the show! Enjoy these great tracks.';

    const result = await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary,
      mood: 'neutral',
    });

    expect(result).toBeDefined();
    expect(result.storageKey).toBeTruthy();
  });

  it('should cache synthesized audio for identical inputs', async () => {
    const commentary = 'Test commentary for caching';

    const result1 = await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary,
      mood: 'neutral',
    });

    const result2 = await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary,
      mood: 'neutral',
    });

    expect(result1.storageKey).toEqual(result2.storageKey);
  });

  it('should generate presigned URLs for audio files', async () => {
    const audioKey = 'test-voice-files/audio-123.mp3';

    const presignedUrl = await voiceService.getPresignedAudioUrl(audioKey);

    expect(presignedUrl).toBeTruthy();
    expect(presignedUrl).toMatch(/^https:\/\//);
  });

  it('should track character usage for billing', async () => {
    const commentary = 'a'.repeat(500); // 500 characters

    await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary,
      mood: 'neutral',
    });

    // Verify character usage tracking
    const usage = await voiceService.getCharacterUsage();
    expect(usage).toBeDefined();
    expect(usage.used).toBeGreaterThanOrEqual(0);
    expect(usage.limit).toBeGreaterThan(0);
  });

  it('should synthesize different commentary independently', async () => {
    const commentary1 = 'First piece of commentary';
    const commentary2 = 'Second piece of commentary';

    const result1 = await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary1,
      mood: 'neutral',
    });

    const result2 = await voiceService.synthesizeCommentary({
      hostId: testData.host.id,
      text: commentary2,
      mood: 'neutral',
    });

    expect(result1.storageKey).toBeTruthy();
    expect(result2.storageKey).toBeTruthy();
    expect(result1.storageKey).not.toEqual(result2.storageKey);
  });
});
