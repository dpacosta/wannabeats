/**
 * Auth Middleware - JWT validation and user extraction
 */

import express from 'express';
import jwt from 'jsonwebtoken';
import { Container } from 'typedi';
import type { Config } from '../../config/env';
import type { CachePort } from '../../domain/ports/CachePort';

export interface AuthenticatedRequest extends express.Request {
  userId?: string;
  token?: string;
}

export const authMiddleware = async (
  req: AuthenticatedRequest,
  res: express.Response,
  next: express.NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader?.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Missing or invalid authorization header' });
    }

    const token = authHeader.substring(7);

    const config = Container.get('Config');

    try {
      const decoded = jwt.verify(token, config.jwtSecret) as { userId: string; iat: number };
      req.userId = decoded.userId;
      req.token = token;

      // Check token blacklist / revocation list in cache
      try {
        const cache = Container.get('CachePort');
        const val = await cache.get(`token:blacklist:${token}`);
        if (val) {
          return res.status(401).json({ error: 'Token revoked' });
        }
        return next();
      } catch (cacheErr) {
        console.error('Cache lookup error:', cacheErr);
        return res.status(500).json({ error: 'Internal server error' });
      }
    } catch (error) {
      return res.status(401).json({ error: 'Invalid or expired token' });
    }
  } catch (error) {
    console.error('Auth middleware error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
};

export const optionalAuthMiddleware = (
  req: AuthenticatedRequest,
  res: express.Response,
  next: express.NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader?.startsWith('Bearer ')) {
      return next();
    }

    const token = authHeader.substring(7);

    try {
      const config = Container.get('Config');
      const decoded = jwt.verify(token, config.jwtSecret) as { userId: string; iat: number };
      req.userId = decoded.userId;
      req.token = token;
    } catch (error) {
      // Silently ignore invalid token
    }

    next();
  } catch (error) {
    console.error('Auth middleware error:', error);
    next();
  }
};
