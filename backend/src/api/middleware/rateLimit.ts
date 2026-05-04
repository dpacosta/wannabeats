/**
 * Rate Limiting Middleware - Global and per-user rate limiting
 */

import express from 'express';
import { Container } from 'typedi';
import type { Config } from '../../config/env';
import type { CachePort } from '../../domain/ports/CachePort';

/**
 * Global rate limiter using Redis via CachePort.
 * - Identifies client by userId (if authenticated) or IP address
 * - Buckets requests into time windows using `windowMs`
 */
export const createRateLimitMiddleware =
  (maxRequests: number, windowMs: number) =>
  async (req: express.Request, res: express.Response, next: express.NextFunction) => {
    try {
      const cache = Container.get('CachePort');
      const config = Container.get('Config');

      const identifier = (req as any).userId || req.ip || 'unknown';
      const windowKey = Math.floor(Date.now() / windowMs);
      const key = `ratelimit:${identifier}:${windowKey}`;

      const count = await cache.increment(key, 1);

      // Ensure TTL is set for the bucket (set only when first created)
      if (count === 1) {
        // TTL in seconds
        const ttlSec = Math.ceil(windowMs / 1000);
        await cache.set(key, String(count), ttlSec);
      }

      if (count > maxRequests) {
        res.setHeader('Retry-After', String(Math.ceil(windowMs / 1000)));
        return res.status(429).json({ error: 'Too many requests' });
      }

      return next();
    } catch (error) {
      console.error('Rate limit middleware error:', error);
      // Fail-open: allow request if rate limiter fails to avoid outage
      return next();
    }
  };

// Default middleware using values from config
export const rateLimitMiddleware = (
  req: express.Request,
  res: express.Response,
  next: express.NextFunction
) => {
  try {
    const config = Container.get('Config');
    const middleware = createRateLimitMiddleware(
      config.rateLimitMaxRequests,
      config.rateLimitWindowMs
    );
    // call the generated middleware
    (middleware as any)(req, res, next);
  } catch (error) {
    console.error('Rate limit middleware bootstrap error:', error);
    next();
  }
};
