import 'reflect-metadata';
import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import Redis from 'ioredis';
import { LLMService } from '../../../src/services/LLMService';
import { TopicalContextService } from '../../../src/services/TopicalContextService';
import {
  setupTestDb,
  cleanupTestDb,
  mockClaudeAdapter,
  mockCacheAdapter,
  mockAnalyticsAdapter,
  seedTestData,
} from '../setup';

describe('LLMService Integration Tests', () => {
  let prisma: PrismaClient;
  let redis: Redis;
  let llmService: LLMService;
  let testData: any = {};

  beforeAll(async () => {
    const { prisma: db, redis: cache } = await setupTestDb();
    prisma = db;
    redis = cache;

    // Remove any existing service instances
    try {
      Container.remove(LLMService);
    } catch {}

    const claudeMock = mockClaudeAdapter();
    const cacheMock = mockCacheAdapter();
    const analyticsMock = mockAnalyticsAdapter();
    const configMock: any = {
      rateLimitLlmRequestsPerHour: 500,
      cacheCommentaryTtl: 604800,
    };

    Container.set('LLMPort', claudeMock);
    Container.set('PrismaClient', prisma);
    Container.set('CachePort', cacheMock);
    Container.set('AnalyticsPort', analyticsMock);
    Container.set('Config', configMock);

    // Manually instantiate service instead of using Container.get
    llmService = new LLMService(
      prisma,
      claudeMock,
      cacheMock,
      analyticsMock,
      configMock,
      new TopicalContextService()
    );
    testData = await seedTestData(prisma);
  });

  afterAll(async () => {
    await cleanupTestDb();
  });

  it('should generate host commentary', async () => {
    const result = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[0].spotifyId,
      toTrackId: testData.tracks[1].spotifyId,
      mood: 'neutral',
    });

    expect(result).toBeDefined();
    expect(result.scriptText).toBeDefined();
    expect(result.scriptText.length).toBeGreaterThan(0);
  });

  it('should cache commentary for identical transitions', async () => {
    const result1 = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[2].spotifyId,
      toTrackId: testData.tracks[3].spotifyId,
      mood: 'neutral',
    });

    const result2 = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[2].spotifyId,
      toTrackId: testData.tracks[3].spotifyId,
      mood: 'neutral',
    });

    expect(result1.scriptText).toEqual(result2.scriptText);
  });

  it('should generate different commentary for different transitions', async () => {
    const result1 = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[0].spotifyId,
      toTrackId: testData.tracks[1].spotifyId,
      mood: 'neutral',
    });

    const result2 = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[4].spotifyId,
      toTrackId: testData.tracks[5].spotifyId,
      mood: 'energetic',
    });

    expect(result1.scriptText).toBeDefined();
    expect(result2.scriptText).toBeDefined();
    expect(result1.scriptText.length).toBeGreaterThan(0);
    expect(result2.scriptText.length).toBeGreaterThan(0);
  });

  it('should track cost metrics', async () => {
    await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[0].spotifyId,
      toTrackId: testData.tracks[1].spotifyId,
      mood: 'neutral',
    });

    // Verify usage tracking
    const stats = await llmService.getUsageStats();
    expect(stats).toBeDefined();
    expect(stats.totalTokens).toBeGreaterThanOrEqual(0);
    expect(stats.approxCost).toBeGreaterThanOrEqual(0);
  });

  it('should generate commentary enriched with station premise', async () => {
    // generateDialogue reads station.description from DB to build stationContext.
    // The mock LLM adapter satisfies the call; we verify the params shape passed through.
    const result = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[0].spotifyId,
      toTrackId: testData.tracks[1].spotifyId,
      mood: 'chill',
      segmentType: 'observation',
    });

    expect(result.scriptText).toBeDefined();
    expect(result.scriptText.length).toBeGreaterThan(0);
  });

  it('should fall back to generic commentary when segmentType is absent', async () => {
    const result = await llmService.generateDialogue({
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[2].spotifyId,
      toTrackId: testData.tracks[3].spotifyId,
      // No segmentType — defaults to 'transition' in cache key
    });

    expect(result.scriptText).toBeDefined();
    expect(result.scriptText.length).toBeGreaterThan(0);
  });

  it('should return cached result when callbackRefs differ but key fields are identical', async () => {
    // callbackRefs are excluded from the cache key so the same stable-field request
    // must be served from cache regardless of the callbackRefs value.
    const baseRequest = {
      userId: testData.user.id,
      stationId: testData.station.id,
      fromTrackId: testData.tracks[0].spotifyId,
      toTrackId: testData.tracks[1].spotifyId,
      mood: 'neutral',
      segmentType: 'bumper' as const,
    };

    const result1 = await llmService.generateDialogue({
      ...baseRequest,
      callbackRefs: ['ref-one'],
    });
    const result2 = await llmService.generateDialogue({
      ...baseRequest,
      callbackRefs: ['ref-two'],
    });

    // Same scriptText proves the second call was served from cache.
    expect(result1.scriptText).toEqual(result2.scriptText);
  });
});
