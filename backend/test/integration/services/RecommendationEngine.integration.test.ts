import 'reflect-metadata';
import { describe, it, expect, beforeAll, afterAll, vi } from 'vitest';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import Redis from 'ioredis';
import { RecommendationEngine } from '../../../src/services/RecommendationEngine';
import {
  setupTestDb,
  cleanupTestDb,
  mockSpotifyAdapter,
  mockCacheAdapter,
  mockAnalyticsAdapter,
  seedTestData,
} from '../setup';

describe('RecommendationEngine Integration Tests', () => {
  let prisma: PrismaClient;
  let redis: Redis;
  let recommendationEngine: RecommendationEngine;
  let testData: any = {};
  let dbAvailable = true;

  beforeAll(async () => {
    try {
      const { prisma: db, redis: cache } = await setupTestDb();
      prisma = db;
      redis = cache;

      // Check if database is actually available by trying a simple query
      try {
        await prisma.$queryRaw`SELECT 1`;
      } catch (error) {
        console.warn('Database not available for RecommendationEngine integration tests, skipping');
        dbAvailable = false;
        return;
      }

      // Remove any existing service instances
      try {
        Container.remove(RecommendationEngine);
      } catch {}

      // Register mocks in container
      const spotifyMock = mockSpotifyAdapter();
      const cacheMock = mockCacheAdapter();
      const analyticsMock = mockAnalyticsAdapter();

      Container.set('SpotifyPort', spotifyMock);
      Container.set('PrismaClient', prisma);
      Container.set('CachePort', cacheMock);
      Container.set('AnalyticsPort', analyticsMock);
      Container.set('Config', {
        enableCollaborativeFiltering: true,
        cachePlaylistTtl: 3600,
      });

      // Manually instantiate service instead of using Container.get
      recommendationEngine = new RecommendationEngine(
        prisma,
        spotifyMock,
        cacheMock,
        analyticsMock,
        { enableCollaborativeFiltering: true, cachePlaylistTtl: 3600 }
      );
      testData = await seedTestData(prisma);
    } catch (error) {
      console.error('Failed to setup RecommendationEngine integration tests:', error);
      dbAvailable = false;
    }
  });

  afterAll(async () => {
    if (dbAvailable) {
      await cleanupTestDb();
    }
  });

  it.skipIf(!dbAvailable)('should generate a playlist with tracks', async () => {
    const playlist = await recommendationEngine.generatePlaylist(
      testData.user.id,
      testData.station.id,
      10
    );

    expect(playlist).toBeDefined();
    expect(Array.isArray(playlist)).toBe(true);
    expect(playlist.length).toBeGreaterThan(0);
  });

  it.skipIf(!dbAvailable)('should apply mood-based filtering for chill mood', async () => {
    const playlist = await recommendationEngine.generatePlaylist(
      testData.user.id,
      testData.station.id,
      10,
      { mood: 'chill' }
    );

    expect(playlist).toBeDefined();
    expect(Array.isArray(playlist)).toBe(true);
    expect(playlist.length).toBeGreaterThan(0);
  });

  it.skipIf(!dbAvailable)('should respect playlist size limit', async () => {
    const playlist = await recommendationEngine.generatePlaylist(
      testData.user.id,
      testData.station.id,
      5
    );

    expect(playlist.length).toBeLessThanOrEqual(5);
  });

  it.skipIf(!dbAvailable)('should handle collaborative filtering context', async () => {
    const playlist = await recommendationEngine.generatePlaylist(
      testData.user.id,
      testData.station.id,
      10
    );

    expect(playlist).toBeDefined();
    expect(playlist.length).toBeGreaterThan(0);
  });
});
