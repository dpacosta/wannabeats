/**
 * Stations Routes - CRUD operations and playlist generation
 */

import express from 'express';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import { z } from 'zod';
import { authMiddleware, type AuthenticatedRequest } from '../middleware/auth';
import { validateBody } from '../middleware/validation';
import { RecommendationEngine } from '../../services/RecommendationEngine';
import { StationGenerationService } from '../../services/StationGenerationService';

export const createStationsRouter = () => {
  const router = express.Router();
  const recommendationEngine = Container.get(RecommendationEngine);
  const stationGenerationService = Container.get(StationGenerationService);
  const prisma = Container.get('PrismaClient');

  const generateStarterStationsSchema = z.object({
    count: z.number().int().min(1).max(5).default(3),
    idempotencyKey: z.string().min(8).max(128).optional(),
    moodInfluence: z.enum(['calm', 'energetic', 'balanced']).optional(),
  });

  /**
   * GET /api/v1/stations
   * List all stations for current user
   * Query params: limit (default 50), offset (default 0)
   */
  router.get('/', authMiddleware, async (req: AuthenticatedRequest, res: express.Response) => {
    try {
      if (!req.userId) {
        return void res.status(401).json({ error: 'Unauthorized' });
      }

      const limit = Math.min(parseInt(req.query.limit as string) || 50, 100);
      const offset = parseInt(req.query.offset as string) || 0;

      const stations = await prisma.station.findMany({
        where: {
          ownerId: req.userId,
        },
        take: limit,
        skip: offset,
        include: {
          hosts: true,
          followers: {
            where: {
              userId: req.userId,
            },
          },
        },
      });

      const total = await prisma.station.count({
        where: { ownerId: req.userId },
      });

      res.json({
        data: stations.map((s) => ({
          id: s.id,
          name: s.name,
          description: s.description,
          genre: s.genre,
          vibe: s.vibe,
          mood: s.mood,
          createdAt: s.createdAt,
          updatedAt: s.updatedAt,
          hosts: s.hosts,
          isFollowed: s.followers.length > 0,
          followerCount: s.followers.length,
        })),
        pagination: {
          total,
          limit,
          offset,
        },
      });
    } catch (error) {
      console.error('List stations error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * POST /api/v1/stations
   * Create new station
   * Body: { name, description, genre, vibe, mood, hostIds[] }
   */
  router.post('/', authMiddleware, async (req: AuthenticatedRequest, res: express.Response) => {
    try {
      if (!req.userId) {
        return void res.status(401).json({ error: 'Unauthorized' });
      }

      const { name, description, genre, vibe, mood, hostIds } = req.body;

      if (!name) {
        return void res.status(400).json({ error: 'Station name is required' });
      }

      const station = await prisma.station.create({
        data: {
          ownerId: req.userId,
          name,
          description: description || '',
          genre: genre || 'mixed',
          vibe: vibe || 'balanced',
          mood: mood || 'neutral',
          hosts: {
            create: hostIds ? hostIds.map((id: string) => ({ hostId: id })) : [],
          },
        },
        include: {
          hosts: true,
        },
      });

      res.status(201).json(station);
    } catch (error) {
      console.error('Create station error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * POST /api/v1/stations/generate-starters
   * Generate personalized starter stations for first-time users.
   */
  router.post(
    '/generate-starters',
    authMiddleware,
    validateBody(generateStarterStationsSchema),
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const payload = req.body as z.infer<typeof generateStarterStationsSchema>;
        const result = await stationGenerationService.generateStarterStations(req.userId, payload);

        const statusCode = result.source === 'created' ? 201 : 200;
        return void res.status(statusCode).json({
          data: result.stations,
          source: result.source,
          createdCount: result.stations.length,
        });
      } catch (error) {
        console.error('Generate starter stations error:', error);
        return void res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/stations/:stationId
   * Get station details
   */
  router.get(
    '/:stationId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        const { stationId } = req.params;

        const station = await prisma.station.findUnique({
          where: { id: stationId },
          include: {
            hosts: true,
            followers: {
              where: { userId: req.userId },
            },
          },
        });

        if (!station) {
          return void res.status(404).json({ error: 'Station not found' });
        }

        res.json({
          id: station.id,
          name: station.name,
          description: station.description,
          genre: station.genre,
          vibe: station.vibe,
          mood: station.mood,
          createdAt: station.createdAt,
          updatedAt: station.updatedAt,
          hosts: station.hosts,
          isFollowed: station.followers.length > 0,
          isOwner: station.ownerId === req.userId,
        });
      } catch (error) {
        console.error('Get station error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * PUT /api/v1/stations/:stationId
   * Update station (owner only)
   * Body: { name, description, genre, vibe, mood }
   */
  router.put(
    '/:stationId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { stationId } = req.params;
        const { name, description, genre, vibe, mood } = req.body;

        const station = await prisma.station.findUnique({
          where: { id: stationId },
        });

        if (!station) {
          return void res.status(404).json({ error: 'Station not found' });
        }

        if (station.ownerId !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        const updated = await prisma.station.update({
          where: { id: stationId },
          data: {
            ...(name && { name }),
            ...(description !== undefined && { description }),
            ...(genre && { genre }),
            ...(vibe && { vibe }),
            ...(mood && { mood }),
            updatedAt: new Date(),
          },
          include: {
            hosts: true,
          },
        });

        res.json(updated);
      } catch (error) {
        console.error('Update station error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * DELETE /api/v1/stations/:stationId
   * Delete station (owner only)
   */
  router.delete(
    '/:stationId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { stationId } = req.params;

        const station = await prisma.station.findUnique({
          where: { id: stationId },
        });

        if (!station) {
          return void res.status(404).json({ error: 'Station not found' });
        }

        if (station.ownerId !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        await prisma.station.delete({
          where: { id: stationId },
        });

        res.json({ success: true });
      } catch (error) {
        console.error('Delete station error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * POST /api/v1/stations/:stationId/playlist
   * Generate playlist for station (calls RecommendationEngine)
   * Query params: limit (default 50), seed (optional, for deterministic generation)
   * Returns: { tracks[], metadata }
   */
  router.post(
    '/:stationId/playlist',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { stationId } = req.params;
        const limit = Math.min(parseInt(req.query.limit as string) || 50, 200);

        const station = await prisma.station.findUnique({
          where: { id: stationId },
        });

        if (!station) {
          return void res.status(404).json({ error: 'Station not found' });
        }

        // Generate playlist using RecommendationEngine
        const playlist = await recommendationEngine.generatePlaylist(req.userId, stationId, limit);

        res.json({
          stationId,
          userId: req.userId,
          tracks: playlist,
          metadata: {
            generatedAt: new Date(),
            totalTracks: playlist.length,
            averageScore:
              playlist.length > 0
                ? playlist.reduce((sum: number, t: any) => sum + (t.score || 0), 0) /
                  playlist.length
                : 0,
          },
        });
      } catch (error) {
        console.error('Generate playlist error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * POST /api/v1/stations/:stationId/follow
   * Follow a station
   */
  router.post(
    '/:stationId/follow',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { stationId } = req.params;

        const station = await prisma.station.findUnique({
          where: { id: stationId },
        });

        if (!station) {
          return void res.status(404).json({ error: 'Station not found' });
        }

        // Create or update follow
        await prisma.stationFollow.upsert({
          where: {
            userId_stationId: {
              userId: req.userId,
              stationId,
            },
          },
          create: {
            userId: req.userId,
            stationId,
          },
          update: {},
        });

        res.json({ success: true });
      } catch (error) {
        console.error('Follow station error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * DELETE /api/v1/stations/:stationId/follow
   * Unfollow a station
   */
  router.delete(
    '/:stationId/follow',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { stationId } = req.params;

        await prisma.stationFollow.deleteMany({
          where: {
            userId: req.userId,
            stationId,
          },
        });

        res.json({ success: true });
      } catch (error) {
        console.error('Unfollow station error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  return router;
};

export default createStationsRouter;
