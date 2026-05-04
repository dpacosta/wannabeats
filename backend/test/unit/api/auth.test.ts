import { describe, it, expect, vi } from 'vitest';
import express from 'express';
import request from 'supertest';
import { Container } from 'typedi';

// Minimal auth router import
import createAuthRouter from '../../../src/api/routes/auth';

describe('Auth routes (unit-level)', () => {
  it('GET /login returns authUrl', async () => {
    // Register minimal Config and CachePort in TypeDI container for router
    Container.set('Config', {
      spotifyClientId: 'clientid',
      spotifyClientSecret: 'secret',
      spotifyRedirectUri: 'http://localhost/callback',
      jwtSecret: 'jwtsecret',
    });
    Container.set('CachePort', {
      get: async (k: string) => undefined,
      set: async (k: string, v: any, ttl?: number) => {},
      delete: async (k: string) => {},
    });

    const app = express();
    app.use(express.json());
    app.use('/api/v1/auth', createAuthRouter());

    const res = await request(app).get('/api/v1/auth/login');
    expect(res.status).toBe(200);
    expect(res.body).toHaveProperty('authUrl');
  });

  it('POST /callback rejects missing body', async () => {
    const app = express();
    app.use(express.json());
    app.use('/api/v1/auth', createAuthRouter());

    const res = await request(app).post('/api/v1/auth/callback').send({});
    expect([400, 403, 500]).toContain(res.status);
  });
});
