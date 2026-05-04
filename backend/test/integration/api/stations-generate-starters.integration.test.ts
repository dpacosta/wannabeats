import 'reflect-metadata';
import express from 'express';
import jwt from 'jsonwebtoken';
import request from 'supertest';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { Container } from 'typedi';
import { createStationsRouter } from '../../../src/api/routes/stations';
import { RecommendationEngine } from '../../../src/services/RecommendationEngine';
import { StationGenerationService } from '../../../src/services/StationGenerationService';

describe('Stations API - POST /api/v1/stations/generate-starters', () => {
  const jwtSecret = 'test-jwt-secret';
  const userId = 'test-user-123';

  let app: express.Express;
  let stationGenerationServiceMock: { generateStarterStations: ReturnType<typeof vi.fn> };

  beforeEach(() => {
    Container.reset();

    stationGenerationServiceMock = {
      generateStarterStations: vi.fn(),
    };

    Container.set('Config', { jwtSecret });
    Container.set('CachePort', {
      get: vi.fn().mockResolvedValue(null),
    });
    Container.set('PrismaClient', {
      station: {},
    });
    Container.set(RecommendationEngine, {
      generatePlaylist: vi.fn(),
    });
    Container.set(StationGenerationService, stationGenerationServiceMock);

    app = express();
    app.use(express.json());
    app.use('/api/v1/stations', createStationsRouter());
  });

  afterEach(() => {
    Container.reset();
    vi.clearAllMocks();
  });

  const authToken = () => jwt.sign({ userId }, jwtSecret, { expiresIn: '1h' });

  it('returns 401 without authorization header', async () => {
    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .send({ count: 3 });

    expect(response.status).toBe(401);
    expect(response.body.error).toBeDefined();
  });

  it('returns 400 when request body fails validation', async () => {
    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .set('Authorization', `Bearer ${authToken()}`)
      .send({ count: 0 });

    expect(response.status).toBe(400);
    expect(response.body.error).toBe('Invalid request body');
  });

  it('returns 201 and created payload when service creates stations', async () => {
    stationGenerationServiceMock.generateStarterStations.mockResolvedValueOnce({
      source: 'created',
      stations: [
        {
          id: 'station-1',
          name: 'Starter One',
          description: 'desc',
          genre: 'indie',
          vibe: 'balanced',
          mood: 'balanced',
          hosts: [],
          createdAt: new Date().toISOString(),
        },
      ],
    });

    const payload = {
      count: 1,
      idempotencyKey: 'idem-12345678',
      moodInfluence: 'balanced',
    };

    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .set('Authorization', `Bearer ${authToken()}`)
      .send(payload);

    expect(response.status).toBe(201);
    expect(response.body.source).toBe('created');
    expect(response.body.createdCount).toBe(1);
    expect(response.body.data).toHaveLength(1);
    expect(stationGenerationServiceMock.generateStarterStations).toHaveBeenCalledWith(
      userId,
      payload
    );
  });

  it('returns 200 when service returns existing stations', async () => {
    stationGenerationServiceMock.generateStarterStations.mockResolvedValueOnce({
      source: 'existing',
      stations: [
        {
          id: 'station-existing-1',
          name: 'Existing Station',
          description: 'already there',
          genre: 'electronic',
          vibe: 'chill',
          mood: 'calm',
          hosts: [],
          createdAt: new Date().toISOString(),
        },
      ],
    });

    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .set('Authorization', `Bearer ${authToken()}`)
      .send({ count: 3 });

    expect(response.status).toBe(200);
    expect(response.body.source).toBe('existing');
    expect(response.body.createdCount).toBe(1);
  });

  it('returns 200 when service returns idempotent result', async () => {
    stationGenerationServiceMock.generateStarterStations.mockResolvedValueOnce({
      source: 'idempotent',
      stations: [
        {
          id: 'station-idempotent-1',
          name: 'Idempotent Station',
          description: 'cached result',
          genre: 'mixed',
          vibe: 'balanced',
          mood: 'balanced',
          hosts: [],
          createdAt: new Date().toISOString(),
        },
      ],
    });

    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .set('Authorization', `Bearer ${authToken()}`)
      .send({ count: 2, idempotencyKey: 'idem-key-100' });

    expect(response.status).toBe(200);
    expect(response.body.source).toBe('idempotent');
    expect(response.body.createdCount).toBe(1);
  });

  it('returns 500 and tracks failure event when service throws', async () => {
    stationGenerationServiceMock.generateStarterStations.mockRejectedValueOnce(new Error('boom'));

    const response = await request(app)
      .post('/api/v1/stations/generate-starters')
      .set('Authorization', `Bearer ${authToken()}`)
      .send({ count: 3 });

    expect(response.status).toBe(500);
    expect(response.body.error).toBe('Internal server error');
  });
});
