/**
 * Hosts Routes - Host management and personality configuration
 */

import express from 'express';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import { authMiddleware, type AuthenticatedRequest } from '../middleware/auth';

export const createHostsRouter = () => {
  const router = express.Router();
  const prisma = Container.get('PrismaClient');

  /**
   * GET /api/v1/hosts
   * List all hosts
   * Query params: limit (default 50), offset (default 0)
   */
  router.get('/', async (_req: express.Request, res: express.Response) => {
    try {
      const limit = Math.min(parseInt(_req.query.limit as string) || 50, 100);
      const offset = parseInt(_req.query.offset as string) || 0;

      const hosts = await prisma.host.findMany({
        take: limit,
        skip: offset,
        include: {
          voices: true,
        },
      });

      const total = await prisma.host.count();

      res.json({
        data: hosts,
        pagination: {
          total,
          limit,
          offset,
        },
      });
    } catch (error) {
      console.error('List hosts error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * GET /api/v1/hosts/:hostId
   * Get host details
   */
  router.get('/:hostId', async (req: express.Request, res: express.Response) => {
    try {
      const { hostId } = req.params;

      const host = await prisma.host.findUnique({
        where: { id: hostId },
        include: {
          voices: true,
        },
      });

      if (!host) {
        return void res.status(404).json({ error: 'Host not found' });
      }

      res.json(host);
    } catch (error) {
      console.error('Get host error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * POST /api/v1/hosts
   * Create new host (authenticated users only)
   * Body: { name, bio, tone, vocabulary, catchphrases[], topics[], voiceId }
   */
  router.post('/', authMiddleware, async (req: AuthenticatedRequest, res: express.Response) => {
    try {
      if (!req.userId) {
        return void res.status(401).json({ error: 'Unauthorized' });
      }

      const { name, description } = req.body;

      if (!name) {
        return void res.status(400).json({ error: 'Host name is required' });
      }

      const host = await prisma.host.create({
        data: {
          name,
          description: description || null,
          createdBy: req.userId,
        },
        include: {
          voices: true,
        },
      });

      res.status(201).json(host);
    } catch (error) {
      console.error('Create host error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * PUT /api/v1/hosts/:hostId
   * Update host personality (creator only)
   * Body: { name, bio, tone, vocabulary, catchphrases[], topics[] }
   */
  router.put(
    '/:hostId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { hostId } = req.params;
        const { name, description } = req.body;

        const host = await prisma.host.findUnique({
          where: { id: hostId },
        });

        if (!host) {
          return void res.status(404).json({ error: 'Host not found' });
        }

        if (host.createdBy !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        const updated = await prisma.host.update({
          where: { id: hostId },
          data: {
            ...(name && { name }),
            ...(description !== undefined && { description }),
            updatedAt: new Date(),
          },
          include: {
            voices: true,
          },
        });

        res.json(updated);
      } catch (error) {
        console.error('Update host error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * DELETE /api/v1/hosts/:hostId
   * Delete host (creator only)
   */
  router.delete(
    '/:hostId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { hostId } = req.params;

        const host = await prisma.host.findUnique({
          where: { id: hostId },
        });

        if (!host) {
          return void res.status(404).json({ error: 'Host not found' });
        }

        if (host.createdBy !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        await prisma.host.delete({
          where: { id: hostId },
        });

        res.json({ success: true });
      } catch (error) {
        console.error('Delete host error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/hosts/:hostId/schedule
   * Get host's broadcast schedule
   */
  router.get('/:hostId/schedule', async (req: express.Request, res: express.Response) => {
    try {
      const { hostId } = req.params;

      const schedules = await prisma.hostSchedule.findMany({
        where: {
          stationHost: { hostId },
        },
        include: { stationHost: true },
      });

      res.json({
        hostId,
        schedules,
      });
    } catch (error) {
      console.error('Get host schedule error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * POST /api/v1/hosts/:hostId/schedule
   * Create/update host broadcast schedule
   * Body: { programId, dayOfWeek, startHour, endHour }
   */
  router.post(
    '/:hostId/schedule',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { hostId } = req.params;
        const { stationHostId, startAt, endAt } = req.body;

        // Verify host ownership/permission
        const host = await prisma.host.findUnique({
          where: { id: hostId },
        });

        if (host?.createdBy !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        if (!stationHostId || !startAt || !endAt) {
          return void res
            .status(400)
            .json({ error: 'Missing required fields: stationHostId, startAt, endAt' });
        }

        const schedule = await prisma.hostSchedule.create({
          data: {
            stationHostId,
            startAt: new Date(startAt),
            endAt: new Date(endAt),
            isActive: true,
          },
        });

        res.status(201).json(schedule);
      } catch (error) {
        console.error('Create schedule error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * DELETE /api/v1/hosts/:hostId/schedule/:scheduleId
   * Remove host from broadcast schedule
   */
  router.delete(
    '/:hostId/schedule/:scheduleId',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response) => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const { hostId, scheduleId } = req.params;

        // Verify host ownership
        const host = await prisma.host.findUnique({
          where: { id: hostId },
        });

        if (host?.createdBy !== req.userId) {
          return void res.status(403).json({ error: 'Forbidden' });
        }

        await prisma.hostSchedule.delete({
          where: { id: scheduleId },
        });

        res.json({ success: true });
      } catch (error) {
        console.error('Delete schedule error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  return router;
};

export default createHostsRouter;
