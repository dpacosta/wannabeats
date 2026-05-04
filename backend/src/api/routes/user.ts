/**
 * User Preferences Routes - Personalization and listening preferences
 */

import express from 'express';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type { Config } from '../../config/env';
import { authMiddleware, type AuthenticatedRequest } from '../middleware/auth';
import { resolveMonetizationContext } from '../../domain/monetization';

export const createUserRouter = () => {
  const router = express.Router();
  const prisma = Container.get('PrismaClient');
  const config = Container.get('Config');

  /**
   * GET /api/v1/user/preferences
   * Get current user's listening preferences
   */
  router.get(
    '/preferences',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        let preferences = await prisma.userPreference.findUnique({
          where: { userId: req.userId },
        });

        // Create default preferences if they don't exist
        if (!preferences) {
          preferences = await prisma.userPreference.create({
            data: {
              userId: req.userId,
              genres: [],
              artists: [],
              moods: [],
              tonePreference: null,
              energyPreference: 'balanced',
              hostAffinity: [],
              excludeArtists: [],
              excludeGenres: [],
              excludeTopics: [],
            },
          });
        }

        res.json({
          ...preferences,
          monetization: resolveMonetizationContext(config),
        });
      } catch (error) {
        console.error('Get preferences error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * PUT /api/v1/user/preferences
   * Update user's listening preferences
   * Body: { favoriteGenres[], favoriteTones[], dontPlayArtists[], dontPlayGenres[], energyLevel, moodFilter, exclusiveHosts[] }
   */
  router.put(
    '/preferences',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const normalized = normalizePreferencePayload(req.body);

        const updated = await prisma.userPreference.upsert({
          where: { userId: req.userId },
          create: {
            userId: req.userId,
            genres: normalized.genres || [],
            artists: normalized.artists || [],
            moods: normalized.moods || [],
            tonePreference: normalized.tonePreference || null,
            energyPreference: normalized.energyPreference || 'balanced',
            hostAffinity: normalized.hostAffinity || [],
            excludeArtists: normalized.excludeArtists || [],
            excludeGenres: normalized.excludeGenres || [],
            excludeTopics: normalized.excludeTopics || [],
          },
          update: {
            ...(normalized.genres !== undefined && { genres: normalized.genres }),
            ...(normalized.artists !== undefined && { artists: normalized.artists }),
            ...(normalized.moods !== undefined && { moods: normalized.moods }),
            ...(normalized.tonePreference !== undefined && {
              tonePreference: normalized.tonePreference,
            }),
            ...(normalized.energyPreference !== undefined && {
              energyPreference: normalized.energyPreference,
            }),
            ...(normalized.hostAffinity !== undefined && { hostAffinity: normalized.hostAffinity }),
            ...(normalized.excludeArtists !== undefined && {
              excludeArtists: normalized.excludeArtists,
            }),
            ...(normalized.excludeGenres !== undefined && {
              excludeGenres: normalized.excludeGenres,
            }),
            ...(normalized.excludeTopics !== undefined && {
              excludeTopics: normalized.excludeTopics,
            }),
            updatedAt: new Date(),
          },
        });

        res.json(updated);
      } catch (error) {
        console.error('Update preferences error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/user/history
   * Get user's listening history
   * Query params: limit (default 50), offset (default 0)
   */
  router.get(
    '/history',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const limit = Math.min(parseInt(req.query.limit as string) || 50, 500);
        const offset = parseInt(req.query.offset as string) || 0;

        const history = await prisma.listeningHistory.findMany({
          where: { userId: req.userId },
          orderBy: { playedAt: 'desc' },
          take: limit,
          skip: offset,
        });

        const total = await prisma.listeningHistory.count({
          where: { userId: req.userId },
        });

        res.json({
          data: history,
          pagination: {
            total,
            limit,
            offset,
          },
        });
      } catch (error) {
        console.error('Get history error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * POST /api/v1/user/history
   * Log a track play event
   * Body: { trackId, stationId, hostId, positionMs, durationMs }
   */
  router.post(
    '/history',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { trackId, stationId, hostId, positionMs, durationMs } = req.body;

        if (!trackId || !stationId) {
          return void res.status(400).json({ error: 'Missing required fields' });
        }

        const history = await prisma.listeningHistory.create({
          data: {
            userId: req.userId,
            trackId,
            stationId,
            durationMs: durationMs || 0,
            metadata: hostId || positionMs ? { hostId, positionMs } : undefined,
            playedAt: new Date(),
          },
        });

        res.status(201).json(history);
      } catch (error) {
        console.error('Log history error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/user/listening-stats
   * Get user's listening statistics
   */
  router.get(
    '/listening-stats',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);

        // Get stats from last 30 days
        const history = await prisma.listeningHistory.findMany({
          where: {
            userId: req.userId,
            playedAt: {
              gte: thirtyDaysAgo,
            },
          },
        });

        const totalTracks = history.length;
        const totalMinutes = history.reduce((sum, h) => sum + (h.durationMs || 0), 0) / 60000;
        const stationBreakdown = history.reduce(
          (acc, h) => {
            if (h.stationId) {
              acc[h.stationId] = (acc[h.stationId] || 0) + 1;
            }
            return acc;
          },
          {} as Record<string, number>
        );

        const hostBreakdown = history.reduce(
          (acc, h) => {
            const hostId = h.metadata?.hostId;
            if (hostId) {
              acc[hostId] = (acc[hostId] || 0) + 1;
            }
            return acc;
          },
          {} as Record<string, number>
        );

        res.json({
          period: 'last_30_days',
          stats: {
            totalTracks,
            totalMinutes: Math.round(totalMinutes),
            averageMinutesPerDay: Math.round(totalMinutes / 30),
            stationBreakdown,
            hostBreakdown,
          },
        });
      } catch (error) {
        console.error('Get stats error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/user/profile
   * Get user's profile information
   */
  router.get(
    '/profile',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const profile = await prisma.user.findUnique({
          where: { id: req.userId },
          select: {
            id: true,
            email: true,
            displayName: true,
            profileImage: true,
            createdAt: true,
            updatedAt: true,
          },
        });

        if (!profile) {
          return void res.status(404).json({ error: 'User not found' });
        }

        res.json({
          ...profile,
          monetization: resolveMonetizationContext(config),
        });
      } catch (error) {
        console.error('Get profile error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  return router;
};

interface NormalizedPreferencePayload {
  genres?: string[];
  artists?: string[];
  moods?: string[];
  tonePreference?: string | null;
  energyPreference?: string;
  hostAffinity?: string[];
  excludeArtists?: string[];
  excludeGenres?: string[];
  excludeTopics?: string[];
}

function normalizePreferencePayload(body: Record<string, any>): NormalizedPreferencePayload {
  return {
    genres: body.genres ?? body.favoriteGenres,
    artists: body.artists,
    moods: body.moods,
    tonePreference: body.tonePreference ?? body.favoriteTones?.[0] ?? undefined,
    energyPreference: body.energyPreference ?? body.energyLevel,
    hostAffinity: body.hostAffinity ?? body.exclusiveHosts,
    excludeArtists: body.excludeArtists ?? body.dontPlayArtists,
    excludeGenres: body.excludeGenres ?? body.dontPlayGenres,
    excludeTopics: body.excludeTopics,
  };
}

export default createUserRouter;
